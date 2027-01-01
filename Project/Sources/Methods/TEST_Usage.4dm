#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $measurement; $measurement2 : cs.ChannelMeasurementsEntity
var $correction : cs.ChannelMeasurementCorrectionsEntity
var $first; $repeat; $mismatch; $duplicate; $invalid; $second; $usage; $badRange; $status : Object
var $corrected; $retryCorrection; $mismatchCorrection; $staleCorrection; $invalidCorrection; $retryOriginal : Object
var $missingReason; $missingOperator; $noChange; $retained; $retainedFirst; $retainedSecond; $retainedRetry : Object
var $row; $channelRow; $emptyRow : Object
var $key; $channelCode; $correctionKey : Text
var $day : Date
var $retainedDay : Date
var $cleanupOK : Boolean
$booking:=ds.Bookings.get($bookingID)
$channelCode:=$booking.point.channel.channelCode
$day:=$booking.serviceDate
$key:=Generate UUID
$invalid:=Channel_RecordMeasurement($channelCode; $day; -1; 0; "Operator"; "Test"; Generate UUID)
$first:=Channel_RecordMeasurement($channelCode; $day; 1000; 900; "Operator"; "Test day one"; $key)
If (Not($first.ok))
	return New object("allPassed"; False; "error"; "First channel measurement failed: "+$first.message)
End if
$repeat:=Channel_RecordMeasurement($channelCode; $day; 1000; 900; "Operator"; "Test day one"; $key)
$mismatch:=Channel_RecordMeasurement($channelCode; $day; 1000; 901; "Operator"; "Test day one"; $key)
$duplicate:=Channel_RecordMeasurement($channelCode; $day; 1000; 900; "Operator"; "Duplicate"; Generate UUID)
$second:=Channel_RecordMeasurement($channelCode; $day+1; 800; 950; "Operator"; "Test day two"; Generate UUID)
If (Not($second.ok))
	return New object("allPassed"; False; "error"; "Second channel measurement failed: "+$second.message)
End if
$correctionKey:=Generate UUID
$invalidCorrection:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; -1; 910; "Operator"; "Correction"; Generate UUID)
$missingReason:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1100; 910; "Operator"; ""; Generate UUID)
$missingOperator:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1100; 910; ""; "Correction"; Generate UUID)
$noChange:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1000; 900; "Operator"; "Correction"; Generate UUID)
$corrected:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1100; 910; "Operator"; "Correction"; $correctionKey)
$retryCorrection:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1100; 910; "Operator"; "Correction"; $correctionKey)
$mismatchCorrection:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1100; 911; "Operator"; "Correction"; $correctionKey)
$staleCorrection:=Channel_CorrectMeasurement($first.measurementID; 1000; 900; 1200; 910; "Operator"; "Correction"; Generate UUID)
$retryOriginal:=Channel_RecordMeasurement($channelCode; $day; 1000; 900; "Operator"; "Test day one"; $key)
$usage:=Usage_Build($booking.seasonID; $day; $day+1)
$badRange:=Usage_Build($booking.seasonID; $day+1; $day)
If (Not($usage.ok))
	return New object("allPassed"; False; "error"; "Water-use report failed: "+$usage.message)
End if
$channelRow:=Null
$emptyRow:=Null
For each ($row; $usage.rows)
	If ($row.channelCode=$channelCode)
		$channelRow:=$row
	Else
		If ($row.measuredDays=0)
			$emptyRow:=$row
		End if
	End if
End for each
$report:=New object("invalidRejected"; Not($invalid.ok); "idempotent"; ($repeat.ok & $repeat.alreadyRecorded); "keyMismatchRejected"; Not($mismatch.ok); "duplicateDayRejected"; Not($duplicate.ok); "badRangeRejected"; Not($badRange.ok); "channelFound"; ($channelRow#Null); "missingMeasurementExplicit"; ($emptyRow#Null))
$report.correctionSaved:=$corrected.ok
$report.invalidCorrectionRejected:=Not($invalidCorrection.ok)
$report.correctionDetailsRequired:=(Not($missingReason.ok) & Not($missingOperator.ok) & Not($noChange.ok))
$report.correctionRetry:=($retryCorrection.ok & $retryCorrection.alreadySaved)
$report.correctionKeyMismatchRejected:=Not($mismatchCorrection.ok)
$report.staleCorrectionRejected:=Not($staleCorrection.ok)
$report.originalRetryAfterCorrection:=($retryOriginal.ok & $retryOriginal.alreadyRecorded)
$correction:=ds.ChannelMeasurementCorrections.query("operationKey === :1"; $correctionKey).first()
$report.correctionHistoryRetained:=False
If ($correction#Null)
	$report.correctionHistoryRetained:=($correction.previousInflowKL=1000) & ($correction.previousOutflowKL=900) & ($correction.newInflowKL=1100) & ($correction.newOutflowKL=910) & ($correction.changeReason="Correction") & ($correction.operatorName="Operator")
End if
$report.correctLatestDeliveryAndBalance:=False
If ($channelRow#Null)
	$report.correctLatestDeliveryAndBalance:=($channelRow.deliveredKL=800) & ($channelRow.measuredDays=2) & ($channelRow.periodDays=2) & ($channelRow.inflowKL=1900) & ($channelRow.outflowKL=1860) & ($channelRow.differenceKL=40)
End if
If ($emptyRow#Null)
	$report.missingMeasurementExplicit:=($emptyRow.measurementText="No channel measurements.") & ($emptyRow.inflowKL=Null) & ($emptyRow.outflowKL=Null) & ($emptyRow.differenceKL=Null)
End if
$measurement:=ds.ChannelMeasurements.get($first.measurementID)
$measurement2:=ds.ChannelMeasurements.get($second.measurementID)
$cleanupOK:=False
If ($correction#Null)
	$status:=$correction.drop()
	$cleanupOK:=$status.success
End if
$status:=$measurement.drop()
$cleanupOK:=$cleanupOK & $status.success
$status:=$measurement2.drop()
$cleanupOK:=$cleanupOK & $status.success
$report.fixtureRemoved:=$cleanupOK
$retainedDay:=!2040/01/01!
While (ds.ChannelMeasurements.query("channelID = :1 and observedOn = :2"; $booking.point.channelID; $retainedDay).length>0)
	$retainedDay:=$retainedDay+1
End while
$key:=Generate UUID
$retained:=Channel_RecordMeasurement($channelCode; $retainedDay; 50; 40; "Operator"; "Persistence fixture"; $key)
$report.multipleCorrectionsRetained:=False
If ($retained.ok)
	$retainedFirst:=Channel_CorrectMeasurement($retained.measurementID; 50; 40; 60; 45; "Operator"; "First correction"; Generate UUID)
	$retainedSecond:=Channel_CorrectMeasurement($retained.measurementID; 60; 45; 70; 48; "Operator"; "Second correction"; Generate UUID)
	$retainedRetry:=Channel_RecordMeasurement($channelCode; $retainedDay; 50; 40; "Operator"; "Persistence fixture"; $key)
	$report.multipleCorrectionsRetained:=$retainedFirst.ok & $retainedSecond.ok & $retainedRetry.ok & $retainedRetry.alreadyRecorded & (ds.ChannelMeasurementCorrections.query("measurementID = :1"; $retained.measurementID).length=2)
End if
$report.allPassed:=$report.invalidRejected & $report.idempotent & $report.keyMismatchRejected & $report.duplicateDayRejected & $report.badRangeRejected & $report.channelFound & $report.missingMeasurementExplicit & $report.correctLatestDeliveryAndBalance & $report.fixtureRemoved & $report.correctionSaved & $report.invalidCorrectionRejected & $report.correctionDetailsRequired & $report.correctionRetry & $report.correctionKeyMismatchRejected & $report.staleCorrectionRejected & $report.originalRetryAfterCorrection & $report.correctionHistoryRetained & $report.multipleCorrectionsRetained
