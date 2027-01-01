#DECLARE($agreementID : Integer; $expectedStart : Date; $expectedEnd : Date; $expectedTerms : Text; $newStart : Date; $newEnd : Date; $newTerms : Text; $changeReason : Text; $operationKey : Text) -> $result : Object
var $agreement : cs.ServiceAgreementsEntity
var $change : cs.AgreementChangesEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The agreement could not be amended."
Try
	If (($agreementID<=0) | (Not(Agreement_Valid($newStart; $newEnd; $newTerms))) | (Length(Replace string($changeReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter valid inclusive dates, terms and a reason."
		throw(4201; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4202; $reason)
	End if
	$guardHeld:=True
	$change:=ds.AgreementChanges.query("operationKey === :1"; $operationKey).first()
	If ($change#Null)
		If (($change.agreementID#$agreementID) | ($change.previousStart#$expectedStart) | ($change.previousEnd#$expectedEnd) | ($change.previousTerms#$expectedTerms) | ($change.newStart#$newStart) | ($change.newEnd#$newEnd) | ($change.newTerms#$newTerms) | ($change.changeReason#$changeReason))
			$reason:="This operation identifier belongs to another agreement amendment."
			throw(4203; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This agreement amendment was already saved.")
	Else
		$agreement:=ds.ServiceAgreements.get($agreementID)
		If ($agreement=Null)
			$reason:="The agreement no longer exists."
			throw(4204; $reason)
		End if
		$status:=$agreement.lock()
		If (Not($status.success))
			$reason:="The agreement is busy."
			throw(4205; $reason)
		End if
		$locked:=True
		$status:=$agreement.reload()
		If (Not($status.success))
			$reason:="The agreement could not be refreshed."
			throw(4206; $reason)
		End if
		If (($agreement.startsOn#$expectedStart) | ($agreement.endsOn#$expectedEnd) | ($agreement.terms#$expectedTerms))
			$reason:="The agreement changed. Refresh before amending."
			throw(4207; $reason)
		End if
		If (ds.AgreementRevocations.query("agreementID = :1"; $agreement.ID).length>0)
			$reason:="A revoked agreement cannot be amended."
			throw(4212; $reason)
		End if
		If (($newStart=$expectedStart) & ($newEnd=$expectedEnd) & ($newTerms=$expectedTerms))
			$reason:="Enter a change before amending."
			throw(4208; $reason)
		End if
		If (Agreement_Overlaps($agreement.propertyID; $agreement.ID; $newStart; $newEnd))
			$reason:="Another agreement covers part of that period."
			throw(4209; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$agreement.startsOn:=$newStart
		$agreement.endsOn:=$newEnd
		$agreement.terms:=$newTerms
		$status:=$agreement.save()
		If (Not($status.success))
			$reason:="The agreement could not be saved."
			throw(4210; $reason)
		End if
		$change:=ds.AgreementChanges.new()
		$change.agreement:=$agreement
		$change.previousStart:=$expectedStart
		$change.previousEnd:=$expectedEnd
		$change.previousTerms:=$expectedTerms
		$change.newStart:=$newStart
		$change.newEnd:=$newEnd
		$change.newTerms:=$newTerms
		$change.changeReason:=$changeReason
		$change.operationKey:=$operationKey
		$change.changedAt:=Timestamp
		$status:=$change.save()
		If (Not($status.success))
			$reason:="The agreement amendment history could not be saved."
			throw(4211; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Agreement amended; its previous terms and dates were retained.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$agreement.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
