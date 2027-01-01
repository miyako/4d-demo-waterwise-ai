#DECLARE -> $report : Object
var $season : cs.SeasonsEntity
var $recorded; $repeat; $different; $invalid : Object
var $before; $revision : Integer
var $key : Text
$season:=ds.Seasons.all().first()
$revision:=$season.currentRevision
$before:=ds.SupplyObservations.all().length
$key:=Generate UUID
$recorded:=Supply_Record($season.ID; Current date; "Reservoir inspection"; 700000; "Reduced supply"; $key)
$repeat:=Supply_Record($season.ID; Current date; "Reservoir inspection"; 700000; "Reduced supply"; $key)
$different:=Supply_Record($season.ID; Current date; "Reservoir inspection"; 699999; "Reduced supply"; $key)
$invalid:=Supply_Record($season.ID; Current date; "Reservoir inspection"; -1; ""; Generate UUID)
$season:=ds.Seasons.get($season.ID)
$report:=New object("recorded"; $recorded.ok; "idempotent"; ($repeat.ok & $repeat.alreadyRecorded); "keyMismatchRejected"; Not($different.ok); "invalidRejected"; Not($invalid.ok); "oneRecord"; (ds.SupplyObservations.all().length=($before+1)); "policyUnchanged"; ($season.currentRevision=$revision))
$report.allPassed:=$report.recorded & $report.idempotent & $report.keyMismatchRejected & $report.invalidRejected & $report.oneRecord & $report.policyUnchanged
