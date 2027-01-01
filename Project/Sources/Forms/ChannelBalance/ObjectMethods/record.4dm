var $result : Object
$result:=Channel_RecordMeasurement(Form.channelCode; Form.observedOn; Form.inflowKL; Form.outflowKL; Form.observer; Form.note; Form.operationKey)
If ($result.ok)
	Form.notice:=$result.message
	Form.operationKey:=Generate UUID
	Form.measurements:=ds.ChannelMeasurements.all().orderBy("observedOn desc, ID desc")
Else
	ALERT($result.message)
End if
