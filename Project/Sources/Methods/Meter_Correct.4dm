#DECLARE($bookingID : Integer; $expectedReadingID : Integer; $correctedEndKL : Real; $correctionReason : Text; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $booking : cs.BookingsEntity
var $account : cs.ApproversEntity
var $oldReading; $newReading : cs.DeliveryReadingsEntity
var $correction : cs.MeterCorrectionsEntity
var $policy : cs.PolicyVersionsEntity
var $allocation : cs.AllocationLinesEntity
var $member : cs.MembersEntity
var $status; $obligations : Object
var $actualKL : Real
var $guardHeld; $accountLocked; $bookingLocked; $transactionOpen; $overAllocation : Boolean
var $reason : Text
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$accountLocked:=False
$bookingLocked:=False
$transactionOpen:=False
$reason:="The correction could not be saved."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($accountName="") | ($password="") | (Length($password)>72) | ($correctionReason=""))
		$reason:="An approver, password, operation identifier and correction reason are required."
		throw(2401; $reason)
	End if
	If (($correctedEndKL<0) | ($correctedEndKL>90000000) | ($correctedEndKL#Round($correctedEndKL; 0)))
		$reason:="The corrected reading must be a non-negative whole number of kilolitres."
		throw(2402; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2403; $reason)
	End if
	$guardHeld:=True
	$account:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($account=Null)
		$reason:="Approval credentials are invalid."
		throw(2404; $reason)
	End if
	$status:=$account.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(2405; $reason)
	End if
	$accountLocked:=True
	$status:=$account.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(2406; $reason)
	End if
	If ((Not($account.enabled)) | (Not(Verify password hash($password; $account.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(2407; $reason)
	End if
	$booking:=ds.Bookings.get($bookingID)
	If ($booking=Null)
		$reason:="The booking no longer exists."
		throw(2408; $reason)
	End if
	$status:=$booking.lock()
	If (Not($status.success))
		$reason:="The booking is busy."
		throw(2409; $reason)
	End if
	$bookingLocked:=True
	$status:=$booking.reload()
	If (Not($status.success))
		$reason:="The booking could not be refreshed."
		throw(2410; $reason)
	End if
	$newReading:=ds.DeliveryReadings.query("operationKey === :1"; $operationKey).first()
	If ($newReading#Null)
		$correction:=ds.MeterCorrections.query("correctedReadingID = :1"; $newReading.ID).first()
		If ($correction=Null)
			$reason:="This operation identifier belongs to another operation."
			throw(2411; $reason)
		End if
		If (($newReading.bookingID#$bookingID) | ($newReading.endKL#$correctedEndKL) | ($correction.originalReadingID#$expectedReadingID) | ($correction.approverID#$account.ID) | ($correction.correctionReason#$correctionReason))
			$reason:="This operation identifier belongs to a different correction."
			throw(2412; $reason)
		End if
		$result:=New object("ok"; True; "alreadyCorrected"; True; "readingID"; $newReading.ID; "actualKL"; $newReading.actualKL; "chargeCents"; $newReading.chargeCents; "overAllocation"; $newReading.overAllocation; "message"; "This correction was already recorded.")
	Else
		If ($booking.bookingState#"posted")
			$reason:="Only a posted delivery can be corrected."
			throw(2413; $reason)
		End if
		$oldReading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
		If ($oldReading=Null)
			$reason:="The posted delivery has no reading."
			throw(2414; $reason)
		End if
		If ($oldReading.ID#$expectedReadingID)
			$reason:="The reading changed. Refresh before correcting it."
			throw(2415; $reason)
		End if
		If (($correctedEndKL<$oldReading.startKL) | ($correctedEndKL=$oldReading.endKL))
			$reason:="The corrected end reading must differ and cannot precede the start reading."
			throw(2416; $reason)
		End if
		$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $booking.seasonID; $booking.season.currentRevision).first()
		If ($policy=Null)
			$reason:="The season has no current approved allocation."
			throw(2417; $reason)
		End if
		$member:=Booking_Member($booking)
		If ($member=Null)
			$reason:="The booking has no valid member attribution."
			throw(2423; $reason)
		End if
		$allocation:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $member.ID).first()
		If ($allocation=Null)
			$reason:="The member has no current allocation."
			throw(2418; $reason)
		End if
		$obligations:=Member_Obligations($booking.seasonID; $member.ID)
		If (Not($obligations.ok))
			$reason:=$obligations.message
			throw(2419; $reason)
		End if
		$actualKL:=$correctedEndKL-$oldReading.startKL
		$overAllocation:=(($obligations.totalKL-$oldReading.actualKL+$actualKL)>$allocation.allocatedKL)
		ds.startTransaction()
		$transactionOpen:=True
		$newReading:=ds.DeliveryReadings.new()
		$newReading.booking:=$booking
		$newReading.tariff:=$oldReading.tariff
		$newReading.revision:=$oldReading.revision+1
		$newReading.startKL:=$oldReading.startKL
		$newReading.endKL:=$correctedEndKL
		$newReading.actualKL:=$actualKL
		$newReading.rateCentsPerML:=$oldReading.rateCentsPerML
		$newReading.chargeCents:=Round(($actualKL*$oldReading.rateCentsPerML)/1000; 0)
		$newReading.operationKey:=$operationKey
		$newReading.recordedAt:=Timestamp
		$newReading.operatorName:=$oldReading.operatorName
		$newReading.operatorNote:=$oldReading.operatorNote
		$newReading.overAllocation:=$overAllocation
		$status:=$newReading.save()
		If (Not($status.success))
			$reason:="The corrected reading could not be saved."
			throw(2420; $reason)
		End if
		$correction:=ds.MeterCorrections.new()
		$correction.originalReading:=$oldReading
		$correction.correctedReading:=$newReading
		$correction.approver:=$account
		$correction.originalEndKL:=$oldReading.endKL
		$correction.correctedEndKL:=$correctedEndKL
		$correction.correctionReason:=$correctionReason
		$correction.approvedAt:=Timestamp
		$status:=$correction.save()
		If (Not($status.success))
			$reason:="The correction audit could not be saved."
			throw(2421; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyCorrected"; False; "readingID"; $newReading.ID; "actualKL"; $actualKL; "chargeCents"; $newReading.chargeCents; "overAllocation"; $overAllocation; "message"; "Correction and audit recorded.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($bookingLocked)
	$booking.unlock()
End if
If ($accountLocked)
	$account.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
