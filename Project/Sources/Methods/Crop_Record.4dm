#DECLARE($propertyID : Integer; $seasonID : Integer; $cropName : Text; $areaHa : Real; $operationKey : Text) -> $result : Object
var $property : cs.PropertiesEntity
var $season : cs.SeasonsEntity
var $crop : cs.CropPlansEntity
var $firstChange : cs.CropPlanChangesEntity
var $status : Object
var $reason; $originalName : Text
var $originalArea : Real
var $guardHeld; $locked : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$reason:="The crop plan could not be saved."
Try
	If ((Not(Crop_Valid($cropName; $areaHa))) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a crop and a positive area to two decimal places."
		throw(3401; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(3402; $reason)
	End if
	$guardHeld:=True
	$crop:=ds.CropPlans.query("operationKey === :1"; $operationKey).first()
	If ($crop#Null)
		$originalName:=$crop.cropName
		$originalArea:=$crop.areaHa
		$firstChange:=ds.CropPlanChanges.query("cropPlanID = :1 order by ID asc"; $crop.ID).first()
		If ($firstChange#Null)
			$originalName:=$firstChange.previousName
			$originalArea:=$firstChange.previousAreaHa
		End if
		If (($crop.propertyID#$propertyID) | ($crop.seasonID#$seasonID) | ($originalName#$cropName) | ($originalArea#$areaHa))
			$reason:="This operation identifier belongs to another crop plan."
			throw(3403; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "cropID"; $crop.ID; "message"; "This crop plan was already recorded.")
	Else
		$property:=ds.Properties.get($propertyID)
		$season:=ds.Seasons.get($seasonID)
		If (($property=Null) | ($season=Null))
			$reason:="The property or season no longer exists."
			throw(3404; $reason)
		End if
		$status:=$property.lock()
		If (Not($status.success))
			$reason:="The property is busy."
			throw(3405; $reason)
		End if
		$locked:=True
		$status:=$property.reload()
		If (Not($status.success))
			$reason:="The property could not be refreshed."
			throw(3406; $reason)
		End if
		$crop:=ds.CropPlans.new()
		$crop.property:=$property
		$crop.season:=$season
		$crop.cropName:=$cropName
		$crop.areaHa:=$areaHa
		$crop.operationKey:=$operationKey
		$status:=$crop.save()
		If (Not($status.success))
			$reason:="The crop plan could not be saved."
			throw(3407; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; False; "cropID"; $crop.ID; "message"; "Crop plan recorded.")
	End if
Catch
	$result.message:=$reason
End try
If ($locked)
	$property.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
