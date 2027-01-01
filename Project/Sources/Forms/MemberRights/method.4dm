If (FORM Event.code=On Load)
	var $member : cs.MembersEntity
	FORM GOTO PAGE(1; *)
	$member:=ds.Members.get(Form.memberID)
	Form.memberLabel:=$member.memberCode+" / "+$member.memberName
	Form.expectedKL:=Round($member.entitlementML*1000; 0)
	Form.expectedRank:=$member.priorityRank
	Form.newKL:=Form.expectedKL
	Form.newRank:=Form.expectedRank
	Form.reason:=""
	Form.accountName:=""
	Form.password:=""
	Form.operationKey:=Generate UUID
	Form.notice:="A change affects future scenarios, not an already approved allocation."
End if
