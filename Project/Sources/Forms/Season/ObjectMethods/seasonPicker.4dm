var $window : Integer
var $context : Object
var $season : cs.SeasonsEntity
$context:=New object("selectedSeasonID"; Form.seasonID)
$window:=Open form window("SeasonPicker"; Plain form window)
DIALOG("SeasonPicker"; $context)
CLOSE WINDOW($window)
If (($context.selectedSeasonID>0) & ($context.selectedSeasonID#Form.seasonID))
	$season:=ds.Seasons.get($context.selectedSeasonID)
	If ($season=Null)
		ALERT("The selected season no longer exists.")
	Else
		Form.seasonID:=$season.ID
		Form.context:=$season.seasonName+"  |  initial supply "+String($season.supplyML)+" ML  |  initial reserve "+String($season.reserveML)+" ML  |  approved revision "+String($season.currentRevision)+"  |  "+String(ds.Members.all().length)+" members"
		Form.scenarioSupply:=$season.supplyML
		Form.scenarioReserve:=$season.reserveML
		Form.preview:=Null
		Form.password:=""
		Form.details:="Enter a source volume and reserve, then choose a policy to preview its member shares."
		Form.notice:="Season changed. Run a fresh scenario before approval."
	End if
End if
