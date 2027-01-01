MESSAGES OFF
var $result; $cached; $report : Object
$result:=Weather_Get()
$cached:=Weather_Get()
$report:=New object("first"; $result; "second"; $cached; "cacheReused"; ($result.ok & $cached.ok & $cached.cached & ($result.retrievedAt=$cached.retrievedAt)))
File("/PACKAGE/weather-report.json").setText(JSON Stringify($report; *))
QUIT 4D
