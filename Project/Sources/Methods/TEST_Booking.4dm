#DECLARE -> $report : Object
var $season : cs.SeasonsEntity
var $a; $b; $c; $unallocated : cs.DeliveryPointsEntity
var $first; $repeat; $touching; $shared; $over; $noBalance; $badVolume : Object
var $account : cs.ApproversEntity
var $calculator : cs.AllocationScenario
var $status; $zeroPreview; $policyRejected : Object
var $serviceDate : Date
var $key : Text
var $accountName; $password : Text
var $before : Integer
$season:=ds.Seasons.all().first()
$a:=ds.DeliveryPoints.query("pointCode === :1"; "DP-101").first()
$b:=ds.DeliveryPoints.query("pointCode === :1"; "DP-102").first()
$c:=ds.DeliveryPoints.query("pointCode === :1"; "DP-103").first()
$unallocated:=ds.DeliveryPoints.query("pointCode === :1"; "DP-109").first()
$before:=ds.Bookings.all().length
$serviceDate:=Current date+($before*10)
$key:=Generate UUID
$first:=Booking_Reserve($season.ID; $a.ID; $serviceDate; 600; 660; 800; 800; $key)
$repeat:=Booking_Reserve($season.ID; $a.ID; $serviceDate; 600; 660; 800; 800; $key)
$touching:=Booking_Reserve($season.ID; $b.ID; $serviceDate; 660; 720; 800; 800; Generate UUID)
$shared:=Booking_Reserve($season.ID; $c.ID; $serviceDate; 630; 690; 400; 400; Generate UUID)
$over:=Booking_Reserve($season.ID; $b.ID; $serviceDate; 630; 690; 1; 1; Generate UUID)
$noBalance:=Booking_Reserve($season.ID; $unallocated.ID; $serviceDate; 800; 860; 100; 100; Generate UUID)
$badVolume:=Booking_Reserve($season.ID; $a.ID; $serviceDate; 800; 860; 100; 101; Generate UUID)
$accountName:="booking-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$calculator:=cs.AllocationScenario.new()
$zeroPreview:=$calculator.calculate(100; 100; "priority"; 0)
$season:=ds.Seasons.get($season.ID)
$policyRejected:=Policy_Commit($season.ID; $season.currentRevision; Generate UUID; $zeroPreview; $accountName; $password)
$report:=New object("firstBooked"; $first.ok; "duplicateIdempotent"; ($repeat.ok & $repeat.alreadyBooked); "touchingWindowsAllowed"; $touching.ok; "disjointOverlapsAllowed"; $shared.ok; "overCapacityRejected"; Not($over.ok); "unallocatedRejected"; Not($noBalance.ok); "impossibleVolumeRejected"; Not($badVolume.ok); "exactWriteCount"; ((ds.Bookings.all().length-$before)=3))
$report.firstBookingID:=$first.bookingID
$report.commitmentPreserved:=Not($policyRejected.ok)
$report.allPassed:=$report.firstBooked & $report.duplicateIdempotent & $report.touchingWindowsAllowed & $report.disjointOverlapsAllowed & $report.overCapacityRejected & $report.unallocatedRejected & $report.impossibleVolumeRejected & $report.exactWriteCount & $report.commitmentPreserved
