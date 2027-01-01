var $result : Object
$result:=Agreement_Amend(Form.agreementID; Form.expectedStart; Form.expectedEnd; Form.expectedTerms; Form.newStart; Form.newEnd; Form.newTerms; Form.changeReason; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
