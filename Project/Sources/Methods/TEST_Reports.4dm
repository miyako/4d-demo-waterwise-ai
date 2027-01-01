#DECLARE($bookingID : Integer) -> $report : Object
var $booking : cs.BookingsEntity
var $reading : cs.DeliveryReadingsEntity
var $certificate; $statement; $reconciliation; $unknown : Object
$booking:=ds.Bookings.get($bookingID)
$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
$certificate:=Report_Build("certificate"; $booking.seasonID; $booking.point.memberID)
$statement:=Report_Build("statement"; $booking.seasonID; $booking.point.memberID)
$reconciliation:=Report_Build("reconciliation"; $booking.seasonID; 0)
$unknown:=Report_Build("unknown"; $booking.seasonID; $booking.point.memberID)
$report:=New object("certificateBuilt"; ($certificate.ok & ($certificate.lines.length>5)); "statementBuilt"; ($statement.ok & ($statement.totalKL>=$reading.actualKL) & ($statement.totalCents>=$reading.chargeCents)); "reconciliationBuilt"; ($reconciliation.ok & ($reconciliation.allocatedKL=600000) & ($reconciliation.totalKL>=$statement.totalKL)); "unknownRejected"; Not($unknown.ok))
$report.allPassed:=$report.certificateBuilt & $report.statementBuilt & $report.reconciliationBuilt & $report.unknownRejected
