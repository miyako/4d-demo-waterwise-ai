#DECLARE($propertyID : Integer; $excludeID : Integer; $startsOn : Date; $endsOn : Date) -> $overlaps : Boolean
var $candidates : cs.ServiceAgreementsSelection
var $agreement : cs.ServiceAgreementsEntity
var $revocation : cs.AgreementRevocationsEntity
$overlaps:=False
$candidates:=ds.ServiceAgreements.query("propertyID = :1 and ID != :2 and startsOn <= :3 and endsOn >= :4"; $propertyID; $excludeID; $endsOn; $startsOn)
For each ($agreement; $candidates)
	$revocation:=ds.AgreementRevocations.query("agreementID = :1"; $agreement.ID).first()
	If ($revocation=Null)
		$overlaps:=True
	Else
		If (($revocation.effectiveOn>$agreement.startsOn) & ($revocation.effectiveOn>$startsOn))
			$overlaps:=True
		End if
	End if
End for each
