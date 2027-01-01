MESSAGES OFF
var $policy : cs.PolicyVersionsEntity
var $season : cs.SeasonsEntity
var $report; $reconciliation : Object
$season:=ds.Seasons.all().first()
$policy:=ds.PolicyVersions.query("seasonID = :1 and revision = :2"; $season.ID; $season.currentRevision).first()
$reconciliation:=Report_Build("reconciliation"; $season.ID; 0)
$report:=New object("legacyPolicyFound"; ($policy#Null); "legacyConstraintNull"; ($policy.constraintKL=Null); "legacyBasisNull"; ($policy.constraintNote=Null); "zeroWithholding"; (Policy_Constraints($policy)=0); "reconciliationOK"; $reconciliation.ok)
If ($reconciliation.ok)
	$report.reconciliationTotals:=($reconciliation.lines.indexOf("Additional withholding: 0 kL")>=0) & ($reconciliation.lines.indexOf("Distributable supply: "+String($policy.sourceKL-$policy.reserveKL)+" kL")>=0)
Else
	$report.reconciliationTotals:=False
End if
$report.allPassed:=$report.legacyPolicyFound & $report.legacyConstraintNull & $report.legacyBasisNull & $report.zeroWithholding & $report.reconciliationOK & $report.reconciliationTotals
File("/PACKAGE/constraint-legacy-report.json").setText(JSON Stringify($report; *))
QUIT 4D
