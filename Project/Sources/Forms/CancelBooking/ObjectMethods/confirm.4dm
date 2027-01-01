var $result : Object
$result:=Booking_Cancel(Form.bookingID; Form.reason; Form.operationKey)
If ($result.ok)
	ALERT($result.message)
	ACCEPT
Else
	ALERT($result.message)
End if
