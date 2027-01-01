#DECLARE($booking : cs.BookingsEntity) -> $member : cs.MembersEntity
If ($booking.memberID=Null)
	If ($booking.point#Null)
		$member:=$booking.point.member
	End if
Else
	$member:=$booking.member
End if
