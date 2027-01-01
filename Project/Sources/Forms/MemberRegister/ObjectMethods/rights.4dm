var $window : Integer
If (Form.selectedMember=Null)
	ALERT("Select a member first.")
Else
	$window:=Open form window("MemberRights"; Plain form window)
	DIALOG("MemberRights"; New object("memberID"; Form.selectedMember.ID))
	CLOSE WINDOW($window)
	Member_Refresh(Form)
End if
