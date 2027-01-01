If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.search:=""
	Form.detail:="Select a member, then choose Inspect."
	Form.status:="Certificates and accounts retain issued snapshots; reconciliation is live."
	Member_Refresh(Form)
End if
