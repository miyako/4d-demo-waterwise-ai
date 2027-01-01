var $result : Object
$result:=Agreement_Record(Form.propertyID; Form.agreementCode; Form.startsOn; Form.endsOn; Form.terms; Form.agreementKey)
If ($result.ok)
	Form.notice:=$result.message+" Agreements do not enforce booking eligibility."
	Form.agreementCode:=""
	Form.terms:=""
	Form.agreementKey:=Generate UUID
	Farm_Refresh(Form)
Else
	ALERT($result.message)
End if
