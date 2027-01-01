#DECLARE -> $report : Object
var $point : cs.DeliveryPointsEntity
var $linksOK : Boolean
var $pointsFound; $i : Integer
$linksOK:=True
$pointsFound:=0
For ($i; 101; 112)
	$point:=ds.DeliveryPoints.query("pointCode === :1"; "DP-"+String($i)).first()
	If ($point=Null)
		$linksOK:=False
	Else
		$pointsFound:=$pointsFound+1
		If ($point.property=Null)
			$linksOK:=False
		Else
			If (($point.property.memberID#$point.memberID) | ($point.property.propertyCode#("FARM-"+String($i))))
				$linksOK:=False
			End if
			If ((ds.CropPlans.query("propertyID = :1"; $point.propertyID).length=0) | (ds.ServiceAgreements.query("propertyID = :1"; $point.propertyID).length=0))
				$linksOK:=False
			End if
		End if
	End if
End for
$report:=New object("twelvePoints"; ($pointsFound=12); "twelveProperties"; (ds.Properties.all().length>=12); "twelveCropPlans"; (ds.CropPlans.all().length>=12); "twelveAgreements"; (ds.ServiceAgreements.all().length>=12); "relatedToMembers"; $linksOK)
$report.allPassed:=$report.twelvePoints & $report.twelveProperties & $report.twelveCropPlans & $report.twelveAgreements & $report.relatedToMembers
