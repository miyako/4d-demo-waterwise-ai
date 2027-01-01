If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.startKL:=0
	Form.endKL:=0
	Form.correctedEndKL:=0
	Form.operatorName:=""
	Form.operatorNote:=""
	Form.correctionReason:=""
	Form.accountName:=""
	Form.password:=""
	Form.postKey:=Generate UUID
	Form.correctionKey:=Generate UUID
	Form.correctionOriginalID:=0
	Form.notice:="Readings are whole kilolitres. Corrections require approval and a reason."
	Meter_Refresh(Form)
End if
