MESSAGES OFF
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $report; $export; $results : Object
var $kinds : Collection
var $kind; $path : Text
var $i : Integer
$season:=ds.Seasons.all().first()
$member:=ds.Members.all().first()
$kinds:=New collection("certificate"; "statement"; "reconciliation")
$results:=New object()
For ($i; 0; $kinds.length-1)
	$kind:=$kinds[$i]
	$report:=Report_Build($kind; $season.ID; $member.ID)
	$path:=Folder(fk database folder).file("Waterwise-"+$kind+"-"+Generate UUID+".pdf").platformPath
	$export:=Report_Export($report; $path)
	$results[$kind]:=$export
End for
File("/PACKAGE/report-export-results.json").setText(JSON Stringify($results; *))
QUIT 4D
