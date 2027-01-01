If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.operatorName:=""
	Form.note:=""
	Form.operationKey:=Generate UUID
	Form.notice:="Event times are recorded when submitted."
	Field_Refresh(Form)
End if
