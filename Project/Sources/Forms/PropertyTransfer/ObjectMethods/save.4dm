var $result : Object
If (Form.selectedMember=Null)
	ALERT("Choose the new member.")
Else
	CONFIRM("Transfer this property and its points to "+Form.selectedMember.memberName+"? Historical bookings remain with their original member."; "Transfer"; "Cancel")
	If (OK=1)
		$result:=Property_Transfer(Form.propertyID; Form.expectedMemberID; Form.selectedMember.ID; Form.operatorName; Form.transferReason; Form.operationKey)
		If ($result.ok)
			ACCEPT
		Else
			ALERT($result.message)
		End if
	End if
End if
