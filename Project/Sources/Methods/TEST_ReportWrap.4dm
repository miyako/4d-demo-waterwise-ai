#DECLARE -> $report : Object
var $input; $wrapped; $multi : Collection
var $long; $joined; $line : Text
var $i : Integer
var $bounded : Boolean
$long:=""
For ($i; 1; 100)
	$long:=$long+"W"
End for
$input:=New collection($long)
$wrapped:=Report_WrapLines($input)
$joined:=""
$bounded:=True
For each ($line; $wrapped)
	$joined:=$joined+$line
	If (Length($line)>44)
		$bounded:=False
	End if
End for each
$multi:=Report_WrapLines(New collection("first"+Char(13)+Char(10)+"second"))
$report:=New object("longLinePreserved"; ($joined=$long); "bounded"; $bounded; "lineBreaksCounted"; (($multi.length=2) & ($multi[0]="first") & ($multi[1]="second")))
$report.allPassed:=$report.longLinePreserved & $report.bounded & $report.lineBreaksCounted
