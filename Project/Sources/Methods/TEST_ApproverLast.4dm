MESSAGES OFF
var $seeded : Boolean
var $bootstrap; $disabled; $report : Object
var $password : Text
$seeded:=Seed_Ensure()
$password:="last-"+Generate UUID
$bootstrap:=Auth_Bootstrap("last-approver"; $password)
$disabled:=Auth_ManageApprover("last-approver"; $password; "last-approver"; ""; "disable"; "Test"; Generate UUID)
$report:=New object("seeded"; $seeded; "bootstrapped"; $bootstrap.ok; "lastApproverProtected"; (Not($disabled.ok) & ($disabled.message="The last enabled approver cannot be disabled.")); "noAuditOnFailure"; (ds.ApproverEvents.all().length=0))
$report.allPassed:=$report.seeded & $report.bootstrapped & $report.lastApproverProtected & $report.noAuditOnFailure
File("/PACKAGE/approver-last-report.json").setText(JSON Stringify($report; *))
QUIT 4D
