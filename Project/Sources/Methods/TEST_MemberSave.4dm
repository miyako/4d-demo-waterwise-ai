#DECLARE -> $report : Object
var $member : cs.MembersEntity
var $changes : cs.MemberChangesSelection
var $change : cs.MemberChangesEntity
var $created; $repeat; $mismatch; $duplicate; $blank; $renamed; $again; $stale; $status : Object
var $key; $renameKey; $code : Text
var $createdOK; $cleanupOK : Boolean
$code:="T-"+Substring(Generate UUID; 1; 20)
$key:=Generate UUID
$blank:=Member_Save(0; " "; ""; " "; Generate UUID)
$created:=Member_Save(0; $code; ""; "Test member"; $key)
If (Not($created.ok))
	return New object("allPassed"; False; "error"; "Member creation failed: "+$created.message)
End if
$member:=ds.Members.get($created.memberID)
$createdOK:=($member.entitlementML=0) & ($member.priorityRank=999)
$repeat:=Member_Save(0; $code; ""; "Test member"; $key)
$mismatch:=Member_Save(0; $code; ""; "Different name"; $key)
$duplicate:=Member_Save(0; $code; ""; "Duplicate member"; Generate UUID)
$renameKey:=Generate UUID
$renamed:=Member_Save($member.ID; $code; "Test member"; "Renamed member"; $renameKey)
$again:=Member_Save($member.ID; $code; "Test member"; "Renamed member"; $renameKey)
$stale:=Member_Save($member.ID; $code; "Test member"; "Stale edit"; Generate UUID)
$member:=ds.Members.get($created.memberID)
$report:=New object("blankRejected"; Not($blank.ok); "zeroRights"; $createdOK; "creationIdempotent"; ($repeat.ok & $repeat.alreadySaved & ($repeat.memberID=$created.memberID)); "keyMismatchRejected"; Not($mismatch.ok); "duplicateCodeRejected"; Not($duplicate.ok); "renamed"; ($renamed.ok & ($member.memberName="Renamed member")); "renameIdempotent"; ($again.ok & $again.alreadySaved); "staleRejected"; Not($stale.ok); "auditRetained"; (ds.MemberChanges.query("memberID = :1"; $member.ID).length=2))
$cleanupOK:=True
$changes:=ds.MemberChanges.query("memberID = :1"; $member.ID)
For each ($change; $changes)
	$status:=$change.drop()
	$cleanupOK:=$cleanupOK & $status.success
End for each
$status:=$member.drop()
$cleanupOK:=$cleanupOK & $status.success
$report.fixtureRemoved:=$cleanupOK
$report.allPassed:=$report.blankRejected & $report.zeroRights & $report.creationIdempotent & $report.keyMismatchRejected & $report.duplicateCodeRejected & $report.renamed & $report.renameIdempotent & $report.staleRejected & $report.auditRetained & $report.fixtureRemoved
