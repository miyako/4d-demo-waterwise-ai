#DECLARE($kind : Text; $seasonID : Integer; $memberID : Integer; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $account : cs.ApproversEntity
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $policy : cs.PolicyVersionsEntity
var $document : cs.IssuedDocumentsEntity
var $status; $report; $read : Object
var $lines : Collection
var $line; $reason; $issuedAt; $documentCode : Text
var $guardHeld; $accountLocked : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$accountLocked:=False
$reason:="The document could not be issued."
Try
	If ((($kind#"certificate") & ($kind#"statement")) | ($accountName="") | ($password="") | (Length($password)>72) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Choose a member document and provide an approver and operation identifier."
		throw(3801; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(3802; $reason)
	End if
	$guardHeld:=True
	$account:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($account=Null)
		$reason:="Approval credentials are invalid."
		throw(3803; $reason)
	End if
	$status:=$account.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(3804; $reason)
	End if
	$accountLocked:=True
	$status:=$account.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(3805; $reason)
	End if
	If ((Not($account.enabled)) | (Not(Verify password hash($password; $account.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(3806; $reason)
	End if
	$document:=ds.IssuedDocuments.query("operationKey === :1"; $operationKey).first()
	If ($document#Null)
		If (($document.documentKind#$kind) | ($document.seasonID#$seasonID) | ($document.memberID#$memberID) | ($document.approverID#$account.ID))
			$reason:="This operation identifier belongs to another document."
			throw(3807; $reason)
		End if
		$read:=Document_Read($document.ID)
		If (Not($read.ok))
			$reason:=$read.message
			throw(3808; $reason)
		End if
		$result:=New object("ok"; True; "alreadyIssued"; True; "documentID"; $document.ID; "documentCode"; $document.documentCode; "report"; $read.report; "message"; "This document was already issued.")
	Else
		$season:=ds.Seasons.get($seasonID)
		$member:=ds.Members.get($memberID)
		If (($season=Null) | ($member=Null))
			$reason:="The season or member no longer exists."
			throw(3809; $reason)
		End if
		$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
		If ($policy=Null)
			$reason:="Approve an allocation before issuing a document."
			throw(3810; $reason)
		End if
		$report:=Report_BuildCore($kind; $seasonID; $memberID)
		If (Not($report.ok))
			$reason:=$report.message
			throw(3811; $reason)
		End if
		$documentCode:="WW-"+Generate UUID
		$issuedAt:=Timestamp
		$lines:=New collection("Document: "+$documentCode; "Issued: "+$issuedAt+"  |  Approver: "+$account.accountName; "")
		For each ($line; $report.lines)
			$lines.push($line)
		End for each
		$report.lines:=$lines
		$report.generatedAt:=$issuedAt
		$report.sourceLabel:="Issued snapshot"
		$document:=ds.IssuedDocuments.new()
		$document.season:=$season
		$document.member:=$member
		$document.policy:=$policy
		$document.approver:=$account
		$document.documentCode:=$documentCode
		$document.documentKind:=$kind
		$document.snapshot:=JSON Stringify($report)
		$document.issuedAt:=$issuedAt
		$document.operationKey:=$operationKey
		$status:=$document.save()
		If (Not($status.success))
			$reason:="The document snapshot could not be saved."
			throw(3812; $reason)
		End if
		$result:=New object("ok"; True; "alreadyIssued"; False; "documentID"; $document.ID; "documentCode"; $documentCode; "report"; $report; "message"; "Document issued and its content snapshot retained.")
	End if
Catch
	$result.message:=$reason
End try
If ($accountLocked)
	$account.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
