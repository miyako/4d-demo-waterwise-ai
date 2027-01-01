#DECLARE($cropID : Integer; $expectedName : Text; $expectedArea : Real; $newName : Text; $newArea : Real; $changeReason : Text; $operationKey : Text) -> $result : Object
var $crop : cs.CropPlansEntity
var $change : cs.CropPlanChangesEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The crop plan could not be amended."
Try
	If (($cropID<=0) | (Not(Crop_Valid($newName; $newArea))) | (Length(Replace string($changeReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a crop, positive area to two decimal places and a reason."
		throw(4101; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4102; $reason)
	End if
	$guardHeld:=True
	$change:=ds.CropPlanChanges.query("operationKey === :1"; $operationKey).first()
	If ($change#Null)
		If (($change.cropPlanID#$cropID) | ($change.previousName#$expectedName) | ($change.previousAreaHa#$expectedArea) | ($change.newName#$newName) | ($change.newAreaHa#$newArea) | ($change.changeReason#$changeReason))
			$reason:="This operation identifier belongs to another crop amendment."
			throw(4103; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This crop amendment was already saved.")
	Else
		$crop:=ds.CropPlans.get($cropID)
		If ($crop=Null)
			$reason:="The crop plan no longer exists."
			throw(4104; $reason)
		End if
		$status:=$crop.lock()
		If (Not($status.success))
			$reason:="The crop plan is busy."
			throw(4105; $reason)
		End if
		$locked:=True
		$status:=$crop.reload()
		If (Not($status.success))
			$reason:="The crop plan could not be refreshed."
			throw(4106; $reason)
		End if
		If (($crop.cropName#$expectedName) | ($crop.areaHa#$expectedArea))
			$reason:="The crop plan changed. Refresh before amending."
			throw(4107; $reason)
		End if
		If (($newName=$expectedName) & ($newArea=$expectedArea))
			$reason:="Enter a change before amending."
			throw(4108; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$crop.cropName:=$newName
		$crop.areaHa:=$newArea
		$status:=$crop.save()
		If (Not($status.success))
			$reason:="The crop plan could not be saved."
			throw(4109; $reason)
		End if
		$change:=ds.CropPlanChanges.new()
		$change.cropPlan:=$crop
		$change.previousName:=$expectedName
		$change.previousAreaHa:=$expectedArea
		$change.newName:=$newName
		$change.newAreaHa:=$newArea
		$change.changeReason:=$changeReason
		$change.operationKey:=$operationKey
		$change.changedAt:=Timestamp
		$status:=$change.save()
		If (Not($status.success))
			$reason:="The crop amendment history could not be saved."
			throw(4110; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Crop plan amended; its previous values were retained.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$crop.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
