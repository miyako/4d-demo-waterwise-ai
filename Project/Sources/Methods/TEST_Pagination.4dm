MESSAGES OFF
var $report; $result : Object
var $lines : Collection
var $path : Text
var $i : Integer
$lines:=New collection()
For ($i; 1; 42)
	$lines.push("Pagination check line "+String($i))
End for
$report:=New object("ok"; True; "title"; "Pagination check"; "lines"; $lines; "generatedAt"; Timestamp)
$path:=Folder(fk database folder).file("pagination-test-"+Generate UUID+".pdf").platformPath
$result:=Report_Export($report; $path)
File("/PACKAGE/pagination-results.json").setText(JSON Stringify($result; *))
QUIT 4D
