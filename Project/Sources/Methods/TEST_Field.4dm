#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $before; $after; $early; $dispatch; $repeat; $mismatch; $noReason; $interrupt; $again; $resume; $cancel : Object
var $key : Text
$booking:=ds.Bookings.get($bookingID)
$before:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$early:=Field_Record($bookingID; "interruption"; "Field operator"; "Pump stopped"; Generate UUID)
$key:=Generate UUID
$dispatch:=Field_Record($bookingID; "dispatch"; "Field operator"; ""; $key)
$repeat:=Field_Record($bookingID; "dispatch"; "Field operator"; ""; $key)
$mismatch:=Field_Record($bookingID; "dispatch"; "Other operator"; ""; $key)
$noReason:=Field_Record($bookingID; "interruption"; "Field operator"; ""; Generate UUID)
$interrupt:=Field_Record($bookingID; "interruption"; "Field operator"; "Pump stopped"; Generate UUID)
$again:=Field_Record($bookingID; "interruption"; "Field operator"; "Still stopped"; Generate UUID)
$resume:=Field_Record($bookingID; "resume"; "Field operator"; "Flow restored"; Generate UUID)
$cancel:=Booking_Cancel($bookingID; "Unsafe release"; Generate UUID)
$after:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$report:=New object("earlyRejected"; Not($early.ok); "dispatchRecorded"; $dispatch.ok; "idempotent"; ($repeat.ok & $repeat.alreadyRecorded); "keyMismatchRejected"; Not($mismatch.ok); "reasonRequired"; Not($noReason.ok); "interruptionRecorded"; $interrupt.ok; "duplicateTransitionRejected"; Not($again.ok); "resumed"; $resume.ok; "cancellationRejected"; Not($cancel.ok); "reservationRetained"; ($before.ok & $after.ok & ($before.totalKL=$after.totalKL)); "historyRetained"; (ds.FieldEvents.query("bookingID = :1"; $bookingID).length=3))
$report.allPassed:=$report.earlyRejected & $report.dispatchRecorded & $report.idempotent & $report.keyMismatchRejected & $report.reasonRequired & $report.interruptionRecorded & $report.duplicateTransitionRejected & $report.resumed & $report.cancellationRejected & $report.reservationRetained & $report.historyRetained
