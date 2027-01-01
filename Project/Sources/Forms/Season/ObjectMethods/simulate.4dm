var $result : Object
$result:=Simulation_Proportional(700; 100)
If ($result.ok)
	Form.details:=$result.lines
	Form.notice:=$result.message
Else
	ALERT($result.message)
End if
