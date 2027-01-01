#DECLARE($form : Object; $policy : Text)
var $calculator : cs.AllocationScenario
var $result : Object
var $row : Object
var $season : cs.SeasonsEntity
var $lines : Text
var $i : Integer
$calculator:=cs.AllocationScenario.new()
$form.preview:=Null
$result:=$calculator.calculate($form.scenarioSupply; $form.scenarioReserve; $policy; $form.scenarioConstraint)
If ($result.ok)
	If (($result.constraintKL>0) & (Length(Replace string($form.scenarioConstraintNote; " "; ""))=0))
		ALERT("Explain the additional withholding before previewing.")
		return
	End if
	$result.constraintNote:=$form.scenarioConstraintNote
	$season:=ds.Seasons.get($form.seasonID)
	If ($season=Null)
		ALERT("This season no longer exists.")
		return
	End if
	If ($season.currentRevision=Null)
		ALERT("This season needs a valid revision before approval.")
		return
	End if
	$lines:=""
	For ($i; 0; $result.rows.length-1)
		$row:=$result.rows[$i]
		$lines:=$lines+$row.memberCode+"   "+$row.memberName+"   priority "+String($row.rank)+"   "+String($row.allocationKL/1000)+" ML"+Char(13)
	End for
	$form.details:=$lines
	$form.preview:=$result
	$form.expectedRevision:=$season.currentRevision
	$form.operationKey:=Generate UUID
	$form.notice:=$policy+"  |  allocated "+String($result.allocatedKL/1000)+" ML  |  "+$result.message
Else
	ALERT($result.message)
End if
