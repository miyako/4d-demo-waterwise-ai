If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.tariffs:=Tariff_List()
	Form.tariffName:=""
	Form.effectiveOn:=Current date+1
	Form.rate:=0
	Form.accountName:=""
	Form.password:=""
	Form.operationKey:=Generate UUID
	Form.notice:="Posted deliveries retain their original tariff and rate."
End if
