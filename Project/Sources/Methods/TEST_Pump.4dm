#DECLARE($firstBookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $point : cs.DeliveryPointsEntity
var $pump : cs.PumpsEntity
var $otherChannel : cs.ChannelsEntity
var $otherPoint : cs.DeliveryPointsEntity
var $conflict; $recorded; $repeat; $blocked; $touching; $sharedPump; $status : Object
var $key : Text
var $before : Integer
$booking:=ds.Bookings.get($firstBookingID)
$point:=$booking.point
$pump:=$point.channel.pump
If ($pump=Null)
	return New object("allPassed"; False; "error"; "The demonstration pump is missing.")
End if
$otherChannel:=ds.Channels.new()
$otherChannel.channelCode:="TEST-"+Substring(Generate UUID; 1; 20)
$otherChannel.channelName:="Disposable shared-pump channel"
$otherChannel.capacityKLHour:=1200
$otherChannel.pump:=$pump
$status:=$otherChannel.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable shared-pump channel.")
End if
$otherPoint:=ds.DeliveryPoints.new()
$otherPoint.pointCode:="TEST-"+Substring(Generate UUID; 1; 20)
$otherPoint.channel:=$otherChannel
$otherPoint.member:=$point.member
$status:=$otherPoint.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable shared-pump point.")
End if
$before:=ds.Bookings.all().length
$sharedPump:=Booking_Reserve($booking.seasonID; $otherPoint.ID; $booking.serviceDate; 600; 610; 500; 1; Generate UUID)
$conflict:=PumpOutage_Record($pump.ID; $booking.serviceDate; 630; 690; "Maintenance"; Generate UUID)
$key:=Generate UUID
$recorded:=PumpOutage_Record($pump.ID; $booking.serviceDate; 800; 860; "Maintenance"; $key)
$repeat:=PumpOutage_Record($pump.ID; $booking.serviceDate; 800; 860; "Maintenance"; $key)
$blocked:=Booking_Reserve($booking.seasonID; $point.ID; $booking.serviceDate; 810; 820; 100; 1; Generate UUID)
$touching:=Booking_Reserve($booking.seasonID; $point.ID; $booking.serviceDate; 860; 870; 100; 1; Generate UUID)
$report:=New object("sharedPumpCapacityEnforced"; (Not($sharedPump.ok) & ($sharedPump.message="The booking would exceed pump capacity.")); "conflictRejected"; Not($conflict.ok); "recorded"; $recorded.ok; "idempotent"; ($repeat.ok & $repeat.alreadyRecorded); "outageEnforced"; (Not($blocked.ok) & ($blocked.message="The pump is unavailable during the requested window.")); "touchingAllowed"; $touching.ok; "commitmentsPreserved"; (ds.Bookings.all().length=($before+1)))
$report.allPassed:=$report.sharedPumpCapacityEnforced & $report.conflictRejected & $report.recorded & $report.idempotent & $report.outageEnforced & $report.touchingAllowed & $report.commitmentsPreserved
