If (FORM Event.code=On Load)
	var $season : cs.SeasonsEntity
	var $members : cs.MembersSelection
	FORM GOTO PAGE(1; *)
	$season:=ds.Seasons.all().first()
	$members:=ds.Members.all()
	Form.context:=$season.seasonName+"  |  supply "+String($season.supplyML)+" ML  |  reserve "+String($season.reserveML)+" ML  |  "+String($members.length)+" members"
	Form.details:="Select Simulate reduced supply to compare each member's proportional share of 600 ML."
	Form.notice:="Prototype: simulation is read-only and not an approved allocation."
End if
