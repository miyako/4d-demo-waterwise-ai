If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.context:="Current plan: "+Form.expectedName+" / "+String(Form.expectedArea)+" ha"
	Form.newName:=Form.expectedName
	Form.newArea:=Form.expectedArea
	Form.changeReason:=""
	Form.operationKey:=Generate UUID
	Form.history:=ds.CropPlanChanges.query("cropPlanID = :1 order by ID desc"; Form.cropID)
End if
