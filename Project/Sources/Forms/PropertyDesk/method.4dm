If (FORM Event.code=On Load)
	var $member : cs.MembersEntity
	var $channels : cs.ChannelsSelection
	var $channel : cs.ChannelsEntity
	var $codes : Collection
	FORM GOTO PAGE(1; *)
	Form.propertyCode:=""
	Form.propertyName:=""
	Form.pointCode:=""
	Form.channelCode:=""
	Form.operationKey:=Generate UUID
	$codes:=New collection()
	$channels:=ds.Channels.all().orderBy("channelCode asc")
	For each ($channel; $channels)
		$codes.push($channel.channelCode)
	End for each
	Form.notice:="Available channels: "+$codes.join(", ")
	$member:=ds.Members.get(Form.memberID)
	If ($member=Null)
		Form.memberLabel:="Member no longer exists."
	Else
		Form.memberLabel:=$member.memberCode+" / "+$member.memberName
	End if
	Property_Refresh(Form)
End if
