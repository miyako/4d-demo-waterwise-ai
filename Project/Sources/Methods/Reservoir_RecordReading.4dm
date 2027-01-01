#DECLARE($code : Text; $observedOn : Date; $storageKL : Real; $observer : Text; $note : Text; $operationKey : Text) -> $result : Object
var $reservoir : cs.ReservoirsEntity
var $reading : cs.ReservoirReadingsEntity
var $firstCorrection : cs.ReservoirReadingCorrectionsEntity
var $originalStorage : Real
var $status : Object
var $reason : Text
var $guardHeld; $locked : Boolean
$result:=New object("ok"; False; "alreadyRecorded"; False; "message"; "")
$guardHeld:=False
$locked:=False
$reason:="The reservoir reading could not be recorded."
Try
	If ((Length(Replace string($code; " "; ""))=0) | (Length($code)>30) | ($observedOn=!00/00/00!) | ($storageKL<0) | ($storageKL>90000000) | ($storageKL#Round($storageKL; 0)) | (Length(Replace string($observer; " "; ""))=0) | (Length($observer)>80) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter a reservoir, date, observer and non-negative whole-kL storage."
		throw(4601; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4602; $reason)
	End if
	$guardHeld:=True
	$reading:=ds.ReservoirReadings.query("operationKey === :1"; $operationKey).first()
	If ($reading#Null)
		$originalStorage:=$reading.storageKL
		$firstCorrection:=ds.ReservoirReadingCorrections.query("readingID = :1 order by ID asc"; $reading.ID).first()
		If ($firstCorrection#Null)
			$originalStorage:=$firstCorrection.previousStorageKL
		End if
		If (($reading.reservoir.reservoirCode#$code) | ($reading.observedOn#$observedOn) | ($originalStorage#$storageKL) | ($reading.observer#$observer) | ($reading.readingNote#$note))
			$reason:="This operation identifier belongs to another reading."
			throw(4603; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "readingID"; $reading.ID; "message"; "This reading was already recorded.")
	Else
		$reservoir:=ds.Reservoirs.query("reservoirCode === :1"; $code).first()
		If ($reservoir=Null)
			$reason:="The reservoir was not found."
			throw(4604; $reason)
		End if
		$status:=$reservoir.lock()
		If (Not($status.success))
			$reason:="The reservoir is busy."
			throw(4605; $reason)
		End if
		$locked:=True
		$status:=$reservoir.reload()
		If (Not($status.success))
			$reason:="The reservoir could not be refreshed."
			throw(4606; $reason)
		End if
		If ($storageKL>$reservoir.capacityKL)
			$reason:="Storage cannot exceed the registered reservoir capacity."
			throw(4607; $reason)
		End if
		$reading:=ds.ReservoirReadings.new()
		$reading.reservoir:=$reservoir
		$reading.observedOn:=$observedOn
		$reading.storageKL:=$storageKL
		$reading.observer:=$observer
		$reading.readingNote:=$note
		$reading.operationKey:=$operationKey
		$reading.recordedAt:=Timestamp
		$status:=$reading.save()
		If (Not($status.success))
			$reason:="The reservoir reading could not be saved."
			throw(4608; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; False; "readingID"; $reading.ID; "message"; "Reservoir reading recorded. It does not change supply or allocation.")
	End if
Catch
	$result.message:=$reason
End try
If ($locked)
	$reservoir.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
