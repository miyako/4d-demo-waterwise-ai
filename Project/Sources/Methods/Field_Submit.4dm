#DECLARE($form : Object; $eventType : Text)
var $result : Object
$result:=Field_Record($form.bookingID; $eventType; $form.operatorName; $form.note; $form.operationKey)
If ($result.ok)
	$form.notice:=$result.message
	$form.operationKey:=Generate UUID
	$form.note:=""
	Field_Refresh($form)
Else
	ALERT($result.message)
End if
