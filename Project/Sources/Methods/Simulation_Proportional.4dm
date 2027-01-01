#DECLARE($supply : Real; $reserve : Real) -> $result : Object
var $calculator : cs.AllocationScenario
var $row : Object
var $lines : Text
var $i : Integer
$calculator:=cs.AllocationScenario.new()
$result:=$calculator.calculate($supply; $reserve; "proportional"; 0)
If ($result.ok)
	$lines:=""
	For ($i; 0; $result.rows.length-1)
		$row:=$result.rows[$i]
		$lines:=$lines+$row.memberCode+"   "+$row.memberName+"   "+String($row.allocationKL/1000)+" ML"+Char(13)
	End for
	$result.lines:=$lines
	$result.available:=$result.availableKL/1000
	$result.entitlement:=$result.entitlementKL/1000
End if
