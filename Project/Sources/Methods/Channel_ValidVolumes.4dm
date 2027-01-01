#DECLARE($inflowKL : Real; $outflowKL : Real) -> $valid : Boolean
$valid:=($inflowKL>=0) & ($outflowKL>=0) & ($inflowKL<=90000000) & ($outflowKL<=90000000) & ($inflowKL=Round($inflowKL; 0)) & ($outflowKL=Round($outflowKL; 0))
