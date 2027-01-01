#DECLARE($form : Object)
$form.restrictions:=ds.Restrictions.query("seasonID = :1"; $form.seasonID).orderBy("serviceDate desc, startMinute asc")
