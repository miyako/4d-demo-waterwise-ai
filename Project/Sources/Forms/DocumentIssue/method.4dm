If (FORM Event.code=On Load)
	var $member : cs.MembersEntity
	FORM GOTO PAGE(1; *)
	$member:=ds.Members.get(Form.memberID)
	Form.memberLabel:="Member unavailable."
	If ($member#Null)
		Form.memberLabel:=$member.memberCode+" / "+$member.memberName
	End if
	Form.title:="Issue member account"
	If (Form.kind="certificate")
		Form.title:="Issue allocation certificate"
	End if
	Form.accountName:=""
	Form.password:=""
	Form.operationKey:=Generate UUID
End if
