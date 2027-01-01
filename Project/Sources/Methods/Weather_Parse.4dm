#DECLARE($body : Object) -> $result : Object
var $current : Object
$result:=New object("ok"; False; "message"; "The weather service returned an invalid response.")
If (Value type($body.current)=Is object)
	$current:=$body.current
	If ((Value type($current.time)=Is text) & (Value type($current.temperature_2m)=Is real) & (Value type($current.precipitation)=Is real))
		If ((Length($current.time)>=16) & ($current.temperature_2m>=-100) & ($current.temperature_2m<=70) & ($current.precipitation>=0) & ($current.precipitation<=1000))
			$result:=New object("ok"; True; "forecastTime"; $current.time; "temperatureC"; $current.temperature_2m; "precipitationMM"; $current.precipitation)
		End if
	End if
End if
