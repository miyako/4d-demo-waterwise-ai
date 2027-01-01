var $window : Integer
If (Form.selectedPoint=Null)
	ALERT("Select a property first.")
Else
	If (Form.selectedPoint.propertyID=0)
		ALERT("This point is not linked to a property.")
	Else
		$window:=Open form window("PropertyRename"; Plain form window)
		DIALOG("PropertyRename"; New object("propertyID"; Form.selectedPoint.propertyID; "expectedName"; Form.selectedPoint.propertyName))
		CLOSE WINDOW($window)
		Property_Refresh(Form)
	End if
End if
