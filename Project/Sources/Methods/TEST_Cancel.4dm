#DECLARE($firstBookingID : Integer) -> $report : Object
var $first; $booking : cs.BookingsEntity
var $before; $after; $cancelled; $repeat; $noReason; $posted; $oldRequest : Object
var $key : Text
$first:=ds.Bookings.get($firstBookingID)
$booking:=ds.Bookings.query("seasonID = :1 and point.pointCode === :2 and serviceDate = :3 and startMinute = :4"; $first.seasonID; "DP-102"; $first.serviceDate; 660).first()
If ($booking=Null)
	return New object("allPassed"; False; "error"; "The scheduled demonstration booking is missing.")
End if
$before:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$noReason:=Booking_Cancel($booking.ID; ""; Generate UUID)
$posted:=Booking_Cancel($first.ID; "Not allowed"; Generate UUID)
$key:=Generate UUID
$cancelled:=Booking_Cancel($booking.ID; "Member requested change"; $key)
$repeat:=Booking_Cancel($booking.ID; "Member requested change"; $key)
$after:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$oldRequest:=Booking_Reserve($booking.seasonID; $booking.pointID; $booking.serviceDate; $booking.startMinute; $booking.endMinute; $booking.flowKLHour; $booking.volumeKL; $booking.operationKey)
$booking:=ds.Bookings.get($booking.ID)
$report:=New object("reasonRequired"; Not($noReason.ok); "postedRejected"; Not($posted.ok); "cancelled"; ($cancelled.ok & ($booking.bookingState="cancelled")); "idempotent"; ($repeat.ok & $repeat.alreadyCancelled); "balanceReleased"; (($before.totalKL-$after.totalKL)=$booking.volumeKL); "auditRetained"; (ds.BookingCancellations.query("bookingID = :1"; $booking.ID).length=1); "impactRetained"; (ds.RestrictionBookings.query("bookingID = :1"; $booking.ID).length>0); "oldRequestNotRebooked"; Not($oldRequest.ok))
$report.allPassed:=$report.reasonRequired & $report.postedRejected & $report.cancelled & $report.idempotent & $report.balanceReleased & $report.auditRetained & $report.impactRetained & $report.oldRequestNotRebooked
