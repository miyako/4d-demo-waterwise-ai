If (FORM Event.code=On Load)
	var $property : cs.PropertiesEntity
	var $season : cs.SeasonsEntity
	FORM GOTO PAGE(1; *)
	$property:=ds.Properties.get(Form.propertyID)
	$season:=ds.Seasons.all().first()
	Form.propertyLabel:="Property or season unavailable."
	Form.seasonID:=0
	If (($property#Null) & ($season#Null))
		Form.propertyLabel:=$property.propertyCode+" / "+$property.propertyName+"  |  "+$season.seasonName
		Form.seasonID:=$season.ID
	End if
	Form.cropName:=""
	Form.areaHa:=0
	Form.cropKey:=Generate UUID
	Form.agreementCode:=""
	Form.startsOn:=Current date
	Form.endsOn:=Current date
	Form.terms:=""
	Form.agreementKey:=Generate UUID
	Form.notice:="Plans and agreements are informational; they do not enforce booking eligibility."
	Farm_Refresh(Form)
End if
