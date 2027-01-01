#DECLARE -> $report : Object
var $season : cs.SeasonsEntity
var $reading : cs.ReservoirReadingsEntity
var $code; $registerKey; $readingKey : Text
var $beforeRevision; $beforeSupply : Real
var $registered; $registerRetry; $registerMismatch; $duplicateCode; $badCapacity; $first; $retry; $mismatch; $tooMuch; $negative; $missingObserver; $unknown; $second : Object
$season:=ds.Seasons.all().first()
$beforeRevision:=$season.currentRevision
$beforeSupply:=$season.supplyML
$code:="TEST-"+Substring(Generate UUID; 1; 20)
$registerKey:=Generate UUID
$readingKey:=Generate UUID
$badCapacity:=Reservoir_Register("BAD"; "Bad"; 0; Generate UUID)
$registered:=Reservoir_Register($code; "Test reservoir"; 1000; $registerKey)
$registerRetry:=Reservoir_Register($code; "Test reservoir"; 1000; $registerKey)
$registerMismatch:=Reservoir_Register($code; "Changed"; 1000; $registerKey)
$duplicateCode:=Reservoir_Register($code; "Duplicate"; 1000; Generate UUID)
$first:=Reservoir_RecordReading($code; Current date; 800; "Operator"; "Gauge reading"; $readingKey)
$retry:=Reservoir_RecordReading($code; Current date; 800; "Operator"; "Gauge reading"; $readingKey)
$mismatch:=Reservoir_RecordReading($code; Current date; 801; "Operator"; "Gauge reading"; $readingKey)
$tooMuch:=Reservoir_RecordReading($code; Current date; 1001; "Operator"; ""; Generate UUID)
$negative:=Reservoir_RecordReading($code; Current date; -1; "Operator"; ""; Generate UUID)
$missingObserver:=Reservoir_RecordReading($code; Current date; 500; ""; ""; Generate UUID)
$unknown:=Reservoir_RecordReading("missing-reservoir"; Current date; 500; "Operator"; ""; Generate UUID)
$second:=Reservoir_RecordReading($code; Current date; 790; "Operator"; "Later observation"; Generate UUID)
$reading:=ds.ReservoirReadings.query("operationKey === :1"; $readingKey).first()
$report:=New object("registered"; $registered.ok; "registrationRetry"; ($registerRetry.ok & $registerRetry.alreadyRecorded); "registrationMismatchRejected"; Not($registerMismatch.ok); "duplicateCodeRejected"; Not($duplicateCode.ok); "invalidCapacityRejected"; Not($badCapacity.ok); "readingRecorded"; $first.ok; "readingRetry"; ($retry.ok & $retry.alreadyRecorded); "readingMismatchRejected"; Not($mismatch.ok); "invalidReadingsRejected"; (Not($tooMuch.ok) & Not($negative.ok) & Not($missingObserver.ok) & Not($unknown.ok)); "sameDayHistoryAllowed"; $second.ok; "readingLinked"; False; "policyUnchanged"; False)
If ($reading#Null)
	$report.readingLinked:=($reading.reservoir.reservoirCode=$code) & ($reading.storageKL=800) & ($reading.observer="Operator")
End if
$season:=ds.Seasons.get($season.ID)
$report.policyUnchanged:=($season.currentRevision=$beforeRevision) & ($season.supplyML=$beforeSupply)
$report.allPassed:=$report.registered & $report.registrationRetry & $report.registrationMismatchRejected & $report.duplicateCodeRejected & $report.invalidCapacityRejected & $report.readingRecorded & $report.readingRetry & $report.readingMismatchRejected & $report.invalidReadingsRejected & $report.sameDayHistoryAllowed & $report.readingLinked & $report.policyUnchanged
