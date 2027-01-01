If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Agreement: "+Form.agreementCode
	Form.newStart:=Form.expectedStart
	Form.newEnd:=Form.expectedEnd
	Form.newTerms:=Form.expectedTerms
	Form.changeReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.AgreementChanges.query("agreementID = :1 order by ID desc"; Form.agreementID)
End if
