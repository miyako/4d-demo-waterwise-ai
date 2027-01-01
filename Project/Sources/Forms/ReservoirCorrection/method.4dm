If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Reservoir "+Form.reservoirCode+" / "+String(Form.observedOn)
	Form.newStorage:=Form.expectedStorage
	Form.operatorName:=""
	Form.changeReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.ReservoirReadingCorrections.query("readingID = :1 order by ID desc"; Form.readingID)
End if
