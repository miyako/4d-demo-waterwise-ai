var $result : Object
$result:=Property_Add(Form.memberID; Form.propertyCode; Form.propertyName; Form.pointCode; Form.channelCode; Form.operationKey)
If ($result.ok)
	Form.notice:=$result.message
	Form.propertyCode:=""
	Form.propertyName:=""
	Form.pointCode:=""
	Form.channelCode:=""
	Form.operationKey:=Generate UUID
	Property_Refresh(Form)
Else
	ALERT($result.message)
End if
