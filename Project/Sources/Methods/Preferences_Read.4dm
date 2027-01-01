#DECLARE($file : 4D.File) -> $result : Object
var $data : Object
$result:=New object("ok"; True; "scheme"; "inherited")
Try
	If ($file.exists)
		$data:=JSON Parse($file.getText())
		If ((Value type($data.scheme)#Is text) | (($data.scheme#"light") & ($data.scheme#"dark") & ($data.scheme#"inherited")))
			return New object("ok"; False; "message"; "Appearance preferences are invalid.")
		End if
		$result.scheme:=$data.scheme
	End if
Catch
	$result:=New object("ok"; False; "message"; "Appearance preferences could not be read.")
End try
