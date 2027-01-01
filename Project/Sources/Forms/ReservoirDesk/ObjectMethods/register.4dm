var $result : Object
$result:=Reservoir_Register(Form.code; Form.name; Form.capacityKL; Form.registerKey)
If ($result.ok)
	Form.notice:=$result.message
	Form.registerKey:=Generate UUID
	Form.reservoirs:=ds.Reservoirs.all().orderBy("reservoirCode asc")
Else
	ALERT($result.message)
End if
