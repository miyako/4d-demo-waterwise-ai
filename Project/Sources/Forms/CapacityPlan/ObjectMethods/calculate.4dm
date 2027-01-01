var $plan : Object
$plan:=Capacity_Plan(Form.channelCode; Form.serviceDate)
If ($plan.ok)
	Form.rows:=$plan.rows
	Form.bookings:=Booking_Rows($plan.bookings)
	Form.pumpLabel:="Shared pump: "+$plan.pumpLabel
	Form.notice:=$plan.message
Else
	Form.rows:=New collection()
	Form.bookings:=New collection()
	Form.pumpLabel:=""
	ALERT($plan.message)
End if
