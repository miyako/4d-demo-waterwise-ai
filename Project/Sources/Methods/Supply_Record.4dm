#DECLARE($seasonID : Integer; $observedOn : Date; $sourceName : Text; $availableKL : Real; $note : Text; $operationKey : Text) -> $result : Object
var $season : cs.SeasonsEntity
var $observation : cs.SupplyObservationsEntity
var $status : Object
var $reason : Text
var $guardHeld : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$reason:="The supply observation could not be recorded."
Try
	If (($observedOn=!00-00-00!) | ($sourceName="") | (Length($sourceName)>80) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="A date, source and operation identifier are required."
		throw(2801; $reason)
	End if
	If (($availableKL<0) | ($availableKL>90000000) | ($availableKL#Round($availableKL; 0)))
		$reason:="Supply must be a non-negative whole number of kilolitres within the calculation limit."
		throw(2802; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2803; $reason)
	End if
	$guardHeld:=True
	$season:=ds.Seasons.get($seasonID)
	If ($season=Null)
		$reason:="The selected season no longer exists."
		throw(2804; $reason)
	End if
	If (Not(Season_ContainsDate($season; $observedOn)))
		$reason:="The observation date is outside the season."
		throw(2807; $reason)
	End if
	$observation:=ds.SupplyObservations.query("operationKey === :1"; $operationKey).first()
	If ($observation#Null)
		If (($observation.seasonID#$seasonID) | ($observation.observedOn#$observedOn) | ($observation.sourceName#$sourceName) | ($observation.availableKL#$availableKL) | ($observation.observationNote#$note))
			$reason:="This operation identifier belongs to a different observation."
			throw(2805; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "observationID"; $observation.ID; "message"; "This observation was already recorded.")
	Else
		$observation:=ds.SupplyObservations.new()
		$observation.season:=$season
		$observation.observedOn:=$observedOn
		$observation.sourceName:=$sourceName
		$observation.availableKL:=$availableKL
		$observation.observationNote:=$note
		$observation.recordedAt:=Timestamp
		$observation.operationKey:=$operationKey
		$status:=$observation.save()
		If (Not($status.success))
			$reason:="The supply observation could not be saved."
			throw(2806; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; False; "observationID"; $observation.ID; "message"; "Observation recorded. It does not change the approved allocation.")
	End if
Catch
	$result.message:=$reason
End try
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
