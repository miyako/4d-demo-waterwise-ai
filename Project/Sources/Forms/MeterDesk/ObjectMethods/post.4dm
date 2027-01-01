var $result : Object
$result:=Delivery_Post(Form.bookingID; Form.startKL; Form.endKL; Form.operatorName; Form.operatorNote; Form.postKey)
If ($result.ok)
	Form.notice:=$result.message+" Actual "+String($result.actualKL)+" kL; charge "+String($result.chargeCents)+" cents."
	If ($result.overAllocation)
		Form.notice:=Form.notice+" WARNING: allocation exceeded."
	End if
	Meter_Refresh(Form)
Else
	ALERT($result.message)
End if
