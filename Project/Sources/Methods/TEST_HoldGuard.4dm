#DECLARE($state : Object)
var $start : Integer
If (Semaphore("WaterwiseAllocation"))
	Use ($state)
		$state.done:=True
	End use
	return
End if
Use ($state)
	$state.ready:=True
End use
$start:=Milliseconds
While ((Not($state.release)) & ((Milliseconds-$start)<5000))
	DELAY PROCESS(Current process; 1)
End while
CLEAR SEMAPHORE("WaterwiseAllocation")
Use ($state)
	$state.done:=True
End use
