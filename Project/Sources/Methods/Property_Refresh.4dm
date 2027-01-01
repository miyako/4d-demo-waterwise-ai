#DECLARE($form : Object)
var $points : cs.DeliveryPointsSelection
var $point : cs.DeliveryPointsEntity
var $propertyCode; $propertyName : Text
var $propertyID : Integer
$form.points:=New collection()
$points:=ds.DeliveryPoints.query("memberID = :1 order by pointCode asc"; $form.memberID)
For each ($point; $points)
	$propertyCode:="(unlinked)"
	$propertyName:="Existing point"
	$propertyID:=0
	If ($point.property#Null)
		$propertyID:=$point.property.ID
		$propertyCode:=$point.property.propertyCode
		$propertyName:=$point.property.propertyName
	End if
	$form.points.push(New object("propertyID"; $propertyID; "propertyCode"; $propertyCode; "propertyName"; $propertyName; "pointCode"; $point.pointCode; "channelCode"; $point.channel.channelCode))
End for each
