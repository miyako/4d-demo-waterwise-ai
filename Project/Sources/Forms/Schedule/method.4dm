If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.pointCode:="DP-101"
	Form.serviceDate:=Current date
	Form.startMinute:=600
	Form.endMinute:=660
	Form.flowKLHour:=800
	Form.volumeKL:=800
	Form.operationKey:=Generate UUID
	Form.status:="Bookings require an approved seasonal allocation."
	Schedule_Refresh(Form)
End if
