var $policy : cs.PolicyVersionsEntity
var $allocation : cs.AllocationLinesEntity
var $lines : cs.AllocationLinesSelection
var $i : Integer
If (Form.selectedPolicy=Null)
	ALERT("Select a policy revision first.")
Else
	$policy:=ds.PolicyVersions.get(Form.selectedPolicy.ID)
	$lines:=ds.AllocationLines.query("policyID = :1"; $policy.ID).orderBy("memberID asc")
	Form.lines:=""
	If ($policy.constraintNote#Null)
		If ($policy.constraintNote#"")
			Form.lines:="Withholding basis: "+$policy.constraintNote+Char(Carriage return)+Char(Carriage return)
		End if
	End if
	For ($i; 0; $lines.length-1)
		$allocation:=$lines[$i]
		Form.lines:=Form.lines+$allocation.member.memberCode+"  /  "+$allocation.member.memberName+"  /  "+String($allocation.allocatedKL)+" kL"+Char(Carriage return)
	End for
	Form.notice:="Revision "+String($policy.revision)+" / "+$policy.policyName+" / source "+String($policy.sourceKL)+" kL / reserve "+String($policy.reserveKL)+" kL / withheld "+String(Policy_Constraints($policy))+" kL / "+$policy.approvedAt
End if
