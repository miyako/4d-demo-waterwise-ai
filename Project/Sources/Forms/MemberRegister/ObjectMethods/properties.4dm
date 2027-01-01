var $window : Integer
If (Form.selectedMember=Null)
	ALERT("Select a member first.")
Else
	$window:=Open form window("PropertyDesk"; Plain form window)
	DIALOG("PropertyDesk"; New object("memberID"; Form.selectedMember.ID; "seasonID"; Form.seasonID))
	CLOSE WINDOW($window)
End if
