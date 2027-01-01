var $window : Integer
If (Form.selectedMeasurement=Null)
	ALERT("Select a channel measurement first.")
Else
	$window:=Open form window("ChannelCorrection"; Plain form window)
	DIALOG("ChannelCorrection"; New object("measurementID"; Form.selectedMeasurement.ID; "channelCode"; Form.selectedMeasurement.channel.channelCode; "observedOn"; Form.selectedMeasurement.observedOn; "expectedInflow"; Form.selectedMeasurement.inflowKL; "expectedOutflow"; Form.selectedMeasurement.outflowKL))
	CLOSE WINDOW($window)
	Form.measurements:=ds.ChannelMeasurements.all().orderBy("observedOn desc, ID desc")
	Form.selectedMeasurement:=Null
	Form.results:=New collection()
	Form.notice:="Recalculate the report after changing a measurement."
End if
