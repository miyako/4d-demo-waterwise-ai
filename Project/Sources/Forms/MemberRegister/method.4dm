If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.search:=""
	Form.detail:="Select a member, then choose Inspect."
	Form.status:="Reports use current persisted data and are exported to your Documents folder."
	Member_Refresh(Form)
End if
