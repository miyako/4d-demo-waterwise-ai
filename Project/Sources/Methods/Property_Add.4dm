#DECLARE($memberID : Integer; $propertyCode : Text; $propertyName : Text; $pointCode : Text; $channelCode : Text; $operationKey : Text) -> $result : Object
var $member : cs.MembersEntity
var $property : cs.PropertiesEntity
var $point : cs.DeliveryPointsEntity
var $channel : cs.ChannelsEntity
var $firstChange : cs.PropertyChangesEntity
var $firstTransfer : cs.PropertyTransfersEntity
var $status : Object
var $reason; $originalName : Text
var $originalMemberID : Integer
var $guardHeld; $locked; $pointLocked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$pointLocked:=False
$transactionOpen:=False
$reason:="The property and delivery point could not be saved."
Try
	If ((Length(Replace string($propertyCode; " "; ""))=0) | (Length($propertyCode)>30) | (Length(Replace string($propertyName; " "; ""))=0) | (Length($propertyName)>120) | (Length(Replace string($pointCode; " "; ""))=0) | (Length($pointCode)>30) | (Length(Replace string($channelCode; " "; ""))=0) | (Length($channelCode)>30) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a property, point, channel and operation identifier within their length limits."
		throw(3301; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(3302; $reason)
	End if
	$guardHeld:=True
	$property:=ds.Properties.query("operationKey === :1"; $operationKey).first()
	If ($property#Null)
		$point:=ds.DeliveryPoints.query("propertyID = :1"; $property.ID).first()
		If ($point=Null)
			$reason:="The existing operation has no delivery point."
			throw(3303; $reason)
		End if
		$originalName:=$property.propertyName
		$originalMemberID:=$property.memberID
		$firstChange:=ds.PropertyChanges.query("propertyID = :1 order by ID asc"; $property.ID).first()
		If ($firstChange#Null)
			$originalName:=$firstChange.previousName
		End if
		$firstTransfer:=ds.PropertyTransfers.query("propertyID = :1 order by ID asc"; $property.ID).first()
		If ($firstTransfer#Null)
			$originalMemberID:=$firstTransfer.previousMemberID
		End if
		If (($originalMemberID#$memberID) | ($property.propertyCode#$propertyCode) | ($originalName#$propertyName) | ($point.pointCode#$pointCode) | ($point.channel.channelCode#$channelCode))
			$reason:="This operation identifier belongs to another property."
			throw(3304; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "propertyID"; $property.ID; "pointID"; $point.ID; "message"; "This property and point were already saved.")
	Else
		$member:=ds.Members.get($memberID)
		If ($member=Null)
			$reason:="The member no longer exists."
			throw(3305; $reason)
		End if
		$status:=$member.lock()
		If (Not($status.success))
			$reason:="The member is busy."
			throw(3306; $reason)
		End if
		$locked:=True
		$status:=$member.reload()
		If (Not($status.success))
			$reason:="The member could not be refreshed."
			throw(3307; $reason)
		End if
		$channel:=ds.Channels.query("channelCode === :1"; $channelCode).first()
		If ($channel=Null)
			$reason:="The channel code was not found."
			throw(3308; $reason)
		End if
		If (ds.Properties.query("propertyCode === :1"; $propertyCode).length>0)
			$reason:="The property code is already in use."
			throw(3309; $reason)
		End if
		$point:=ds.DeliveryPoints.query("pointCode === :1"; $pointCode).first()
		If ($point#Null)
			$status:=$point.lock()
			If (Not($status.success))
				$reason:="The delivery point is busy."
				throw(3312; $reason)
			End if
			$pointLocked:=True
			$status:=$point.reload()
			If (Not($status.success))
				$reason:="The delivery point could not be refreshed."
				throw(3313; $reason)
			End if
			If (($point.property#Null) | ($point.memberID#$member.ID) | ($point.channelID#$channel.ID))
				$reason:="The point is already linked or belongs to a different member or channel."
				throw(3314; $reason)
			End if
		Else
			$point:=ds.DeliveryPoints.new()
			$point.member:=$member
			$point.channel:=$channel
			$point.pointCode:=$pointCode
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$property:=ds.Properties.new()
		$property.member:=$member
		$property.propertyCode:=$propertyCode
		$property.propertyName:=$propertyName
		$property.operationKey:=$operationKey
		$status:=$property.save()
		If (Not($status.success))
			$reason:="The property could not be saved."
			throw(3310; $reason)
		End if
		$point.property:=$property
		$status:=$point.save()
		If (Not($status.success))
			$reason:="The delivery point could not be saved; no property was added."
			throw(3311; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "propertyID"; $property.ID; "pointID"; $point.ID; "message"; "Property and delivery point added.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($pointLocked)
	$point.unlock()
End if
If ($locked)
	$member.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
