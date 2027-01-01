#DECLARE -> $report : Object
var $member : cs.MembersEntity
var $property : cs.PropertiesEntity
var $point : cs.DeliveryPointsEntity
var $legacyPoint : cs.DeliveryPointsEntity
var $channel : cs.ChannelsEntity
var $created; $repeat; $mismatch; $missingChannel; $duplicatePoint; $legacyLink; $wrongChannel; $status : Object
var $key; $code; $pointCode; $legacyCode; $legacyPropertyCode : Text
var $beforeProperties; $beforePoints : Integer
var $cleanupOK : Boolean
$member:=ds.Members.all().first()
$code:="T-"+Substring(Generate UUID; 1; 20)
$pointCode:="P-"+Substring(Generate UUID; 1; 20)
$key:=Generate UUID
$beforeProperties:=ds.Properties.all().length
$beforePoints:=ds.DeliveryPoints.all().length
$missingChannel:=Property_Add($member.ID; $code; "Test property"; $pointCode; "NO-SUCH-CHANNEL"; Generate UUID)
$duplicatePoint:=Property_Add($member.ID; $code; "Test property"; "DP-101"; "CH-1"; Generate UUID)
$created:=Property_Add($member.ID; $code; "Test property"; $pointCode; "CH-1"; $key)
If (Not($created.ok))
	return New object("allPassed"; False; "error"; "Property creation failed: "+$created.message)
End if
$repeat:=Property_Add($member.ID; $code; "Test property"; $pointCode; "CH-1"; $key)
$mismatch:=Property_Add($member.ID; $code; "Different property"; $pointCode; "CH-1"; $key)
$property:=ds.Properties.get($created.propertyID)
$point:=ds.DeliveryPoints.get($created.pointID)
$report:=New object("missingChannelRejected"; Not($missingChannel.ok); "duplicatePointRejected"; Not($duplicatePoint.ok); "onePairOnly"; ((ds.Properties.all().length=($beforeProperties+1)) & (ds.DeliveryPoints.all().length=($beforePoints+1))); "linkedToMemberAndChannel"; (($property.memberID=$member.ID) & ($point.memberID=$member.ID) & ($point.propertyID=$property.ID) & ($point.channel.channelCode="CH-1")); "idempotent"; ($repeat.ok & $repeat.alreadySaved & ($repeat.pointID=$point.ID)); "keyMismatchRejected"; Not($mismatch.ok))
$status:=$point.drop()
$cleanupOK:=$status.success
$status:=$property.drop()
$cleanupOK:=$cleanupOK & $status.success
$legacyCode:="L-"+Substring(Generate UUID; 1; 20)
$legacyPropertyCode:="F-"+Substring(Generate UUID; 1; 20)
$channel:=ds.Channels.query("channelCode === :1"; "CH-1").first()
$legacyPoint:=ds.DeliveryPoints.new()
$legacyPoint.pointCode:=$legacyCode
$legacyPoint.member:=$member
$legacyPoint.channel:=$channel
$status:=$legacyPoint.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create an unlinked point fixture.")
End if
$wrongChannel:=Property_Add($member.ID; $legacyPropertyCode; "Legacy property"; $legacyCode; "CH-2"; Generate UUID)
$legacyLink:=Property_Add($member.ID; $legacyPropertyCode; "Legacy property"; $legacyCode; "CH-1"; Generate UUID)
$report.wrongChannelRejected:=Not($wrongChannel.ok)
$report.existingPointLinked:=False
If ($legacyLink.ok)
	$legacyPoint:=ds.DeliveryPoints.get($legacyPoint.ID)
	$report.existingPointLinked:=($legacyPoint.propertyID=$legacyLink.propertyID)
	$property:=ds.Properties.get($legacyLink.propertyID)
End if
$status:=$legacyPoint.drop()
$cleanupOK:=$cleanupOK & $status.success
If ($legacyLink.ok)
	$status:=$property.drop()
	$cleanupOK:=$cleanupOK & $status.success
End if
$report.fixtureRemoved:=$cleanupOK
$report.allPassed:=$report.missingChannelRejected & $report.duplicatePointRejected & $report.onePairOnly & $report.linkedToMemberAndChannel & $report.idempotent & $report.keyMismatchRejected & $report.wrongChannelRejected & $report.existingPointLinked & $report.fixtureRemoved
