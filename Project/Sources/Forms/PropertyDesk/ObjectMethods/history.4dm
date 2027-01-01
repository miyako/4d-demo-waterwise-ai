var $window : Integer
If (Form.selectedPoint=Null)
	ALERT("Select a property first.")
Else
	If (Form.selectedPoint.propertyID=0)
		ALERT("This point is not linked to a property.")
	Else
		$window:=Open form window("PropertyHistory"; Plain form window)
		DIALOG("PropertyHistory"; New object("propertyID"; Form.selectedPoint.propertyID))
		CLOSE WINDOW($window)
	End if
End if
