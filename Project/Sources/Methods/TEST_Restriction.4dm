#DECLARE($firstBookingID : Integer) -> $report : Object
var $first : cs.BookingsEntity
var $point : cs.DeliveryPointsEntity
var $account : cs.ApproversEntity
var $restriction : cs.RestrictionsEntity
var $status; $applied; $repeat; $different; $blocked; $beforeWindow; $afterWindow : Object
var $accountName; $password; $key : Text
var $before : Integer
$first:=ds.Bookings.get($firstBookingID)
$point:=$first.point
$accountName:="restriction-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$before:=ds.Bookings.all().length
$key:=Generate UUID
$applied:=Restriction_Apply($first.seasonID; $point.channelID; $first.serviceDate; 625; 695; 100; "Maintenance"; $accountName; $password; $key)
$repeat:=Restriction_Apply($first.seasonID; $point.channelID; $first.serviceDate; 625; 695; 100; "Maintenance"; $accountName; $password; $key)
$different:=Restriction_Apply($first.seasonID; $point.channelID; $first.serviceDate; 625; 695; 200; "Maintenance"; $accountName; $password; $key)
$blocked:=Booking_Reserve($first.seasonID; $point.ID; $first.serviceDate; 615; 630; 60; 1; Generate UUID)
$beforeWindow:=Booking_Reserve($first.seasonID; $point.ID; $first.serviceDate; 590; 600; 100; 1; Generate UUID)
$afterWindow:=Booking_Reserve($first.seasonID; $point.ID; $first.serviceDate; 720; 730; 100; 1; Generate UUID)
$restriction:=ds.Restrictions.get($applied.restrictionID)
$report:=New object("applied"; $applied.ok; "membersIdentified"; ($applied.memberCount=4); "bookingsIdentified"; ($applied.bookingCount=2); "duplicateIdempotent"; ($repeat.ok & $repeat.alreadyApplied & ($repeat.memberCount=4) & ($repeat.bookingCount=2)); "keyMismatchRejected"; Not($different.ok); "newOverlapRejected"; (Not($blocked.ok) & ($blocked.message="The booking would exceed channel capacity or a recorded restriction.")); "outsideWindowAllowed"; ($beforeWindow.ok & $afterWindow.ok); "existingBookingsPreserved"; (ds.Bookings.all().length=($before+2)); "impactPersisted"; (($restriction#Null) & ($restriction.affectedMembers.length=4) & ($restriction.affectedBookings.length=2)))
$report.allPassed:=$report.applied & $report.membersIdentified & $report.bookingsIdentified & $report.duplicateIdempotent & $report.keyMismatchRejected & $report.newOverlapRejected & $report.outsideWindowAllowed & $report.existingBookingsPreserved & $report.impactPersisted
