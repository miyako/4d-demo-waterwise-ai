#DECLARE($seasonID : Integer; $pointID : Integer; $serviceDate : Date; $startMinute : Integer; $endMinute : Integer; $flowKLHour : Integer; $volumeKL : Integer; $operationKey : Text) -> $result : Object
var $season : cs.SeasonsEntity
var $point : cs.DeliveryPointsEntity
var $channel : cs.ChannelsEntity
var $pump : cs.PumpsEntity
var $policy : cs.PolicyVersionsEntity
var $allocation : cs.AllocationLinesEntity
var $bookingMember : cs.MembersEntity
var $booking; $other : cs.BookingsEntity
var $channelBookings; $pumpBookings : cs.BookingsSelection
var $outages : cs.PumpOutagesSelection
var $restrictions : cs.RestrictionsSelection
var $restriction : cs.RestrictionsEntity
var $events; $locked : Collection
var $lockedEntity; $status; $obligations : Object
var $i; $j; $eventMinute : Integer
var $reserved; $flowAtEvent; $capacityAtEvent : Real
var $guardHeld; $transactionOpen : Boolean
var $reason : Text
$result:=New object("ok"; False; "message"; "")
$locked:=New collection()
$guardHeld:=False
$transactionOpen:=False
$reason:="The booking could not be saved."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($serviceDate=!00-00-00!) | ($startMinute<0) | ($endMinute>1440) | ($startMinute>=$endMinute) | ($flowKLHour<=0) | ($volumeKL<=0))
		$reason:="Enter a date, a same-day time window, positive flow and positive volume."
		throw(2201; $reason)
	End if
	If (($flowKLHour>90000000) | ($volumeKL>90000000))
		$reason:="Flow or volume exceeds the prototype calculation limit."
		throw(2202; $reason)
	End if
	If (($volumeKL*60.0)>($flowKLHour*($endMinute-$startMinute)))
		$reason:="The requested volume does not fit the flow and time window."
		throw(2203; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2204; $reason)
	End if
	$guardHeld:=True
	$season:=ds.Seasons.get($seasonID)
	$point:=ds.DeliveryPoints.get($pointID)
	If (($season=Null) | ($point=Null))
		$reason:="The selected season or delivery point no longer exists."
		throw(2205; $reason)
	End if
	$status:=$season.lock()
	If (Not($status.success))
		$reason:="The season is busy."
		throw(2206; $reason)
	End if
	$locked.push($season)
	$status:=$season.reload()
	If (Not($status.success))
		$reason:="The season could not be refreshed."
		throw(2207; $reason)
	End if
	If (Not(Season_ContainsDate($season; $serviceDate)))
		$reason:="The delivery date is outside the season."
		throw(2226; $reason)
	End if
	$status:=$point.lock()
	If (Not($status.success))
		$reason:="The delivery point is busy."
		throw(2208; $reason)
	End if
	$locked.push($point)
	$status:=$point.reload()
	If (Not($status.success))
		$reason:="The delivery point could not be refreshed."
		throw(2209; $reason)
	End if
	$channel:=$point.channel
	If (($channel=Null) | ($point.member=Null))
		$reason:="The delivery point has a missing channel or member."
		throw(2210; $reason)
	End if
	$status:=$channel.lock()
	If (Not($status.success))
		$reason:="The channel is busy."
		throw(2211; $reason)
	End if
	$locked.push($channel)
	$status:=$channel.reload()
	If (Not($status.success))
		$reason:="The channel could not be refreshed."
		throw(2212; $reason)
	End if
	$booking:=ds.Bookings.query("operationKey === :1"; $operationKey).first()
	If ($booking#Null)
		If (($booking.seasonID#$seasonID) | ($booking.pointID#$pointID) | ($booking.serviceDate#$serviceDate) | ($booking.startMinute#$startMinute) | ($booking.endMinute#$endMinute) | ($booking.flowKLHour#$flowKLHour) | ($booking.volumeKL#$volumeKL))
			$reason:="This operation identifier belongs to a different booking."
			throw(2213; $reason)
		End if
		$bookingMember:=Booking_Member($booking)
		If ($bookingMember=Null)
			$reason:="The booking has no valid member attribution."
			throw(2227; $reason)
		End if
		If ($bookingMember.ID#$point.memberID)
			$reason:="This earlier booking belongs to a previous point owner. Use a new request."
			throw(2228; $reason)
		End if
		If ($booking.bookingState="cancelled")
			$reason:="This request was cancelled. Start a new request to book again."
			throw(2225; $reason)
		End if
		$result:=New object("ok"; True; "alreadyBooked"; True; "bookingID"; $booking.ID; "message"; "This booking was already recorded.")
	Else
		If ($season.currentRevision=Null)
			$reason:="This season has no approved allocation."
			throw(2214; $reason)
		End if
		$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
		If ($policy=Null)
			$reason:="This season has no approved allocation."
			throw(2215; $reason)
		End if
		$allocation:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $point.memberID).first()
		If ($allocation=Null)
			$reason:="The member has no allocation in the current policy."
			throw(2216; $reason)
		End if
		$obligations:=Member_Obligations($season.ID; $point.memberID)
		If (Not($obligations.ok))
			$reason:=$obligations.message
			throw(2220; $reason)
		End if
		$reserved:=$obligations.totalKL
		If (($reserved+$volumeKL)>$allocation.allocatedKL)
			$reason:="The booking exceeds the member's remaining allocation."
			throw(2217; $reason)
		End if
		$channelBookings:=ds.Bookings.query("point.channelID = :1 and serviceDate = :2 and (bookingState = :3 or bookingState = :4)"; $channel.ID; $serviceDate; "scheduled"; "posted")
		$restrictions:=ds.Restrictions.query("channelID = :1 and serviceDate = :2"; $channel.ID; $serviceDate)
		$events:=New collection($startMinute)
		For ($i; 0; $channelBookings.length-1)
			$other:=$channelBookings[$i]
			If (($other.startMinute>$startMinute) & ($other.startMinute<$endMinute))
				$events.push($other.startMinute)
			End if
		End for
		For ($i; 0; $restrictions.length-1)
			$restriction:=$restrictions[$i]
			If (($restriction.startMinute>$startMinute) & ($restriction.startMinute<$endMinute))
				$events.push($restriction.startMinute)
			End if
		End for
		For ($i; 0; $events.length-1)
			$eventMinute:=$events[$i]
			$flowAtEvent:=$flowKLHour
			$capacityAtEvent:=$channel.capacityKLHour
			For ($j; 0; $channelBookings.length-1)
				$other:=$channelBookings[$j]
				If (($other.startMinute<=$eventMinute) & ($other.endMinute>$eventMinute))
					$flowAtEvent:=$flowAtEvent+$other.flowKLHour
				End if
			End for
			For ($j; 0; $restrictions.length-1)
				$restriction:=$restrictions[$j]
				If (($restriction.startMinute<=$eventMinute) & ($restriction.endMinute>$eventMinute) & ($restriction.capacityKLHour<$capacityAtEvent))
					$capacityAtEvent:=$restriction.capacityKLHour
				End if
			End for
			If ($flowAtEvent>$capacityAtEvent)
				$reason:="The booking would exceed channel capacity or a recorded restriction."
				throw(2218; $reason)
			End if
		End for
		$pump:=$channel.pump
		If ($pump#Null)
			$status:=$pump.lock()
			If (Not($status.success))
				$reason:="The pump is busy."
				throw(2221; $reason)
			End if
			$locked.push($pump)
			$status:=$pump.reload()
			If (Not($status.success))
				$reason:="The pump could not be refreshed."
				throw(2222; $reason)
			End if
			$outages:=ds.PumpOutages.query("pumpID = :1 and serviceDate = :2 and startMinute < :3 and endMinute > :4"; $pump.ID; $serviceDate; $endMinute; $startMinute)
			If ($outages.length>0)
				$reason:="The pump is unavailable during the requested window."
				throw(2223; $reason)
			End if
			$pumpBookings:=ds.Bookings.query("point.channel.pumpID = :1 and serviceDate = :2 and (bookingState = :3 or bookingState = :4)"; $pump.ID; $serviceDate; "scheduled"; "posted")
			$events:=New collection($startMinute)
			For ($i; 0; $pumpBookings.length-1)
				$other:=$pumpBookings[$i]
				If (($other.startMinute>$startMinute) & ($other.startMinute<$endMinute))
					$events.push($other.startMinute)
				End if
			End for
			For ($i; 0; $events.length-1)
				$eventMinute:=$events[$i]
				$flowAtEvent:=$flowKLHour
				For ($j; 0; $pumpBookings.length-1)
					$other:=$pumpBookings[$j]
					If (($other.startMinute<=$eventMinute) & ($other.endMinute>$eventMinute))
						$flowAtEvent:=$flowAtEvent+$other.flowKLHour
					End if
				End for
				If ($flowAtEvent>$pump.capacityKLHour)
					$reason:="The booking would exceed pump capacity."
					throw(2224; $reason)
				End if
			End for
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$booking:=ds.Bookings.new()
		$booking.season:=$season
		$booking.point:=$point
		$booking.member:=$point.member
		$booking.serviceDate:=$serviceDate
		$booking.startMinute:=$startMinute
		$booking.endMinute:=$endMinute
		$booking.flowKLHour:=$flowKLHour
		$booking.volumeKL:=$volumeKL
		$booking.bookingState:="scheduled"
		$booking.operationKey:=$operationKey
		$status:=$booking.save()
		If (Not($status.success))
			$reason:="The booking could not be saved."
			throw(2219; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyBooked"; False; "bookingID"; $booking.ID; "message"; "Delivery booked.")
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
