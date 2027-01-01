#DECLARE -> $report : Object
var $property : cs.PropertiesEntity
var $season : cs.SeasonsEntity
var $crop : cs.CropPlansEntity
var $agreement; $nextAgreement : cs.ServiceAgreementsEntity
var $badArea; $cropResult; $cropRepeat; $cropMismatch; $badDates; $agreementResult; $agreementRepeat; $overlap; $next; $status : Object
var $cropKey; $agreementKey; $code; $nextCode : Text
var $cleanupOK : Boolean
$property:=ds.Properties.all().first()
$season:=ds.Seasons.all().first()
$cropKey:=Generate UUID
$badArea:=Crop_Record($property.ID; $season.ID; "Test crop"; 0.001; Generate UUID)
$cropResult:=Crop_Record($property.ID; $season.ID; "Test crop"; 12.5; $cropKey)
If (Not($cropResult.ok))
	return New object("allPassed"; False; "error"; "Crop recording failed: "+$cropResult.message)
End if
$cropRepeat:=Crop_Record($property.ID; $season.ID; "Test crop"; 12.5; $cropKey)
$cropMismatch:=Crop_Record($property.ID; $season.ID; "Test crop"; 15; $cropKey)
$agreementKey:=Generate UUID
$code:="A-"+Substring(Generate UUID; 1; 20)
$nextCode:="B-"+Substring(Generate UUID; 1; 20)
$badDates:=Agreement_Record($property.ID; $code; !2029/02/01!; !2029/01/01!; "Test terms"; Generate UUID)
$agreementResult:=Agreement_Record($property.ID; $code; !2029/01/01!; !2029/01/31!; "Test terms"; $agreementKey)
If (Not($agreementResult.ok))
	return New object("allPassed"; False; "error"; "Agreement recording failed: "+$agreementResult.message)
End if
$agreementRepeat:=Agreement_Record($property.ID; $code; !2029/01/01!; !2029/01/31!; "Test terms"; $agreementKey)
$overlap:=Agreement_Record($property.ID; $nextCode; !2029/01/31!; !2029/02/10!; "Test terms"; Generate UUID)
$next:=Agreement_Record($property.ID; $nextCode; !2029/02/01!; !2029/02/10!; "Test terms"; Generate UUID)
$crop:=ds.CropPlans.get($cropResult.cropID)
$agreement:=ds.ServiceAgreements.get($agreementResult.agreementID)
$report:=New object("invalidAreaRejected"; Not($badArea.ok); "cropPersisted"; (($crop.propertyID=$property.ID) & ($crop.seasonID=$season.ID) & ($crop.areaHa=12.5)); "cropIdempotent"; ($cropRepeat.ok & $cropRepeat.alreadySaved); "cropKeyMismatchRejected"; Not($cropMismatch.ok); "invalidDatesRejected"; Not($badDates.ok); "agreementPersisted"; (($agreement.propertyID=$property.ID) & ($agreement.terms="Test terms")); "agreementIdempotent"; ($agreementRepeat.ok & $agreementRepeat.alreadySaved); "inclusiveOverlapRejected"; Not($overlap.ok); "nextDayAllowed"; $next.ok)
$cleanupOK:=True
$status:=$crop.drop()
$cleanupOK:=$cleanupOK & $status.success
$status:=$agreement.drop()
$cleanupOK:=$cleanupOK & $status.success
If ($next.ok)
	$nextAgreement:=ds.ServiceAgreements.get($next.agreementID)
	$status:=$nextAgreement.drop()
	$cleanupOK:=$cleanupOK & $status.success
End if
$report.fixtureRemoved:=$cleanupOK
$report.allPassed:=$report.invalidAreaRejected & $report.cropPersisted & $report.cropIdempotent & $report.cropKeyMismatchRejected & $report.invalidDatesRejected & $report.agreementPersisted & $report.agreementIdempotent & $report.inclusiveOverlapRejected & $report.nextDayAllowed & $report.fixtureRemoved
