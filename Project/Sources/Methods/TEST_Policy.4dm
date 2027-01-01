#DECLARE -> $report : Object
var $account : cs.ApproversEntity
var $season : cs.SeasonsEntity
var $firstPolicy : cs.PolicyVersionsEntity
var $calculator : cs.AllocationScenario
var $firstPreview; $secondPreview; $first; $repeat; $second; $stale; $denied; $status; $bootstrap; $secondBootstrap : Object
var $accountName; $password; $firstKey; $secondKey : Text
var $baseRevision; $beforePolicies; $beforeLines : Integer
var $transactionRolledBack : Boolean
var $bootstrapTested; $bootstrapSafe : Boolean
var $guardReleasedAfterDenied; $guardReleasedAfterFirst; $guardReleasedAfterRepeat; $guardReleasedAfterStale; $guardReleasedAfterSecond : Boolean
$accountName:="test-"+Generate UUID
$password:="test-"+Generate UUID
$firstKey:=Generate UUID
$secondKey:=Generate UUID
$bootstrapTested:=(ds.Approvers.all().length=0)
$bootstrapSafe:=True
If ($bootstrapTested)
	$bootstrap:=Auth_Bootstrap($accountName; $password)
	$secondBootstrap:=Auth_Bootstrap("second-"+Generate UUID; "test-"+Generate UUID)
	$bootstrapSafe:=($bootstrap.ok & Not($secondBootstrap.ok) & (ds.Approvers.all().length=1))
Else
	$account:=ds.Approvers.new()
	$account.accountName:=$accountName
	$account.passwordHash:=Generate password hash($password)
	$account.enabled:=True
	$status:=$account.save()
	If (Not($status.success))
		return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
	End if
End if
$season:=ds.Seasons.all().first()
$baseRevision:=$season.currentRevision
$beforePolicies:=ds.PolicyVersions.all().length
$beforeLines:=ds.AllocationLines.all().length
$calculator:=cs.AllocationScenario.new()
$firstPreview:=$calculator.calculate(1000; 100; "proportional")
$secondPreview:=$calculator.calculate(700; 100; "priority")
$denied:=Policy_Commit($season.ID; $baseRevision; Generate UUID; $firstPreview; $accountName; "not-the-test-password")
$guardReleasedAfterDenied:=Not(Test semaphore("WaterwiseAllocation"))
$first:=Policy_Commit($season.ID; $baseRevision; $firstKey; $firstPreview; $accountName; $password)
$guardReleasedAfterFirst:=Not(Test semaphore("WaterwiseAllocation"))
If (Not($first.ok))
	return New object("allPassed"; False; "error"; "First approval failed: "+$first.message)
End if
$repeat:=Policy_Commit($season.ID; $baseRevision; $firstKey; $firstPreview; $accountName; $password)
$guardReleasedAfterRepeat:=Not(Test semaphore("WaterwiseAllocation"))
$stale:=Policy_Commit($season.ID; $baseRevision; Generate UUID; $secondPreview; $accountName; $password)
$guardReleasedAfterStale:=Not(Test semaphore("WaterwiseAllocation"))
$second:=Policy_Commit($season.ID; $baseRevision+1; $secondKey; $secondPreview; $accountName; $password)
$guardReleasedAfterSecond:=Not(Test semaphore("WaterwiseAllocation"))
If ((Not($repeat.ok)) | (Not($second.ok)))
	return New object("allPassed"; False; "error"; "Repeat: "+$repeat.message+"; second approval: "+$second.message)
End if
$season:=ds.Seasons.get($season.ID)
$firstPolicy:=ds.PolicyVersions.get($first.policyID)
$report:=New object()
$report.bootstrapTested:=$bootstrapTested
$report.bootstrapSafe:=$bootstrapSafe
$report.deniedUnauthorized:=Not($denied.ok)
$report.firstApproved:=($first.ok & ($first.revision=($baseRevision+1)))
$report.duplicateIdempotent:=($repeat.ok & $repeat.alreadyCommitted & ($repeat.policyID=$first.policyID))
$report.staleRejected:=Not($stale.ok)
$report.secondApproved:=($second.ok & ($second.revision=($baseRevision+2)))
$report.previousVersionRetained:=($firstPolicy#Null)
If ($firstPolicy#Null)
	$report.previousVersionRetained:=($firstPolicy.revision=($baseRevision+1)) & ($firstPolicy.allocationLines.length=12)
End if
$report.exactWriteCounts:=((ds.PolicyVersions.all().length-$beforePolicies)=2) & ((ds.AllocationLines.all().length-$beforeLines)=24) & ($season.currentRevision=($baseRevision+2))
$report.guardReleasedAfterEveryOutcome:=$guardReleasedAfterDenied & $guardReleasedAfterFirst & $guardReleasedAfterRepeat & $guardReleasedAfterStale & $guardReleasedAfterSecond
ds.startTransaction()
$account:=ds.Approvers.new()
$account.accountName:="rollback-"+Generate UUID
$account.passwordHash:=Generate password hash(Generate UUID)
$account.enabled:=True
$status:=$account.save()
$transactionRolledBack:=$status.success
ds.cancelTransaction()
$report.transactionRollback:=($transactionRolledBack & (ds.Approvers.query("accountName = :1"; $account.accountName).length=0))
$report.allPassed:=$report.bootstrapSafe & $report.deniedUnauthorized & $report.firstApproved & $report.duplicateIdempotent & $report.staleRejected & $report.secondApproved & $report.previousVersionRetained & $report.exactWriteCounts & $report.guardReleasedAfterEveryOutcome & $report.transactionRollback
