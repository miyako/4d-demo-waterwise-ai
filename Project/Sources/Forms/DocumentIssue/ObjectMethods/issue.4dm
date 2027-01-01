var $issued; $export : Object
var $path : Text
$issued:=Document_Issue(Form.kind; Form.seasonID; Form.memberID; Form.accountName; Form.password; Form.operationKey)
Form.password:=""
If (Not($issued.ok))
	ALERT($issued.message)
	return
End if
$path:=Folder(fk documents folder).file("Waterwise-"+$issued.documentCode+"-"+Generate UUID+".pdf").platformPath
$export:=Report_Export($issued.report; $path)
If ($export.ok)
	ALERT("Issued "+$issued.documentCode+". PDF created: "+$export.path)
	ACCEPT
Else
	ALERT("Document "+$issued.documentCode+" was issued, but the PDF failed: "+$export.message+" Use Issued documents to reprint it.")
End if
