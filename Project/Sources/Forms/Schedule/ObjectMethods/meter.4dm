var $window : Integer
If (Form.selectedBooking=Null)
	ALERT("Select a delivery first.")
Else
	$window:=Open form window("MeterDesk"; Plain form window)
	DIALOG("MeterDesk"; New object("bookingID"; Form.selectedBooking.ID); *)
End if
