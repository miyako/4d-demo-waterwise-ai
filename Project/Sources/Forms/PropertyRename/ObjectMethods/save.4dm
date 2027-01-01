var $result : Object
$result:=Property_Rename(Form.propertyID; Form.expectedName; Form.newName; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
