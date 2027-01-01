var $result : Object
If (Form.readingID=0)
	ALERT("Post a reading before making a correction.")
Else
	If (Form.correctionOriginalID=0)
		Form.correctionOriginalID:=Form.readingID
	End if
	$result:=Meter_Correct(Form.bookingID; Form.correctionOriginalID; Form.correctedEndKL; Form.correctionReason; Form.accountName; Form.password; Form.correctionKey)
	Form.password:=""
	If ($result.ok)
		Form.notice:=$result.message+" Actual "+String($result.actualKL)+" kL; charge "+String($result.chargeCents)+" cents."
		If ($result.overAllocation)
			Form.notice:=Form.notice+" WARNING: allocation exceeded."
		End if
		Meter_Refresh(Form)
	Else
		ALERT($result.message)
	End if
End if
