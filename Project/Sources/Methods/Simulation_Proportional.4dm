#DECLARE($supply : Real; $reserve : Real) -> $result : Object
var $members : cs.MembersSelection
var $member : cs.MembersEntity
var $total : Real
var $available : Real
var $ratio : Real
var $i : Integer
var $lines : Text
$result:=New object("ok"; False; "message"; "")
If (($supply<0) | ($reserve<0) | ($reserve>$supply))
	$result.message:="Supply and reserve must be non-negative, and reserve cannot exceed supply."
Else
	$members:=ds.Members.all().orderBy("memberCode")
	$total:=0
	For ($i; 0; $members.length-1)
		$member:=$members[$i]
		If ($member.entitlementML<0)
			$result.message:="A member has a negative entitlement. Correct the data before simulating."
			return
		End if
		$total:=$total+$member.entitlementML
	End for
	$available:=$supply-$reserve
	If ($total<=0)
		$result.message:="There are no positive entitlements to distribute."
	Else
		$ratio:=$available/$total
		If ($ratio>1)
			$ratio:=1
		End if
		$lines:=""
		For ($i; 0; $members.length-1)
			$member:=$members[$i]
			$lines:=$lines+$member.memberCode+"   "+$member.memberName+"   "+String(Round($member.entitlementML*$ratio; 2))+" ML"+Char(13)
		End for
		$result.ok:=True
		$result.available:=$available
		$result.entitlement:=$total
		$result.ratio:=$ratio
		$result.lines:=$lines
		$result.message:="Simulation only; values are rounded for display. No allocation has been approved or saved."
	End if
End if
