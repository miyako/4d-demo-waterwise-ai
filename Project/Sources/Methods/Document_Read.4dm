#DECLARE($documentID : Integer) -> $result : Object
var $document : cs.IssuedDocumentsEntity
var $report : Object
$result:=New object("ok"; False; "message"; "The issued document could not be read.")
Try
	$document:=ds.IssuedDocuments.get($documentID)
	If ($document=Null)
		$result.message:="The issued document no longer exists."
	Else
		$report:=JSON Parse($document.snapshot)
		If ((Value type($report.title)#Is text) | (Value type($report.generatedAt)#Is text) | (Value type($report.lines)#Is collection))
			$result.message:="The issued document snapshot is invalid."
		Else
			$result:=New object("ok"; True; "documentID"; $document.ID; "documentCode"; $document.documentCode; "report"; $report)
		End if
	End if
Catch
	$result.message:="The issued document snapshot is invalid."
End try
