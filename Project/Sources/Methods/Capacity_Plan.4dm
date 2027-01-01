#DECLARE($channelCode : Text; $serviceDate : Date) -> $result : Object
var $channel : cs.ChannelsEntity
var $pump : cs.PumpsEntity
var $bookings; $pumpBookings : cs.BookingsSelection
var $booking : cs.BookingsEntity
var $restrictions : cs.RestrictionsSelection
var $restriction : cs.RestrictionsEntity
var $outages : cs.PumpOutagesSelection
var $outage : cs.PumpOutagesEntity
var $rows : Collection
var $statusText; $reason; $pumpText; $pumpFlowText; $pumpLimitText : Text
var $minute; $nextMinute : Integer
var $channelFlow; $channelLimit; $pumpFlow; $pumpLimit; $headroom : Real
var $guardHeld; $hasPump : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$reason:="The capacity plan could not be calculated."
Try
	If (($serviceDate=!00/00/00!) | (Length(Replace string($channelCode; " "; ""))=0))
		$reason:="Enter a channel and date."
		throw(4401; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4402; $reason)
	End if
	$guardHeld:=True
	$channel:=ds.Channels.query("channelCode === :1"; $channelCode).first()
	If ($channel=Null)
		$reason:="The channel was not found."
		throw(4403; $reason)
	End if
	$bookings:=ds.Bookings.query("point.channelID = :1 and serviceDate = :2 and (bookingState = :3 or bookingState = :4)"; $channel.ID; $serviceDate; "scheduled"; "posted")
	$restrictions:=ds.Restrictions.query("channelID = :1 and serviceDate = :2"; $channel.ID; $serviceDate)
	$pump:=$channel.pump
	$hasPump:=($pump#Null)
	$pumpText:="No pump assigned"
	If ($hasPump)
		$pumpText:=$pump.pumpCode
		$pumpBookings:=ds.Bookings.query("point.channel.pumpID = :1 and serviceDate = :2 and (bookingState = :3 or bookingState = :4)"; $pump.ID; $serviceDate; "scheduled"; "posted")
		$outages:=ds.PumpOutages.query("pumpID = :1 and serviceDate = :2"; $pump.ID; $serviceDate)
	End if
	$rows:=New collection()
	$minute:=0
	While ($minute<1440)
		$nextMinute:=1440
		$channelFlow:=0
		$channelLimit:=$channel.capacityKLHour
		$pumpFlow:=0
		$pumpLimit:=0
		For each ($booking; $bookings)
			If (($booking.startMinute<=$minute) & ($booking.endMinute>$minute))
				$channelFlow:=$channelFlow+$booking.flowKLHour
			End if
			If (($booking.startMinute>$minute) & ($booking.startMinute<$nextMinute))
				$nextMinute:=$booking.startMinute
			End if
			If (($booking.endMinute>$minute) & ($booking.endMinute<$nextMinute))
				$nextMinute:=$booking.endMinute
			End if
		End for each
		For each ($restriction; $restrictions)
			If (($restriction.startMinute<=$minute) & ($restriction.endMinute>$minute) & ($restriction.capacityKLHour<$channelLimit))
				$channelLimit:=$restriction.capacityKLHour
			End if
			If (($restriction.startMinute>$minute) & ($restriction.startMinute<$nextMinute))
				$nextMinute:=$restriction.startMinute
			End if
			If (($restriction.endMinute>$minute) & ($restriction.endMinute<$nextMinute))
				$nextMinute:=$restriction.endMinute
			End if
		End for each
		If ($hasPump)
			$pumpLimit:=$pump.capacityKLHour
			For each ($booking; $pumpBookings)
				If (($booking.startMinute<=$minute) & ($booking.endMinute>$minute))
					$pumpFlow:=$pumpFlow+$booking.flowKLHour
				End if
				If (($booking.startMinute>$minute) & ($booking.startMinute<$nextMinute))
					$nextMinute:=$booking.startMinute
				End if
				If (($booking.endMinute>$minute) & ($booking.endMinute<$nextMinute))
					$nextMinute:=$booking.endMinute
				End if
			End for each
			For each ($outage; $outages)
				If (($outage.startMinute<=$minute) & ($outage.endMinute>$minute))
					$pumpLimit:=0
				End if
				If (($outage.startMinute>$minute) & ($outage.startMinute<$nextMinute))
					$nextMinute:=$outage.startMinute
				End if
				If (($outage.endMinute>$minute) & ($outage.endMinute<$nextMinute))
					$nextMinute:=$outage.endMinute
				End if
			End for each
		End if
		$headroom:=$channelLimit-$channelFlow
		$statusText:="Available"
		If ($hasPump)
			If (($pumpLimit-$pumpFlow)<$headroom)
				$headroom:=$pumpLimit-$pumpFlow
			End if
		End if
		If ($headroom<0)
			$statusText:="Overcommitted"
			$headroom:=0
		Else
			If ($headroom=0)
				$statusText:="No capacity"
			End if
		End if
		$pumpFlowText:="N/A"
		$pumpLimitText:="N/A"
		If ($hasPump)
			$pumpFlowText:=String($pumpFlow)
			$pumpLimitText:=String($pumpLimit)
		End if
		$rows.push(New object("startMinute"; $minute; "endMinute"; $nextMinute; "channelFlow"; $channelFlow; "channelLimit"; $channelLimit; "pumpFlow"; $pumpFlow; "pumpLimit"; $pumpLimit; "pumpFlowText"; $pumpFlowText; "pumpLimitText"; $pumpLimitText; "hasPump"; $hasPump; "additionalFlow"; $headroom; "status"; $statusText))
		$minute:=$nextMinute
	End while
	$result:=New object("ok"; True; "rows"; $rows; "bookings"; $bookings.orderBy("startMinute asc"); "pumpLabel"; $pumpText; "message"; "Plan for "+$channel.channelCode+" on "+String($serviceDate)+". Informational; booking rechecks all constraints.")
Catch
	$result.message:=$reason
End try
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
