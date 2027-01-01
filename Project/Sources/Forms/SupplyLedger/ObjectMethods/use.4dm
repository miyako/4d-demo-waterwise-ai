If (Form.selectedObservation=Null)
	ALERT("Select an observation first.")
Else
	Form.selectedSupplyKL:=Form.selectedObservation.availableKL
	ACCEPT
End if
