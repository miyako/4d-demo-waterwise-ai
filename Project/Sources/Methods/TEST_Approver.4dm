#DECLARE -> $report : Object
var $actor; $target : cs.ApproversEntity
var $status; $denied; $short; $created; $repeat; $disabled; $disabledAttempt; $enabled; $otherPassword; $samePassword; $rotated; $oldDenied; $newAccepted : Object
var $form; $row : Object
var $actorName; $targetName; $extraName; $oldPassword; $newPassword; $targetPassword; $key : Text
var $before : Integer
var $disabledVisible : Boolean
$actorName:="account-test-"+Generate UUID
$targetName:="account-target-"+Generate UUID
$extraName:="account-extra-"+Generate UUID
$oldPassword:="old-"+Generate UUID
$newPassword:="new-"+Generate UUID
$targetPassword:="target-"+Generate UUID
$actor:=ds.Approvers.new()
$actor.accountName:=$actorName
$actor.passwordHash:=Generate password hash($oldPassword)
$actor.enabled:=True
$status:=$actor.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable test approver.")
End if
$before:=ds.ApproverEvents.all().length
$key:=Generate UUID
$denied:=Auth_ManageApprover($actorName; "wrong"; $targetName; $targetPassword; "create"; "Test"; Generate UUID)
$short:=Auth_ManageApprover($actorName; $oldPassword; $targetName; "short"; "create"; "Test"; Generate UUID)
$created:=Auth_ManageApprover($actorName; $oldPassword; $targetName; $targetPassword; "create"; "Test"; $key)
$repeat:=Auth_ManageApprover($actorName; $oldPassword; $targetName; $targetPassword; "create"; "Test"; $key)
$disabled:=Auth_ManageApprover($actorName; $oldPassword; $targetName; ""; "disable"; "Test"; Generate UUID)
$form:=New object()
AuthDesk_Refresh($form)
$disabledVisible:=False
For each ($row; $form.accounts)
	If (($row.accountName=$targetName) & ($row.state="Disabled"))
		$disabledVisible:=True
	End if
End for each
$disabledAttempt:=Auth_ManageApprover($targetName; $targetPassword; $extraName; $targetPassword; "create"; "Test"; Generate UUID)
$enabled:=Auth_ManageApprover($actorName; $oldPassword; $targetName; ""; "enable"; "Test"; Generate UUID)
$otherPassword:=Auth_ManageApprover($actorName; $oldPassword; $targetName; $newPassword; "password"; "Test"; Generate UUID)
$samePassword:=Auth_ManageApprover($actorName; $oldPassword; $actorName; $oldPassword; "password"; "Test"; Generate UUID)
$rotated:=Auth_ManageApprover($actorName; $oldPassword; $actorName; $newPassword; "password"; "Test"; Generate UUID)
$oldDenied:=Auth_ManageApprover($actorName; $oldPassword; $extraName; $targetPassword; "create"; "Test"; Generate UUID)
$newAccepted:=Auth_ManageApprover($actorName; $newPassword; $extraName; $targetPassword; "create"; "Test"; Generate UUID)
$target:=ds.Approvers.query("accountName === :1"; $targetName).first()
$report:=New object("unauthorizedRejected"; Not($denied.ok); "shortPasswordRejected"; Not($short.ok); "created"; $created.ok; "duplicateOperationRejected"; Not($repeat.ok); "disabled"; $disabled.ok; "disabledStateVisible"; $disabledVisible; "disabledActorRejected"; Not($disabledAttempt.ok); "reenabled"; $enabled.ok; "otherPasswordChangeRejected"; Not($otherPassword.ok); "samePasswordRejected"; Not($samePassword.ok); "passwordChanged"; $rotated.ok; "oldPasswordRejected"; Not($oldDenied.ok); "newPasswordAccepted"; $newAccepted.ok; "targetEnabled"; False; "auditCount"; (ds.ApproverEvents.all().length=($before+5)))
If ($target#Null)
	$report.targetEnabled:=$target.enabled
End if
$report.allPassed:=$report.unauthorizedRejected & $report.shortPasswordRejected & $report.created & $report.duplicateOperationRejected & $report.disabled & $report.disabledStateVisible & $report.disabledActorRejected & $report.reenabled & $report.otherPasswordChangeRejected & $report.samePasswordRejected & $report.passwordChanged & $report.oldPasswordRejected & $report.newPasswordAccepted & $report.targetEnabled & $report.auditCount
