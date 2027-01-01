#DECLARE($propertyID : Integer; $agreementCode : Text; $startsOn : Date; $endsOn : Date; $terms : Text; $operationKey : Text) -> $result : Object
var $property : cs.PropertiesEntity
var $agreement : cs.ServiceAgreementsEntity
var $firstChange : cs.AgreementChangesEntity
var $status : Object
var $reason; $originalTerms : Text
var $originalStart; $originalEnd : Date
var $guardHeld; $locked : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$reason:="The service agreement could not be saved."
Try
	If ((Length(Replace string($agreementCode; " "; ""))=0) | (Length($agreementCode)>30) | (Not(Agreement_Valid($startsOn; $endsOn; $terms))) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter an agreement code, valid inclusive dates and terms."
		throw(3501; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(3502; $reason)
	End if
	$guardHeld:=True
	$agreement:=ds.ServiceAgreements.query("operationKey === :1"; $operationKey).first()
	If ($agreement#Null)
		$originalStart:=$agreement.startsOn
		$originalEnd:=$agreement.endsOn
		$originalTerms:=$agreement.terms
		$firstChange:=ds.AgreementChanges.query("agreementID = :1 order by ID asc"; $agreement.ID).first()
		If ($firstChange#Null)
			$originalStart:=$firstChange.previousStart
			$originalEnd:=$firstChange.previousEnd
			$originalTerms:=$firstChange.previousTerms
		End if
		If (($agreement.propertyID#$propertyID) | ($agreement.agreementCode#$agreementCode) | ($originalStart#$startsOn) | ($originalEnd#$endsOn) | ($originalTerms#$terms))
			$reason:="This operation identifier belongs to another agreement."
			throw(3503; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "agreementID"; $agreement.ID; "message"; "This agreement was already recorded.")
	Else
		$property:=ds.Properties.get($propertyID)
		If ($property=Null)
			$reason:="The property no longer exists."
			throw(3504; $reason)
		End if
		$status:=$property.lock()
		If (Not($status.success))
			$reason:="The property is busy."
			throw(3505; $reason)
		End if
		$locked:=True
		$status:=$property.reload()
		If (Not($status.success))
			$reason:="The property could not be refreshed."
			throw(3506; $reason)
		End if
		If (ds.ServiceAgreements.query("propertyID = :1 and startsOn <= :2 and endsOn >= :3"; $propertyID; $endsOn; $startsOn).length>0)
			$reason:="An agreement already covers part of that period."
			throw(3507; $reason)
		End if
		$agreement:=ds.ServiceAgreements.new()
		$agreement.property:=$property
		$agreement.agreementCode:=$agreementCode
		$agreement.startsOn:=$startsOn
		$agreement.endsOn:=$endsOn
		$agreement.terms:=$terms
		$agreement.operationKey:=$operationKey
		$agreement.recordedAt:=Timestamp
		$status:=$agreement.save()
		If (Not($status.success))
			$reason:="The agreement could not be saved; its code may already exist."
			throw(3508; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; False; "agreementID"; $agreement.ID; "message"; "Service agreement recorded.")
	End if
Catch
	$result.message:=$reason
End try
If ($locked)
	$property.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
