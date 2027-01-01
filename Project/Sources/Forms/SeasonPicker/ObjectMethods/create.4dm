var $result : Object
$result:=Season_Register(Form.name; Form.startsOn; Form.endsOn; Form.sourceML; Form.reserveML; Form.accountName; Form.password; Form.operationKey)
Form.password:=""
If ($result.ok)
	Form.notice:=$result.message
	Form.operationKey:=Generate UUID
	Form.seasons:=ds.Seasons.all().orderBy("ID asc")
Else
	ALERT($result.message)
End if
