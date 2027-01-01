#DECLARE($pumpID : Integer; $serviceDate : Date; $startMinute : Integer; $endMinute : Integer; $outageReason : Text; $operationKey : Text) -> $result : Object
var $pump : cs.PumpsEntity
var $outage : cs.PumpOutagesEntity
var $bookings : cs.BookingsSelection
var $status : Object
var $reason : Text
var $guardHeld; $pumpLocked : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$pumpLocked:=False
$reason:="The pump outage could not be saved."
Try
	If (($serviceDate=!00-00-00!) | ($startMinute<0) | ($endMinute>1440) | ($startMinute>=$endMinute) | ($outageReason="") | ($operationKey="") | (Length($operationKey)>80))
		$reason:="A date, same-day window, reason and operation identifier are required."
		throw(2901; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2902; $reason)
	End if
	$guardHeld:=True
	$pump:=ds.Pumps.get($pumpID)
	If ($pump=Null)
		$reason:="The selected pump no longer exists."
		throw(2903; $reason)
	End if
	$status:=$pump.lock()
	If (Not($status.success))
		$reason:="The pump is busy."
		throw(2904; $reason)
	End if
	$pumpLocked:=True
	$status:=$pump.reload()
	If (Not($status.success))
		$reason:="The pump could not be refreshed."
		throw(2905; $reason)
	End if
	$outage:=ds.PumpOutages.query("operationKey === :1"; $operationKey).first()
	If ($outage#Null)
		If (($outage.pumpID#$pumpID) | ($outage.serviceDate#$serviceDate) | ($outage.startMinute#$startMinute) | ($outage.endMinute#$endMinute) | ($outage.outageReason#$outageReason))
			$reason:="This operation identifier belongs to a different pump outage."
			throw(2906; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "outageID"; $outage.ID; "message"; "This pump outage was already recorded.")
	Else
		$bookings:=ds.Bookings.query("point.channel.pumpID = :1 and serviceDate = :2 and bookingState = :3 and startMinute < :4 and endMinute > :5"; $pump.ID; $serviceDate; "scheduled"; $endMinute; $startMinute)
		If ($bookings.length>0)
			$reason:="This outage overlaps "+String($bookings.length)+" scheduled deliveries. Review them using a channel restriction before recording an outage."
			throw(2907; $reason)
		End if
		$outage:=ds.PumpOutages.new()
		$outage.pump:=$pump
		$outage.serviceDate:=$serviceDate
		$outage.startMinute:=$startMinute
		$outage.endMinute:=$endMinute
		$outage.outageReason:=$outageReason
		$outage.operationKey:=$operationKey
		$outage.recordedAt:=Timestamp
		$status:=$outage.save()
		If (Not($status.success))
			$reason:="The pump outage could not be saved."
			throw(2908; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; False; "outageID"; $outage.ID; "message"; "Pump outage recorded.")
	End if
Catch
	$result.message:=$reason
End try
If ($pumpLocked)
	$pump.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
