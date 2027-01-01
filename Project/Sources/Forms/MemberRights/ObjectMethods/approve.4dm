var $result : Object
$result:=Member_ChangeRights(Form.memberID; Form.expectedKL; Form.expectedRank; Form.newKL; Form.newRank; Form.reason; Form.accountName; Form.password; Form.operationKey)
Form.password:=""
If ($result.ok)
	ALERT($result.message)
	ACCEPT
Else
	ALERT($result.message)
End if
