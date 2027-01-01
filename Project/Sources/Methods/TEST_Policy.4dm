#DECLARE -> $report : Object
var $account : cs.ApproversEntity
var $season : cs.SeasonsEntity
var $firstPolicy; $secondPolicy : cs.PolicyVersionsEntity
var $baselineLine; $oldLine; $newLine : cs.AllocationLinesEntity
var $observation : cs.SupplyObservationsEntity
var $calculator : cs.AllocationScenario
var $firstPreview; $proportionalPreview; $secondPreview; $first; $repeat; $second; $secondRepeat; $constraintMismatch; $noteMismatch; $missingNote; $stale; $denied; $status; $bootstrap; $secondBootstrap; $inspection; $guard : Object
var $accountName; $password; $firstKey; $secondKey : Text
var $baseRevision; $beforePolicies; $beforeLines; $beforeSimulationPolicies; $beforeSimulationLines : Integer
var $baselineAllocation : Real
var $transactionRolledBack : Boolean
var $bootstrapTested; $bootstrapSafe : Boolean
var $guardReleasedAfterDenied; $guardReleasedAfterFirst; $guardReleasedAfterRepeat; $guardReleasedAfterStale; $guardReleasedAfterSecond : Boolean
var $simulationReadOnly : Boolean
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
$firstPreview:=$calculator.calculate(1000; 100; "proportional"; 0)
$guard:=TEST_Guard($season.ID; $baseRevision; $firstPreview; $accountName; $password)
$denied:=Policy_Commit($season.ID; $baseRevision; Generate UUID; $firstPreview; $accountName; "not-the-test-password")
$guardReleasedAfterDenied:=Not(Test semaphore("WaterwiseAllocation"))
$first:=Policy_Commit($season.ID; $baseRevision; $firstKey; $firstPreview; $accountName; $password)
$guardReleasedAfterFirst:=Not(Test semaphore("WaterwiseAllocation"))
If (Not($first.ok))
	return New object("allPassed"; False; "error"; "First approval failed: "+$first.message)
End if
$baselineLine:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $first.policyID; $firstPreview.rows[0].memberID).first()
If ($baselineLine=Null)
	return New object("allPassed"; False; "error"; "Baseline allocation snapshot is missing.")
End if
$baselineAllocation:=$baselineLine.allocatedKL
$inspection:=Supply_Record($season.ID; Current date; "Reservoir inspection"; 700000; "Reduced supply"; Generate UUID)
If (Not($inspection.ok))
	return New object("allPassed"; False; "error"; "Inspection recording failed: "+$inspection.message)
End if
$observation:=ds.SupplyObservations.get($inspection.observationID)
$beforeSimulationPolicies:=ds.PolicyVersions.all().length
$beforeSimulationLines:=ds.AllocationLines.all().length
$proportionalPreview:=$calculator.calculate($observation.availableKL/1000; 100; "proportional"; 25)
$secondPreview:=$calculator.calculate($observation.availableKL/1000; 100; "priority"; 25)
$proportionalPreview.constraintNote:="Network delivery constraint"
$secondPreview.constraintNote:="Network delivery constraint"
$season:=ds.Seasons.get($season.ID)
$simulationReadOnly:=($season.currentRevision=($baseRevision+1)) & (ds.PolicyVersions.all().length=$beforeSimulationPolicies) & (ds.AllocationLines.all().length=$beforeSimulationLines)
$repeat:=Policy_Commit($season.ID; $baseRevision; $firstKey; $firstPreview; $accountName; $password)
$guardReleasedAfterRepeat:=Not(Test semaphore("WaterwiseAllocation"))
$stale:=Policy_Commit($season.ID; $baseRevision; Generate UUID; $secondPreview; $accountName; $password)
$guardReleasedAfterStale:=Not(Test semaphore("WaterwiseAllocation"))
$secondPreview.constraintNote:=""
$missingNote:=Policy_Commit($season.ID; $baseRevision+1; Generate UUID; $secondPreview; $accountName; $password)
$secondPreview.constraintNote:="Network delivery constraint"
$second:=Policy_Commit($season.ID; $baseRevision+1; $secondKey; $secondPreview; $accountName; $password)
$secondRepeat:=Policy_Commit($season.ID; $baseRevision+1; $secondKey; $secondPreview; $accountName; $password)
$constraintMismatch:=New object("policy"; $secondPreview.policy; "sourceKL"; $secondPreview.sourceKL; "reserveKL"; $secondPreview.reserveKL; "constraintKL"; 26000; "constraintNote"; $secondPreview.constraintNote)
$constraintMismatch:=Policy_Commit($season.ID; $baseRevision+1; $secondKey; $constraintMismatch; $accountName; $password)
$noteMismatch:=New object("policy"; $secondPreview.policy; "sourceKL"; $secondPreview.sourceKL; "reserveKL"; $secondPreview.reserveKL; "constraintKL"; $secondPreview.constraintKL; "constraintNote"; "Changed basis")
$noteMismatch:=Policy_Commit($season.ID; $baseRevision+1; $secondKey; $noteMismatch; $accountName; $password)
$guardReleasedAfterSecond:=Not(Test semaphore("WaterwiseAllocation"))
If ((Not($repeat.ok)) | (Not($second.ok)))
	return New object("allPassed"; False; "error"; "Repeat: "+$repeat.message+"; second approval: "+$second.message)
End if
$season:=ds.Seasons.get($season.ID)
$firstPolicy:=ds.PolicyVersions.get($first.policyID)
$secondPolicy:=ds.PolicyVersions.get($second.policyID)
$oldLine:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $first.policyID; $firstPreview.rows[0].memberID).first()
$newLine:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $second.policyID; $firstPreview.rows[0].memberID).first()
$report:=New object()
$report.bootstrapTested:=$bootstrapTested
$report.bootstrapSafe:=$bootstrapSafe
$report.crossProcessGuard:=$guard
$report.deniedUnauthorized:=Not($denied.ok)
$report.firstApproved:=($first.ok & ($first.revision=($baseRevision+1)))
$report.duplicateIdempotent:=($repeat.ok & $repeat.alreadyCommitted & ($repeat.policyID=$first.policyID))
$report.staleRejected:=Not($stale.ok)
$report.secondApproved:=($second.ok & ($second.revision=($baseRevision+2)))
$report.constraintBasisRequired:=Not($missingNote.ok)
$report.constraintRetained:=($secondPolicy.constraintKL=25000) & ($secondPolicy.constraintNote="Network delivery constraint") & (Policy_Constraints($firstPolicy)=0)
$report.constraintRetry:=($secondRepeat.ok & $secondRepeat.alreadyCommitted & Not($constraintMismatch.ok) & Not($noteMismatch.ok))
$report.previousVersionRetained:=($firstPolicy#Null)
If ($firstPolicy#Null)
	$report.previousVersionRetained:=($firstPolicy.revision=($baseRevision+1)) & ($firstPolicy.allocationLines.length=12)
End if
$report.reducedInspectionCompared:=($observation.availableKL=700000) & $proportionalPreview.ok & $secondPreview.ok & ($proportionalPreview.allocatedKL=575000) & ($secondPreview.allocatedKL=575000) & ($proportionalPreview.rows[0].allocationKL#$secondPreview.rows[0].allocationKL)
$report.scenariosReadOnly:=$simulationReadOnly
$report.priorAllocationUnchanged:=False
If (($oldLine#Null) & ($newLine#Null))
	$report.priorAllocationUnchanged:=($oldLine.allocatedKL=$baselineAllocation) & ($newLine.allocatedKL=$secondPreview.rows[0].allocationKL)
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
$report.allPassed:=$report.bootstrapSafe & $guard.allPassed & $report.deniedUnauthorized & $report.firstApproved & $report.duplicateIdempotent & $report.staleRejected & $report.secondApproved & $report.constraintBasisRequired & $report.constraintRetained & $report.constraintRetry & $report.previousVersionRetained & $report.reducedInspectionCompared & $report.scenariosReadOnly & $report.priorAllocationUnchanged & $report.exactWriteCounts & $report.guardReleasedAfterEveryOutcome & $report.transactionRollback
