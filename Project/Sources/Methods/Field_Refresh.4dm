#DECLARE($form : Object)
var $booking : cs.BookingsEntity
$booking:=ds.Bookings.get($form.bookingID)
If ($booking=Null)
	$form.info:="Booking no longer exists."
Else
	$form.info:="Booking "+String($booking.ID)+"  |  "+$booking.point.pointCode+"  |  "+$booking.point.member.memberName+"  |  "+$booking.bookingState
End if
$form.events:=ds.FieldEvents.query("bookingID = :1 order by ID asc"; $form.bookingID)
