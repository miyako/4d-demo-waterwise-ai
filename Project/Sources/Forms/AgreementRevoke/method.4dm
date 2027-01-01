var $revocation : cs.AgreementRevocationsEntity
If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Agreement: "+Form.agreementCode+"  /  "+String(Form.expectedStart)+" to "+String(Form.expectedEnd)
	Form.effectiveOn:=Current date
	If (Form.expectedStart>Form.effectiveOn)
		Form.effectiveOn:=Form.expectedStart
	End if
	Form.operatorName:=""
	Form.revocationReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.AgreementRevocations.query("agreementID = :1"; Form.agreementID)
	$revocation:=Form.history.first()
	If ($revocation#Null)
		Form.effectiveOn:=$revocation.effectiveOn
		Form.operatorName:=$revocation.operatorName
		Form.revocationReason:=$revocation.revocationReason
		OBJECT SET ENABLED(*; "effective"; False)
		OBJECT SET ENABLED(*; "operator"; False)
		OBJECT SET ENABLED(*; "reason"; False)
		OBJECT SET ENABLED(*; "save"; False)
	End if
End if
