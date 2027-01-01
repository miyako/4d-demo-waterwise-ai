#DECLARE -> $report : Object
var $member : cs.MembersEntity
var $account : cs.ApproversEntity
var $season : cs.SeasonsEntity
var $policy : cs.PolicyVersionsEntity
var $line : cs.AllocationLinesEntity
var $status; $denied; $changed; $repeat; $stale; $restored : Object
var $accountName; $password; $key : Text
var $previousKL; $snapshotKL : Real
var $previousRank; $before : Integer
$member:=ds.Members.query("memberCode === :1"; "VWC-101").first()
$season:=ds.Seasons.all().first()
$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
$line:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $member.ID).first()
$snapshotKL:=$line.entitlementKL
$previousKL:=Round($member.entitlementML*1000; 0)
$previousRank:=$member.priorityRank
$before:=ds.EntitlementChanges.all().length
$accountName:="rights-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$denied:=Member_ChangeRights($member.ID; $previousKL; $previousRank; $previousKL+1000; $previousRank; "Test"; $accountName; "wrong"; Generate UUID)
$key:=Generate UUID
$changed:=Member_ChangeRights($member.ID; $previousKL; $previousRank; $previousKL+1000; $previousRank; "Test"; $accountName; $password; $key)
$repeat:=Member_ChangeRights($member.ID; $previousKL; $previousRank; $previousKL+1000; $previousRank; "Test"; $accountName; $password; $key)
$stale:=Member_ChangeRights($member.ID; $previousKL; $previousRank; $previousKL+2000; $previousRank; "Test"; $accountName; $password; Generate UUID)
$line:=ds.AllocationLines.get($line.ID)
$report:=New object("unauthorizedRejected"; Not($denied.ok); "changed"; $changed.ok; "idempotent"; ($repeat.ok & $repeat.alreadyChanged); "staleRejected"; Not($stale.ok); "snapshotUnchanged"; ($line.entitlementKL=$snapshotKL))
$restored:=Member_ChangeRights($member.ID; $previousKL+1000; $previousRank; $previousKL; $previousRank; "Restore test fixture"; $accountName; $password; Generate UUID)
$report.restored:=$restored.ok
$report.auditCount:=(ds.EntitlementChanges.all().length=($before+2))
$report.allPassed:=$report.unauthorizedRejected & $report.changed & $report.idempotent & $report.staleRejected & $report.snapshotUnchanged & $report.restored & $report.auditCount
