#DECLARE($measurementID : Integer; $expectedInflow : Real; $expectedOutflow : Real; $newInflow : Real; $newOutflow : Real; $operatorName : Text; $changeReason : Text; $operationKey : Text) -> $result : Object
var $measurement : cs.ChannelMeasurementsEntity
var $correction : cs.ChannelMeasurementCorrectionsEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "alreadySaved"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The measurement could not be corrected."
Try
	If (($measurementID<=0) | (Not(Channel_ValidVolumes($newInflow; $newOutflow))) | (Length(Replace string($operatorName; " "; ""))=0) | (Length($operatorName)>80) | (Length(Replace string($changeReason; " "; ""))=0) | ($operationKey="") | (Length($operationKey)>80))
		$reason:="Enter non-negative whole-kL readings, an operator and a reason."
		throw(4301; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(4302; $reason)
	End if
	$guardHeld:=True
	$correction:=ds.ChannelMeasurementCorrections.query("operationKey === :1"; $operationKey).first()
	If ($correction#Null)
		If (($correction.measurementID#$measurementID) | ($correction.previousInflowKL#$expectedInflow) | ($correction.previousOutflowKL#$expectedOutflow) | ($correction.newInflowKL#$newInflow) | ($correction.newOutflowKL#$newOutflow) | ($correction.operatorName#$operatorName) | ($correction.changeReason#$changeReason))
			$reason:="This operation identifier belongs to another correction."
			throw(4303; $reason)
		End if
		$result:=New object("ok"; True; "alreadySaved"; True; "message"; "This correction was already saved.")
	Else
		$measurement:=ds.ChannelMeasurements.get($measurementID)
		If ($measurement=Null)
			$reason:="The measurement no longer exists."
			throw(4304; $reason)
		End if
		$status:=$measurement.lock()
		If (Not($status.success))
			$reason:="The measurement is busy."
			throw(4305; $reason)
		End if
		$locked:=True
		$status:=$measurement.reload()
		If (Not($status.success))
			$reason:="The measurement could not be refreshed."
			throw(4306; $reason)
		End if
		If (($measurement.inflowKL#$expectedInflow) | ($measurement.outflowKL#$expectedOutflow))
			$reason:="The measurement changed. Refresh before correcting."
			throw(4307; $reason)
		End if
		If (($newInflow=$expectedInflow) & ($newOutflow=$expectedOutflow))
			$reason:="Enter a change before correcting."
			throw(4308; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$measurement.inflowKL:=$newInflow
		$measurement.outflowKL:=$newOutflow
		$status:=$measurement.save()
		If (Not($status.success))
			$reason:="The measurement could not be saved."
			throw(4309; $reason)
		End if
		$correction:=ds.ChannelMeasurementCorrections.new()
		$correction.measurement:=$measurement
		$correction.previousInflowKL:=$expectedInflow
		$correction.previousOutflowKL:=$expectedOutflow
		$correction.newInflowKL:=$newInflow
		$correction.newOutflowKL:=$newOutflow
		$correction.operatorName:=$operatorName
		$correction.changeReason:=$changeReason
		$correction.operationKey:=$operationKey
		$correction.changedAt:=Timestamp
		$status:=$correction.save()
		If (Not($status.success))
			$reason:="The correction history could not be saved."
			throw(4310; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadySaved"; False; "message"; "Measurement corrected; previous values were retained.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$measurement.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
