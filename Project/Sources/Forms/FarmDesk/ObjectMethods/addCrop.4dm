var $result : Object
$result:=Crop_Record(Form.propertyID; Form.seasonID; Form.cropName; Form.areaHa; Form.cropKey)
If ($result.ok)
	Form.notice:=$result.message+" Plans do not change allocations."
	Form.cropName:=""
	Form.areaHa:=0
	Form.cropKey:=Generate UUID
	Farm_Refresh(Form)
Else
	ALERT($result.message)
End if
