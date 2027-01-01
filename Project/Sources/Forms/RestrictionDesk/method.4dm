If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.channelCode:="CH-1"
	Form.serviceDate:=Current date
	Form.startMinute:=600
	Form.endMinute:=660
	Form.capacityKLHour:=0
	Form.restrictionReason:=""
	Form.accountName:=""
	Form.password:=""
	Form.operationKey:=Generate UUID
	Form.status:="Existing bookings remain in place and must be reviewed."
	Form.impact:="Select a restriction and choose Show impact."
	Restriction_Refresh(Form)
End if
