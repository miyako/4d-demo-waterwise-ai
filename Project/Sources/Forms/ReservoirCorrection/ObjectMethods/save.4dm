var $result : Object
$result:=Reservoir_CorrectReading(Form.readingID; Form.expectedStorage; Form.newStorage; Form.operatorName; Form.changeReason; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
