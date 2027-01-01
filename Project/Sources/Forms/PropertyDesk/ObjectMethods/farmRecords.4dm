var $window : Integer
If (Form.selectedPoint=Null)
	ALERT("Select a property first.")
Else
	If (Form.selectedPoint.propertyID=0)
		ALERT("This existing delivery point is not linked to a property.")
	Else
		$window:=Open form window("FarmDesk"; Plain form window)
		DIALOG("FarmDesk"; New object("propertyID"; Form.selectedPoint.propertyID; "seasonID"; Form.seasonID))
		CLOSE WINDOW($window)
	End if
End if
