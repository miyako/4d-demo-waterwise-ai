If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Channel "+Form.channelCode+" / "+String(Form.observedOn)
	Form.newInflow:=Form.expectedInflow
	Form.newOutflow:=Form.expectedOutflow
	Form.operatorName:=""
	Form.changeReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.ChannelMeasurementCorrections.query("measurementID = :1 order by ID desc"; Form.measurementID)
End if
