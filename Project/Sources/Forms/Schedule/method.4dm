If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.pointCode:="DP-101"
	Form.serviceDate:=Current date
	Form.startMinute:=600
	Form.endMinute:=660
	Form.flowKLHour:=800
	Form.volumeKL:=800
	Form.operationKey:=Generate UUID
	Form.status:="Run and approve a season scenario before booking."
	Schedule_Refresh(Form)
End if
