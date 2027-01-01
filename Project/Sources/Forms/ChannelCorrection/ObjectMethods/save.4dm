var $result : Object
$result:=Channel_CorrectMeasurement(Form.measurementID; Form.expectedInflow; Form.expectedOutflow; Form.newInflow; Form.newOutflow; Form.operatorName; Form.changeReason; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
