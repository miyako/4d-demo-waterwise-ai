#DECLARE($form : Object)
If ($form.search="")
	$form.members:=ds.Members.all().orderBy("memberCode asc")
Else
	$form.members:=ds.Members.query("memberCode = :1 or memberName = :1"; "@"+$form.search+"@").orderBy("memberCode asc")
End if
