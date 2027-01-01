var $ok : Boolean
var $window : Integer
var $preferences : Object
$preferences:=Preferences_Read(Folder(fk user preferences folder).file("waterwise-appearance.json"))
If ($preferences.ok)
	SET APPLICATION COLOR SCHEME($preferences.scheme)
Else
	ALERT($preferences.message)
End if
$ok:=Seed_Ensure()
If ($ok)
	If (ds.Approvers.all().length=0)
		$window:=Open form window("FirstApprover"; Plain form window)
		DIALOG("FirstApprover"; New object())
		CLOSE WINDOW($window)
	End if
	$window:=Open form window("Season"; Plain form window)
	DIALOG("Season"; New object())
	CLOSE WINDOW($window)
Else
	ALERT("Waterwise could not initialise the demonstration data. Existing data was not changed.")
End if
QUIT 4D
