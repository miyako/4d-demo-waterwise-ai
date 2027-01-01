If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.name:=""
	Form.startsOn:=Current date
	Form.endsOn:=Current date+365
	Form.sourceML:=0
	Form.reserveML:=0
	Form.accountName:=""
	Form.password:=""
	Form.operationKey:=Generate UUID
	Form.seasons:=ds.Seasons.all().orderBy("ID asc")
	Form.selectedSeason:=Null
	Form.notice:="Dates are inclusive. Legacy demonstration seasons have no date bounds."
End if
