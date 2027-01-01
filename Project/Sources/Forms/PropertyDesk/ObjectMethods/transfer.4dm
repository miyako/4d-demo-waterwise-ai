var $window : Integer
If (Form.selectedPoint=Null)
	ALERT("Select a property first.")
Else
	If (Form.selectedPoint.propertyID=0)
		ALERT("This point is not linked to a property.")
	Else
		$window:=Open form window("PropertyTransfer"; Plain form window)
		DIALOG("PropertyTransfer"; New object("propertyID"; Form.selectedPoint.propertyID; "propertyName"; Form.selectedPoint.propertyName; "expectedMemberID"; Form.memberID))
		CLOSE WINDOW($window)
		Property_Refresh(Form)
	End if
End if
