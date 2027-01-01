If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.channelCode:="CH-1"
	Form.serviceDate:=Current date
	Form.rows:=New collection()
	Form.bookings:=ds.Bookings.query("ID = :1"; -1)
	Form.notice:="Choose a channel and date, then calculate."
	Form.pumpLabel:=""
End if
