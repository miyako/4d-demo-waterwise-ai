#DECLARE($memberID : Integer; $expectedKL : Real; $expectedRank : Integer; $newKL : Real; $newRank : Integer; $changeReason : Text; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $member : cs.MembersEntity
var $otherMember : cs.MembersEntity
var $members : cs.MembersSelection
var $account : cs.ApproversEntity
var $change : cs.EntitlementChangesEntity
var $status : Object
var $reason : Text
var $totalKL : Real
var $i : Integer
var $guardHeld; $memberLocked; $accountLocked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$memberLocked:=False
$accountLocked:=False
$transactionOpen:=False
$reason:="The entitlement could not be changed."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($accountName="") | ($password="") | (Length($password)>72) | ($changeReason=""))
		$reason:="An approver, password, operation identifier and reason are required."
		throw(3001; $reason)
	End if
	If (($newKL<0) | ($newKL>90000000) | ($newKL#Round($newKL; 0)) | ($newRank<1) | ($newRank>999))
		$reason:="Enter a non-negative whole number of kilolitres and a priority from 1 to 999."
		throw(3002; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(3003; $reason)
	End if
	$guardHeld:=True
	$account:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($account=Null)
		$reason:="Approval credentials are invalid."
		throw(3004; $reason)
	End if
	$status:=$account.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(3005; $reason)
	End if
	$accountLocked:=True
	$status:=$account.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(3006; $reason)
	End if
	If ((Not($account.enabled)) | (Not(Verify password hash($password; $account.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(3007; $reason)
	End if
	$member:=ds.Members.get($memberID)
	If ($member=Null)
		$reason:="The member no longer exists."
		throw(3008; $reason)
	End if
	$status:=$member.lock()
	If (Not($status.success))
		$reason:="The member is busy."
		throw(3009; $reason)
	End if
	$memberLocked:=True
	$status:=$member.reload()
	If (Not($status.success))
		$reason:="The member could not be refreshed."
		throw(3010; $reason)
	End if
	$change:=ds.EntitlementChanges.query("operationKey === :1"; $operationKey).first()
	If ($change#Null)
		If (($change.memberID#$memberID) | ($change.previousKL#$expectedKL) | ($change.previousRank#$expectedRank) | ($change.newKL#$newKL) | ($change.newRank#$newRank) | ($change.changeReason#$changeReason) | ($change.approverID#$account.ID))
			$reason:="This operation identifier belongs to a different entitlement change."
			throw(3011; $reason)
		End if
		$result:=New object("ok"; True; "alreadyChanged"; True; "message"; "This entitlement change was already recorded.")
	Else
		If ((Round($member.entitlementML*1000; 0)#$expectedKL) | ($member.priorityRank#$expectedRank))
			$reason:="The entitlement changed. Refresh before approving."
			throw(3012; $reason)
		End if
		If (($newKL=$expectedKL) & ($newRank=$expectedRank))
			$reason:="Enter a change before approving."
			throw(3013; $reason)
		End if
		$members:=ds.Members.all()
		$totalKL:=$newKL
		For ($i; 0; $members.length-1)
			$otherMember:=$members[$i]
			If ($otherMember.ID#$member.ID)
				$totalKL:=$totalKL+Round($otherMember.entitlementML*1000; 0)
			End if
		End for
		If ($totalKL>90000000)
			$reason:="Total entitlements would exceed the 90,000 ML calculation limit."
			throw(3016; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$change:=ds.EntitlementChanges.new()
		$change.member:=$member
		$change.approver:=$account
		$change.previousKL:=$expectedKL
		$change.newKL:=$newKL
		$change.previousRank:=$expectedRank
		$change.newRank:=$newRank
		$change.changeReason:=$changeReason
		$change.operationKey:=$operationKey
		$change.changedAt:=Timestamp
		$status:=$change.save()
		If (Not($status.success))
			$reason:="The entitlement audit could not be saved."
			throw(3014; $reason)
		End if
		$member.entitlementML:=$newKL/1000
		$member.priorityRank:=$newRank
		$status:=$member.save()
		If (Not($status.success))
			$reason:="The entitlement could not be saved."
			throw(3015; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyChanged"; False; "message"; "Entitlement changed. Approved allocation snapshots are unchanged until a new policy is approved.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($memberLocked)
	$member.unlock()
End if
If ($accountLocked)
	$account.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
