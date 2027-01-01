#DECLARE($seasonID : Integer) -> $report : Object
var $account : cs.ApproversEntity
var $point : cs.DeliveryPointsEntity
var $tariff : cs.TariffsEntity
var $approval : cs.TariffApprovalsEntity
var $status; $denied; $backdated; $badRate; $booking; $posting; $blocked; $approved; $repeat; $mismatch; $duplicate; $nextBooking; $nextPosting : Object
var $accountName; $password; $key : Text
var $postedDate; $effectiveOn : Date
$accountName:="tariff-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable tariff approver.")
End if
$postedDate:=Current date+1000+(ds.Tariffs.all().length*10)
$effectiveOn:=$postedDate+1
$denied:=Tariff_Approve("Test tariff"; $effectiveOn; 12345; $accountName; "wrong-password"; Generate UUID)
$backdated:=Tariff_Approve("Test tariff"; Current date; 12345; $accountName; $password; Generate UUID)
$badRate:=Tariff_Approve("Test tariff"; $effectiveOn; 1.5; $accountName; $password; Generate UUID)
$point:=ds.DeliveryPoints.query("pointCode === :1"; "DP-104").first()
$booking:=Booking_Reserve($seasonID; $point.ID; $postedDate; 100; 160; 200; 200; Generate UUID)
If (Not($booking.ok))
	return New object("allPassed"; False; "error"; "Future booking failed: "+$booking.message)
End if
$posting:=Delivery_Post($booking.bookingID; 0; 200; "Test operator"; "Future test delivery"; Generate UUID)
If (Not($posting.ok))
	return New object("allPassed"; False; "error"; "Future posting failed: "+$posting.message)
End if
$blocked:=Tariff_Approve("Test tariff"; $postedDate; 12345; $accountName; $password; Generate UUID)
$key:=Generate UUID
$approved:=Tariff_Approve("Test tariff"; $effectiveOn; 12345; $accountName; $password; $key)
If (Not($approved.ok))
	return New object("allPassed"; False; "error"; "Tariff approval failed: "+$approved.message)
End if
$repeat:=Tariff_Approve("Test tariff"; $effectiveOn; 12345; $accountName; $password; $key)
$mismatch:=Tariff_Approve("Test tariff"; $effectiveOn; 12346; $accountName; $password; $key)
$duplicate:=Tariff_Approve("Another tariff"; $effectiveOn; 12345; $accountName; $password; Generate UUID)
$tariff:=ds.Tariffs.get($approved.tariffID)
$approval:=ds.TariffApprovals.query("tariffID = :1"; $tariff.ID).first()
$nextBooking:=Booking_Reserve($seasonID; $point.ID; $effectiveOn+1; 100; 160; 200; 200; Generate UUID)
If (Not($nextBooking.ok))
	return New object("allPassed"; False; "error"; "New-rate booking failed: "+$nextBooking.message)
End if
$nextPosting:=Delivery_Post($nextBooking.bookingID; 0; 200; "Test operator"; "New tariff"; Generate UUID)
$report:=New object("credentialsRequired"; Not($denied.ok); "backdatingRejected"; Not($backdated.ok); "fractionalRateRejected"; Not($badRate.ok); "postedDeliveryProtectsRate"; Not($blocked.ok); "approved"; $approved.ok; "idempotent"; ($repeat.ok & $repeat.alreadyApproved & ($repeat.tariffID=$approved.tariffID)); "keyMismatchRejected"; Not($mismatch.ok); "duplicateDateRejected"; Not($duplicate.ok); "newRateApplied"; ($nextPosting.ok & ($nextPosting.chargeCents=2469)); "approvalRetained"; False)
If ($approval#Null)
	$report.approvalRetained:=($approval.approverID=$account.ID) & ($approval.operationKey=$key) & ($tariff.centsPerML=12345)
End if
$report.allPassed:=$report.credentialsRequired & $report.backdatingRejected & $report.fractionalRateRejected & $report.postedDeliveryProtectsRate & $report.approved & $report.idempotent & $report.keyMismatchRejected & $report.duplicateDateRejected & $report.newRateApplied & $report.approvalRetained
