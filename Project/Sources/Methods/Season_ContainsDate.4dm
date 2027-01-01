#DECLARE($season : cs.SeasonsEntity; $date : Date) -> $valid : Boolean
$valid:=False
If ($season=Null)
	return
End if
If (($season.startsOn=Null) & ($season.endsOn=Null))
	$valid:=True
Else
	If (($season.startsOn#Null) & ($season.endsOn#Null))
		$valid:=($date>=$season.startsOn) & ($date<=$season.endsOn)
	End if
End if
