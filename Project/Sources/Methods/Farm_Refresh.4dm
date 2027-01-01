#DECLARE($form : Object)
var $agreements : cs.ServiceAgreementsSelection
var $agreement : cs.ServiceAgreementsEntity
var $revocation : cs.AgreementRevocationsEntity
var $state : Text
$form.crops:=ds.CropPlans.query("propertyID = :1 order by ID desc"; $form.propertyID)
$form.agreements:=New collection()
$agreements:=ds.ServiceAgreements.query("propertyID = :1 order by startsOn desc"; $form.propertyID)
For each ($agreement; $agreements)
	$state:="Not revoked"
	$revocation:=ds.AgreementRevocations.query("agreementID = :1"; $agreement.ID).first()
	If ($revocation#Null)
		$state:="Revoked from "+String($revocation.effectiveOn)
	End if
	$form.agreements.push(New object("ID"; $agreement.ID; "agreementCode"; $agreement.agreementCode; "startsOn"; $agreement.startsOn; "endsOn"; $agreement.endsOn; "terms"; $agreement.terms; "state"; $state))
End for each
