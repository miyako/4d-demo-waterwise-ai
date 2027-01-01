#DECLARE -> $result : Object
var $cache : cs.WeatherCacheEntity
var $request : 4D.HTTPRequest
var $options; $parsed; $status : Object
var $url; $reason : Text
var $guardHeld : Boolean
$url:="https://api.open-meteo.com/v1/forecast?latitude=-36.38&longitude=145.40&current=temperature_2m,precipitation&timezone=UTC"
$result:=New object("ok"; False; "message"; "Weather unavailable.")
$guardHeld:=False
$reason:="Weather unavailable."
Try
	If (Semaphore("WaterwiseWeather"))
		$reason:="A weather update is already in progress."
		throw(2601; $reason)
	End if
	$guardHeld:=True
	$cache:=ds.WeatherCache.all().orderBy("ID desc").first()
	If (($cache#Null) & ($cache.retrievedOn=Current date))
		$result:=New object("ok"; True; "cached"; True; "stale"; False; "forecastTime"; $cache.forecastTime; "temperatureC"; $cache.temperatureC; "precipitationMM"; $cache.precipitationMM; "retrievedAt"; $cache.retrievedAt; "sourceURL"; $cache.sourceURL; "message"; "Today's cached Open-Meteo forecast.")
	Else
		$options:=New object("method"; "GET"; "dataType"; "object"; "timeout"; 8)
		$request:=4D.HTTPRequest.new($url; $options)
		$request.wait()
		If ((Value type($request.response)#Is object) | (Value type($request.response.status)#Is real))
			$reason:="Open-Meteo could not be reached."
			throw(2602; $reason)
		End if
		If ($request.response.status#200)
			$reason:="Open-Meteo returned HTTP "+String($request.response.status)+"."
			throw(2603; $reason)
		End if
		If (Value type($request.response.body)#Is object)
			$reason:="Open-Meteo returned a non-JSON response."
			throw(2604; $reason)
		End if
		$parsed:=Weather_Parse($request.response.body)
		If (Not($parsed.ok))
			$reason:=$parsed.message
			throw(2605; $reason)
		End if
		$cache:=ds.WeatherCache.new()
		$cache.retrievedOn:=Current date
		$cache.retrievedAt:=Timestamp
		$cache.forecastTime:=$parsed.forecastTime
		$cache.temperatureC:=$parsed.temperatureC
		$cache.precipitationMM:=$parsed.precipitationMM
		$cache.sourceURL:=$url
		$status:=$cache.save()
		If (Not($status.success))
			$reason:="The weather forecast could not be cached."
			throw(2606; $reason)
		End if
		$result:=New object("ok"; True; "cached"; False; "stale"; False; "forecastTime"; $cache.forecastTime; "temperatureC"; $cache.temperatureC; "precipitationMM"; $cache.precipitationMM; "retrievedAt"; $cache.retrievedAt; "sourceURL"; $cache.sourceURL; "message"; "Open-Meteo forecast retrieved.")
	End if
Catch
	$cache:=ds.WeatherCache.all().orderBy("ID desc").first()
	If ($cache#Null)
		$result:=New object("ok"; True; "cached"; True; "stale"; True; "forecastTime"; $cache.forecastTime; "temperatureC"; $cache.temperatureC; "precipitationMM"; $cache.precipitationMM; "retrievedAt"; $cache.retrievedAt; "sourceURL"; $cache.sourceURL; "message"; $reason+" Showing older cached data.")
	Else
		$result.message:=$reason
	End if
End try
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseWeather")
End if
