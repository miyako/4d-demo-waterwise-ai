#DECLARE($seasonID : Integer; $channelID : Integer; $serviceDate : Date; $startMinute : Integer; $endMinute : Integer; $capacityKLHour : Integer; $restrictionReason : Text; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $season : cs.SeasonsEntity
var $channel : cs.ChannelsEntity
var $account : cs.ApproversEntity
var $restriction : cs.RestrictionsEntity
var $point : cs.DeliveryPointsEntity
var $booking : cs.BookingsEntity
var $memberImpact : cs.RestrictionMembersEntity
var $bookingImpact : cs.RestrictionBookingsEntity
var $points : cs.DeliveryPointsSelection
var $bookings : cs.BookingsSelection
var $seenMembers; $locked : Collection
var $lockedEntity; $status : Object
var $i : Integer
var $guardHeld; $transactionOpen : Boolean
var $reason : Text
$result:=New object("ok"; False; "message"; "")
$locked:=New collection()
$guardHeld:=False
$transactionOpen:=False
$reason:="The restriction could not be saved."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($accountName="") | ($password="") | (Length($password)>72) | ($restrictionReason=""))
		$reason:="An approver, password, operation identifier and restriction reason are required."
		throw(2501; $reason)
	End if
	If (($serviceDate=!00-00-00!) | ($startMinute<0) | ($endMinute>1440) | ($startMinute>=$endMinute) | ($capacityKLHour<0))
		$reason:="Enter a date, a same-day time window and a non-negative capacity."
		throw(2502; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2503; $reason)
	End if
	$guardHeld:=True
	$account:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($account=Null)
		$reason:="Approval credentials are invalid."
		throw(2504; $reason)
	End if
	$status:=$account.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(2505; $reason)
	End if
	$locked.push($account)
	$status:=$account.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(2506; $reason)
	End if
	If ((Not($account.enabled)) | (Not(Verify password hash($password; $account.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(2507; $reason)
	End if
	$season:=ds.Seasons.get($seasonID)
	$channel:=ds.Channels.get($channelID)
	If (($season=Null) | ($channel=Null))
		$reason:="The selected season or channel no longer exists."
		throw(2508; $reason)
	End if
	$status:=$season.lock()
	If (Not($status.success))
		$reason:="The season is busy."
		throw(2509; $reason)
	End if
	$locked.push($season)
	$status:=$season.reload()
	If (Not($status.success))
		$reason:="The season could not be refreshed."
		throw(2510; $reason)
	End if
	If (Not(Season_ContainsDate($season; $serviceDate)))
		$reason:="The restriction date is outside the season."
		throw(2518; $reason)
	End if
	$status:=$channel.lock()
	If (Not($status.success))
		$reason:="The channel is busy."
		throw(2511; $reason)
	End if
	$locked.push($channel)
	$status:=$channel.reload()
	If (Not($status.success))
		$reason:="The channel could not be refreshed."
		throw(2512; $reason)
	End if
	$restriction:=ds.Restrictions.query("operationKey === :1"; $operationKey).first()
	If ($restriction#Null)
		If (($restriction.seasonID#$seasonID) | ($restriction.channelID#$channelID) | ($restriction.serviceDate#$serviceDate) | ($restriction.startMinute#$startMinute) | ($restriction.endMinute#$endMinute) | ($restriction.capacityKLHour#$capacityKLHour) | ($restriction.restrictionReason#$restrictionReason) | ($restriction.approverID#$account.ID))
			$reason:="This operation identifier belongs to a different restriction."
			throw(2513; $reason)
		End if
		$result:=New object("ok"; True; "alreadyApplied"; True; "restrictionID"; $restriction.ID; "memberCount"; $restriction.affectedMembers.length; "bookingCount"; $restriction.affectedBookings.length; "message"; "This restriction was already recorded.")
	Else
		If ($capacityKLHour>$channel.capacityKLHour)
			$reason:="A restriction cannot increase channel capacity."
			throw(2514; $reason)
		End if
		$points:=ds.DeliveryPoints.query("channelID = :1"; $channel.ID)
		$bookings:=ds.Bookings.query("point.channelID = :1 and serviceDate = :2 and bookingState = :3 and startMinute < :4 and endMinute > :5"; $channel.ID; $serviceDate; "scheduled"; $endMinute; $startMinute)
		$seenMembers:=New collection()
		ds.startTransaction()
		$transactionOpen:=True
		$restriction:=ds.Restrictions.new()
		$restriction.season:=$season
		$restriction.channel:=$channel
		$restriction.serviceDate:=$serviceDate
		$restriction.startMinute:=$startMinute
		$restriction.endMinute:=$endMinute
		$restriction.capacityKLHour:=$capacityKLHour
		$restriction.restrictionReason:=$restrictionReason
		$restriction.approver:=$account
		$restriction.appliedAt:=Timestamp
		$restriction.operationKey:=$operationKey
		$status:=$restriction.save()
		If (Not($status.success))
			$reason:="The restriction could not be saved."
			throw(2515; $reason)
		End if
		For ($i; 0; $points.length-1)
			$point:=$points[$i]
			If ($seenMembers.indexOf($point.memberID)=-1)
				$seenMembers.push($point.memberID)
				$memberImpact:=ds.RestrictionMembers.new()
				$memberImpact.restriction:=$restriction
				$memberImpact.member:=$point.member
				$status:=$memberImpact.save()
				If (Not($status.success))
					$reason:="Affected members could not be recorded."
					throw(2516; $reason)
				End if
			End if
		End for
		For ($i; 0; $bookings.length-1)
			$booking:=$bookings[$i]
			$bookingImpact:=ds.RestrictionBookings.new()
			$bookingImpact.restriction:=$restriction
			$bookingImpact.booking:=$booking
			$status:=$bookingImpact.save()
			If (Not($status.success))
				$reason:="Affected bookings could not be recorded."
				throw(2517; $reason)
			End if
		End for
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyApplied"; False; "restrictionID"; $restriction.ID; "memberCount"; $seenMembers.length; "bookingCount"; $bookings.length; "message"; "Restriction recorded; existing bookings require review.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
For ($i; 0; $locked.length-1)
	$lockedEntity:=$locked[$i]
	$lockedEntity.unlock()
End for
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
