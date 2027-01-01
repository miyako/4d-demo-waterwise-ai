MESSAGES OFF
var $ok : Boolean
var $result : Object
var $invalid : Object
var $before : Integer
var $report : Object
var $calculator : cs.AllocationScenario
var $priority : Object
var $zero : Object
var $ample : Object
var $fractional : Object
var $unknown : Object
var $invalidConstraint; $fractionalConstraint; $negativeConstraint; $constrained : Object
var $i : Integer
var $rowsValid : Boolean
var $row : Object
var $sum : Real
var $policyReport : Object
var $bookingReport : Object
var $deliveryReport : Object
var $restrictionReport : Object
var $weatherReport : Object
var $documentReport : Object
var $supplyReport : Object
var $reservoirReport : Object
var $seasonReport : Object
var $approverReport : Object
var $preferencesReport : Object
var $searchReport : Object
var $pumpReport : Object
var $capacityReport : Object
var $cancelReport : Object
var $rightsReport : Object
var $fieldReport : Object
var $memberSaveReport : Object
var $propertyReport : Object
var $propertyTransferReport : Object
var $farmReport : Object
var $agreementRevocationReport : Object
var $seedLinksReport : Object
var $usageReport : Object
var $issuanceReport : Object
var $wrapReport : Object
var $tariffReport : Object
var $priorFieldEvent : cs.FieldEventsEntity
var $priorDocument : cs.IssuedDocumentsEntity
var $priorTariffApproval : cs.TariffApprovalsEntity
var $priorPropertyChange : cs.PropertyChangesEntity
var $priorPropertyTransfer : cs.PropertyTransfersEntity
var $priorCropChange : cs.CropPlanChangesEntity
var $priorAgreementChange : cs.AgreementChangesEntity
var $priorAgreementRevocation : cs.AgreementRevocationsEntity
var $priorChannelCorrection : cs.ChannelMeasurementCorrectionsEntity
var $priorReservoirReading : cs.ReservoirReadingsEntity
var $priorReservoirCorrection : cs.ReservoirReadingCorrectionsEntity
var $priorSeasonRegistration : cs.SeasonRegistrationsEntity
var $priorApproverEvent : cs.ApproverEventsEntity
var $priorFieldID : Integer
var $priorDocumentID : Integer
var $priorSnapshot : Text
var $priorTariffID : Integer
var $priorTariffRate : Real
var $priorPropertyChangeID : Integer
var $priorPropertyTransferID : Integer
var $priorPropertyTransferMemberID : Integer
var $priorPropertyName : Text
var $priorCropChangeID : Integer
var $priorCropArea : Real
var $priorAgreementChangeID : Integer
var $priorAgreementRevocationID : Integer
var $priorRevocationDate : Date
var $priorAgreementTerms : Text
var $priorChannelCorrectionID : Integer
var $priorChannelInflow : Real
var $priorReservoirReadingID : Integer
var $priorReservoirCorrectionID : Integer
var $priorReservoirCorrectionStorage : Real
var $priorReservoirStorage : Real
var $priorSeasonRegistrationID : Integer
var $priorSeasonName : Text
var $priorApproverEventID : Integer
var $priorApproverEventType : Text
$priorApproverEvent:=ds.ApproverEvents.all().first()
$priorApproverEventID:=0
$priorApproverEventType:=""
If ($priorApproverEvent#Null)
	$priorApproverEventID:=$priorApproverEvent.ID
	$priorApproverEventType:=$priorApproverEvent.eventType
End if
$priorSeasonRegistration:=ds.SeasonRegistrations.all().first()
$priorSeasonRegistrationID:=0
$priorSeasonName:=""
If ($priorSeasonRegistration#Null)
	$priorSeasonRegistrationID:=$priorSeasonRegistration.ID
	$priorSeasonName:=$priorSeasonRegistration.season.seasonName
End if
$priorReservoirReading:=ds.ReservoirReadings.all().first()
$priorReservoirCorrection:=ds.ReservoirReadingCorrections.all().first()
$priorReservoirCorrectionID:=0
If ($priorReservoirCorrection#Null)
	$priorReservoirCorrectionID:=$priorReservoirCorrection.ID
	$priorReservoirCorrectionStorage:=$priorReservoirCorrection.previousStorageKL
End if
$priorReservoirReadingID:=0
$priorReservoirStorage:=0
If ($priorReservoirReading#Null)
	$priorReservoirReadingID:=$priorReservoirReading.ID
	$priorReservoirStorage:=$priorReservoirReading.storageKL
End if
$priorChannelCorrection:=ds.ChannelMeasurementCorrections.all().first()
$priorChannelCorrectionID:=0
$priorChannelInflow:=0
If ($priorChannelCorrection#Null)
	$priorChannelCorrectionID:=$priorChannelCorrection.ID
	$priorChannelInflow:=$priorChannelCorrection.previousInflowKL
End if
$priorFieldEvent:=ds.FieldEvents.all().first()
$priorFieldID:=0
If ($priorFieldEvent#Null)
	$priorFieldID:=$priorFieldEvent.ID
End if
$priorDocument:=ds.IssuedDocuments.all().first()
$priorDocumentID:=0
$priorSnapshot:=""
$priorTariffApproval:=ds.TariffApprovals.all().first()
$priorTariffID:=0
$priorTariffRate:=0
$priorPropertyChange:=ds.PropertyChanges.all().first()
$priorPropertyTransfer:=ds.PropertyTransfers.all().first()
$priorPropertyTransferID:=0
If ($priorPropertyTransfer#Null)
	$priorPropertyTransferID:=$priorPropertyTransfer.ID
	$priorPropertyTransferMemberID:=$priorPropertyTransfer.previousMemberID
End if
$priorPropertyChangeID:=0
$priorPropertyName:=""
$priorCropChange:=ds.CropPlanChanges.all().first()
$priorCropChangeID:=0
$priorCropArea:=0
$priorAgreementChange:=ds.AgreementChanges.all().first()
$priorAgreementRevocation:=ds.AgreementRevocations.all().first()
$priorAgreementRevocationID:=0
If ($priorAgreementRevocation#Null)
	$priorAgreementRevocationID:=$priorAgreementRevocation.ID
	$priorRevocationDate:=$priorAgreementRevocation.effectiveOn
End if
$priorAgreementChangeID:=0
$priorAgreementTerms:=""
If ($priorAgreementChange#Null)
	$priorAgreementChangeID:=$priorAgreementChange.ID
	$priorAgreementTerms:=$priorAgreementChange.previousTerms
End if
If ($priorCropChange#Null)
	$priorCropChangeID:=$priorCropChange.ID
	$priorCropArea:=$priorCropChange.previousAreaHa
End if
If ($priorPropertyChange#Null)
	$priorPropertyChangeID:=$priorPropertyChange.ID
	$priorPropertyName:=$priorPropertyChange.previousName
End if
If ($priorTariffApproval#Null)
	$priorTariffID:=$priorTariffApproval.ID
	$priorTariffRate:=$priorTariffApproval.tariff.centsPerML
End if
If ($priorDocument#Null)
	$priorDocumentID:=$priorDocument.ID
	$priorSnapshot:=$priorDocument.snapshot
End if
$ok:=Seed_Ensure()
$seedLinksReport:=TEST_SeedLinks()
$before:=ds.Members.all().length
$result:=Simulation_Proportional(700; 100)
$invalid:=Simulation_Proportional(10; 20)
$calculator:=cs.AllocationScenario.new()
$priority:=$calculator.calculate(700; 100; "priority"; 0)
$zero:=$calculator.calculate(100; 100; "proportional"; 0)
$ample:=$calculator.calculate(2000; 100; "proportional"; 0)
$fractional:=$calculator.calculate(1.0001; 0; "priority"; 0)
$unknown:=$calculator.calculate(700; 100; "unknown"; 0)
$invalidConstraint:=$calculator.calculate(700; 100; "priority"; 601)
$fractionalConstraint:=$calculator.calculate(700; 100; "priority"; 0.0001)
$negativeConstraint:=$calculator.calculate(700; 100; "priority"; -1)
$constrained:=$calculator.calculate(700; 100; "proportional"; 25)
$sum:=0
$rowsValid:=True
For ($i; 0; $priority.rows.length-1)
	$row:=$priority.rows[$i]
	$sum:=$sum+$row.allocationKL
	If (($row.allocationKL<0) | ($row.allocationKL>$row.entitlementKL))
		$rowsValid:=False
	End if
End for
$report:=New object("seeded"; $ok; "memberCount"; $before; "simulationOK"; $result.ok; "availableML"; $result.available; "entitlementML"; $result.entitlement; "invalidRejected"; Not($invalid.ok); "simulationDidNotChangeMemberCount"; (ds.Members.all().length=$before); "seedAgain"; Seed_Ensure())
$report.compiledMode:=Is compiled mode
$report.seedLinks:=$seedLinksReport
$report.proportionalExact:=($result.allocatedKL=600000)
$report.priorityExact:=($priority.ok & ($priority.allocatedKL=600000) & ($sum=600000) & $rowsValid & ($priority.rows[0].allocationKL=50000) & ($priority.rows[8].allocationKL=0))
$report.zeroAndAmple:=($zero.ok & ($zero.allocatedKL=0) & $ample.ok & ($ample.allocatedKL=1260000))
$report.invalidPoliciesRejected:=(Not($fractional.ok) & Not($unknown.ok))
$report.constraintCalculation:=($constrained.ok & ($constrained.availableKL=575000) & ($constrained.allocatedKL=575000) & Not($invalidConstraint.ok) & Not($fractionalConstraint.ok) & Not($negativeConstraint.ok))
$policyReport:=TEST_Policy()
$report.policy:=$policyReport
If ($policyReport.allPassed)
	$bookingReport:=TEST_Booking()
Else
	$bookingReport:=New object("allPassed"; False; "error"; "Policy prerequisite failed.")
End if
$report.booking:=$bookingReport
If ($bookingReport.allPassed)
	$fieldReport:=TEST_Field($bookingReport.firstBookingID)
Else
	$fieldReport:=New object("allPassed"; False; "error"; "Booking prerequisite failed.")
End if
$report.fieldOperations:=$fieldReport
$report.priorFieldHistoryObserved:=($priorFieldID>0)
$report.priorFieldHistoryRetained:=True
If ($priorFieldID>0)
	$report.priorFieldHistoryRetained:=(ds.FieldEvents.get($priorFieldID)#Null)
End if
If ($fieldReport.allPassed)
	$deliveryReport:=TEST_Delivery($bookingReport.firstBookingID)
Else
	$deliveryReport:=New object("allPassed"; False; "error"; "Field operations prerequisite failed.")
End if
$report.delivery:=$deliveryReport
If ($deliveryReport.allPassed)
	$usageReport:=TEST_Usage($bookingReport.firstBookingID)
Else
	$usageReport:=New object("allPassed"; False; "error"; "Delivery prerequisite failed.")
End if
$report.waterUse:=$usageReport
$report.priorChannelCorrectionObserved:=($priorChannelCorrectionID>0)
$report.priorChannelCorrectionRetained:=True
If ($priorChannelCorrectionID>0)
	$priorChannelCorrection:=ds.ChannelMeasurementCorrections.get($priorChannelCorrectionID)
	If ($priorChannelCorrection=Null)
		$report.priorChannelCorrectionRetained:=False
	Else
		$report.priorChannelCorrectionRetained:=($priorChannelCorrection.previousInflowKL=$priorChannelInflow)
	End if
End if
If ($deliveryReport.allPassed)
	$restrictionReport:=TEST_Restriction($bookingReport.firstBookingID)
Else
	$restrictionReport:=New object("allPassed"; False; "error"; "Delivery prerequisite failed.")
End if
$report.restriction:=$restrictionReport
If ($restrictionReport.allPassed)
	$pumpReport:=TEST_Pump($bookingReport.firstBookingID)
Else
	$pumpReport:=New object("allPassed"; False; "error"; "Restriction prerequisite failed.")
End if
$report.pump:=$pumpReport
If ($pumpReport.allPassed)
	$capacityReport:=TEST_CapacityPlan($bookingReport.firstBookingID)
Else
	$capacityReport:=New object("allPassed"; False; "error"; "Pump prerequisite failed.")
End if
$report.capacityPlan:=$capacityReport
If ($pumpReport.allPassed)
	$cancelReport:=TEST_Cancel($bookingReport.firstBookingID)
Else
	$cancelReport:=New object("allPassed"; False; "error"; "Pump prerequisite failed.")
End if
$report.cancellation:=$cancelReport
If ($deliveryReport.allPassed)
	$documentReport:=TEST_Reports($bookingReport.firstBookingID)
Else
	$documentReport:=New object("allPassed"; False; "error"; "Delivery prerequisite failed.")
End if
$report.documents:=$documentReport
$wrapReport:=TEST_ReportWrap()
$report.reportWrapping:=$wrapReport
If ($documentReport.allPassed)
	$issuanceReport:=TEST_Issuance($bookingReport.firstBookingID)
Else
	$issuanceReport:=New object("allPassed"; False; "error"; "Document prerequisite failed.")
End if
$report.issuance:=$issuanceReport
$report.priorDocumentObserved:=($priorDocumentID>0)
$report.priorDocumentRetained:=True
If ($priorDocumentID>0)
	$priorDocument:=ds.IssuedDocuments.get($priorDocumentID)
	If ($priorDocument=Null)
		$report.priorDocumentRetained:=False
	Else
		$report.priorDocumentRetained:=($priorDocument.snapshot=$priorSnapshot)
	End if
End if
$supplyReport:=TEST_Supply()
$report.supply:=$supplyReport
$reservoirReport:=TEST_Reservoirs()
$report.reservoirs:=$reservoirReport
$report.priorReservoirCorrectionObserved:=($priorReservoirCorrectionID>0)
$report.priorReservoirCorrectionRetained:=True
If ($priorReservoirCorrectionID>0)
	$priorReservoirCorrection:=ds.ReservoirReadingCorrections.get($priorReservoirCorrectionID)
	If ($priorReservoirCorrection=Null)
		$report.priorReservoirCorrectionRetained:=False
	Else
		$report.priorReservoirCorrectionRetained:=($priorReservoirCorrection.previousStorageKL=$priorReservoirCorrectionStorage)
	End if
End if
$report.priorReservoirReadingObserved:=($priorReservoirReadingID>0)
$report.priorReservoirReadingRetained:=True
If ($priorReservoirReadingID>0)
	$priorReservoirReading:=ds.ReservoirReadings.get($priorReservoirReadingID)
	If ($priorReservoirReading=Null)
		$report.priorReservoirReadingRetained:=False
	Else
		$report.priorReservoirReadingRetained:=($priorReservoirReading.storageKL=$priorReservoirStorage)
	End if
End if
$weatherReport:=TEST_Weather()
$report.weatherParsing:=$weatherReport
$preferencesReport:=TEST_Preferences()
$report.preferences:=$preferencesReport
$searchReport:=TEST_MemberSearch()
$report.search:=$searchReport
If ($policyReport.allPassed)
	$rightsReport:=TEST_Rights()
Else
	$rightsReport:=New object("allPassed"; False; "error"; "Policy prerequisite failed.")
End if
$report.rights:=$rightsReport
$memberSaveReport:=TEST_MemberSave()
$report.memberMaintenance:=$memberSaveReport
$propertyReport:=TEST_Property()
$report.propertyRegistration:=$propertyReport
$propertyTransferReport:=TEST_PropertyTransfer()
$report.propertyTransfer:=$propertyTransferReport
$report.priorPropertyTransferObserved:=($priorPropertyTransferID>0)
$report.priorPropertyTransferRetained:=True
If ($priorPropertyTransferID>0)
	$priorPropertyTransfer:=ds.PropertyTransfers.get($priorPropertyTransferID)
	If ($priorPropertyTransfer=Null)
		$report.priorPropertyTransferRetained:=False
	Else
		$report.priorPropertyTransferRetained:=($priorPropertyTransfer.previousMemberID=$priorPropertyTransferMemberID)
	End if
End if
$report.priorPropertyChangeObserved:=($priorPropertyChangeID>0)
$report.priorPropertyChangeRetained:=True
If ($priorPropertyChangeID>0)
	$priorPropertyChange:=ds.PropertyChanges.get($priorPropertyChangeID)
	If ($priorPropertyChange=Null)
		$report.priorPropertyChangeRetained:=False
	Else
		$report.priorPropertyChangeRetained:=($priorPropertyChange.previousName=$priorPropertyName)
	End if
End if
$farmReport:=TEST_FarmRecords()
$report.farmRecords:=$farmReport
$agreementRevocationReport:=TEST_AgreementRevoke()
$report.agreementRevocation:=$agreementRevocationReport
$report.priorAgreementRevocationObserved:=($priorAgreementRevocationID>0)
$report.priorAgreementRevocationRetained:=True
If ($priorAgreementRevocationID>0)
	$priorAgreementRevocation:=ds.AgreementRevocations.get($priorAgreementRevocationID)
	If ($priorAgreementRevocation=Null)
		$report.priorAgreementRevocationRetained:=False
	Else
		$report.priorAgreementRevocationRetained:=($priorAgreementRevocation.effectiveOn=$priorRevocationDate)
	End if
End if
$report.priorCropChangeObserved:=($priorCropChangeID>0)
$report.priorCropChangeRetained:=True
If ($priorCropChangeID>0)
	$priorCropChange:=ds.CropPlanChanges.get($priorCropChangeID)
	If ($priorCropChange=Null)
		$report.priorCropChangeRetained:=False
	Else
		$report.priorCropChangeRetained:=($priorCropChange.previousAreaHa=$priorCropArea)
	End if
End if
$report.priorAgreementChangeObserved:=($priorAgreementChangeID>0)
$report.priorAgreementChangeRetained:=True
If ($priorAgreementChangeID>0)
	$priorAgreementChange:=ds.AgreementChanges.get($priorAgreementChangeID)
	If ($priorAgreementChange=Null)
		$report.priorAgreementChangeRetained:=False
	Else
		$report.priorAgreementChangeRetained:=($priorAgreementChange.previousTerms=$priorAgreementTerms)
	End if
End if
If ($policyReport.allPassed)
	$tariffReport:=TEST_Tariffs(ds.Seasons.all().first().ID)
Else
	$tariffReport:=New object("allPassed"; False; "error"; "Policy prerequisite failed.")
End if
$report.tariffApproval:=$tariffReport
$report.priorTariffObserved:=($priorTariffID>0)
$report.priorTariffRetained:=True
If ($priorTariffID>0)
	$priorTariffApproval:=ds.TariffApprovals.get($priorTariffID)
	If ($priorTariffApproval=Null)
		$report.priorTariffRetained:=False
	Else
		$report.priorTariffRetained:=($priorTariffApproval.tariff.centsPerML=$priorTariffRate)
	End if
End if
$seasonReport:=TEST_Seasons()
$report.seasonRegistration:=$seasonReport
$report.priorSeasonRegistrationObserved:=($priorSeasonRegistrationID>0)
$report.priorSeasonRegistrationRetained:=True
If ($priorSeasonRegistrationID>0)
	$priorSeasonRegistration:=ds.SeasonRegistrations.get($priorSeasonRegistrationID)
	If ($priorSeasonRegistration=Null)
		$report.priorSeasonRegistrationRetained:=False
	Else
		$report.priorSeasonRegistrationRetained:=($priorSeasonRegistration.season.seasonName=$priorSeasonName)
	End if
End if
$report.allPassed:=$ok & $seedLinksReport.allPassed & ($before=12) & $result.ok & ($result.available=600) & ($result.entitlement=1260) & (Not($invalid.ok)) & $report.simulationDidNotChangeMemberCount & $report.seedAgain & $report.proportionalExact & $report.priorityExact & $report.zeroAndAmple & $report.invalidPoliciesRejected & $policyReport.allPassed & $bookingReport.allPassed & $fieldReport.allPassed & $report.priorFieldHistoryRetained & $deliveryReport.allPassed & $usageReport.allPassed & $restrictionReport.allPassed & $pumpReport.allPassed & $cancelReport.allPassed & $documentReport.allPassed & $wrapReport.allPassed & $issuanceReport.allPassed & $report.priorDocumentRetained & $supplyReport.allPassed & $weatherReport.allPassed & $preferencesReport.allPassed & $searchReport.allPassed & $rightsReport.allPassed & $memberSaveReport.allPassed & $propertyReport.allPassed & $report.priorPropertyChangeRetained & $farmReport.allPassed & $report.priorCropChangeRetained & $report.priorAgreementChangeRetained & $tariffReport.allPassed & $report.priorTariffRetained
$approverReport:=TEST_Approver()
$report.approverManagement:=$approverReport
$report.priorApproverEventObserved:=($priorApproverEventID>0)
$report.priorApproverEventRetained:=True
If ($priorApproverEventID>0)
	$priorApproverEvent:=ds.ApproverEvents.get($priorApproverEventID)
	If ($priorApproverEvent=Null)
		$report.priorApproverEventRetained:=False
	Else
		$report.priorApproverEventRetained:=($priorApproverEvent.eventType=$priorApproverEventType)
	End if
End if
$report.allPassed:=$report.allPassed & $report.constraintCalculation & $report.priorChannelCorrectionRetained & $capacityReport.allPassed & $reservoirReport.allPassed & $report.priorReservoirReadingRetained & $report.priorReservoirCorrectionRetained & $seasonReport.allPassed & $report.priorSeasonRegistrationRetained & $approverReport.allPassed & $report.priorApproverEventRetained & $agreementRevocationReport.allPassed & $report.priorAgreementRevocationRetained & $propertyTransferReport.allPassed & $report.priorPropertyTransferRetained
File("/PACKAGE/test-report.json").setText(JSON Stringify($report; *))
QUIT 4D
