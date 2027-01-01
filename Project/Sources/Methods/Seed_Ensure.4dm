#DECLARE -> $ok : Boolean
var $season : cs.SeasonsEntity
var $member : cs.MembersEntity
var $status : Object
var $names : Collection
var $channels : Collection
var $channel : cs.ChannelsEntity
var $pump : cs.PumpsEntity
var $point : cs.DeliveryPointsEntity
var $property : cs.PropertiesEntity
var $crop : cs.CropPlansEntity
var $agreement : cs.ServiceAgreementsEntity
var $tariff : cs.TariffsEntity
var $reservoir : cs.ReservoirsEntity
var $i : Integer
$ok:=False
If ((ds.ChannelMeasurementCorrections.all().length>0) | (ds.Reservoirs.all().length>0) | (ds.ReservoirReadings.all().length>0) | (ds.SeasonRegistrations.all().length>0) | (ds.ApproverEvents.all().length>0) | (ds.AgreementRevocations.all().length>0) | (ds.PropertyTransfers.all().length>0) | (ds.ReservoirReadingCorrections.all().length>0))
	return ((ds.Members.all().length>0) & (ds.Seasons.all().length>0))
End if
If ((ds.Members.all().length>0) | (ds.Seasons.all().length>0) | (ds.Approvers.all().length>0) | (ds.PolicyVersions.all().length>0) | (ds.AllocationLines.all().length>0) | (ds.Channels.all().length>0) | (ds.DeliveryPoints.all().length>0) | (ds.Bookings.all().length>0) | (ds.Tariffs.all().length>0) | (ds.DeliveryReadings.all().length>0) | (ds.MeterCorrections.all().length>0) | (ds.Restrictions.all().length>0) | (ds.RestrictionMembers.all().length>0) | (ds.RestrictionBookings.all().length>0) | (ds.SupplyObservations.all().length>0) | (ds.Pumps.all().length>0) | (ds.PumpOutages.all().length>0) | (ds.BookingCancellations.all().length>0) | (ds.EntitlementChanges.all().length>0) | (ds.FieldEvents.all().length>0) | (ds.MemberChanges.all().length>0) | (ds.Properties.all().length>0) | (ds.CropPlans.all().length>0) | (ds.ServiceAgreements.all().length>0) | (ds.ChannelMeasurements.all().length>0) | (ds.IssuedDocuments.all().length>0) | (ds.TariffApprovals.all().length>0) | (ds.PropertyChanges.all().length>0) | (ds.CropPlanChanges.all().length>0) | (ds.AgreementChanges.all().length>0))
	$ok:=((ds.Members.all().length>0) & (ds.Seasons.all().length>0))
Else
	$names:=New collection("Acacia Farm"; "Bend Orchard"; "Cedar Flats"; "Dune Pastures"; "Eastbank Produce"; "Fern Hill"; "Grove Fields"; "Highwater Farm"; "Iris Orchard"; "Juniper Acres"; "Kingfisher Farm"; "Lowland Growers")
	Try
		ds.startTransaction()
		$season:=ds.Seasons.new()
		$season.seasonName:="Demonstration season"
		$season.supplyML:=1000
		$season.reserveML:=100
		$season.currentRevision:=0
		$status:=$season.save()
		If (Not($status.success))
			throw(1001; "Could not save demonstration season")
		End if
		For ($i; 1; 2)
			$reservoir:=ds.Reservoirs.new()
			$reservoir.reservoirCode:="RES-"+String($i)
			$reservoir.reservoirName:="Valley reservoir "+String($i)
			$reservoir.capacityKL:=600000+($i*300000)
			$reservoir.operationKey:="seed-reservoir-"+String($i)
			$status:=$reservoir.save()
			If (Not($status.success))
				throw(1011; "Could not save demonstration reservoir")
			End if
		End for
		$tariff:=ds.Tariffs.new()
		$tariff.tariffName:="2026 demonstration tariff"
		$tariff.effectiveOn:=!2026/01/01!
		$tariff.centsPerML:=3000
		$status:=$tariff.save()
		If (Not($status.success))
			throw(1005; "Could not save demonstration tariff")
		End if
		$tariff:=ds.Tariffs.new()
		$tariff.tariffName:="2027 demonstration tariff"
		$tariff.effectiveOn:=!2027/01/01!
		$tariff.centsPerML:=4500
		$status:=$tariff.save()
		If (Not($status.success))
			throw(1006; "Could not save demonstration tariff")
		End if
		$channels:=New collection()
		For ($i; 1; 3)
			$pump:=ds.Pumps.new()
			$pump.pumpCode:="P-"+String($i)
			$pump.pumpName:="Valley pump "+String($i)
			$pump.capacityKLHour:=1200
			$status:=$pump.save()
			If (Not($status.success))
				throw(1007; "Could not save demonstration pump")
			End if
			$channel:=ds.Channels.new()
			$channel.channelCode:="CH-"+String($i)
			$channel.channelName:="Valley channel "+String($i)
			$channel.capacityKLHour:=1200
			$channel.pump:=$pump
			$status:=$channel.save()
			If (Not($status.success))
				throw(1003; "Could not save demonstration channel")
			End if
			$channels.push($channel)
		End for
		For ($i; 0; $names.length-1)
			$member:=ds.Members.new()
			$member.memberCode:="VWC-"+String($i+101)
			$member.memberName:=$names[$i]
			$member.entitlementML:=50+($i*10)
			$member.priorityRank:=1+($i\4)
			$status:=$member.save()
			If (Not($status.success))
				throw(1002; "Could not save demonstration member")
			End if
			$property:=ds.Properties.new()
			$property.propertyCode:="FARM-"+String($i+101)
			$property.propertyName:=$names[$i]
			$property.member:=$member
			$property.operationKey:="seed-property-"+String($i+101)
			$status:=$property.save()
			If (Not($status.success))
				throw(1008; "Could not save demonstration property")
			End if
			$crop:=ds.CropPlans.new()
			$crop.property:=$property
			$crop.season:=$season
			$crop.cropName:="Irrigated crop"
			$crop.areaHa:=20+($i*5)
			$crop.operationKey:="seed-crop-"+String($i+101)
			$status:=$crop.save()
			If (Not($status.success))
				throw(1009; "Could not save demonstration crop plan")
			End if
			$agreement:=ds.ServiceAgreements.new()
			$agreement.property:=$property
			$agreement.agreementCode:="AGR-"+String($i+101)
			$agreement.startsOn:=!2026/01/01!
			$agreement.endsOn:=!2028/12/31!
			$agreement.terms:="Synthetic demonstration agreement"
			$agreement.operationKey:="seed-agreement-"+String($i+101)
			$agreement.recordedAt:=Timestamp
			$status:=$agreement.save()
			If (Not($status.success))
				throw(1010; "Could not save demonstration agreement")
			End if
			$point:=ds.DeliveryPoints.new()
			$point.pointCode:="DP-"+String($i+101)
			$point.member:=$member
			$point.property:=$property
			$point.channel:=$channels[$i\4]
			$status:=$point.save()
			If (Not($status.success))
				throw(1004; "Could not save demonstration delivery point")
			End if
		End for
		ds.validateTransaction()
		$ok:=True
	Catch
		ds.cancelTransaction()
		$ok:=False
	End try
End if
