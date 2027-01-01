#DECLARE($lines : Collection) -> $wrapped : Collection
var $line; $chunk; $character : Text
var $i; $j; $breakAt : Integer
var $produced; $wasCR : Boolean
$wrapped:=New collection()
For each ($line; $lines)
	$chunk:=""
	$produced:=False
	$wasCR:=False
	For ($i; 1; Length($line))
		$character:=Substring($line; $i; 1)
		If (($character=Char(13)) | ($character=Char(10)))
			If (Not(($character=Char(10)) & $wasCR))
				$wrapped.push($chunk)
				$produced:=True
				$chunk:=""
			End if
			$wasCR:=($character=Char(13))
		Else
			$wasCR:=False
			$chunk:=$chunk+$character
			If (Length($chunk)>=44)
				$breakAt:=0
				For ($j; Length($chunk); 1; -1)
					If (Substring($chunk; $j; 1)=" ")
						$breakAt:=$j
						break
					End if
				End for
				If ($breakAt>1)
					$wrapped.push(Substring($chunk; 1; $breakAt-1))
					$chunk:=Substring($chunk; $breakAt+1)
				Else
					$wrapped.push($chunk)
					$chunk:=""
				End if
				$produced:=True
			End if
		End if
	End for
	If (($chunk#"") | (Not($produced)))
		$wrapped.push($chunk)
	End if
End for each
