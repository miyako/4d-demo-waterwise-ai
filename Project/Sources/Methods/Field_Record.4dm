#DECLARE($bookingID : Integer; $eventType : Text; $operatorName : Text; $note : Text; $operationKey : Text) -> $result : Object
var $booking : cs.BookingsEntity
var $event; $previous : cs.FieldEventsEntity
var $status : Object
var $reason : Text
var $guardHeld; $locked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$locked:=False
$transactionOpen:=False
$reason:="The field event could not be recorded."
Try
	If (($operationKey="") | (Length($operationKey)>80) | ($operatorName="") | (Length($operatorName)>80))
		$reason:="An operator and operation identifier are required."
		throw(3101; $reason)
	End if
	If (($eventType#"dispatch") & ($eventType#"interruption") & ($eventType#"resume"))
		$reason:="The field event type is invalid."
		throw(3102; $reason)
	End if
	If (($eventType="interruption") & ($note=""))
		$reason:="An interruption requires a reason."
		throw(3103; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(3104; $reason)
	End if
	$guardHeld:=True
	$booking:=ds.Bookings.get($bookingID)
	If ($booking=Null)
		$reason:="The booking no longer exists."
		throw(3105; $reason)
	End if
	$status:=$booking.lock()
	If (Not($status.success))
		$reason:="The booking is busy."
		throw(3106; $reason)
	End if
	$locked:=True
	$status:=$booking.reload()
	If (Not($status.success))
		$reason:="The booking could not be refreshed."
		throw(3107; $reason)
	End if
	$event:=ds.FieldEvents.query("operationKey === :1"; $operationKey).first()
	If ($event#Null)
		If (($event.bookingID#$bookingID) | ($event.eventType#$eventType) | ($event.operatorName#$operatorName) | ($event.eventNote#$note))
			$reason:="This operation identifier belongs to another event."
			throw(3108; $reason)
		End if
		$result:=New object("ok"; True; "alreadyRecorded"; True; "message"; "This field event was already recorded.")
	Else
		If ($booking.bookingState#"scheduled")
			$reason:="Only an unposted, scheduled delivery can receive field events."
			throw(3109; $reason)
		End if
		$previous:=ds.FieldEvents.query("bookingID = :1 order by ID desc"; $bookingID).first()
		If ($previous=Null)
			If ($eventType#"dispatch")
				$reason:="Dispatch the delivery before recording an interruption or resumption."
				throw(3110; $reason)
			End if
		Else
			If (($eventType="dispatch") | (($eventType="interruption") & ($previous.eventType="interruption")) | (($eventType="resume") & ($previous.eventType#"interruption")))
				$reason:="This event does not follow the current field state."
				throw(3111; $reason)
			End if
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$event:=ds.FieldEvents.new()
		$event.booking:=$booking
		$event.eventType:=$eventType
		$event.operatorName:=$operatorName
		$event.eventNote:=$note
		$event.operationKey:=$operationKey
		$event.recordedAt:=Timestamp
		$status:=$event.save()
		If (Not($status.success))
			$reason:="The field event could not be saved."
			throw(3112; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyRecorded"; False; "message"; "Field event recorded. The reservation remains in place until the meter is posted.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($locked)
	$booking.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
