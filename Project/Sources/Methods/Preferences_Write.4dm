#DECLARE($file : 4D.File; $scheme : Text) -> $result : Object
$result:=New object("ok"; False; "message"; "Appearance preferences could not be saved.")
If (($scheme#"light") & ($scheme#"dark") & ($scheme#"inherited"))
	$result.message:="Unknown appearance."
	return $result
End if
Try
	$file.setText(JSON Stringify(New object("scheme"; $scheme)))
	$result:=New object("ok"; True; "scheme"; $scheme)
Catch
	$result.message:="Appearance preferences could not be saved."
End try
