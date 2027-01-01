#DECLARE($bookingID : Integer; $startKL : Real; $endKL : Real; $operatorName : Text; $note : Text; $operationKey : Text) -> $result : Object
var $booking : cs.BookingsEntity
var $reading : cs.DeliveryReadingsEntity
var $tariff : cs.TariffsEntity
var $policy : cs.PolicyVersionsEntity
var $allocation : cs.AllocationLinesEntity
var $member : cs.MembersEntity
var $status; $obligations : Object
var $actualKL : Real
var $guardHeld; $locked; $transactionOpen; $overAllocation : Boolean
var $reason : Text
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The delivery could not be posted."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($operatorName="") | (Length($operatorName)>80))
		$reason:="An operator and operation identifier are required."
		throw(2301; $reason)
	End if
	If (($startKL<0) | ($endKL<$startKL) | ($endKL>90000000) | ($startKL#Round($startKL; 0)) | ($endKL#Round($endKL; 0)))
		$reason:="Meter readings must be non-negative whole kilolitres, with the end no lower than the start."
		throw(2302; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2303; $reason)
	End if
	$guardHeld:=True
	$booking:=ds.Bookings.get($bookingID)
	If ($booking=Null)
		$reason:="The booking no longer exists."
		throw(2304; $reason)
	End if
	$status:=$booking.lock()
	If (Not($status.success))
		$reason:="The booking is busy."
		throw(2305; $reason)
	End if
	$locked:=True
	$status:=$booking.reload()
	If (Not($status.success))
		$reason:="The booking could not be refreshed."
		throw(2306; $reason)
	End if
	$reading:=ds.DeliveryReadings.query("operationKey === :1"; $operationKey).first()
	If ($reading#Null)
		If (($reading.bookingID#$bookingID) | ($reading.revision#1) | ($reading.startKL#$startKL) | ($reading.endKL#$endKL) | ($reading.operatorName#$operatorName) | ($reading.operatorNote#$note))
			$reason:="This operation identifier belongs to a different reading."
			throw(2307; $reason)
		End if
		$result:=New object("ok"; True; "alreadyPosted"; True; "readingID"; $reading.ID; "actualKL"; $reading.actualKL; "chargeCents"; $reading.chargeCents; "overAllocation"; $reading.overAllocation; "message"; "This reading was already posted.")
	Else
		If ($booking.bookingState#"scheduled")
			$reason:="Only a scheduled booking can be posted."
			throw(2308; $reason)
		End if
		$tariff:=ds.Tariffs.query("effectiveOn <= :1 order by effectiveOn desc"; $booking.serviceDate).first()
		If ($tariff=Null)
			$reason:="No tariff was effective on the delivery date."
			throw(2309; $reason)
		End if
		If (($tariff.centsPerML<0) | ($tariff.centsPerML>90000000))
			$reason:="The effective tariff rate is invalid."
			throw(2310; $reason)
		End if
		$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $booking.seasonID; $booking.season.currentRevision).first()
		If ($policy=Null)
			$reason:="The season has no current approved allocation."
			throw(2311; $reason)
		End if
		$member:=Booking_Member($booking)
		If ($member=Null)
			$reason:="The booking has no valid member attribution."
			throw(2316; $reason)
		End if
		$allocation:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $member.ID).first()
		If ($allocation=Null)
			$reason:="The member has no current allocation."
			throw(2312; $reason)
		End if
		$obligations:=Member_Obligations($booking.seasonID; $member.ID)
		If (Not($obligations.ok))
			$reason:=$obligations.message
			throw(2313; $reason)
		End if
		$actualKL:=$endKL-$startKL
		$overAllocation:=(($obligations.totalKL-$booking.volumeKL+$actualKL)>$allocation.allocatedKL)
		ds.startTransaction()
		$transactionOpen:=True
		$reading:=ds.DeliveryReadings.new()
		$reading.booking:=$booking
		$reading.tariff:=$tariff
		$reading.revision:=1
		$reading.startKL:=$startKL
		$reading.endKL:=$endKL
		$reading.actualKL:=$actualKL
		$reading.rateCentsPerML:=$tariff.centsPerML
		$reading.chargeCents:=Round(($actualKL*$tariff.centsPerML)/1000; 0)
		$reading.operationKey:=$operationKey
		$reading.recordedAt:=Timestamp
		$reading.operatorName:=$operatorName
		$reading.operatorNote:=$note
		$reading.overAllocation:=$overAllocation
		$status:=$reading.save()
		If (Not($status.success))
			$reason:="The meter reading could not be saved."
			throw(2314; $reason)
		End if
		$booking.bookingState:="posted"
		$status:=$booking.save()
		If (Not($status.success))
			$reason:="The booking could not be posted."
			throw(2315; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyPosted"; False; "readingID"; $reading.ID; "actualKL"; $actualKL; "chargeCents"; $reading.chargeCents; "overAllocation"; $overAllocation; "message"; "Delivery posted from the meter reading.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$booking.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
