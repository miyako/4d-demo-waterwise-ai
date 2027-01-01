#DECLARE($name : Text; $effectiveOn : Date; $rate : Real; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $account : cs.ApproversEntity
var $tariff : cs.TariffsEntity
var $approval : cs.TariffApprovalsEntity
var $status : Object
var $reason : Text
var $guardHeld; $accountLocked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$accountLocked:=False
$transactionOpen:=False
$reason:="The tariff could not be approved."
Try
	If ((Length(Replace string($name; " "; ""))=0) | (Length($name)>80) | ($operationKey="") | (Length($operationKey)>80) | ($accountName="") | ($password="") | (Length($password)>72))
		$reason:="Enter a tariff name and approval credentials."
		throw(3901; $reason)
	End if
	If (($rate<0) | ($rate>90000000) | ($rate#Round($rate; 0)) | ($effectiveOn=!00-00-00!))
		$reason:="Enter a date and a non-negative whole-number rate in cents per ML."
		throw(3902; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(3903; $reason)
	End if
	$guardHeld:=True
	$account:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($account=Null)
		$reason:="Approval credentials are invalid."
		throw(3904; $reason)
	End if
	$status:=$account.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(3905; $reason)
	End if
	$accountLocked:=True
	$status:=$account.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(3906; $reason)
	End if
	If ((Not($account.enabled)) | (Not(Verify password hash($password; $account.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(3907; $reason)
	End if
	$approval:=ds.TariffApprovals.query("operationKey === :1"; $operationKey).first()
	If ($approval#Null)
		$tariff:=$approval.tariff
		If (($tariff=Null) | ($approval.approverID#$account.ID))
			$reason:="This operation identifier belongs to another approval."
			throw(3908; $reason)
		End if
		If (($tariff.tariffName#$name) | ($tariff.effectiveOn#$effectiveOn) | ($tariff.centsPerML#$rate))
			$reason:="This operation identifier belongs to another tariff."
			throw(3909; $reason)
		End if
		$result:=New object("ok"; True; "alreadyApproved"; True; "tariffID"; $tariff.ID; "message"; "This tariff was already approved.")
	Else
		If ($effectiveOn<=Current date)
			$reason:="A new tariff must start after today; existing rates are not changed retroactively."
			throw(3910; $reason)
		End if
		If (ds.Tariffs.query("effectiveOn = :1"; $effectiveOn).length>0)
			$reason:="A tariff already starts on this date."
			throw(3911; $reason)
		End if
		If (ds.Bookings.query("bookingState = :1 and serviceDate >= :2"; "posted"; $effectiveOn).length>0)
			$reason:="A posted delivery exists on or after this date; review it before adding a tariff."
			throw(3912; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$tariff:=ds.Tariffs.new()
		$tariff.tariffName:=$name
		$tariff.effectiveOn:=$effectiveOn
		$tariff.centsPerML:=$rate
		$status:=$tariff.save()
		If (Not($status.success))
			$reason:="The tariff could not be saved."
			throw(3913; $reason)
		End if
		$approval:=ds.TariffApprovals.new()
		$approval.tariff:=$tariff
		$approval.approver:=$account
		$approval.operationKey:=$operationKey
		$approval.approvedAt:=Timestamp
		$status:=$approval.save()
		If (Not($status.success))
			$reason:="The tariff approval audit could not be saved."
			throw(3914; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyApproved"; False; "tariffID"; $tariff.ID; "message"; "The future tariff and approval were recorded.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($accountLocked)
	$account.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
