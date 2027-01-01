var $report; $export : Object
var $path : Text
$report:=Usage_Build(Form.seasonID; Form.startDate; Form.endDate)
If (Not($report.ok))
	ALERT($report.message)
	return
End if
$path:=Folder(fk documents folder).file("Waterwise-water-use-"+Generate UUID+".pdf").platformPath
$export:=Report_Export($report; $path)
If ($export.ok)
	Form.notice:="PDF created: "+$export.path
	ALERT(Form.notice)
Else
	ALERT($export.message)
End if
