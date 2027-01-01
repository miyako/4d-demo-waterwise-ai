If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.channelCode:="CH-1"
	Form.serviceDate:=Current date
	Form.rows:=New collection()
	Form.bookings:=New collection()
	Form.notice:="Choose a channel and date, then calculate."
	Form.pumpLabel:=""
End if
