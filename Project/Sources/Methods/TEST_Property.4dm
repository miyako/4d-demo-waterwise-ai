#DECLARE -> $report : Object
var $member : cs.MembersEntity
var $property : cs.PropertiesEntity
var $point : cs.DeliveryPointsEntity
var $legacyPoint : cs.DeliveryPointsEntity
var $channel : cs.ChannelsEntity
var $change : cs.PropertyChangesEntity
var $created; $repeat; $mismatch; $missingChannel; $duplicatePoint; $legacyLink; $wrongChannel; $status; $renamed; $renameRepeat; $renameMismatch; $stale; $creationRepeat; $seedRename; $seedRestore : Object
var $key; $code; $pointCode; $legacyCode; $legacyPropertyCode; $renameKey; $seedName : Text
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
$renameKey:=Generate UUID
$renamed:=Property_Rename($property.ID; "Test property"; "Renamed property"; $renameKey)
$renameRepeat:=Property_Rename($property.ID; "Test property"; "Renamed property"; $renameKey)
$renameMismatch:=Property_Rename($property.ID; "Test property"; "Different name"; $renameKey)
$stale:=Property_Rename($property.ID; "Test property"; "Stale name"; Generate UUID)
$creationRepeat:=Property_Add($member.ID; $code; "Test property"; $pointCode; "CH-1"; $key)
$property:=ds.Properties.get($property.ID)
$change:=ds.PropertyChanges.query("operationKey === :1"; $renameKey).first()
$report.renamed:=($renamed.ok & ($property.propertyName="Renamed property"))
$report.renameIdempotent:=($renameRepeat.ok & $renameRepeat.alreadySaved)
$report.renameMismatchRejected:=Not($renameMismatch.ok)
$report.staleRenameRejected:=Not($stale.ok)
$report.registrationRetryAfterRename:=($creationRepeat.ok & $creationRepeat.alreadySaved & ($creationRepeat.propertyID=$property.ID))
$report.renameHistoryRetained:=False
If ($change#Null)
	$report.renameHistoryRetained:=($change.previousName="Test property") & ($change.newName="Renamed property")
End if
$cleanupOK:=True
If ($change#Null)
	$status:=$change.drop()
	$cleanupOK:=$status.success
End if
$status:=$point.drop()
$cleanupOK:=$cleanupOK & $status.success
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
$property:=ds.Properties.query("propertyCode === :1"; "FARM-101").first()
$seedName:=$property.propertyName
$seedRename:=Property_Rename($property.ID; $seedName; $seedName+" test"; Generate UUID)
$seedRestore:=New object("ok"; False)
If ($seedRename.ok)
	$seedRestore:=Property_Rename($property.ID; $seedName+" test"; $seedName; Generate UUID)
End if
$report.seedNameRestored:=($seedRename.ok & $seedRestore.ok)
$report.allPassed:=$report.missingChannelRejected & $report.duplicatePointRejected & $report.onePairOnly & $report.linkedToMemberAndChannel & $report.idempotent & $report.keyMismatchRejected & $report.renamed & $report.renameIdempotent & $report.renameMismatchRejected & $report.staleRenameRejected & $report.registrationRetryAfterRename & $report.renameHistoryRetained & $report.wrongChannelRejected & $report.existingPointLinked & $report.fixtureRemoved & $report.seedNameRestored
