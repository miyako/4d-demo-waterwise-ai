var $weather : Object
$weather:=Weather_Get()
If ($weather.ok)
	ALERT($weather.message+Char(Carriage return)+"Demonstration location: Shepparton area, Australia."+Char(Carriage return)+"Model time (UTC): "+$weather.forecastTime+Char(Carriage return)+"Temperature: "+String($weather.temperatureC)+" C; precipitation: "+String($weather.precipitationMM)+" mm."+Char(Carriage return)+"Retrieved: "+$weather.retrievedAt+Char(Carriage return)+"Source: Open-Meteo (CC BY 4.0). Context only; not an allocation input.")
Else
	ALERT($weather.message)
End if
