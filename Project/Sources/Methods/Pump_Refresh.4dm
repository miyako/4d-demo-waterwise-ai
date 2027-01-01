#DECLARE($form : Object)
$form.outages:=ds.PumpOutages.all().orderBy("serviceDate desc, startMinute asc")
