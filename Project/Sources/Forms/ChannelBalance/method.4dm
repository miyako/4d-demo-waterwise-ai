If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.channelCode:=""
	Form.observedOn:=Current date
	Form.inflowKL:=0
	Form.outflowKL:=0
	Form.observer:=""
	Form.note:=""
	Form.operationKey:=Generate UUID
	Form.startDate:=Current date-30
	Form.endDate:=Current date
	Form.results:=New collection()
	Form.notice:="No measurement is treated as unavailable, not zero loss."
	Form.measurements:=ds.ChannelMeasurements.all().orderBy("observedOn desc, ID desc")
	Form.selectedMeasurement:=Null
End if
