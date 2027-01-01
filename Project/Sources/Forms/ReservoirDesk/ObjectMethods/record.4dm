var $result : Object
$result:=Reservoir_RecordReading(Form.readingCode; Form.observedOn; Form.storageKL; Form.observer; Form.note; Form.readingKey)
If ($result.ok)
	Form.notice:=$result.message
	Form.readingKey:=Generate UUID
	Form.readings:=ds.ReservoirReadings.all().orderBy("observedOn desc, ID desc")
Else
	ALERT($result.message)
End if
