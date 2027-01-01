var $result : Object
If (Value type(Form.preview)#Is object)
	ALERT("Run a scenario before requesting approval.")
Else
	If ((Abs((Form.scenarioSupply*1000)-Form.preview.sourceKL)>0.00001) | (Abs((Form.scenarioReserve*1000)-Form.preview.reserveKL)>0.00001) | (Abs((Form.scenarioConstraint*1000)-Form.preview.constraintKL)>0.00001) | (Form.scenarioConstraintNote#Form.preview.constraintNote))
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
