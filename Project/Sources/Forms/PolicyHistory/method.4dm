If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.policies:=ds.PolicyVersions.query("seasonID = :1"; Form.seasonID).orderBy("revision desc")
	Form.lines:=""
	Form.notice:="Select a policy revision, then choose Show allocations."
End if
