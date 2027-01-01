If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.reason:=""
	Form.operationKey:=Generate UUID
	Form.info:="Booking "+String(Form.bookingID)+" will remain in history. Posted deliveries cannot be cancelled."
End if
