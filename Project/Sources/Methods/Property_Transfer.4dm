#DECLARE($propertyID : Integer; $expectedMemberID : Integer; $newMemberID : Integer; $operatorName : Text; $transferReason : Text; $operationKey : Text) -> $result : Object
var $property : cs.PropertiesEntity
var $newMember : cs.MembersEntity
var $points : cs.DeliveryPointsSelection
var $point : cs.DeliveryPointsEntity
var $bookings : cs.BookingsSelection
var $booking : cs.BookingsEntity
var $bookingMember : cs.MembersEntity
var $transfer : cs.PropertyTransfersEntity
var $locked; $pointRows; $bookingRows : Collection
var $entity; $status : Object
var $reason : Text
var $guardHeld; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$locked:=New collection()
$pointRows:=New collection()
$bookingRows:=New collection()
$guardHeld:=False
$transactionOpen:=False
$reason:="The property could not be transferred."
Try
	If (($propertyID<=0) | ($expectedMemberID<=0) | ($newMemberID<=0) | ($expectedMemberID=$newMemberID) | (Length(Replace string($operatorName; " "; ""))=0) | (Length($operatorName)>80) | (Length(Replace string($transferReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Choose a different member and enter an operator and reason."
		throw(4801; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4802; $reason)
	End if
	$guardHeld:=True
	$transfer:=ds.PropertyTransfers.query("operationKey === :1"; $operationKey).first()
	If ($transfer#Null)
		If (($transfer.propertyID#$propertyID) | ($transfer.previousMemberID#$expectedMemberID) | ($transfer.newMemberID#$newMemberID) | ($transfer.operatorName#$operatorName) | ($transfer.transferReason#$transferReason))
			$reason:="This operation identifier belongs to another property transfer."
			throw(4803; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This property transfer was already recorded.")
	Else
		$property:=ds.Properties.get($propertyID)
		$newMember:=ds.Members.get($newMemberID)
		If (($property=Null) | ($newMember=Null))
			$reason:="The property or destination member no longer exists."
			throw(4804; $reason)
		End if
		$status:=$property.lock()
		If (Not($status.success))
			$reason:="The property is busy."
			throw(4805; $reason)
		End if
		$locked.push($property)
		$status:=$property.reload()
		If (Not($status.success))
			$reason:="The property could not be refreshed."
			throw(4806; $reason)
		End if
		If ($property.memberID#$expectedMemberID)
			$reason:="The property owner changed. Refresh before transferring."
			throw(4807; $reason)
		End if
		$status:=$newMember.lock()
		If (Not($status.success))
			$reason:="The destination member is busy."
			throw(4808; $reason)
		End if
		$locked.push($newMember)
		$status:=$newMember.reload()
		If (Not($status.success))
			$reason:="The destination member could not be refreshed."
			throw(4809; $reason)
		End if
		$points:=ds.DeliveryPoints.query("propertyID = :1 order by ID asc"; $property.ID)
		For each ($point; $points)
			$status:=$point.lock()
			If (Not($status.success))
				$reason:="A delivery point is busy."
				throw(4810; $reason)
			End if
			$locked.push($point)
			$status:=$point.reload()
			If (Not($status.success))
				$reason:="A delivery point could not be refreshed."
				throw(4811; $reason)
			End if
			If ($point.memberID#$expectedMemberID)
				$reason:="A delivery point has an inconsistent owner."
				throw(4812; $reason)
			End if
			$pointRows.push($point)
			$bookings:=ds.Bookings.query("pointID = :1 order by ID asc"; $point.ID)
			For each ($booking; $bookings)
				$status:=$booking.lock()
				If (Not($status.success))
					$reason:="A delivery booking is busy."
					throw(4813; $reason)
				End if
				$locked.push($booking)
				$status:=$booking.reload()
				If (Not($status.success))
					$reason:="A delivery booking could not be refreshed."
					throw(4814; $reason)
				End if
				If (($booking.bookingState#"posted") & ($booking.bookingState#"cancelled"))
					$reason:="Complete or cancel every outstanding booking before transferring."
					throw(4815; $reason)
				End if
				$bookingMember:=Booking_Member($booking)
				If ($bookingMember=Null)
					$reason:="A booking has no valid member attribution."
					throw(4816; $reason)
				End if
				$bookingRows.push($booking)
			End for each
		End for each
		ds.startTransaction()
		$transactionOpen:=True
		For each ($booking; $bookingRows)
			If ($booking.memberID=Null)
				$booking.member:=$booking.point.member
				$status:=$booking.save()
				If (Not($status.success))
					$reason:="Historical booking attribution could not be saved."
					throw(4817; $reason)
				End if
			End if
		End for each
		For each ($point; $pointRows)
			$point.member:=$newMember
			$status:=$point.save()
			If (Not($status.success))
				$reason:="A delivery point could not be transferred."
				throw(4818; $reason)
			End if
		End for each
		$transfer:=ds.PropertyTransfers.new()
		$transfer.property:=$property
		$transfer.previousMember:=$property.member
		$transfer.newMember:=$newMember
		$transfer.operatorName:=$operatorName
		$transfer.transferReason:=$transferReason
		$transfer.operationKey:=$operationKey
		$transfer.transferredAt:=Timestamp
		$status:=$transfer.save()
		If (Not($status.success))
			$reason:="Transfer history could not be saved."
			throw(4819; $reason)
		End if
		$property.member:=$newMember
		$status:=$property.save()
		If (Not($status.success))
			$reason:="The property owner could not be saved."
			throw(4820; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Property transferred. Historical bookings retain their member.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
For each ($entity; $locked)
	$entity.unlock()
End for each
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
