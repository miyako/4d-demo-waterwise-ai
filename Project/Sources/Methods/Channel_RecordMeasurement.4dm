#DECLARE($channelCode : Text; $observedOn : Date; $inflowKL : Real; $outflowKL : Real; $observer : Text; $note : Text; $operationKey : Text) -> $result : Object
var $channel : cs.ChannelsEntity
var $measurement : cs.ChannelMeasurementsEntity
var $firstCorrection : cs.ChannelMeasurementCorrectionsEntity
var $originalInflow; $originalOutflow : Real
var $status : Object
var $reason : Text
var $guardHeld; $locked : Boolean
$result:=New object("ok"; False; "alreadyRecorded"; False; "message"; "")
$guardHeld:=False
$locked:=False
$reason:="The channel measurement could not be saved."
Try
	If (($observedOn=!00/00/00!) | (Length(Replace string($channelCode; " "; ""))=0) | (Length($channelCode)>30) | (Length(Replace string($observer; " "; ""))=0) | (Length($observer)>80) | ($operationKey="") | (Length($operationKey)>80) | (Not(Channel_ValidVolumes($inflowKL; $outflowKL))))
		$reason:="Enter a channel, date, observer and non-negative whole-kL measurements."
		throw(3601; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(3602; $reason)
	End if
	$guardHeld:=True
	$measurement:=ds.ChannelMeasurements.query("operationKey === :1"; $operationKey).first()
	If ($measurement#Null)
		$originalInflow:=$measurement.inflowKL
		$originalOutflow:=$measurement.outflowKL
		$firstCorrection:=ds.ChannelMeasurementCorrections.query("measurementID = :1 order by ID asc"; $measurement.ID).first()
		If ($firstCorrection#Null)
			$originalInflow:=$firstCorrection.previousInflowKL
			$originalOutflow:=$firstCorrection.previousOutflowKL
		End if
		If (($measurement.channel.channelCode#$channelCode) | ($measurement.observedOn#$observedOn) | ($originalInflow#$inflowKL) | ($originalOutflow#$outflowKL) | ($measurement.observer#$observer) | ($measurement.measurementNote#$note))
			$reason:="This operation identifier belongs to another measurement."
			throw(3603; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "measurementID"; $measurement.ID; "message"; "This measurement was already recorded.")
	Else
		$channel:=ds.Channels.query("channelCode === :1"; $channelCode).first()
		If ($channel=Null)
			$reason:="The channel was not found."
			throw(3604; $reason)
		End if
		$status:=$channel.lock()
		If (Not($status.success))
			$reason:="The channel is busy."
			throw(3605; $reason)
		End if
		$locked:=True
		$status:=$channel.reload()
		If (Not($status.success))
			$reason:="The channel could not be refreshed."
			throw(3606; $reason)
		End if
		If (ds.ChannelMeasurements.query("channelID = :1 and observedOn = :2"; $channel.ID; $observedOn).length>0)
			$reason:="A measurement already exists for that channel and date."
			throw(3607; $reason)
		End if
		$measurement:=ds.ChannelMeasurements.new()
		$measurement.channel:=$channel
		$measurement.observedOn:=$observedOn
		$measurement.inflowKL:=$inflowKL
		$measurement.outflowKL:=$outflowKL
		$measurement.observer:=$observer
		$measurement.measurementNote:=$note
		$measurement.operationKey:=$operationKey
		$measurement.recordedAt:=Timestamp
		$status:=$measurement.save()
		If (Not($status.success))
			$reason:="The measurement could not be saved."
			throw(3608; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; False; "measurementID"; $measurement.ID; "message"; "Channel measurement recorded.")
	End if
Catch
	$result.message:=$reason
End try
If ($locked)
	$channel.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
