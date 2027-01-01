var $window : Integer
If (Form.selectedAgreement=Null)
	ALERT("Select an agreement first.")
Else
	$window:=Open form window("AgreementRevoke"; Plain form window)
	DIALOG("AgreementRevoke"; New object("agreementID"; Form.selectedAgreement.ID; "agreementCode"; Form.selectedAgreement.agreementCode; "expectedStart"; Form.selectedAgreement.startsOn; "expectedEnd"; Form.selectedAgreement.endsOn; "expectedTerms"; Form.selectedAgreement.terms))
	CLOSE WINDOW($window)
	Farm_Refresh(Form)
End if
