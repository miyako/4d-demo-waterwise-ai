#DECLARE($report : Object; $path : Text) -> $result : Object
var $file : 4D.File
var $page : Object
var $body; $reason; $sourceLabel : Text
var $height; $i; $pageNumber; $pageCount; $last : Integer
var $jobOpen : Boolean
var $wrapped : Collection
$result:=New object("ok"; False; "message"; "")
$jobOpen:=False
$reason:="The PDF could not be created."
Try
	If (Not($report.ok))
		$reason:=$report.message
		throw(2720; $reason)
	End if
	$file:=File($path; fk platform path)
	If ($file.exists)
		$reason:="The destination already exists; choose a new file."
		throw(2721; $reason)
	End if
	SET PRINT OPTION(Destination option; 3; $path)
	OPEN PRINTING JOB
	If (OK#1)
		$reason:="The native print job could not be opened."
		throw(2722; $reason)
	End if
	$jobOpen:=True
	$wrapped:=Report_WrapLines($report.lines)
	$sourceLabel:="Live operational data"
	If (Value type($report.sourceLabel)=Is text)
		$sourceLabel:=$report.sourceLabel
	End if
	$pageCount:=Int(($wrapped.length+23)/24)
	If ($pageCount<1)
		$pageCount:=1
	End if
	For ($pageNumber; 1; $pageCount)
		$body:=""
		$last:=($pageNumber*24)-1
		If ($last>=($wrapped.length-1))
			$last:=$wrapped.length-1
		End if
		For ($i; (($pageNumber-1)*24); $last)
			$body:=$body+$wrapped[$i]+Char(Carriage return)
		End for
		$page:=New object("title"; $report.title; "generated"; "Generated "+$report.generatedAt+"  /  "+$sourceLabel; "body"; $body; "footer"; "Waterwise  /  Demonstration document  /  Page "+String($pageNumber)+" of "+String($pageCount))
		$height:=Print form("ReportPage"; $page; 0; 680)
		If ($pageNumber<$pageCount)
			PAGE BREAK
		End if
	End for
	CLOSE PRINTING JOB
	$jobOpen:=False
	If ((Not($file.exists)) | ($file.size=0))
		$reason:="The native print job did not produce a PDF."
		throw(2723; $reason)
	End if
	$result:=New object("ok"; True; "path"; $path; "message"; "PDF created.")
Catch
	If ($jobOpen)
		CANCEL
		CLOSE PRINTING JOB
	End if
	$result.message:=$reason
End try
