var $result : Object
$result:=Member_Save(Form.memberID; Form.memberCode; Form.expectedName; Form.memberName; Form.operationKey)
If ($result.ok)
	ALERT($result.message)
	ACCEPT
Else
	ALERT($result.message)
End if
