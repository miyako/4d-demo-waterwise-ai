If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.observedOn:=Current date
	Form.sourceName:="Reservoir inspection"
	Form.availableKL:=700000
	Form.note:=""
	Form.operationKey:=Generate UUID
	Form.status:="Observations do not change the approved allocation."
	Supply_Refresh(Form)
End if
