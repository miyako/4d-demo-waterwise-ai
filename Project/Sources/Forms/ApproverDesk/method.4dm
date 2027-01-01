If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.actorName:=""
	Form.password:=""
	Form.targetName:=""
	Form.newPassword:=""
	Form.confirmPassword:=""
	Form.reason:=""
	Form.operationKey:=Generate UUID
	AuthDesk_Refresh(Form)
	Form.notice:="All enabled approvers can manage accounts. Password changes are self-service only."
End if
