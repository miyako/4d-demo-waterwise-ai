#DECLARE($policy : cs.PolicyVersionsEntity) -> $amount : Real
$amount:=0
If ($policy.constraintKL#Null)
	$amount:=$policy.constraintKL
End if
