#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $channel : cs.ChannelsEntity
var $plan; $invalidDate; $missingChannel; $row; $before; $during; $after; $outage; $afterOutage; $emptyPlan; $status : Object
var $emptyChannel : cs.ChannelsEntity
var $otherPoint : cs.DeliveryPointsEntity
var $shared; $sharedPlan; $cancelled : Object
var $countBefore : Integer
$booking:=ds.Bookings.get($bookingID)
$channel:=$booking.point.channel
$countBefore:=ds.Bookings.all().length
$plan:=Capacity_Plan($channel.channelCode; $booking.serviceDate)
$invalidDate:=Capacity_Plan($channel.channelCode; !00/00/00!)
$missingChannel:=Capacity_Plan("no-such-channel"; $booking.serviceDate)
If (Not($plan.ok))
	return New object("allPassed"; False; "error"; $plan.message)
End if
$before:=Null
$during:=Null
$after:=Null
$outage:=Null
$afterOutage:=Null
For each ($row; $plan.rows)
	If (($row.startMinute<=600) & ($row.endMinute>600))
		$before:=$row
	End if
	If (($row.startMinute<=630) & ($row.endMinute>630))
		$during:=$row
	End if
	If (($row.startMinute<=720) & ($row.endMinute>720))
		$after:=$row
	End if
	If (($row.startMinute<=810) & ($row.endMinute>810))
		$outage:=$row
	End if
	If (($row.startMinute<=860) & ($row.endMinute>860))
		$afterOutage:=$row
	End if
End for each
$report:=New object("invalidInputsRejected"; (Not($invalidDate.ok) & Not($missingChannel.ok)); "readOnly"; (ds.Bookings.all().length=$countBefore); "beforeRestriction"; False; "restrictionOvercommit"; False; "afterRestriction"; False; "pumpOutage"; False; "outageEndExclusive"; False; "noPumpExplicit"; False)
$report.sharedPumpCounted:=False
If ($before#Null)
	$report.beforeRestriction:=($before.channelFlow=800) & ($before.channelLimit=1200) & ($before.pumpFlow=800) & ($before.additionalFlow=400)
End if
If ($during#Null)
	$report.restrictionOvercommit:=($during.channelFlow=1200) & ($during.channelLimit=100) & ($during.additionalFlow=0) & ($during.status="Overcommitted")
End if
If ($after#Null)
	$report.afterRestriction:=($after.channelFlow=100) & ($after.channelLimit=1200) & ($after.additionalFlow=1100)
End if
If ($outage#Null)
	$report.pumpOutage:=($outage.pumpLimit=0) & ($outage.additionalFlow=0) & ($outage.status="No capacity")
End if
If ($afterOutage#Null)
	$report.outageEndExclusive:=($afterOutage.pumpLimit=1200) & ($afterOutage.pumpFlow=100) & ($afterOutage.additionalFlow=1100)
End if
$otherPoint:=ds.DeliveryPoints.query("channel.pumpID = :1 and channelID != :2 and memberID = :3 order by ID desc"; $channel.pumpID; $channel.ID; $booking.point.memberID).first()
If ($otherPoint#Null)
	$shared:=Booking_Reserve($booking.seasonID; $otherPoint.ID; $booking.serviceDate; 740; 750; 400; 1; Generate UUID)
	If ($shared.ok)
		$sharedPlan:=Capacity_Plan($channel.channelCode; $booking.serviceDate)
		If ($sharedPlan.ok)
			For each ($row; $sharedPlan.rows)
				If (($row.startMinute<=740) & ($row.endMinute>740))
					$report.sharedPumpCounted:=($row.channelFlow=0) & ($row.pumpFlow=400) & ($row.additionalFlow=800)
				End if
			End for each
		End if
		$cancelled:=Booking_Cancel($shared.bookingID; "Capacity test cleanup"; Generate UUID)
		$report.sharedPumpCounted:=$report.sharedPumpCounted & $cancelled.ok
	End if
End if
$emptyChannel:=ds.Channels.new()
$emptyChannel.channelCode:="TEST-"+Substring(Generate UUID; 1; 20)
$emptyChannel.channelName:="Disposable capacity channel"
$emptyChannel.capacityKLHour:=250
$status:=$emptyChannel.save()
If ($status.success)
	$emptyPlan:=Capacity_Plan($emptyChannel.channelCode; $booking.serviceDate)
	If ($emptyPlan.ok)
		If ($emptyPlan.rows.length=1)
			$row:=$emptyPlan.rows[0]
			$report.noPumpExplicit:=(Not($row.hasPump)) & ($row.pumpLimitText="N/A") & ($row.additionalFlow=250) & ($row.startMinute=0) & ($row.endMinute=1440)
		End if
	End if
	$status:=$emptyChannel.drop()
	$report.noPumpExplicit:=$report.noPumpExplicit & $status.success
End if
$report.allPassed:=$report.invalidInputsRejected & $report.readOnly & $report.beforeRestriction & $report.restrictionOvercommit & $report.afterRestriction & $report.pumpOutage & $report.outageEndExclusive & $report.sharedPumpCounted & $report.noPumpExplicit
