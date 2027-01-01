#DECLARE -> $report : Object
var $member : cs.MembersEntity
var $revocation : cs.AgreementRevocationsEntity
var $property; $created; $voidCreated; $invalidDate; $missingReason; $missingOperator; $stale; $revoked; $retry; $mismatch; $duplicate; $amend; $recordRetry; $before; $after; $overlapAmend; $validAmend; $voided; $spanning; $form : Object
var $propertyCode; $pointCode; $code; $voidCode; $key; $recordKey : Text
var $start; $end; $effective : Date
$member:=ds.Members.all().first()
$propertyCode:="R-"+Substring(Generate UUID; 1; 20)
$pointCode:="Q-"+Substring(Generate UUID; 1; 20)
$property:=Property_Add($member.ID; $propertyCode; "Revocation test property"; $pointCode; "CH-1"; Generate UUID)
If (Not($property.ok))
	return New object("allPassed"; False; "error"; "Could not create property: "+$property.message)
End if
$start:=Current date+10
$end:=$start+20
$effective:=$start+10
$code:="R-"+Substring(Generate UUID; 1; 20)
$recordKey:=Generate UUID
$created:=Agreement_Record($property.propertyID; $code; $start; $end; "Original terms"; $recordKey)
If (Not($created.ok))
	return New object("allPassed"; False; "error"; "Could not create agreement: "+$created.message)
End if
$key:=Generate UUID
$invalidDate:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $start-1; "Operator"; "Reason"; Generate UUID)
$missingReason:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective; "Operator"; ""; Generate UUID)
$missingOperator:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective; ""; "Reason"; Generate UUID)
$stale:=Agreement_Revoke($created.agreementID; $start; $end; "Stale terms"; $effective; "Operator"; "Reason"; Generate UUID)
$revoked:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective; "Operator"; "Reason"; $key)
$retry:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective; "Operator"; "Reason"; $key)
$mismatch:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective+1; "Operator"; "Reason"; $key)
$duplicate:=Agreement_Revoke($created.agreementID; $start; $end; "Original terms"; $effective; "Operator"; "Reason"; Generate UUID)
$amend:=Agreement_Amend($created.agreementID; $start; $end; "Original terms"; $start; $end; "Changed"; "Reason"; Generate UUID)
$recordRetry:=Agreement_Record($property.propertyID; $code; $start; $end; "Original terms"; $recordKey)
$before:=Agreement_Record($property.propertyID; "B-"+Substring(Generate UUID; 1; 20); $effective-1; $effective; "Overlapping"; Generate UUID)
$after:=Agreement_Record($property.propertyID; "N-"+Substring(Generate UUID; 1; 20); $effective; $end; "Replacement"; Generate UUID)
$overlapAmend:=New object("ok"; True)
$validAmend:=New object("ok"; False)
If ($after.ok)
	$overlapAmend:=Agreement_Amend($after.agreementID; $effective; $end; "Replacement"; $effective-1; $end; "Replacement"; "Adjust period"; Generate UUID)
	$validAmend:=Agreement_Amend($after.agreementID; $effective; $end; "Replacement"; $effective; $end-1; "Replacement"; "Adjust period"; Generate UUID)
End if
$voidCode:="V-"+Substring(Generate UUID; 1; 20)
$voidCreated:=Agreement_Record($property.propertyID; $voidCode; $end+20; $end+30; "Not started"; Generate UUID)
If (Not($voidCreated.ok))
	return New object("allPassed"; False; "error"; "Could not create future agreement: "+$voidCreated.message)
End if
$voided:=Agreement_Revoke($voidCreated.agreementID; $end+20; $end+30; "Not started"; $end+20; "Operator"; "Withdrawn before start"; Generate UUID)
$spanning:=Agreement_Record($property.propertyID; "S-"+Substring(Generate UUID; 1; 20); $end+19; $end+31; "Replacement"; Generate UUID)
$revocation:=ds.AgreementRevocations.query("operationKey === :1"; $key).first()
$form:=New object("propertyID"; $property.propertyID)
Farm_Refresh($form)
$report:=New object("dateRejected"; Not($invalidDate.ok); "reasonRequired"; Not($missingReason.ok); "operatorRequired"; Not($missingOperator.ok); "staleRejected"; Not($stale.ok); "recorded"; $revoked.ok; "idempotent"; ($retry.ok & $retry.alreadySaved); "keyMismatchRejected"; Not($mismatch.ok); "duplicateRejected"; Not($duplicate.ok); "amendRejected"; Not($amend.ok); "recordRetry"; ($recordRetry.ok & $recordRetry.alreadySaved); "priorCoverageProtected"; Not($before.ok); "replacementAllowed"; $after.ok; "replacementAmendChecksCoverage"; (Not($overlapAmend.ok) & $validAmend.ok); "voidFromStart"; ($voided.ok & $spanning.ok); "historyRetained"; False; "shownInRegister"; False)
If ($revocation#Null)
	$report.historyRetained:=($revocation.agreementID=$created.agreementID) & ($revocation.effectiveOn=$effective) & ($revocation.operatorName="Operator") & ($revocation.revocationReason="Reason")
	For each ($created; $form.agreements)
		If (($created.ID=$revocation.agreementID) & ($created.state=("Revoked from "+String($effective))))
			$report.shownInRegister:=True
		End if
	End for each
End if
$report.allPassed:=$report.dateRejected & $report.reasonRequired & $report.operatorRequired & $report.staleRejected & $report.recorded & $report.idempotent & $report.keyMismatchRejected & $report.duplicateRejected & $report.amendRejected & $report.recordRetry & $report.priorCoverageProtected & $report.replacementAllowed & $report.replacementAmendChecksCoverage & $report.voidFromStart & $report.historyRetained & $report.shownInRegister
