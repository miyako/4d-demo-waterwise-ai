#DECLARE($form : Object)
var $booking : cs.BookingsEntity
var $member : cs.MembersEntity
var $reading : cs.DeliveryReadingsEntity
$booking:=ds.Bookings.get($form.bookingID)
If ($booking=Null)
	$form.info:="Booking no longer exists."
	$form.readingID:=0
Else
	$member:=Booking_Member($booking)
	If ($member=Null)
		$form.info:="Booking has no valid member attribution."
		$form.readingID:=0
		return
	End if
	$form.info:="Booking "+String($booking.ID)+"  |  "+$booking.point.pointCode+"  |  "+$member.memberName+"  |  "+$booking.bookingState
	$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
	If ($reading=Null)
		$form.readingID:=0
	Else
		$form.readingID:=$reading.ID
		$form.info:=$form.info+"  |  latest end "+String($reading.endKL)+" kL  |  charge "+String($reading.chargeCents)+" cents"
	End if
End if
