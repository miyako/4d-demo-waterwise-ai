#DECLARE($form : Object)
$form.bookings:=Booking_Rows(ds.Bookings.query("seasonID = :1"; $form.seasonID).orderBy("serviceDate asc, startMinute asc"))
