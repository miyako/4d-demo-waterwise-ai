#DECLARE($kind : Text; $seasonID : Integer; $memberID : Integer) -> $result : Object
$result:=New object("ok"; False; "message"; "Another allocation operation is in progress. Try again.")
If (Not(Semaphore("WaterwiseAllocation")))
	Try
		$result:=Report_BuildCore($kind; $seasonID; $memberID)
	Catch
		$result:=New object("ok"; False; "message"; "The report could not be prepared.")
	End try
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
