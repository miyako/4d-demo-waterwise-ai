#DECLARE($form : Object; $scheme : Text)
var $file : 4D.File
var $result : Object
$file:=Folder(fk user preferences folder).file("waterwise-appearance.json")
$result:=Preferences_Write($file; $scheme)
If ($result.ok)
	SET APPLICATION COLOR SCHEME($scheme)
	$form.status:="Appearance saved: "+$scheme+"."
Else
	ALERT($result.message)
End if
