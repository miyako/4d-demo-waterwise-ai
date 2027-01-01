#DECLARE($code : Text; $name : Text; $capacityKL : Real; $operationKey : Text) -> $result : Object
var $reservoir : cs.ReservoirsEntity
var $status : Object
var $reason : Text
var $guardHeld : Boolean
$result:=New object("ok"; False; "alreadyRecorded"; False; "message"; "")
$guardHeld:=False
$reason:="The reservoir could not be registered."
Try
	If ((Length(Replace string($code; " "; ""))=0) | (Length($code)>30) | (Length(Replace string($name; " "; ""))=0) | (Length($name)>120) | ($capacityKL<=0) | ($capacityKL>90000000) | ($capacityKL#Round($capacityKL; 0)) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a code, name and positive whole-kL capacity."
		throw(4501; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4502; $reason)
	End if
	$guardHeld:=True
	$reservoir:=ds.Reservoirs.query("operationKey === :1"; $operationKey).first()
	If ($reservoir#Null)
		If (($reservoir.reservoirCode#$code) | ($reservoir.reservoirName#$name) | ($reservoir.capacityKL#$capacityKL))
			$reason:="This operation identifier belongs to another reservoir."
			throw(4503; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "reservoirID"; $reservoir.ID; "message"; "This reservoir was already registered.")
	Else
		$reservoir:=ds.Reservoirs.new()
		$reservoir.reservoirCode:=$code
		$reservoir.reservoirName:=$name
		$reservoir.capacityKL:=$capacityKL
		$reservoir.operationKey:=$operationKey
		$status:=$reservoir.save()
		If (Not($status.success))
			$reason:="The reservoir could not be saved; its code may already exist."
			throw(4504; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; False; "reservoirID"; $reservoir.ID; "message"; "Reservoir registered.")
	End if
Catch
	$result.message:=$reason
End try
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
