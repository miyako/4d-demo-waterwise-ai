var $result : Object
$result:=Supply_Record(Form.seasonID; Form.observedOn; Form.sourceName; Form.availableKL; Form.note; Form.operationKey)
If ($result.ok)
	Form.status:=$result.message+" Choose New observation for another."
	Supply_Refresh(Form)
Else
	ALERT($result.message)
End if
