#DECLARE -> $report : Object
var $property : cs.PropertiesEntity
var $season : cs.SeasonsEntity
var $crop : cs.CropPlansEntity
var $change : cs.CropPlanChangesEntity
var $agreementChange : cs.AgreementChangesEntity
var $agreement; $nextAgreement : cs.ServiceAgreementsEntity
var $badArea; $cropResult; $cropRepeat; $cropMismatch; $badDates; $agreementResult; $agreementRepeat; $overlap; $next; $status; $amended; $amendRepeat; $amendMismatch; $stale; $noReason; $recordRetry; $seedAmend; $seedRestore : Object
var $agreementAmend; $agreementAmendRepeat; $agreementAmendMismatch; $agreementStale; $agreementNoReason; $agreementOverlap; $agreementRecordRetry; $seedAgreementAmend; $seedAgreementRestore : Object
var $cropKey; $agreementKey; $code; $nextCode; $amendKey; $agreementAmendKey; $seedTerms : Text
var $cleanupOK : Boolean
var $seedArea : Real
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
$amendKey:=Generate UUID
$noReason:=Crop_Amend($crop.ID; "Test crop"; 12.5; "Changed crop"; 14; ""; Generate UUID)
$amended:=Crop_Amend($crop.ID; "Test crop"; 12.5; "Changed crop"; 14; "Revised plan"; $amendKey)
$amendRepeat:=Crop_Amend($crop.ID; "Test crop"; 12.5; "Changed crop"; 14; "Revised plan"; $amendKey)
$amendMismatch:=Crop_Amend($crop.ID; "Test crop"; 12.5; "Changed crop"; 15; "Revised plan"; $amendKey)
$stale:=Crop_Amend($crop.ID; "Test crop"; 12.5; "Stale plan"; 20; "Late update"; Generate UUID)
$recordRetry:=Crop_Record($property.ID; $season.ID; "Test crop"; 12.5; $cropKey)
$crop:=ds.CropPlans.get($crop.ID)
$change:=ds.CropPlanChanges.query("operationKey === :1"; $amendKey).first()
$report.cropAmended:=($amended.ok & ($crop.cropName="Changed crop") & ($crop.areaHa=14))
$report.amendmentReasonRequired:=Not($noReason.ok)
$report.amendmentIdempotent:=($amendRepeat.ok & $amendRepeat.alreadySaved)
$report.amendmentKeyMismatchRejected:=Not($amendMismatch.ok)
$report.staleAmendmentRejected:=Not($stale.ok)
$report.cropRecordRetryAfterAmendment:=($recordRetry.ok & $recordRetry.alreadySaved & ($recordRetry.cropID=$crop.ID))
$report.cropHistoryRetained:=False
If ($change#Null)
	$report.cropHistoryRetained:=($change.previousName="Test crop") & ($change.previousAreaHa=12.5) & ($change.newName="Changed crop") & ($change.newAreaHa=14) & ($change.changeReason="Revised plan")
End if
$agreementAmendKey:=Generate UUID
$agreementNoReason:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/01/31!; "Revised terms"; ""; Generate UUID)
$agreementOverlap:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/02/01!; "Revised terms"; "Revision"; Generate UUID)
$agreementAmend:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/01/31!; "Revised terms"; "Revision"; $agreementAmendKey)
$agreementAmendRepeat:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/01/31!; "Revised terms"; "Revision"; $agreementAmendKey)
$agreementAmendMismatch:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/01/31!; "Different terms"; "Revision"; $agreementAmendKey)
$agreementStale:=Agreement_Amend($agreement.ID; !2029/01/01!; !2029/01/31!; "Test terms"; !2029/01/01!; !2029/01/31!; "Stale terms"; "Late"; Generate UUID)
$agreementRecordRetry:=Agreement_Record($property.ID; $code; !2029/01/01!; !2029/01/31!; "Test terms"; $agreementKey)
$agreement:=ds.ServiceAgreements.get($agreement.ID)
$agreementChange:=ds.AgreementChanges.query("operationKey === :1"; $agreementAmendKey).first()
$report.agreementAmended:=($agreementAmend.ok & ($agreement.terms="Revised terms"))
$report.agreementReasonRequired:=Not($agreementNoReason.ok)
$report.agreementOverlapRejected:=Not($agreementOverlap.ok)
$report.agreementAmendIdempotent:=($agreementAmendRepeat.ok & $agreementAmendRepeat.alreadySaved)
$report.agreementAmendMismatchRejected:=Not($agreementAmendMismatch.ok)
$report.agreementStaleRejected:=Not($agreementStale.ok)
$report.agreementRecordRetryAfterAmendment:=($agreementRecordRetry.ok & $agreementRecordRetry.alreadySaved & ($agreementRecordRetry.agreementID=$agreement.ID))
$report.agreementHistoryRetained:=False
If ($agreementChange#Null)
	$report.agreementHistoryRetained:=($agreementChange.previousTerms="Test terms") & ($agreementChange.newTerms="Revised terms") & ($agreementChange.changeReason="Revision")
End if
$cleanupOK:=True
If ($change#Null)
	$status:=$change.drop()
	$cleanupOK:=$status.success
End if
$status:=$crop.drop()
$cleanupOK:=$cleanupOK & $status.success
If ($agreementChange#Null)
	$status:=$agreementChange.drop()
	$cleanupOK:=$cleanupOK & $status.success
End if
$status:=$agreement.drop()
$cleanupOK:=$cleanupOK & $status.success
If ($next.ok)
	$nextAgreement:=ds.ServiceAgreements.get($next.agreementID)
	$status:=$nextAgreement.drop()
	$cleanupOK:=$cleanupOK & $status.success
End if
$report.fixtureRemoved:=$cleanupOK
$crop:=ds.CropPlans.query("propertyID = :1 and seasonID = :2 order by ID asc"; $property.ID; $season.ID).first()
$seedArea:=$crop.areaHa
$seedAmend:=Crop_Amend($crop.ID; $crop.cropName; $seedArea; $crop.cropName; $seedArea+1; "Test revision"; Generate UUID)
$seedRestore:=New object("ok"; False)
If ($seedAmend.ok)
	$seedRestore:=Crop_Amend($crop.ID; $crop.cropName; $seedArea+1; $crop.cropName; $seedArea; "Restore test data"; Generate UUID)
End if
$report.seedCropRestored:=($seedAmend.ok & $seedRestore.ok)
$agreement:=ds.ServiceAgreements.query("propertyID = :1 order by ID asc"; $property.ID).first()
$seedTerms:=$agreement.terms
$seedAgreementAmend:=Agreement_Amend($agreement.ID; $agreement.startsOn; $agreement.endsOn; $seedTerms; $agreement.startsOn; $agreement.endsOn; $seedTerms+" test"; "Test revision"; Generate UUID)
$seedAgreementRestore:=New object("ok"; False)
If ($seedAgreementAmend.ok)
	$seedAgreementRestore:=Agreement_Amend($agreement.ID; $agreement.startsOn; $agreement.endsOn; $seedTerms+" test"; $agreement.startsOn; $agreement.endsOn; $seedTerms; "Restore test data"; Generate UUID)
End if
$report.seedAgreementRestored:=($seedAgreementAmend.ok & $seedAgreementRestore.ok)
$report.allPassed:=$report.invalidAreaRejected & $report.cropPersisted & $report.cropIdempotent & $report.cropKeyMismatchRejected & $report.cropAmended & $report.amendmentReasonRequired & $report.amendmentIdempotent & $report.amendmentKeyMismatchRejected & $report.staleAmendmentRejected & $report.cropRecordRetryAfterAmendment & $report.cropHistoryRetained & $report.invalidDatesRejected & $report.agreementPersisted & $report.agreementIdempotent & $report.inclusiveOverlapRejected & $report.nextDayAllowed & $report.agreementAmended & $report.agreementReasonRequired & $report.agreementOverlapRejected & $report.agreementAmendIdempotent & $report.agreementAmendMismatchRejected & $report.agreementStaleRejected & $report.agreementRecordRetryAfterAmendment & $report.agreementHistoryRetained & $report.fixtureRemoved & $report.seedCropRestored & $report.seedAgreementRestored
