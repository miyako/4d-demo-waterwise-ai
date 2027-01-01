If (FORM Event.code=On Load)
	FORM GOTO PAGE(1; *)
	Form.code:=""
	Form.name:=""
	Form.capacityKL:=0
	Form.registerKey:=Generate UUID
	Form.readingCode:=""
	Form.observedOn:=Current date
	Form.storageKL:=0
	Form.observer:=""
	Form.note:=""
	Form.readingKey:=Generate UUID
	Form.reservoirs:=ds.Reservoirs.all().orderBy("reservoirCode asc")
	Form.readings:=ds.ReservoirReadings.all().orderBy("observedOn desc, ID desc")
	Form.notice:="Reservoir storage is not automatically treated as available supply."
End if
