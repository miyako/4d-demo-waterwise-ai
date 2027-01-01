Function calculate($supply : Real; $reserve : Real; $policy : Text; $constraint : Real) : Object
	var $result : Object
	var $members : cs.MembersSelection
	var $member : cs.MembersEntity
	var $rows : Collection
	var $row : Object
	var $totalKL; $availableKL; $entitlementKL; $tierKL; $budgetKL; $assignedKL; $remainingKL; $shareKL : Real
	var $i; $j; $end; $rank : Integer
	$result:=New object("ok"; False; "message"; "")
	If (($supply<0) | ($reserve<0) | ($constraint<0) | (($reserve+$constraint)>$supply))
		$result.message:="Supply, reserve and withholding must be non-negative; their combined deductions cannot exceed supply."
		return $result
	End if
	If ($supply>90000)
		$result.message:="Supply exceeds the prototype's 90,000 ML exact-calculation limit."
		return $result
	End if
	If (($policy#"proportional") & ($policy#"priority"))
		$result.message:="Unknown shortage policy."
		return $result
	End if
	If ((Abs(($supply*1000)-Round($supply*1000; 0))>0.00001) | (Abs(($reserve*1000)-Round($reserve*1000; 0))>0.00001) | (Abs(($constraint*1000)-Round($constraint*1000; 0))>0.00001))
		$result.message:="Supply, reserve and withholding must be specified to the nearest kilolitre (0.001 ML)."
		return $result
	End if
	$members:=ds.Members.all().orderBy("priorityRank asc, memberCode asc")
	$rows:=New collection()
	$totalKL:=0
	For ($i; 0; $members.length-1)
		$member:=$members[$i]
		If (($member.entitlementML=Null) | ($member.priorityRank=Null))
			$result.message:="Every member needs an entitlement and priority before simulation."
			return $result
		End if
		If (($member.entitlementML<0) | ($member.priorityRank<1))
			$result.message:="Member entitlements must be non-negative and priorities must be positive."
			return $result
		End if
		$entitlementKL:=Round($member.entitlementML*1000; 0)
		If (Abs(($member.entitlementML*1000)-$entitlementKL)>0.00001)
			$result.message:="Member entitlements must be specified to the nearest kilolitre."
			return $result
		End if
		$rows.push(New object("memberID"; $member.ID; "memberCode"; $member.memberCode; "memberName"; $member.memberName; "rank"; $member.priorityRank; "entitlementKL"; $entitlementKL; "allocationKL"; 0))
		$totalKL:=$totalKL+$entitlementKL
		If ($totalKL>90000000)
			$result.message:="Total entitlements exceed the prototype's 90,000 ML exact-calculation limit."
			return $result
		End if
	End for
	If ($totalKL<=0)
		$result.message:="There are no positive entitlements to distribute."
		return $result
	End if
	$availableKL:=Round((($supply-$reserve)-$constraint)*1000; 0)
	$remainingKL:=$availableKL
	$i:=0
	While ($i<$rows.length)
		$rank:=$rows[$i].rank
		$end:=$i
		$tierKL:=0
		While ($end<$rows.length)
			$row:=$rows[$end]
			If (($policy="priority") & ($row.rank#$rank))
				break
			End if
			$tierKL:=$tierKL+$row.entitlementKL
			$end:=$end+1
		End while
		$budgetKL:=$remainingKL
		If ($budgetKL>$tierKL)
			$budgetKL:=$tierKL
		End if
		$assignedKL:=0
		If ($tierKL>0)
			For ($j; $i; $end-1)
				$row:=$rows[$j]
				$shareKL:=Int(($row.entitlementKL*$budgetKL)/$tierKL)
				$row.allocationKL:=$shareKL
				$assignedKL:=$assignedKL+$shareKL
			End for
			For ($j; $i; $end-1)
				$row:=$rows[$j]
				If (($assignedKL<$budgetKL) & ($row.allocationKL<$row.entitlementKL))
					$row.allocationKL:=$row.allocationKL+1
					$assignedKL:=$assignedKL+1
				End if
			End for
		End if
		$remainingKL:=$remainingKL-$assignedKL
		$i:=$end
	End while
	$result.ok:=True
	$result.availableKL:=$availableKL
	$result.sourceKL:=Round($supply*1000; 0)
	$result.reserveKL:=Round($reserve*1000; 0)
	$result.constraintKL:=Round($constraint*1000; 0)
	$result.constraintNote:=""
	$result.entitlementKL:=$totalKL
	$result.allocatedKL:=$availableKL-$remainingKL
	$result.rows:=$rows
	$result.policy:=$policy
	$result.message:="Read-only simulation. No allocations have been approved or saved."
	return $result
