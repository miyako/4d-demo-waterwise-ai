var $window : Integer
If (Form.selectedReading=Null)
	ALERT("Select a reservoir reading first.")
Else
	$window:=Open form window("ReservoirCorrection"; Plain form window)
	DIALOG("ReservoirCorrection"; New object("readingID"; Form.selectedReading.ID; "reservoirCode"; Form.selectedReading.reservoir.reservoirCode; "observedOn"; Form.selectedReading.observedOn; "expectedStorage"; Form.selectedReading.storageKL))
	CLOSE WINDOW($window)
	Form.readings:=ds.ReservoirReadings.all().orderBy("observedOn desc, ID desc")
End if
