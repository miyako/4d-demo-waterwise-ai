#DECLARE($agreementID : Integer; $expectedStart : Date; $expectedEnd : Date; $expectedTerms : Text; $effectiveOn : Date; $operatorName : Text; $revocationReason : Text; $operationKey : Text) -> $result : Object
var $agreement : cs.ServiceAgreementsEntity
var $revocation : cs.AgreementRevocationsEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$reason:="The agreement could not be revoked."
Try
	If (($agreementID<=0) | ($effectiveOn=!00/00/00!) | (Length(Replace string($operatorName; " "; ""))=0) | (Length($operatorName)>80) | (Length(Replace string($revocationReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter an effective date, operator and reason."
		throw(4401; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4402; $reason)
	End if
	$guardHeld:=True
	$agreement:=ds.ServiceAgreements.get($agreementID)
	If ($agreement=Null)
		$reason:="The agreement no longer exists."
		throw(4403; $reason)
	End if
	$status:=$agreement.lock()
	If (Not($status.success))
		$reason:="The agreement is busy."
		throw(4404; $reason)
	End if
	$locked:=True
	$status:=$agreement.reload()
	If (Not($status.success))
		$reason:="The agreement could not be refreshed."
		throw(4405; $reason)
	End if
	$revocation:=ds.AgreementRevocations.query("operationKey === :1"; $operationKey).first()
	If ($revocation#Null)
		If (($revocation.agreementID#$agreementID) | ($revocation.effectiveOn#$effectiveOn) | ($revocation.operatorName#$operatorName) | ($revocation.revocationReason#$revocationReason) | ($agreement.startsOn#$expectedStart) | ($agreement.endsOn#$expectedEnd) | ($agreement.terms#$expectedTerms))
			$reason:="This operation identifier belongs to another revocation."
			throw(4406; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This revocation was already recorded.")
	Else
		If (($agreement.startsOn#$expectedStart) | ($agreement.endsOn#$expectedEnd) | ($agreement.terms#$expectedTerms))
			$reason:="The agreement changed. Refresh before revoking."
			throw(4407; $reason)
		End if
		If (($effectiveOn<Current date) | ($effectiveOn<$agreement.startsOn) | ($effectiveOn>$agreement.endsOn))
			$reason:="The effective date must be today or later and within the agreement period."
			throw(4408; $reason)
		End if
		If (ds.AgreementRevocations.query("agreementID = :1"; $agreementID).length>0)
			$reason:="The agreement has already been revoked."
			throw(4409; $reason)
		End if
		$revocation:=ds.AgreementRevocations.new()
		$revocation.agreement:=$agreement
		$revocation.effectiveOn:=$effectiveOn
		$revocation.operatorName:=$operatorName
		$revocation.revocationReason:=$revocationReason
		$revocation.operationKey:=$operationKey
		$revocation.recordedAt:=Timestamp
		$status:=$revocation.save()
		If (Not($status.success))
			$reason:="The revocation could not be saved."
			throw(4410; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Revocation recorded; the agreement ends before the effective date.")
	End if
Catch
	$result.message:=$reason
End try
If ($locked)
	$agreement.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
