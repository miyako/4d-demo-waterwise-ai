var $point : cs.DeliveryPointsEntity
var $result : Object
$point:=ds.DeliveryPoints.query("pointCode === :1"; Form.pointCode).first()
If ($point=Null)
	ALERT("Delivery point not found.")
Else
	$result:=Booking_Reserve(Form.seasonID; $point.ID; Form.serviceDate; Form.startMinute; Form.endMinute; Form.flowKLHour; Form.volumeKL; Form.operationKey)
	If ($result.ok)
		Form.status:=$result.message+" Select New request before booking another delivery."
		Schedule_Refresh(Form)
	Else
		ALERT($result.message)
	End if
End if
