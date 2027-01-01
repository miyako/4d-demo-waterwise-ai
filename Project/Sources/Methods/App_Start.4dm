var $ok : Boolean
var $window : Integer
$ok:=Seed_Ensure()
If ($ok)
	$window:=Open form window("Season"; Plain form window)
	DIALOG("Season"; New object())
	CLOSE WINDOW($window)
Else
	ALERT("Waterwise could not initialise the demonstration data. Existing data was not changed.")
End if
QUIT 4D
