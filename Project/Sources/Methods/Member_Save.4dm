#DECLARE($memberID : Integer; $memberCode : Text; $expectedName : Text; $newName : Text; $operationKey : Text) -> $result : Object
var $member : cs.MembersEntity
var $change : cs.MemberChangesEntity
var $status : Object
var $reason; $kind : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The member could not be saved."
Try
	If (($memberID<0) | (Length(Replace string($memberCode; " "; ""))=0) | (Length($memberCode)>30) | (Length(Replace string($newName; " "; ""))=0) | (Length($newName)>120) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a member code, name and operation identifier within their length limits."
		throw(3201; $reason)
	End if
	$kind:="rename"
	If ($memberID=0)
		$kind:="create"
		If ($expectedName#"")
			$reason:="A new member cannot have a previous name."
			throw(3202; $reason)
		End if
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(3203; $reason)
	End if
	$guardHeld:=True
	$change:=ds.MemberChanges.query("operationKey === :1"; $operationKey).first()
	If ($change#Null)
		If (($change.changeKind#$kind) | ($change.member.memberCode#$memberCode) | ($change.previousName#$expectedName) | ($change.newName#$newName) | (($memberID#0) & ($change.memberID#$memberID)))
			$reason:="This operation identifier belongs to another member change."
			throw(3204; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "memberID"; $change.memberID; "message"; "This member change was already saved.")
	Else
		If ($memberID=0)
			If (ds.Members.query("memberCode === :1"; $memberCode).length>0)
				$reason:="That member code is already in use."
				throw(3205; $reason)
			End if
			$member:=ds.Members.new()
			$member.memberCode:=$memberCode
			$member.entitlementML:=0
			$member.priorityRank:=999
		Else
			$member:=ds.Members.get($memberID)
			If ($member=Null)
				$reason:="The member no longer exists."
				throw(3206; $reason)
			End if
			$status:=$member.lock()
			If (Not($status.success))
				$reason:="The member is busy."
				throw(3207; $reason)
			End if
			$locked:=True
			$status:=$member.reload()
			If (Not($status.success))
				$reason:="The member could not be refreshed."
				throw(3208; $reason)
			End if
			If (($member.memberCode#$memberCode) | ($member.memberName#$expectedName))
				$reason:="The member changed. Refresh before saving."
				throw(3209; $reason)
			End if
			If ($expectedName=$newName)
				$reason:="Enter a changed name before saving."
				throw(3210; $reason)
			End if
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$member.memberName:=$newName
		$status:=$member.save()
		If (Not($status.success))
			$reason:="The member could not be saved; the code may already exist."
			throw(3211; $reason)
		End if
		$change:=ds.MemberChanges.new()
		$change.member:=$member
		$change.changeKind:=$kind
		$change.previousName:=$expectedName
		$change.newName:=$newName
		$change.operationKey:=$operationKey
		$change.changedAt:=Timestamp
		$status:=$change.save()
		If (Not($status.success))
			$reason:="The member change history could not be saved."
			throw(3212; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "memberID"; $member.ID; "message"; "Member saved. New members start with zero entitlement and require an approved rights change.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$member.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
