#DECLARE($form : Object)
$form.crops:=ds.CropPlans.query("propertyID = :1 order by ID desc"; $form.propertyID)
$form.agreements:=ds.ServiceAgreements.query("propertyID = :1 order by startsOn desc"; $form.propertyID)
