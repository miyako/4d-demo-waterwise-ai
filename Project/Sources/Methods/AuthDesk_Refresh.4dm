#DECLARE($form : Object)
var $accounts : cs.ApproversSelection
var $account : cs.ApproversEntity
var $state : Text
$form.accounts:=New collection()
$accounts:=ds.Approvers.all().orderBy("accountName asc")
For each ($account; $accounts)
	$state:="Disabled"
	If ($account.enabled)
		$state:="Enabled"
	End if
	$form.accounts.push(New object("accountName"; $account.accountName; "state"; $state))
End for each
$form.events:=ds.ApproverEvents.all().orderBy("ID desc")
