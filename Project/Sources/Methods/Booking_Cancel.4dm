#DECLARE($bookingID : Integer; $cancellationReason : Text; $operationKey : Text) -> $result : Object
var $booking : cs.BookingsEntity
var $cancellation : cs.BookingCancellationsEntity
var $status : Object
var $reason : Text
var $guardHeld; $bookingLocked; $transactionOpen : Boolean
$result:=New object("ok"; False; "message"; "")
$guardHeld:=False
$bookingLocked:=False
$transactionOpen:=False
$reason:="The booking could not be cancelled."
Try
	If (($cancellationReason="") | ($operationKey="") | (Length($operationKey)>80))
		$reason:="A cancellation reason and operation identifier are required."
		throw(2951; $reason)
	End if
	If (Semaphore("WaterwiseAllocation"))
		$reason:="Another allocation operation is in progress. Try again."
		throw(2952; $reason)
	End if
	$guardHeld:=True
	$booking:=ds.Bookings.get($bookingID)
	If ($booking=Null)
		$reason:="The booking no longer exists."
		throw(2953; $reason)
	End if
	$status:=$booking.lock()
	If (Not($status.success))
		$reason:="The booking is busy."
		throw(2954; $reason)
	End if
	$bookingLocked:=True
	$status:=$booking.reload()
	If (Not($status.success))
		$reason:="The booking could not be refreshed."
		throw(2955; $reason)
	End if
	$cancellation:=ds.BookingCancellations.query("operationKey === :1"; $operationKey).first()
	If ($cancellation#Null)
		If (($cancellation.bookingID#$bookingID) | ($cancellation.cancellationReason#$cancellationReason))
			$reason:="This operation identifier belongs to a different cancellation."
			throw(2956; $reason)
		End if
		$result:=New object("ok"; True; "alreadyCancelled"; True; "message"; "This booking was already cancelled.")
	Else
		If ($booking.bookingState#"scheduled")
			$reason:="Only a scheduled booking can be cancelled."
			throw(2957; $reason)
		End if
		If (ds.FieldEvents.query("bookingID = :1"; $booking.ID).length>0)
			$reason:="This booking has been dispatched. Post its actual meter reading instead of cancelling."
			throw(2960; $reason)
		End if
		ds.startTransaction()
		$transactionOpen:=True
		$cancellation:=ds.BookingCancellations.new()
		$cancellation.booking:=$booking
		$cancellation.cancellationReason:=$cancellationReason
		$cancellation.operationKey:=$operationKey
		$cancellation.cancelledAt:=Timestamp
		$status:=$cancellation.save()
		If (Not($status.success))
			$reason:="The cancellation audit could not be saved."
			throw(2958; $reason)
		End if
		$booking.bookingState:="cancelled"
		$status:=$booking.save()
		If (Not($status.success))
			$reason:="The booking state could not be updated."
			throw(2959; $reason)
		End if
		ds.validateTransaction()
		$transactionOpen:=False
		$result:=New object("ok"; True; "alreadyCancelled"; False; "message"; "Booking cancelled; its audit and restriction impacts are retained.")
	End if
Catch
	If ($transactionOpen)
		ds.cancelTransaction()
	End if
	$result.message:=$reason
End try
If ($bookingLocked)
	$booking.unlock()
End if
If ($guardHeld)
	CLEAR SEMAPHORE("WaterwiseAllocation")
End if
