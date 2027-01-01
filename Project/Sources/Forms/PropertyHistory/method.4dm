If (FORM Event.code=On Load)
	var $property : cs.PropertiesEntity
	FORM GOTO PAGE(1; *)
	$property:=ds.Properties.get(Form.propertyID)
	Form.propertyLabel:="Property unavailable."
	If ($property#Null)
		Form.propertyLabel:=$property.propertyCode+" / "+$property.propertyName
	End if
	Form.changes:=ds.PropertyChanges.query("propertyID = :1 order by ID desc"; Form.propertyID)
End if
