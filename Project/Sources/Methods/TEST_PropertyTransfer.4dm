#DECLARE -> $report : Object
var $oldMember; $newMember : cs.MembersEntity
var $season : cs.SeasonsEntity
var $property : cs.PropertiesEntity
var $point; $extraPoint : cs.DeliveryPointsEntity
var $booking; $newBookingEntity : cs.BookingsEntity
var $transfer : cs.PropertyTransfersEntity
var $account : cs.ApproversEntity
var $created; $booked; $blocked; $posted; $status; $inconsistent; $beforeOld; $beforeNew; $afterOld; $afterNew; $statementBefore; $statementAfter; $transferred; $retry; $mismatch; $stale; $creationRetry; $oldBookingRetry; $correction; $correctedOld; $correctedNew; $newBooking; $newPost; $backBlocked; $back; $form; $row : Object
var $propertyCode; $pointCode; $createKey; $bookingKey; $transferKey; $accountName; $password : Text
var $serviceDate : Date
var $shownOld : Boolean
$oldMember:=ds.DeliveryPoints.query("pointCode === :1"; "DP-101").first().member
$newMember:=ds.DeliveryPoints.query("pointCode === :1"; "DP-102").first().member
$season:=ds.Seasons.all().first()
$propertyCode:="T-"+Substring(Generate UUID; 1; 20)
$pointCode:="P-"+Substring(Generate UUID; 1; 20)
$createKey:=Generate UUID
$created:=Property_Add($oldMember.ID; $propertyCode; "Transfer test"; $pointCode; "CH-1"; $createKey)
If (Not($created.ok))
	return New object("allPassed"; False; "error"; "Could not create property: "+$created.message)
End if
$serviceDate:=Current date+10000+(ds.Bookings.all().length*10)
$bookingKey:=Generate UUID
$booked:=Booking_Reserve($season.ID; $created.pointID; $serviceDate; 100; 160; 100; 100; $bookingKey)
If (Not($booked.ok))
	return New object("allPassed"; False; "error"; "Could not create booking: "+$booked.message)
End if
$blocked:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Transfer"; Generate UUID)
$property:=ds.Properties.get($created.propertyID)
$point:=ds.DeliveryPoints.get($created.pointID)
$report:=New object("outstandingBlocked"; (Not($blocked.ok) & ($property.memberID=$oldMember.ID) & ($point.memberID=$oldMember.ID)))
$posted:=Delivery_Post($booked.bookingID; 0; 100; "Operator"; "Transfer test"; Generate UUID)
If (Not($posted.ok))
	return New object("allPassed"; False; "error"; "Could not post booking: "+$posted.message)
End if
$booking:=ds.Bookings.get($booked.bookingID)
$report.newBookingAttributed:=($booking.memberID=$oldMember.ID)
$booking.member:=Null
$status:=$booking.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create legacy attribution fixture.")
End if
$extraPoint:=ds.DeliveryPoints.new()
$extraPoint.pointCode:="X-"+Substring(Generate UUID; 1; 20)
$extraPoint.property:=$property
$extraPoint.channel:=$point.channel
$extraPoint.member:=$newMember
$status:=$extraPoint.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create inconsistent point fixture.")
End if
$inconsistent:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Transfer"; Generate UUID)
$property:=ds.Properties.get($created.propertyID)
$point:=ds.DeliveryPoints.get($created.pointID)
$report.inconsistentPointRejected:=(Not($inconsistent.ok) & ($property.memberID=$oldMember.ID) & ($point.memberID=$oldMember.ID))
$extraPoint.member:=$oldMember
$status:=$extraPoint.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not repair point fixture.")
End if
$beforeOld:=Member_Obligations($season.ID; $oldMember.ID)
$beforeNew:=Member_Obligations($season.ID; $newMember.ID)
$statementBefore:=Report_Build("statement"; $season.ID; $oldMember.ID)
$transferKey:=Generate UUID
$transferred:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Transfer"; $transferKey)
$retry:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Transfer"; $transferKey)
$mismatch:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Different reason"; $transferKey)
$stale:=Property_Transfer($created.propertyID; $oldMember.ID; $newMember.ID; "Operator"; "Stale"; Generate UUID)
$creationRetry:=Property_Add($oldMember.ID; $propertyCode; "Transfer test"; $pointCode; "CH-1"; $createKey)
$oldBookingRetry:=Booking_Reserve($season.ID; $created.pointID; $serviceDate; 100; 160; 100; 100; $bookingKey)
$property:=ds.Properties.get($created.propertyID)
$point:=ds.DeliveryPoints.get($created.pointID)
$extraPoint:=ds.DeliveryPoints.get($extraPoint.ID)
$booking:=ds.Bookings.get($booked.bookingID)
$transfer:=ds.PropertyTransfers.query("operationKey === :1"; $transferKey).first()
$afterOld:=Member_Obligations($season.ID; $oldMember.ID)
$afterNew:=Member_Obligations($season.ID; $newMember.ID)
$statementAfter:=Report_Build("statement"; $season.ID; $oldMember.ID)
$form:=New object("seasonID"; $season.ID)
Schedule_Refresh($form)
$shownOld:=False
For each ($row; $form.bookings)
	If (($row.ID=$booked.bookingID) & ($row.memberName=$oldMember.memberName))
		$shownOld:=True
	End if
End for each
$report.transferred:=($transferred.ok & ($property.memberID=$newMember.ID) & ($point.memberID=$newMember.ID) & ($extraPoint.memberID=$newMember.ID))
$report.legacyAttributionFrozen:=($booking.memberID=$oldMember.ID)
$report.balancePreserved:=($beforeOld.ok & $beforeNew.ok & $afterOld.ok & $afterNew.ok & ($beforeOld.totalKL=$afterOld.totalKL) & ($beforeNew.totalKL=$afterNew.totalKL))
$report.statementPreserved:=($statementBefore.ok & $statementAfter.ok & ($statementBefore.totalKL=$statementAfter.totalKL) & ($statementBefore.totalCents=$statementAfter.totalCents))
$report.scheduleAttribution:=$shownOld
$report.retry:=($retry.ok & $retry.alreadySaved)
$report.keyMismatchRejected:=Not($mismatch.ok)
$report.staleRejected:=Not($stale.ok)
$report.registrationRetry:=($creationRetry.ok & $creationRetry.alreadySaved)
$report.oldBookingRetryRejected:=Not($oldBookingRetry.ok)
$report.history:=False
If ($transfer#Null)
	$report.history:=($transfer.previousMemberID=$oldMember.ID) & ($transfer.newMemberID=$newMember.ID) & ($transfer.transferReason="Transfer")
End if
$accountName:="transfer-test-"+Generate UUID
$password:="test-"+Generate UUID
$account:=ds.Approvers.new()
$account.accountName:=$accountName
$account.passwordHash:=Generate password hash($password)
$account.enabled:=True
$status:=$account.save()
If (Not($status.success))
	return New object("allPassed"; False; "error"; "Could not create disposable approver.")
End if
$correction:=Meter_Correct($booked.bookingID; $posted.readingID; 150; "Test correction"; $accountName; $password; Generate UUID)
$correctedOld:=Member_Obligations($season.ID; $oldMember.ID)
$correctedNew:=Member_Obligations($season.ID; $newMember.ID)
$report.correctionStaysWithOldMember:=($correction.ok & $correctedOld.ok & $correctedNew.ok & ($correctedOld.totalKL=($afterOld.totalKL+50)) & ($correctedNew.totalKL=$afterNew.totalKL))
$newBooking:=Booking_Reserve($season.ID; $point.ID; $serviceDate+1; 100; 160; 100; 100; Generate UUID)
If (Not($newBooking.ok))
	return New object("allPassed"; False; "error"; "New owner booking failed: "+$newBooking.message)
End if
$backBlocked:=Property_Transfer($created.propertyID; $newMember.ID; $oldMember.ID; "Operator"; "Return"; Generate UUID)
$newPost:=Delivery_Post($newBooking.bookingID; 0; 100; "Operator"; "New owner"; Generate UUID)
$newBookingEntity:=ds.Bookings.get($newBooking.bookingID)
$report.newOwnerBooking:=($newPost.ok & Not($backBlocked.ok) & ($newBookingEntity.memberID=$newMember.ID))
$back:=Property_Transfer($created.propertyID; $newMember.ID; $oldMember.ID; "Operator"; "Return"; Generate UUID)
$booking:=ds.Bookings.get($booked.bookingID)
$newBookingEntity:=ds.Bookings.get($newBooking.bookingID)
$report.secondTransferPreservesAttribution:=($back.ok & ($booking.memberID=$oldMember.ID) & ($newBookingEntity.memberID=$newMember.ID))
$report.allPassed:=$report.outstandingBlocked & $report.inconsistentPointRejected & $report.newBookingAttributed & $report.transferred & $report.legacyAttributionFrozen & $report.balancePreserved & $report.statementPreserved & $report.scheduleAttribution & $report.retry & $report.keyMismatchRejected & $report.staleRejected & $report.registrationRetry & $report.oldBookingRetryRejected & $report.history & $report.correctionStaysWithOldMember & $report.newOwnerBooking & $report.secondTransferPreservesAttribution
