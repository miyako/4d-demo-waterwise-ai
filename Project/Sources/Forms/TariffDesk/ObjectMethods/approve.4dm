var $result : Object
$result:=Tariff_Approve(Form.tariffName; Form.effectiveOn; Form.rate; Form.accountName; Form.password; Form.operationKey)
Form.password:=""
If ($result.ok)
	Form.notice:=$result.message
	Form.tariffs:=Tariff_List()
	Form.tariffName:=""
	Form.operationKey:=Generate UUID
Else
	ALERT($result.message)
End if
