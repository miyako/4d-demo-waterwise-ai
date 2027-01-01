#DECLARE($form : Object)
$form.observations:=ds.SupplyObservations.query("seasonID = :1"; $form.seasonID).orderBy("observedOn desc, ID desc")
