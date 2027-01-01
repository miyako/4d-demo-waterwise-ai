var $channel : cs.ChannelsEntity
var $result : Object
$channel:=ds.Channels.query("channelCode === :1"; Form.channelCode).first()
If ($channel=Null)
	ALERT("Channel not found.")
Else
	$result:=Restriction_Apply(Form.seasonID; $channel.ID; Form.serviceDate; Form.startMinute; Form.endMinute; Form.capacityKLHour; Form.restrictionReason; Form.accountName; Form.password; Form.operationKey)
	Form.password:=""
	If ($result.ok)
		Form.status:=$result.message+" Affected: "+String($result.memberCount)+" members, "+String($result.bookingCount)+" bookings."
		Restriction_Refresh(Form)
	Else
		ALERT($result.message)
	End if
End if
