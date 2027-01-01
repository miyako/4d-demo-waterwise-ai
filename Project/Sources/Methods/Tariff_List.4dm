#DECLARE -> $rows : Collection
var $tariffs : cs.TariffsSelection
var $tariff : cs.TariffsEntity
var $approval : cs.TariffApprovalsEntity
var $basis : Text
$rows:=New collection()
$tariffs:=ds.Tariffs.all().orderBy("effectiveOn desc")
For each ($tariff; $tariffs)
	$approval:=ds.TariffApprovals.query("tariffID = :1"; $tariff.ID).first()
	$basis:="Seeded or pre-existing"
	If ($approval#Null)
		$basis:=$approval.approver.accountName+" / "+$approval.approvedAt
	End if
	$rows.push(New object("tariffName"; $tariff.tariffName; "effectiveOn"; $tariff.effectiveOn; "centsPerML"; $tariff.centsPerML; "basis"; $basis))
End for each
