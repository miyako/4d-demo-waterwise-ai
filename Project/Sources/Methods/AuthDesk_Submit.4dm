#DECLARE($form : Object; $action : Text)
var $result : Object
If ((($action="create") | ($action="password")) & ($form.newPassword#$form.confirmPassword))
	$form.password:=""
	$form.newPassword:=""
	$form.confirmPassword:=""
	ALERT("The new passwords do not match.")
	return
End if
$result:=Auth_ManageApprover($form.actorName; $form.password; $form.targetName; $form.newPassword; $action; $form.reason; $form.operationKey)
$form.password:=""
$form.newPassword:=""
$form.confirmPassword:=""
If ($result.ok)
	$form.notice:=$result.message
	$form.operationKey:=Generate UUID
	AuthDesk_Refresh($form)
Else
	ALERT($result.message)
End if
