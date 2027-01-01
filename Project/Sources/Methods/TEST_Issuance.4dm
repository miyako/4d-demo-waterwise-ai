#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $member : cs.MembersEntity
var $account : cs.ApproversEntity
var $status; $invalid; $issued; $repeat; $mismatch; $rename; $read; $restore; $certificate : Object
var $name; $accountName; $password; $key : Text
var $before : Integer
$booking:=ds.Bookings.get($bookingID)
$member:=$booking.point.member
$name:=$member.memberName
$accountName:="issue-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable issue approver.")
End if
$before:=ds.IssuedDocuments.all().length
$invalid:=Document_Issue("statement"; $booking.seasonID; $member.ID; $accountName; "wrong-password"; Generate UUID)
$key:=Generate UUID
$issued:=Document_Issue("statement"; $booking.seasonID; $member.ID; $accountName; $password; $key)
If (Not($issued.ok))
	return New object("allPassed"; False; "error"; "Issue failed: "+$issued.message)
End if
$repeat:=Document_Issue("statement"; $booking.seasonID; $member.ID; $accountName; $password; $key)
$mismatch:=Document_Issue("certificate"; $booking.seasonID; $member.ID; $accountName; $password; $key)
$rename:=Member_Save($member.ID; $member.memberCode; $name; $name+" test"; Generate UUID)
$read:=Document_Read($issued.documentID)
$restore:=New object("ok"; False)
If ($rename.ok)
	$restore:=Member_Save($member.ID; $member.memberCode; $name+" test"; $name; Generate UUID)
End if
$certificate:=Document_Issue("certificate"; $booking.seasonID; $member.ID; $accountName; $password; Generate UUID)
$report:=New object("credentialsRequired"; Not($invalid.ok); "issued"; $issued.ok; "idempotent"; ($repeat.ok & $repeat.alreadyIssued & ($repeat.documentID=$issued.documentID)); "keyMismatchRejected"; Not($mismatch.ok); "renameAndRestore"; ($rename.ok & $restore.ok); "readAfterChange"; $read.ok; "certificateIssued"; $certificate.ok; "twoSnapshotsOnly"; (ds.IssuedDocuments.all().length=($before+2)))
$report.snapshotUnchanged:=False
If ($read.ok)
	$report.snapshotUnchanged:=($read.report.lines.join("|")=$issued.report.lines.join("|")) & ($read.report.sourceLabel="Issued snapshot") & ($read.report.totalKL=$issued.report.totalKL)
End if
$report.allPassed:=$report.credentialsRequired & $report.issued & $report.idempotent & $report.keyMismatchRejected & $report.renameAndRestore & $report.readAfterChange & $report.certificateIssued & $report.twoSnapshotsOnly & $report.snapshotUnchanged
