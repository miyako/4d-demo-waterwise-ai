#DECLARE($form : Object)
var $booking : cs.BookingsEntity
var $member : cs.MembersEntity
$booking:=ds.Bookings.get($form.bookingID)
If ($booking=Null)
	$form.info:="Booking no longer exists."
Else
	$member:=Booking_Member($booking)
	If ($member=Null)
		$form.info:="Booking has no valid member attribution."
		return
	End if
	$form.info:="Booking "+String($booking.ID)+"  |  "+$booking.point.pointCode+"  |  "+$member.memberName+"  |  "+$booking.bookingState
End if
$form.events:=ds.FieldEvents.query("bookingID = :1 order by ID asc"; $form.bookingID)
