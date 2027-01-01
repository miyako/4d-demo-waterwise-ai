#DECLARE($readingID : Integer; $expectedStorage : Real; $newStorage : Real; $operatorName : Text; $changeReason : Text; $operationKey : Text) -> $result : Object
var $reading : cs.ReservoirReadingsEntity
var $correction : cs.ReservoirReadingCorrectionsEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "alreadySaved"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The reservoir reading could not be corrected."
Try
	If (($readingID<=0) | ($newStorage<0) | ($newStorage>90000000) | ($newStorage#Round($newStorage; 0)) | (Length(Replace string($operatorName; " "; ""))=0) | (Length($operatorName)>80) | (Length(Replace string($changeReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter non-negative whole-kL storage, an operator and a reason."
		throw(4901; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4902; $reason)
	End if
	$guardHeld:=True
	$correction:=ds.ReservoirReadingCorrections.query("operationKey === :1"; $operationKey).first()
	If ($correction#Null)
		If (($correction.readingID#$readingID) | ($correction.previousStorageKL#$expectedStorage) | ($correction.newStorageKL#$newStorage) | ($correction.operatorName#$operatorName) | ($correction.changeReason#$changeReason))
			$reason:="This operation identifier belongs to another correction."
			throw(4903; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This correction was already saved.")
	Else
		$reading:=ds.ReservoirReadings.get($readingID)
		If ($reading=Null)
			$reason:="The reading no longer exists."
			throw(4904; $reason)
		End if
		$status:=$reading.lock()
		If (Not($status.success))
			$reason:="The reading is busy."
			throw(4905; $reason)
		End if
		$locked:=True
		$status:=$reading.reload()
		If (Not($status.success))
			$reason:="The reading could not be refreshed."
			throw(4906; $reason)
		End if
		If ($reading.storageKL#$expectedStorage)
			$reason:="The reading changed. Refresh before correcting."
			throw(4907; $reason)
		End if
		If ($newStorage=$expectedStorage)
			$reason:="Enter a change before correcting."
			throw(4908; $reason)
		End if
		If ($reading.reservoir=Null)
			$reason:="The reservoir no longer exists."
			throw(4909; $reason)
		End if
		If ($newStorage>$reading.reservoir.capacityKL)
			$reason:="Storage cannot exceed the registered reservoir capacity."
			throw(4910; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$reading.storageKL:=$newStorage
		$status:=$reading.save()
		If (Not($status.success))
			$reason:="The reading could not be saved."
			throw(4911; $reason)
		End if
		$correction:=ds.ReservoirReadingCorrections.new()
		$correction.reading:=$reading
		$correction.previousStorageKL:=$expectedStorage
		$correction.newStorageKL:=$newStorage
		$correction.operatorName:=$operatorName
		$correction.changeReason:=$changeReason
		$correction.operationKey:=$operationKey
		$correction.changedAt:=Timestamp
		$status:=$correction.save()
		If (Not($status.success))
			$reason:="The correction history could not be saved."
			throw(4912; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Reading corrected; previous storage was retained. Supply is unchanged.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$reading.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
