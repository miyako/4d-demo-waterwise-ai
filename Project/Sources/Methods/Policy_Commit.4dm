#DECLARE($seasonID : Integer; $expectedRevision : Integer; $operationKey : Text; $preview : Object; $accountName : Text; $password : Text) -> $result : Object
var $approver : cs.ApproversEntity
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $policy : cs.PolicyVersionsEntity
var $line : cs.AllocationLinesEntity
var $members : cs.MembersSelection
var $calculator : cs.AllocationScenario
var $current : Object
var $oldRow; $newRow; $status; $lockedEntity; $obligations : Object
var $locked : Collection
var $i : Integer
var $committedKL : Real
var $transactionOpen : Boolean
var $guardHeld : Boolean
var $reason : Text
var $priorConstraintNote : Text
$result:=New object("ok"; False; "message"; "Approval failed.")
$locked:=New collection()
$transactionOpen:=False
$guardHeld:=False
$reason:="Approval failed; no allocation changes were saved."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($accountName="") | ($password="") | (Length($password)>72))
		$reason:="Approval credentials and an operation identifier are required."
		throw(2001; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2016; $reason)
	End if
	$guardHeld:=True
	$approver:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($approver=Null)
		$reason:="Approval credentials are invalid."
		throw(2002; $reason)
	End if
	$status:=$approver.lock()
	If (Not($status.success))
		$reason:="The approver account is busy; try again."
		throw(2003; $reason)
	End if
	$locked.push($approver)
	$status:=$approver.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(2017; $reason)
	End if
	If ((Not($approver.enabled)) | (Not(Verify password hash($password; $approver.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(2004; $reason)
	End if
	$season:=ds.Seasons.get($seasonID)
	If ($season=Null)
		$reason:="The season no longer exists."
		throw(2005; $reason)
	End if
	$status:=$season.lock()
	If (Not($status.success))
		$reason:="The season is being changed; retry after refreshing."
		throw(2006; $reason)
	End if
	$locked.push($season)
	$status:=$season.reload()
	If (Not($status.success))
		$reason:="The season could not be refreshed."
		throw(2018; $reason)
	End if
	$policy:=ds.PolicyVersions.query("operationKey === :1"; $operationKey).first()
	If ($policy#Null)
		$priorConstraintNote:=""
		If ($policy.constraintNote#Null)
			$priorConstraintNote:=$policy.constraintNote
		End if
		If (($policy.seasonID#$seasonID) | ($policy.approverID#$approver.ID) | ($policy.policyName#$preview.policy) | ($policy.sourceKL#$preview.sourceKL) | ($policy.reserveKL#$preview.reserveKL) | (Policy_Constraints($policy)#$preview.constraintKL) | ($priorConstraintNote#$preview.constraintNote))
			$reason:="This operation identifier belongs to a different approval."
			throw(2007; $reason)
		End if
		$result:=New object("ok"; True; "alreadyCommitted"; True; "revision"; $policy.revision; "policyID"; $policy.ID; "message"; "This approval was already recorded.")
	Else
		If (($season.currentRevision=Null) | ($season.currentRevision#$expectedRevision))
			$reason:="The season has changed. Recalculate before approval."
			throw(2008; $reason)
		End if
		$members:=ds.Members.all().orderBy("ID asc")
		For ($i; 0; $members.length-1)
			$member:=$members[$i]
			$status:=$member.lock()
			If (Not($status.success))
				$reason:="A member entitlement is being changed. Recalculate and retry."
				throw(2009; $reason)
			End if
			$locked.push($member)
		End for
		$calculator:=cs.AllocationScenario.new()
		$current:=$calculator.calculate($preview.sourceKL/1000; $preview.reserveKL/1000; $preview.policy; $preview.constraintKL/1000)
		If (Not($current.ok))
			$reason:=$current.message
			throw(2010; $reason)
		End if
		If (($current.constraintKL>0) & (Length(Replace string($preview.constraintNote; " "; ""))=0))
			$reason:="Explain the additional withholding before approval."
			throw(2021; $reason)
		End if
		If ($current.rows.length#$preview.rows.length)
			$reason:="Member entitlements changed. Recalculate before approval."
			throw(2011; $reason)
		End if
		For ($i; 0; $current.rows.length-1)
			$oldRow:=$preview.rows[$i]
			$newRow:=$current.rows[$i]
			If (($oldRow.memberID#$newRow.memberID) | ($oldRow.entitlementKL#$newRow.entitlementKL) | ($oldRow.rank#$newRow.rank) | ($oldRow.allocationKL#$newRow.allocationKL))
				$reason:="Member entitlements changed. Recalculate before approval."
				throw(2012; $reason)
			End if
			$obligations:=Member_Obligations($season.ID; $newRow.memberID)
			If (Not($obligations.ok))
				$reason:=$obligations.message
				throw(2020; $reason)
			End if
			$committedKL:=$obligations.totalKL
			If ($committedKL>$newRow.allocationKL)
				$reason:="The proposed allocation is below existing bookings; resolve their impact first."
				throw(2019; $reason)
			End if
		End for
		ds.startTransaction()
		$transactionOpen:=True
		$policy:=ds.PolicyVersions.new()
		$policy.season:=$season
		$policy.approver:=$approver
		$policy.revision:=$expectedRevision+1
		$policy.operationKey:=$operationKey
		$policy.policyName:=$current.policy
		$policy.sourceKL:=$current.sourceKL
		$policy.reserveKL:=$current.reserveKL
		$policy.constraintKL:=$current.constraintKL
		$policy.constraintNote:=$preview.constraintNote
		$policy.approvedAt:=Timestamp
		$status:=$policy.save()
		If (Not($status.success))
			$reason:="Could not save the policy version."
			throw(2013; $reason)
		End if
		For ($i; 0; $current.rows.length-1)
			$newRow:=$current.rows[$i]
			$member:=ds.Members.get($newRow.memberID)
			$line:=ds.AllocationLines.new()
			$line.policy:=$policy
			$line.member:=$member
			$line.entitlementKL:=$newRow.entitlementKL
			$line.allocatedKL:=$newRow.allocationKL
			$line.priorityRank:=$newRow.rank
			$status:=$line.save()
			If (Not($status.success))
				$reason:="Could not save all allocation snapshots."
				throw(2014; $reason)
			End if
		End for
		$season.currentRevision:=$policy.revision
		$status:=$season.save()
		If (Not($status.success))
			$reason:="The season changed during approval."
			throw(2015; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyCommitted"; False; "revision"; $policy.revision; "policyID"; $policy.ID; "message"; "Policy and member allocation snapshots were approved.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
For ($i; 0; $locked.length-1)
	$lockedEntity:=$locked[$i]
	$lockedEntity.unlock()
End for
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
