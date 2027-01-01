#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $measurement; $measurement2 : cs.ChannelMeasurementsEntity
var $first; $repeat; $mismatch; $duplicate; $invalid; $second; $usage; $badRange; $status : Object
var $row; $channelRow; $emptyRow : Object
var $key; $channelCode : Text
var $day : Date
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
$report.correctLatestDeliveryAndBalance:=False
If ($channelRow#Null)
	$report.correctLatestDeliveryAndBalance:=($channelRow.deliveredKL=800) & ($channelRow.measuredDays=2) & ($channelRow.periodDays=2) & ($channelRow.inflowKL=1800) & ($channelRow.outflowKL=1850) & ($channelRow.differenceKL=-50)
End if
If ($emptyRow#Null)
	$report.missingMeasurementExplicit:=($emptyRow.measurementText="No channel measurements.") & ($emptyRow.inflowKL=Null) & ($emptyRow.outflowKL=Null) & ($emptyRow.differenceKL=Null)
End if
$measurement:=ds.ChannelMeasurements.get($first.measurementID)
$measurement2:=ds.ChannelMeasurements.get($second.measurementID)
$status:=$measurement.drop()
$cleanupOK:=$status.success
$status:=$measurement2.drop()
$cleanupOK:=$cleanupOK & $status.success
$report.fixtureRemoved:=$cleanupOK
$report.allPassed:=$report.invalidRejected & $report.idempotent & $report.keyMismatchRejected & $report.duplicateDayRejected & $report.badRangeRejected & $report.channelFound & $report.missingMeasurementExplicit & $report.correctLatestDeliveryAndBalance & $report.fixtureRemoved
