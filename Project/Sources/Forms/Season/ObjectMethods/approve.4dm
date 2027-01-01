var $result : Object
If (Value type(Form.preview)#Is object)
	ALERT("Run a scenario before requesting approval.")
Else
	If ((Round(Form.scenarioSupply*1000; 0)#Form.preview.sourceKL) | (Round(Form.scenarioReserve*1000; 0)#Form.preview.reserveKL))
		ALERT("Scenario inputs changed. Run the scenario again before approval.")
	Else
		$result:=Policy_Commit(Form.seasonID; Form.expectedRevision; Form.operationKey; Form.preview; Form.accountName; Form.password)
		Form.password:=""
		If ($result.ok)
			Form.notice:=$result.message+" Revision "+String($result.revision)+"."
		Else
			ALERT($result.message)
		End if
	End if
End if
