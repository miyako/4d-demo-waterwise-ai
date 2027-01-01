#DECLARE($bookings : cs.BookingsSelection) -> $rows : Collection
var $booking : cs.BookingsEntity
var $member : cs.MembersEntity
var $memberName : Text
$rows:=New collection()
For each ($booking; $bookings)
	$member:=Booking_Member($booking)
	$memberName:="Missing member"
	If ($member#Null)
		$memberName:=$member.memberName
	End if
	$rows.push(New object("ID"; $booking.ID; "serviceDate"; $booking.serviceDate; "pointCode"; $booking.point.pointCode; "memberName"; $memberName; "startMinute"; $booking.startMinute; "endMinute"; $booking.endMinute; "flowKLHour"; $booking.flowKLHour; "volumeKL"; $booking.volumeKL; "bookingState"; $booking.bookingState))
End for each
