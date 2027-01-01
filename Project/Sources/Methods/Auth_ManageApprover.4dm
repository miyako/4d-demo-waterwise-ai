#DECLARE($actorName : Text; $actorPassword : Text; $targetName : Text; $newPassword : Text; $action : Text; $eventReason : Text; $operationKey : Text) -> $result : Object
var $actor; $target : cs.ApproversEntity
var $event : cs.ApproverEventsEntity
var $status : Object
var $hash; $reason : Text
var $guardHeld; $actorLocked; $targetLocked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$actorLocked:=False
$targetLocked:=False
$transactionOpen:=False
$reason:="The approver change could not be saved."
Try
	If (($actorName="") | ($actorPassword="") | (Length($actorPassword)>72) | (Length(Replace string($targetName; " "; ""))=0) | (Length($targetName)>80) | (Length(Replace string($eventReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter approver credentials, a target account and a reason."
		throw(4801; $reason)
	End if
	If (($action#"create") & ($action#"disable") & ($action#"enable") & ($action#"password"))
		$reason:="The account action is invalid."
		throw(4802; $reason)
	End if
	If (($action="create") | ($action="password"))
		If ((Length($newPassword)<12) | (Length($newPassword)>72))
			$reason:="Use a new password of 12 to 72 characters."
			throw(4803; $reason)
		End if
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4804; $reason)
	End if
	$guardHeld:=True
	$actor:=ds.Approvers.query("accountName === :1"; $actorName).first()
	If ($actor=Null)
		$reason:="Approval credentials are invalid."
		throw(4805; $reason)
	End if
	$status:=$actor.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(4806; $reason)
	End if
	$actorLocked:=True
	$status:=$actor.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(4807; $reason)
	End if
	If ((Not($actor.enabled)) | (Not(Verify password hash($actorPassword; $actor.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(4808; $reason)
	End if
	If (ds.ApproverEvents.query("operationKey === :1"; $operationKey).length>0)
		$reason:="This account operation was already recorded. Refresh and verify the account state."
		throw(4809; $reason)
	End if
	$target:=ds.Approvers.query("accountName === :1"; $targetName).first()
	If ($action="create")
		If ($target#Null)
			$reason:="An approver with this name already exists."
			throw(4810; $reason)
		End if
		$hash:=Generate password hash($newPassword)
		If ($hash="")
			$reason:="The new password could not be protected."
			throw(4811; $reason)
		End if
	Else
		If ($target=Null)
			$reason:="The target approver was not found."
			throw(4812; $reason)
		End if
		If ($target.ID#$actor.ID)
			$status:=$target.lock()
			If (Not($status.success))
				$reason:="The target approver is busy."
				throw(4813; $reason)
			End if
			$targetLocked:=True
			$status:=$target.reload()
			If (Not($status.success))
				$reason:="The target approver could not be refreshed."
				throw(4814; $reason)
			End if
		Else
			$target:=$actor
		End if
		Case of
			: ($action="disable")
				If (Not($target.enabled))
					$reason:="The approver is already disabled."
					throw(4815; $reason)
				End if
				If (ds.Approvers.query("enabled = :1"; True).length<=1)
					$reason:="The last enabled approver cannot be disabled."
					throw(4816; $reason)
				End if
			: ($action="enable")
				If ($target.enabled)
					$reason:="The approver is already enabled."
					throw(4817; $reason)
				End if
			: ($action="password")
				If ($target.ID#$actor.ID)
					$reason:="An approver may change only their own password."
					throw(4818; $reason)
				End if
				If (Verify password hash($newPassword; $actor.passwordHash))
					$reason:="The new password must differ from the current password."
					throw(4819; $reason)
				End if
				$hash:=Generate password hash($newPassword)
				If ($hash="")
					$reason:="The new password could not be protected."
					throw(4820; $reason)
				End if
		End case
	End if
	ds.startTransaction()
	$transactionOpen:=True
	Case of
		: ($action="create")
			$target:=ds.Approvers.new()
			$target.accountName:=$targetName
			$target.passwordHash:=$hash
			$target.enabled:=True
		: ($action="disable")
			$target.enabled:=False
		: ($action="enable")
			$target.enabled:=True
		: ($action="password")
			$target.passwordHash:=$hash
	End case
	$status:=$target.save()
	If (Not($status.success))
		$reason:="The approver account could not be saved."
		throw(4821; $reason)
	End if
	$event:=ds.ApproverEvents.new()
	$event.actor:=$actor
	$event.target:=$target
	$event.eventType:=$action
	$event.eventReason:=$eventReason
	$event.operationKey:=$operationKey
	$event.recordedAt:=Timestamp
	$status:=$event.save()
	If (Not($status.success))
		$reason:="The account audit could not be saved."
		throw(4822; $reason)
	End if
	ds.validateTransaction()
	$transactionOpen:=False
	$result:=New object("ok"; True; "message"; "Approver change recorded.")
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($targetLocked)
	$target.unlock()
End if
If ($actorLocked)
	$actor.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
