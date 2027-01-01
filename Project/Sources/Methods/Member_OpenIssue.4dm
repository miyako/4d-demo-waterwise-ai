#DECLARE($form : Object; $kind : Text)
var $window : Integer
If ($form.selectedMember=Null)
	ALERT("Select a member first.")
Else
	$window:=Open form window("DocumentIssue"; Plain form window)
	DIALOG("DocumentIssue"; New object("memberID"; $form.selectedMember.ID; "seasonID"; $form.seasonID; "kind"; $kind))
	CLOSE WINDOW($window)
End if
