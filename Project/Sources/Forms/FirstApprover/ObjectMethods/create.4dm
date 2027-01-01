var $result : Object
If (Form.password#Form.confirmPassword)
	ALERT("The passwords do not match.")
Else
	$result:=Auth_Bootstrap(Form.accountName; Form.password)
	Form.password:=""
	Form.confirmPassword:=""
	If ($result.ok)
		ACCEPT
	Else
		ALERT($result.message)
	End if
End if
