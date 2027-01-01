#DECLARE($seasonID : Integer; $memberID : Integer) -> $result : Object
var $bookings : cs.BookingsSelection
var $booking : cs.BookingsEntity
var $reading : cs.DeliveryReadingsEntity
var $total : Real
var $i : Integer
$result:=New object("ok"; False; "message"; "")
$bookings:=ds.Bookings.query("seasonID = :1 and point.memberID = :2"; $seasonID; $memberID)
$total:=0
For ($i; 0; $bookings.length-1)
	$booking:=$bookings[$i]
	Case of
		: ($booking.bookingState="scheduled")
			$total:=$total+$booking.volumeKL
		: ($booking.bookingState="posted")
			$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
			If ($reading=Null)
				$result.message:="A posted delivery is missing its meter reading."
				return $result
			End if
			$total:=$total+$reading.actualKL
		: ($booking.bookingState#"cancelled")
			$result.message:="A delivery has an unknown state."
			return $result
	End case
End for
$result:=New object("ok"; True; "totalKL"; $total)
