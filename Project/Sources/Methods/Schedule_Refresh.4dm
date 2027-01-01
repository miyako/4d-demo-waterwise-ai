#DECLARE($form : Object)
$form.bookings:=ds.Bookings.query("seasonID = :1"; $form.seasonID).orderBy("serviceDate asc, startMinute asc")
