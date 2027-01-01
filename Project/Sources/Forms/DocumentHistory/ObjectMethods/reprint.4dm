var $read; $export : Object
var $path : Text
If (Form.selectedDocument=Null)
	ALERT("Select an issued document first.")
Else
	$read:=Document_Read(Form.selectedDocument.ID)
	If (Not($read.ok))
		ALERT($read.message)
	Else
		$path:=Folder(fk documents folder).file("Waterwise-"+$read.documentCode+"-"+Generate UUID+".pdf").platformPath
		$export:=Report_Export($read.report; $path)
		If ($export.ok)
			ALERT("Reprint created: "+$export.path)
		Else
			ALERT($export.message)
		End if
	End if
End if
