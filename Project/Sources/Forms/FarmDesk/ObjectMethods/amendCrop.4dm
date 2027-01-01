var $window : Integer
If (Form.selectedCrop=Null)
	ALERT("Select a crop plan first.")
Else
	$window:=Open form window("CropAmend"; Plain form window)
	DIALOG("CropAmend"; New object("cropID"; Form.selectedCrop.ID; "expectedName"; Form.selectedCrop.cropName; "expectedArea"; Form.selectedCrop.areaHa))
	CLOSE WINDOW($window)
	Farm_Refresh(Form)
End if
