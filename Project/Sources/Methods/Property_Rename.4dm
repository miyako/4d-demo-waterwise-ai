#DECLARE($propertyID : Integer; $expectedName : Text; $newName : Text; $operationKey : Text) -> $result : Object
var $property : cs.PropertiesEntity
var $change : cs.PropertyChangesEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The property could not be renamed."
Try
	If (($propertyID<=0) | (Length(Replace string($newName; " "; ""))=0) | (Length($newName)>120) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a property name within 120 characters."
		throw(4001; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4002; $reason)
	End if
	$guardHeld:=True
	$change:=ds.PropertyChanges.query("operationKey === :1"; $operationKey).first()
	If ($change#Null)
		If (($change.propertyID#$propertyID) | ($change.previousName#$expectedName) | ($change.newName#$newName))
			$reason:="This operation identifier belongs to another property change."
			throw(4003; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This property change was already saved.")
	Else
		$property:=ds.Properties.get($propertyID)
		If ($property=Null)
			$reason:="The property no longer exists."
			throw(4004; $reason)
		End if
		$status:=$property.lock()
		If (Not($status.success))
			$reason:="The property is busy."
			throw(4005; $reason)
		End if
		$locked:=True
		$status:=$property.reload()
		If (Not($status.success))
			$reason:="The property could not be refreshed."
			throw(4006; $reason)
		End if
		If ($property.propertyName#$expectedName)
			$reason:="The property changed. Refresh before saving."
			throw(4007; $reason)
		End if
		If ($newName=$expectedName)
			$reason:="Enter a changed property name."
			throw(4008; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$property.propertyName:=$newName
		$status:=$property.save()
		If (Not($status.success))
			$reason:="The property name could not be saved."
			throw(4009; $reason)
		End if
		$change:=ds.PropertyChanges.new()
		$change.property:=$property
		$change.previousName:=$expectedName
		$change.newName:=$newName
		$change.operationKey:=$operationKey
		$change.changedAt:=Timestamp
		$status:=$change.save()
		If (Not($status.success))
			$reason:="The property change history could not be saved."
			throw(4010; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Property renamed; the previous name was retained.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$property.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
