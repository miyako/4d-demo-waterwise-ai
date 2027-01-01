var $result : Object
$result:=Crop_Amend(Form.cropID; Form.expectedName; Form.expectedArea; Form.newName; Form.newArea; Form.changeReason; Form.operationKey)
If ($result.ok)
	ACCEPT
Else
	ALERT($result.message)
End if
