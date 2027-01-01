If (FORM Event.code=On Load)
	var $member : cs.MembersEntity
	FORM GOTO PAGE(1; *)
	$member:=ds.Members.get(Form.memberID)
	Form.memberLabel:="Member unavailable."
	If ($member#Null)
		Form.memberLabel:=$member.memberCode+" / "+$member.memberName
	End if
	Form.documents:=ds.IssuedDocuments.query("memberID = :1 and seasonID = :2 order by ID desc"; Form.memberID; Form.seasonID)
End if
