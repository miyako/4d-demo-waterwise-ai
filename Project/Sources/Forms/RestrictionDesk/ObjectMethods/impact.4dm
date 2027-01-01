var $restriction : cs.RestrictionsEntity
var $member : cs.RestrictionMembersEntity
var $booking : cs.RestrictionBookingsEntity
var $members : cs.RestrictionMembersSelection
var $bookings : cs.RestrictionBookingsSelection
var $i : Integer
If (Form.selectedRestriction=Null)
	ALERT("Select a restriction first.")
Else
	$restriction:=ds.Restrictions.get(Form.selectedRestriction.ID)
	$members:=$restriction.affectedMembers
	$bookings:=$restriction.affectedBookings
	Form.impact:="Members: "
	For ($i; 0; $members.length-1)
		$member:=$members[$i]
		If ($i>0)
			Form.impact:=Form.impact+", "
		End if
		Form.impact:=Form.impact+$member.member.memberCode
	End for
	Form.impact:=Form.impact+"   |   Booking IDs: "
	For ($i; 0; $bookings.length-1)
		$booking:=$bookings[$i]
		If ($i>0)
			Form.impact:=Form.impact+", "
		End if
		Form.impact:=Form.impact+String($booking.bookingID)
	End for
End if
