If (FORM Event.code=On Load)
	var $season : cs.SeasonsEntity
	var $members : cs.MembersSelection
	FORM GOTO PAGE(1; *)
	$season:=ds.Seasons.all().first()
	$members:=ds.Members.all()
	Form.seasonID:=$season.ID
	Form.accountName:=""
	Form.password:=""
	Form.context:=$season.seasonName+"  |  initial supply "+String($season.supplyML)+" ML  |  initial reserve "+String($season.reserveML)+" ML  |  approved revision "+String($season.currentRevision)+"  |  "+String($members.length)+" members"
	Form.scenarioSupply:=700
	Form.scenarioReserve:=100
	Form.scenarioConstraint:=0
	Form.scenarioConstraintNote:=""
	Form.details:="Enter source, reserve and any additional withholding, then choose a policy to preview member shares."
	Form.notice:="Prototype: simulation is read-only and not an approved allocation."
End if
