#DECLARE -> $report : Object
var $form : Object
var $member : cs.MembersEntity
$form:=New object("search"; "Acacia")
Member_Refresh($form)
$member:=$form.members.first()
$report:=New object("nameFound"; (($form.members.length=1) & ($member.memberCode="VWC-101")))
$form.search:="VWC-102"
Member_Refresh($form)
$member:=$form.members.first()
$report.codeFound:=(($form.members.length=1) & ($member.memberName="Bend Orchard"))
$form.search:="not-a-member"
Member_Refresh($form)
$report.noMatch:=($form.members.length=0)
$form.search:=""
Member_Refresh($form)
$report.clearRestoresAll:=($form.members.length=12)
$report.allPassed:=$report.nameFound & $report.codeFound & $report.noMatch & $report.clearRestoresAll
