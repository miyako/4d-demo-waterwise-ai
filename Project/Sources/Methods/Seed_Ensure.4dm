#DECLARE -> $ok : Boolean
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $status : Object
var $names : Collection
var $i : Integer
$ok:=False
If ((ds.Members.all().length>0) | (ds.Seasons.all().length>0))
	$ok:=((ds.Members.all().length>0) & (ds.Seasons.all().length>0))
Else
	$names:=New collection("Acacia Farm"; "Bend Orchard"; "Cedar Flats"; "Dune Pastures"; "Eastbank Produce"; "Fern Hill"; "Grove Fields"; "Highwater Farm"; "Iris Orchard"; "Juniper Acres"; "Kingfisher Farm"; "Lowland Growers")
	Try
		ds.startTransaction()
		$season:=ds.Seasons.new()
		$season.seasonName:="Demonstration season"
		$season.supplyML:=1000
		$season.reserveML:=100
		$status:=$season.save()
		If (Not($status.success))
			throw(1001; "Could not save demonstration season")
		End if
		For ($i; 0; $names.length-1)
			$member:=ds.Members.new()
			$member.memberCode:="VWC-"+String($i+101)
			$member.memberName:=$names[$i]
			$member.entitlementML:=50+($i*10)
			$status:=$member.save()
			If (Not($status.success))
				throw(1002; "Could not save demonstration member")
			End if
		End for
		ds.validateTransaction()
		$ok:=True
	Catch
		ds.cancelTransaction()
		$ok:=False
	End try
End if
