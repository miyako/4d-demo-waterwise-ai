If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.currentLabel:="Current name: "+Form.expectedName
	Form.newName:=Form.expectedName
	Form.operationKey:=Generate UUID
End if
