#DECLARE -> $report : Object
var $valid; $invalid; $missing; $badRange : Object
$valid:=Weather_Parse(New object("current"; New object("time"; "2026-03-01T04:00"; "temperature_2m"; 24.5; "precipitation"; 1.2)))
$invalid:=Weather_Parse(New object("current"; New object("time"; "2026-03-01T04:00"; "temperature_2m"; "warm"; "precipitation"; 1)))
$missing:=Weather_Parse(New object())
$badRange:=Weather_Parse(New object("current"; New object("time"; "2026-03-01T04:00"; "temperature_2m"; 24; "precipitation"; -1)))
$report:=New object("validParsed"; ($valid.ok & ($valid.temperatureC=24.5) & ($valid.precipitationMM=1.2)); "wrongTypeRejected"; Not($invalid.ok); "missingRejected"; Not($missing.ok); "badRangeRejected"; Not($badRange.ok))
$report.allPassed:=$report.validParsed & $report.wrongTypeRejected & $report.missingRejected & $report.badRangeRejected
