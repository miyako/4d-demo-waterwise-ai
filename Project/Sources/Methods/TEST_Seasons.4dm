#DECLARE -> $report : Object
var $account : cs.ApproversEntity
var $season; $legacy : cs.SeasonsEntity
var $point : cs.DeliveryPointsEntity
var $calculator : cs.AllocationScenario
var $status; $denied; $invalid; $created; $repeat; $mismatch; $duplicate; $startObservation; $endObservation; $outsideObservation; $outsideRestriction; $preview; $approved; $booking; $outsideBooking : Object
var $accountName; $password; $name; $key : Text
var $start; $end : Date
var $beforeRevision : Integer
$legacy:=ds.Seasons.all().first()
$beforeRevision:=$legacy.currentRevision
$point:=ds.DeliveryPoints.query("pointCode === :1"; "DP-101").first()
$start:=Current date+1000
While ((ds.Bookings.query("point.channelID = :1 and serviceDate = :2"; $point.channelID; $start).length>0) | (ds.Restrictions.query("channelID = :1 and serviceDate = :2"; $point.channelID; $start).length>0))
	$start:=$start+1
End while
$end:=$start+100
$accountName:="season-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$name:="Season test "+Generate UUID
$key:=Generate UUID
$denied:=Season_Register($name; $start; $end; 1000; 100; $accountName; "wrong"; Generate UUID)
$invalid:=Season_Register($name; $end; $start; 1000; 100; $accountName; $password; Generate UUID)
$created:=Season_Register($name; $start; $end; 1000; 100; $accountName; $password; $key)
If (Not($created.ok))
	return New object("allPassed"; False; "error"; $created.message)
End if
$repeat:=Season_Register($name; $start; $end; 1000; 100; $accountName; $password; $key)
$mismatch:=Season_Register($name; $start; $end; 999; 100; $accountName; $password; $key)
$duplicate:=Season_Register($name; $start; $end; 1000; 100; $accountName; $password; Generate UUID)
$season:=ds.Seasons.get($created.seasonID)
$startObservation:=Supply_Record($season.ID; $start; "Start inspection"; 900000; ""; Generate UUID)
$endObservation:=Supply_Record($season.ID; $end; "End inspection"; 800000; ""; Generate UUID)
$outsideObservation:=Supply_Record($season.ID; $end+1; "Outside"; 700000; ""; Generate UUID)
$outsideRestriction:=Restriction_Apply($season.ID; $point.channelID; $start-1; 0; 60; 0; "Outside"; $accountName; $password; Generate UUID)
$calculator:=cs.AllocationScenario.new()
$preview:=$calculator.calculate(1000; 100; "priority"; 0)
$approved:=Policy_Commit($season.ID; 0; Generate UUID; $preview; $accountName; $password)
$booking:=Booking_Reserve($season.ID; $point.ID; $start; 100; 101; 60; 1; Generate UUID)
$outsideBooking:=Booking_Reserve($season.ID; $point.ID; $end+1; 100; 101; 60; 1; Generate UUID)
$legacy:=ds.Seasons.get($legacy.ID)
$report:=New object("unauthorizedRejected"; Not($denied.ok); "invalidDatesRejected"; Not($invalid.ok); "registered"; $created.ok; "idempotent"; ($repeat.ok & $repeat.alreadyRecorded); "keyMismatchRejected"; Not($mismatch.ok); "duplicateNameRejected"; Not($duplicate.ok); "inclusiveDateBounds"; ($startObservation.ok & $endObservation.ok & Not($outsideObservation.ok)); "outsideRestrictionRejected"; (Not($outsideRestriction.ok) & ($outsideRestriction.message="The restriction date is outside the season.")); "newSeasonApproved"; $approved.ok; "insideBookingAllowed"; $booking.ok; "outsideBookingRejected"; (Not($outsideBooking.ok) & ($outsideBooking.message="The delivery date is outside the season.")); "priorSeasonUnchanged"; ($legacy.currentRevision=$beforeRevision); "registrationRetained"; (ds.SeasonRegistrations.query("seasonID = :1"; $season.ID).length=1))
$report.allPassed:=$report.unauthorizedRejected & $report.invalidDatesRejected & $report.registered & $report.idempotent & $report.keyMismatchRejected & $report.duplicateNameRejected & $report.inclusiveDateBounds & $report.outsideRestrictionRejected & $report.newSeasonApproved & $report.insideBookingAllowed & $report.outsideBookingRejected & $report.priorSeasonUnchanged & $report.registrationRetained
