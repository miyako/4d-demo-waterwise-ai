MESSAGES OFF
var $ok : Boolean
var $result : Object
var $invalid : Object
var $before : Integer
var $report : Object
$ok:=Seed_Ensure()
$before:=ds.Members.all().length
$result:=Simulation_Proportional(700; 100)
$invalid:=Simulation_Proportional(10; 20)
$report:=New object("seeded"; $ok; "memberCount"; $before; "simulationOK"; $result.ok; "availableML"; $result.available; "entitlementML"; $result.entitlement; "invalidRejected"; Not($invalid.ok); "simulationDidNotChangeMemberCount"; (ds.Members.all().length=$before); "seedAgain"; Seed_Ensure())
$report.allPassed:=$ok & ($before=12) & $result.ok & ($result.available=600) & ($result.entitlement=1260) & (Not($invalid.ok)) & $report.simulationDidNotChangeMemberCount & $report.seedAgain
File("/PACKAGE/test-report.json").setText(JSON Stringify($report; *))
QUIT 4D
