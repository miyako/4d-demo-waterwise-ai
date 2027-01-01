var $window : Integer
If (Form.selectedMember=Null)
	ALERT("Select a member first.")
Else
	$window:=Open form window("DocumentHistory"; Plain form window)
	DIALOG("DocumentHistory"; New object("memberID"; Form.selectedMember.ID; "seasonID"; Form.seasonID))
	CLOSE WINDOW($window)
End if
