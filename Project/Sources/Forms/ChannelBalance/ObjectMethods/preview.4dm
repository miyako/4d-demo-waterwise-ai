var $report : Object
$report:=Usage_Build(Form.seasonID; Form.startDate; Form.endDate)
If ($report.ok)
	Form.results:=$report.rows
	Form.notice:="Partial coverage and storage changes mean the measured difference is not verified leakage."
Else
	ALERT($report.message)
End if
