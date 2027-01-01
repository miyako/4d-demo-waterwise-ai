#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $point : cs.DeliveryPointsEntity
var $account : cs.ApproversEntity
var $original; $corrected : cs.DeliveryReadingsEntity
var $audit : cs.MeterCorrectionsEntity
var $post; $repeat; $correct; $repeatCorrect; $stale; $noReason; $oldBooking; $oldPost; $status; $before; $after; $lateEvent : Object
var $postKey; $correctionKey; $accountName; $password : Text
var $oldDate : Date
$booking:=ds.Bookings.get($bookingID)
$before:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$postKey:=Generate UUID
$post:=Delivery_Post($booking.ID; 10000; 10750; "Demo operator"; "Routine reading"; $postKey)
If (Not($post.ok))
	return New object("allPassed"; False; "error"; "Posting failed: "+$post.message)
End if
$repeat:=Delivery_Post($booking.ID; 10000; 10750; "Demo operator"; "Routine reading"; $postKey)
$lateEvent:=Field_Record($booking.ID; "interruption"; "Demo operator"; "Too late"; Generate UUID)
$after:=Member_Obligations($booking.seasonID; $booking.point.memberID)
$accountName:="reading-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$correctionKey:=Generate UUID
$noReason:=Meter_Correct($booking.ID; $post.readingID; 10800; ""; $accountName; $password; Generate UUID)
$correct:=Meter_Correct($booking.ID; $post.readingID; 10800; "Transcription error"; $accountName; $password; $correctionKey)
If (Not($correct.ok))
	return New object("allPassed"; False; "error"; "Correction failed: "+$correct.message)
End if
$repeatCorrect:=Meter_Correct($booking.ID; $post.readingID; 10800; "Transcription error"; $accountName; $password; $correctionKey)
$stale:=Meter_Correct($booking.ID; $post.readingID; 10820; "Late correction"; $accountName; $password; Generate UUID)
$original:=ds.DeliveryReadings.get($post.readingID)
$corrected:=ds.DeliveryReadings.get($correct.readingID)
$audit:=ds.MeterCorrections.query("correctedReadingID = :1"; $correct.readingID).first()
$point:=ds.DeliveryPoints.query("pointCode === :1"; "DP-103").first()
$oldDate:=!2026/01/01!+ds.DeliveryReadings.all().length
$oldBooking:=Booking_Reserve($booking.seasonID; $point.ID; $oldDate; 100; 160; 200; 200; Generate UUID)
If (Not($oldBooking.ok))
	return New object("allPassed"; False; "error"; "Historical booking failed: "+$oldBooking.message)
End if
$oldPost:=Delivery_Post($oldBooking.bookingID; 0; 200; "Demo operator"; "Historical"; Generate UUID)
If (Not($oldPost.ok))
	return New object("allPassed"; False; "error"; "Historical posting failed: "+$oldPost.message)
End if
$report:=New object()
$report.postedActualAndCharge:=($post.actualKL=750) & ($post.chargeCents=3375)
$report.postDuplicateIdempotent:=($repeat.ok & $repeat.alreadyPosted & ($repeat.readingID=$post.readingID))
$report.fieldEventAfterPostRejected:=Not($lateEvent.ok)
$report.balanceUsesActual:=($before.ok & $after.ok & ($after.totalKL=($before.totalKL-50)))
$report.reasonRequired:=Not($noReason.ok)
$report.correctionAndCharge:=($correct.actualKL=800) & ($correct.chargeCents=3600)
$report.correctionDuplicateIdempotent:=($repeatCorrect.ok & $repeatCorrect.alreadyCorrected & ($repeatCorrect.readingID=$correct.readingID))
$report.staleRejected:=Not($stale.ok)
$report.auditRetainsOriginal:=($audit#Null)
If ($audit#Null)
	$report.auditRetainsOriginal:=($original.endKL=10750) & ($corrected.endKL=10800) & ($audit.originalEndKL=10750) & ($audit.correctedEndKL=10800) & ($audit.correctionReason="Transcription error") & ($audit.approverID=$account.ID)
End if
$report.effectiveDatedTariff:=($oldPost.actualKL=200) & ($oldPost.chargeCents=600)
$report.allPassed:=$report.postedActualAndCharge & $report.postDuplicateIdempotent & $report.fieldEventAfterPostRejected & $report.balanceUsesActual & $report.reasonRequired & $report.correctionAndCharge & $report.correctionDuplicateIdempotent & $report.staleRejected & $report.auditRetainsOriginal & $report.effectiveDatedTariff
