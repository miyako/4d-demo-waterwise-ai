#DECLARE($seasonID : Integer; $startDate : Date; $endDate : Date) -> $result : Object
var $season : cs.SeasonsEntity
var $channels : cs.ChannelsSelection
var $channel : cs.ChannelsEntity
var $bookings : cs.BookingsSelection
var $booking : cs.BookingsEntity
var $reading : cs.DeliveryReadingsEntity
var $measurements : cs.ChannelMeasurementsSelection
var $measurement : cs.ChannelMeasurementsEntity
var $lines; $rows : Collection
var $delivered; $inflow; $outflow; $delta : Real
var $days : Integer
var $reason; $measurementText : Text
var $row : Object
var $guardHeld : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$reason:="The water-use report could not be prepared."
Try
	If (($startDate=!00/00/00!) | ($endDate=!00/00/00!) | ($endDate<$startDate))
		$reason:="Enter a valid reporting date range."
		throw(3701; $reason)
	End if
	$days:=($endDate-$startDate)+1
	If ($days>3660)
		$reason:="Choose a reporting period of at most 3,660 days."
		throw(3702; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another operation is in progress. Try again."
		throw(3703; $reason)
	End if
	$guardHeld:=True
	$season:=ds.Seasons.get($seasonID)
	If ($season=Null)
		$reason:="The season no longer exists."
		throw(3704; $reason)
	End if
	$lines:=New collection()
	$rows:=New collection()
	$lines.push("Season: "+$season.seasonName)
	$lines.push("Inclusive reporting period: "+String($startDate)+" to "+String($endDate))
	$lines.push("Member deliveries use the latest posted meter revision.")
	$lines.push("Channel difference = measured inflow less all measured outflow.")
	$lines.push("This is an apparent balance, not a verified physical loss.")
	$lines.push("")
	$channels:=ds.Channels.all().orderBy("channelCode asc")
	For each ($channel; $channels)
		$delivered:=0
		$bookings:=ds.Bookings.query("seasonID = :1 and point.channelID = :2 and bookingState = :3 and serviceDate >= :4 and serviceDate <= :5"; $seasonID; $channel.ID; "posted"; $startDate; $endDate)
		For each ($booking; $bookings)
			$reading:=ds.DeliveryReadings.query("bookingID = :1 order by revision desc"; $booking.ID).first()
			If ($reading=Null)
				$reason:="A posted delivery is missing its meter reading."
				throw(3705; $reason)
			End if
			$delivered:=$delivered+$reading.actualKL
		End for each
		$measurements:=ds.ChannelMeasurements.query("channelID = :1 and observedOn >= :2 and observedOn <= :3"; $channel.ID; $startDate; $endDate)
		$inflow:=0
		$outflow:=0
		For each ($measurement; $measurements)
			$inflow:=$inflow+$measurement.inflowKL
			$outflow:=$outflow+$measurement.outflowKL
		End for each
		$delta:=$inflow-$outflow
		$measurementText:="No channel measurements."
		If ($measurements.length>0)
			$measurementText:="Measured days "+String($measurements.length)+"/"+String($days)+"  |  In "+String($inflow)+" kL  |  Out "+String($outflow)+" kL  |  Difference "+String($delta)+" kL"
		End if
		$lines.push($channel.channelCode+"  /  Posted member deliveries: "+String($delivered)+" kL")
		$lines.push($measurementText)
		$lines.push("")
		$row:=New object("channelCode"; $channel.channelCode; "deliveredKL"; $delivered; "measuredDays"; $measurements.length; "periodDays"; $days; "inflowKL"; Null; "outflowKL"; Null; "differenceKL"; Null; "measurementText"; $measurementText)
		If ($measurements.length>0)
			$row.inflowKL:=$inflow
			$row.outflowKL:=$outflow
			$row.differenceKL:=$delta
		End if
		$rows.push($row)
	End for each
	$lines.push("Channel totals are not summed: connected channels may double-count water.")
	$result:=New object("ok"; True; "title"; "Water use and channel balance"; "lines"; $lines; "rows"; $rows; "generatedAt"; Timestamp)
Catch
	$result.message:=$reason
End try
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
