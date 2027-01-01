#DECLARE($name : Text; $startsOn : Date; $endsOn : Date; $sourceML : Real; $reserveML : Real; $accountName : Text; $password : Text; $operationKey : Text) -> $result : Object
var $season : cs.SeasonsEntity
var $registration : cs.SeasonRegistrationsEntity
var $approver : cs.ApproversEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "alreadyRecorded"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The season could not be registered."
Try
	If ((Length(Replace string($name; " "; ""))=0) | (Length($name)>80) | ($startsOn=!00/00/00!) | ($endsOn=!00/00/00!) | ($endsOn<$startsOn) | ($sourceML<0) | ($sourceML>90000) | ($reserveML<0) | ($reserveML>$sourceML) | (Abs(($sourceML*1000)-Round($sourceML*1000; 0))>0.00001) | (Abs(($reserveML*1000)-Round($reserveML*1000; 0))>0.00001) | ($accountName="") | ($password="") | (Length($password)>72) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a season name, inclusive dates, valid supply and reserve, and approver credentials."
		throw(4701; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4702; $reason)
	End if
	$guardHeld:=True
	$approver:=ds.Approvers.query("accountName === :1"; $accountName).first()
	If ($approver=Null)
		$reason:="Approval credentials are invalid."
		throw(4703; $reason)
	End if
	$status:=$approver.lock()
	If (Not($status.success))
		$reason:="The approver account is busy."
		throw(4704; $reason)
	End if
	$locked:=True
	$status:=$approver.reload()
	If (Not($status.success))
		$reason:="The approver account could not be refreshed."
		throw(4705; $reason)
	End if
	If ((Not($approver.enabled)) | (Not(Verify password hash($password; $approver.passwordHash))))
		$reason:="Approval credentials are invalid."
		throw(4706; $reason)
	End if
	$registration:=ds.SeasonRegistrations.query("operationKey === :1"; $operationKey).first()
	If ($registration#Null)
		$season:=$registration.season
		If (($registration.approverID#$approver.ID) | ($season.seasonName#$name) | ($season.startsOn#$startsOn) | ($season.endsOn#$endsOn) | ($season.supplyML#$sourceML) | ($season.reserveML#$reserveML))
			$reason:="This operation identifier belongs to another season registration."
			throw(4707; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "seasonID"; $season.ID; "message"; "This season was already registered.")
	Else
		If (ds.Seasons.query("seasonName === :1"; $name).length>0)
			$reason:="A season with this name already exists."
			throw(4708; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$season:=ds.Seasons.new()
		$season.seasonName:=$name
		$season.startsOn:=$startsOn
		$season.endsOn:=$endsOn
		$season.supplyML:=$sourceML
		$season.reserveML:=$reserveML
		$season.currentRevision:=0
		$status:=$season.save()
		If (Not($status.success))
			$reason:="The season could not be saved."
			throw(4709; $reason)
		End if
		$registration:=ds.SeasonRegistrations.new()
		$registration.season:=$season
		$registration.approver:=$approver
		$registration.operationKey:=$operationKey
		$registration.registeredAt:=Timestamp
		$status:=$registration.save()
		If (Not($status.success))
			$reason:="The season registration could not be recorded."
			throw(4710; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyRecorded"; False; "seasonID"; $season.ID; "message"; "Season registered. Approve an allocation before booking.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$approver.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
