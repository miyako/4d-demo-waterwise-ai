var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $policy : cs.PolicyVersionsEntity
var $line : cs.AllocationLinesEntity
var $balance : Object
If (Form.selectedMember=Null)
	ALERT("Select a member first.")
Else
	$member:=ds.Members.get(Form.selectedMember.ID)
	$season:=ds.Seasons.get(Form.seasonID)
	$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
	If ($policy=Null)
		Form.detail:=$member.memberName+" / No approved allocation yet."
	Else
		$line:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $member.ID).first()
		$balance:=Member_Obligations($season.ID; $member.ID)
		If (($line=Null) | (Not($balance.ok)))
			Form.detail:="This member's allocation or delivery balance could not be calculated."
		Else
			Form.detail:=$member.memberName+" / Policy "+String($policy.revision)+" / Allocated "+String($line.allocatedKL)+" kL / Scheduled and delivered "+String($balance.totalKL)+" kL / Remaining "+String($line.allocatedKL-$balance.totalKL)+" kL"
		End if
	End if
End if
