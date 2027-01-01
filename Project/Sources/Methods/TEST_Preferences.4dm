#DECLARE -> $report : Object
var $file : 4D.File
var $missing; $saved; $readBack; $invalid; $corrupt : Object
$file:=Folder(fk database folder).file("preferences-test-"+Generate UUID+".json")
$missing:=Preferences_Read($file)
$saved:=Preferences_Write($file; "dark")
$readBack:=Preferences_Read($file)
$invalid:=Preferences_Write($file; "unknown")
$file.setText("{broken")
$corrupt:=Preferences_Read($file)
$file.delete()
$report:=New object("missingDefaultsToSystem"; ($missing.ok & ($missing.scheme="inherited")); "saved"; $saved.ok; "persisted"; ($readBack.ok & ($readBack.scheme="dark")); "invalidRejected"; Not($invalid.ok); "corruptReported"; Not($corrupt.ok))
$report.allPassed:=$report.missingDefaultsToSystem & $report.saved & $report.persisted & $report.invalidRejected & $report.corruptReported
