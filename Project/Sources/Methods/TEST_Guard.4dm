#DECLARE($seasonID : Integer; $revision : Integer; $preview : Object; $accountName : Text; $password : Text) -> $report : Object
var $state; $blocked : Object
var $process; $start; $before : Integer
var $ready; $finished : Boolean
$state:=New shared object("ready"; False; "release"; False; "done"; False)
$before:=ds.PolicyVersions.all().length
$process:=New process("TEST_HoldGuard"; 0; "Waterwise guard test"; $state)
$start:=Milliseconds
While ((Not($state.ready)) & (Not($state.done)) & ((Milliseconds-$start)<3000))
	DELAY PROCESS(Current process; 1)
End while
$ready:=$state.ready
$blocked:=New object("ok"; True; "message"; "Worker did not acquire the guard.")
If ($ready)
	$blocked:=Policy_Commit($seasonID; $revision; Generate UUID; $preview; $accountName; $password)
End if
Use ($state)
	$state.release:=True
End use
$start:=Milliseconds
While ((Not($state.done)) & ((Milliseconds-$start)<3000))
	DELAY PROCESS(Current process; 1)
End while
$finished:=$state.done
$report:=New object("workerStarted"; ($process>0); "workerHeldGuard"; $ready; "approvalRejectedWhileBusy"; (Not($blocked.ok) & ($blocked.message="Another allocation operation is in progress. Try again.")); "noPolicyWritten"; (ds.PolicyVersions.all().length=$before); "workerReleasedGuard"; ($finished & Not(Test semaphore("WaterwiseAllocation"))))
$report.allPassed:=$report.workerStarted & $report.workerHeldGuard & $report.approvalRejectedWhileBusy & $report.noPolicyWritten & $report.workerReleasedGuard
