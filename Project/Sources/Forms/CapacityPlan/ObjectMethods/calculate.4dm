var $plan : Object
$plan:=Capacity_Plan(Form.channelCode; Form.serviceDate)
If ($plan.ok)
	Form.rows:=$plan.rows
	Form.bookings:=$plan.bookings
	Form.pumpLabel:="Shared pump: "+$plan.pumpLabel
	Form.notice:=$plan.message
Else
	Form.rows:=New collection()
	Form.bookings:=ds.Bookings.query("ID = :1"; -1)
	Form.pumpLabel:=""
	ALERT($plan.message)
End if
