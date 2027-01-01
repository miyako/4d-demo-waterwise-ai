var $pump : cs.PumpsEntity
var $result : Object
$pump:=ds.Pumps.query("pumpCode === :1"; Form.pumpCode).first()
If ($pump=Null)
	ALERT("Pump not found.")
Else
	$result:=PumpOutage_Record($pump.ID; Form.serviceDate; Form.startMinute; Form.endMinute; Form.reason; Form.operationKey)
	If ($result.ok)
		Form.status:=$result.message+" Choose New outage for another."
		Pump_Refresh(Form)
	Else
		ALERT($result.message)
	End if
End if
