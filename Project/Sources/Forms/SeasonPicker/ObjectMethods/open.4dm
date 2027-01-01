If (Form.selectedSeason=Null)
	ALERT("Select a season first.")
Else
	Form.selectedSeasonID:=Form.selectedSeason.ID
	ACCEPT
End if
