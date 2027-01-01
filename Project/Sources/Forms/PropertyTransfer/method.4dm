If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Property: "+Form.propertyName
	Form.members:=ds.Members.query("ID != :1 order by memberName asc"; Form.expectedMemberID)
	Form.operatorName:=""
	Form.transferReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.PropertyTransfers.query("propertyID = :1 order by ID desc"; Form.propertyID)
End if
