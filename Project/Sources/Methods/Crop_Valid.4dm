#DECLARE($name : Text; $area : Real) -> $valid : Boolean
$valid:=(Length(Replace string($name; " "; ""))>0) & (Length($name)<=80) & ($area>0) & ($area<=1000000) & (Abs(($area*100)-Round($area*100; 0))<=0.00001)
