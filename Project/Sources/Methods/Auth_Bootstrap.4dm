#DECLARE($accountName : Text; $password : Text) -> $result : Object
var $season : cs.SeasonsEntity
var $account : cs.ApproversEntity
var $status : Object
var $hash : Text
var $locked; $transactionOpen; $guardHeld : Boolean
var $reason : Text
$result:=New object("ok"; False; "message"; "")
$locked:=False
$transactionOpen:=False
$guardHeld:=False
$reason:="Could not create the initial approver."
Try
	If ((Length($accountName)<1) | (Length($accountName)>80) | (Length($password)<12) | (Length($password)>72))
		$reason:="Use an account name and a password of 12 to 72 characters."
		throw(2101; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress."
		throw(2102; $reason)
	End if
	$guardHeld:=True
	$season:=ds.Seasons.all().first()
	If ($season=Null)
		$reason:="A season is required before initial setup."
		throw(2103; $reason)
	End if
	$status:=$season.lock()
	If (Not($status.success))
		$reason:="The season is busy. Retry setup."
		throw(2104; $reason)
	End if
	$locked:=True
	If (ds.Approvers.all().length>0)
		$reason:="An approver already exists; initial setup is closed."
		throw(2105; $reason)
	End if
	$hash:=Generate password hash($password)
	If ($hash="")
		$reason:="The password could not be protected."
		throw(2106; $reason)
	End if
	ds.startTransaction()
	$transactionOpen:=True
	$account:=ds.Approvers.new()
	$account.accountName:=$accountName
	$account.passwordHash:=$hash
	$account.enabled:=True
	$status:=$account.save()
	If (Not($status.success))
		$reason:="Could not save the initial approver."
		throw(2107; $reason)
	End if
	ds.validateTransaction()
	$transactionOpen:=False
	$result:=New object("ok"; True; "message"; "Initial approver created.")
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$season.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
