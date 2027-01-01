var $window : Integer
If (Form.selectedBooking=Null)
	ALERT("Select a delivery first.")
Else
	$window:=Open form window("CancelBooking"; Plain form window)
	DIALOG("CancelBooking"; New object("bookingID"; Form.selectedBooking.ID))
	CLOSE WINDOW($window)
	Schedule_Refresh(Form)
End if
