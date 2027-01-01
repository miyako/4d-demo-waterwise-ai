var $window : Integer
var $context : Object
$context:=New object("seasonID"; Form.seasonID; "selectedSupplyKL"; -1)
$window:=Open form window("SupplyLedger"; Plain form window)
DIALOG("SupplyLedger"; $context)
CLOSE WINDOW($window)
If ($context.selectedSupplyKL>=0)
	Form.scenarioSupply:=$context.selectedSupplyKL/1000
	Form.notice:="Observation copied to scenario. Preview and approve separately."
End if
