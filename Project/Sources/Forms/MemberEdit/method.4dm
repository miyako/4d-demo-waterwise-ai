If (FORM Event.code=On Load)
	var $member : cs.MembersEntity
	FORM GOTO PAGE(1; *)
	Form.memberCode:=""
	Form.memberName:=""
	Form.expectedName:=""
	Form.operationKey:=Generate UUID
	Form.title:="New member"
	Form.notice:="New members start with zero entitlement and priority 999."
	If (Form.memberID>0)
		$member:=ds.Members.get(Form.memberID)
		If ($member#Null)
			Form.memberCode:=$member.memberCode
			Form.memberName:=$member.memberName
			Form.expectedName:=$member.memberName
			Form.title:="Rename member"
			Form.notice:="The member code cannot be changed. Name changes are recorded."
		Else
			Form.notice:="The member no longer exists."
		End if
	End if
End if
