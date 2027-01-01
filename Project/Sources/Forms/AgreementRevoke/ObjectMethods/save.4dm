var $result : Object
$result:=Agreement_Revoke(Form.agreementID; Form.expectedStart; Form.expectedEnd; Form.expectedTerms; Form.effectiveOn; Form.operatorName; Form.revocationReason; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
