#DECLARE($kind : Text; $seasonID : Integer; $memberID : Integer) -> $result : Object
// The caller must hold the WaterwiseAllocation semaphore.
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $bookingMember : cs.MembersEntity
var $policy : cs.PolicyVersionsEntity
var $allocation : cs.AllocationLinesEntity
var $allocations : cs.AllocationLinesSelection
var $bookings : cs.BookingsSelection
var $booking : cs.BookingsEntity
var $reading : cs.DeliveryReadingsEntity
var $obligations : Object
var $lines : Collection
var $i : Integer
var $totalKL; $totalCents; $allocatedKL; $scheduledKL : Real
var $title; $reason : Text
$result:=New object("ok"; False; "message"; "")
$reason:="The report could not be prepared."
Try
	$season:=ds.Seasons.get($seasonID)
	If ($season=Null)
		$reason:="The selected season no longer exists."
		throw(2702; $reason)
	End if
	$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
	If ($policy=Null)
		$reason:="Approve an allocation before preparing a report."
		throw(2703; $reason)
	End if
	$lines:=New collection()
	$lines.push("Season: "+$season.seasonName+"   |   Policy revision: "+String($policy.revision))
	$lines.push("Policy: "+$policy.policyName+"   |   Approved: "+$policy.approvedAt)
	$lines.push("Source: "+String($policy.sourceKL)+" kL   |   Reserve: "+String($policy.reserveKL)+" kL")
	$lines.push("Additional withholding: "+String(Policy_Constraints($policy))+" kL")
	If ($policy.constraintNote#Null)
		If ($policy.constraintNote#"")
			$lines.push("Withholding basis: "+$policy.constraintNote)
		End if
	End if
	$lines.push("")
	$totalKL:=0
	$totalCents:=0
	$scheduledKL:=0
	$allocatedKL:=0
	Case of
		: (($kind="certificate") | ($kind="statement"))
			$member:=ds.Members.get($memberID)
			If ($member=Null)
				$reason:="The selected member no longer exists."
				throw(2704; $reason)
			End if
			$allocation:=ds.AllocationLines.query("policyID = :1 and memberID = :2"; $policy.ID; $member.ID).first()
			If ($allocation=Null)
				$reason:="The member has no allocation in this policy."
				throw(2705; $reason)
			End if
			$lines.push("Member: "+$member.memberCode+"  /  "+$member.memberName)
			$lines.push("Entitlement at approval: "+String($allocation.entitlementKL)+" kL")
			$lines.push("Approved allocation: "+String($allocation.allocatedKL)+" kL")
			$lines.push("")
			If ($kind="certificate")
				$title:="Seasonal allocation certificate"
				$lines.push("Priority rank at approval: "+String($allocation.priorityRank))
				$lines.push("Allocation is subject to operational restrictions.")
			Else
				$title:="Member water account"
				$lines.push("POSTED DELIVERIES  /  Date, booking, actual kL, charge cents")
				$bookings:=ds.Bookings.query("seasonID = :1 and bookingState = :2 and (memberID = :3 or point.memberID = :3) order by serviceDate asc"; $season.ID; "posted"; $member.ID)
				For ($i; 0; $bookings.length-1)
					$booking:=$bookings[$i]
					$bookingMember:=Booking_Member($booking)
					If ($bookingMember=Null)
						$reason:="A booking has no valid member attribution."
						throw(2711; $reason)
					End if
					If ($bookingMember.ID=$member.ID)
						$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
						If ($reading=Null)
							$reason:="A posted delivery is missing its meter reading."
							throw(2706; $reason)
						End if
						$totalKL:=$totalKL+$reading.actualKL
						$totalCents:=$totalCents+$reading.chargeCents
						$lines.push(String($booking.serviceDate)+"  /  #"+String($booking.ID)+"  /  "+String($reading.actualKL)+" kL  /  "+String($reading.chargeCents)+" cents")
					End if
				End for
				$obligations:=Member_Obligations($season.ID; $member.ID)
				If (Not($obligations.ok))
					$reason:=$obligations.message
					throw(2707; $reason)
				End if
				$lines.push("")
				$lines.push("Delivered: "+String($totalKL)+" kL   |   Charges: "+String($totalCents)+" cents")
				$lines.push("Scheduled and delivered: "+String($obligations.totalKL)+" kL")
				$lines.push("Remaining: "+String($allocation.allocatedKL-$obligations.totalKL)+" kL")
			End if
		: ($kind="reconciliation")
			$title:="Season water reconciliation"
			$allocations:=ds.AllocationLines.query("policyID = :1"; $policy.ID)
			For ($i; 0; $allocations.length-1)
				$allocation:=$allocations[$i]
				$allocatedKL:=$allocatedKL+$allocation.allocatedKL
			End for
			$bookings:=ds.Bookings.query("seasonID = :1"; $season.ID)
			For ($i; 0; $bookings.length-1)
				$booking:=$bookings[$i]
				Case of
					: ($booking.bookingState="scheduled")
						$scheduledKL:=$scheduledKL+$booking.volumeKL
					: ($booking.bookingState="posted")
						$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
						If ($reading=Null)
							$reason:="A posted delivery is missing its meter reading."
							throw(2708; $reason)
						End if
						$totalKL:=$totalKL+$reading.actualKL
						$totalCents:=$totalCents+$reading.chargeCents
					: ($booking.bookingState#"cancelled")
						$reason:="A delivery has an unknown state."
						throw(2709; $reason)
				End case
			End for
			$lines.push("Distributable supply: "+String(($policy.sourceKL-$policy.reserveKL)-Policy_Constraints($policy))+" kL")
			$lines.push("Allocated to members: "+String($allocatedKL)+" kL")
			$lines.push("Unallocated: "+String((($policy.sourceKL-$policy.reserveKL)-Policy_Constraints($policy))-$allocatedKL)+" kL")
			$lines.push("")
			$lines.push("Scheduled commitments: "+String($scheduledKL)+" kL")
			$lines.push("Posted deliveries: "+String($totalKL)+" kL")
			$lines.push("Posted charges: "+String($totalCents)+" cents")
			$lines.push("")
			$lines.push("For measured channel balances, use the dated water-use report.")
		Else
			$reason:="Unknown report type."
			throw(2710; $reason)
	End case
	$result:=New object("ok"; True; "title"; $title; "lines"; $lines; "totalKL"; $totalKL; "totalCents"; $totalCents; "scheduledKL"; $scheduledKL; "allocatedKL"; $allocatedKL; "generatedAt"; Timestamp)
Catch
	$result.message:=$reason
End try
