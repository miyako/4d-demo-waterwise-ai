#DECLARE($startsOn : Date; $endsOn : Date; $terms : Text) -> $valid : Boolean
$valid:=($startsOn#!00/00/00!) & ($endsOn#!00/00/00!) & ($endsOn>=$startsOn) & (Length(Replace string($terms; " "; ""))>0)
