#DECLARE($form : Object; $kind : Text)
var $report; $export : Object
var $memberID : Integer
var $path : Text
$memberID:=0
If ($kind#"reconciliation")
	If ($form.selectedMember=Null)
		ALERT("Select a member first.")
		return
	End if
	$memberID:=$form.selectedMember.ID
End if
$report:=Report_Build($kind; $form.seasonID; $memberID)
If (Not($report.ok))
	ALERT($report.message)
	return
End if
$path:=Folder(fk documents folder).file("Waterwise-"+$kind+"-"+Generate UUID+".pdf").platformPath
$export:=Report_Export($report; $path)
If ($export.ok)
	$form.status:="PDF created: "+$export.path
	ALERT($form.status)
Else
	ALERT($export.message)
End if
