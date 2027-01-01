If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.pumpCode:="P-1"
	Form.serviceDate:=Current date
	Form.startMinute:=600
	Form.endMinute:=660
	Form.reason:=""
	Form.operationKey:=Generate UUID
	Form.status:="Outages cannot be recorded over scheduled deliveries; review impacts first."
	Pump_Refresh(Form)
End if
