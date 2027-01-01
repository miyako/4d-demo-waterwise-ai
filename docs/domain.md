# Waterwise domain and design

## Business model

Valley Water Cooperative's allocation officer manages seasonal entitlements;
the operations manager controls supply and restrictions; field operators and
meter readers record deliveries; member services explains balances; finance
applies approved tariffs. Members own entitlements and operate properties with
delivery points connected to channels.

A season has supply observations, reserves and a succession of approved policy
versions. An allocation version records the policy and the entitlement and
distributable-supply basis used to calculate each member's volume. Those
snapshots must be retained, rather than recalculated using today's rights.
New season registrations record an approver, initial supply and reserve, and
inclusive dates. Booking, restriction and total-supply observation dates must
fall within those bounds. Legacy seasons without dates remain unbounded.
Bookings reserve member allocation and channel capacity for a time interval;
dispatch and meter readings establish actual delivery. Corrections are
append-only, attributed and approved. Posted deliveries are charged using the
tariff effective at delivery. Restrictions identify affected bookings without
deleting them. Financial documents retain their issue-time basis.

Distributable supply is source supply less reserves and operating constraints.
Approved allocation totals must not exceed that volume. Bookings must not
exceed unconsumed allocation or concurrent route capacity. Simulations must
not write operational records. Policy approval, allocation version creation,
and impact recording require a single transaction and conflict detection.

## Interface direction

Two concepts were considered: a map-first network operations board, and a
ledger-first season workspace with a focused supply-to-allocation narrative.
The latter is better for reconciling scarce supply and preserving a clear
audit trail without making geographic data a prerequisite. A map could later
complement, rather than replace, the operational ledger.

## Implemented model and services

`Members` have many `Properties` and `DeliveryPoints`; each new property is
registered with a point owned by the same member. Existing unlinked points may
be linked explicitly. Each point belongs to a `Channel`, and
channels can share a `Pump`. A `Season` has many `PolicyVersions`, each with
immutable `AllocationLines` snapshotting entitlement, priority and allocated
volume. `Bookings` connect a point to a season and time window. `Tariffs` are
effective-dated; each posted `DeliveryReading` snapshots the rate and charge.
`MeterCorrections` link the original and corrected reading and approver.
`Restrictions` record channel/date/time capacity limits and retain junction
rows for potentially affected members and scheduled bookings.
`BookingCancellations` retain reason and operation identifier.
`EntitlementChanges` retain the old and new entitlement and priority, reason
and approver; changes affect future simulations, not approved snapshots.
`FieldEvents` append dispatch, interruption and resumption entries to a
booking, recording the operator, note and submission time.
`MemberChanges` retain names before and after registration or rename;
new members have zero rights until separately approved. `CropPlans` relate a
property to a season; `ServiceAgreements` retain non-overlapping effective
periods and terms. These latter records are informational, not booking gates.
`PropertyChanges` record old and new names; property registration retries
compare against the original name even after subsequent renames.
`PropertyTransfers` record the previous and new member, reason, self-reported
operator and timestamp. Transfers move every linked point atomically and reject
outstanding bookings. New bookings snapshot their member. Legacy bookings
resolve through their point until the first transfer, which freezes their
member in the same transaction before changing ownership. Historical meter
corrections and statements therefore remain with the original member. Rights
stay with members; crop plans and informational agreements stay with properties.
`CropPlanChanges` retain the old and new crop and area, reason and timestamp;
recording retries compare against the original values after amendments.
`AgreementChanges` retain previous and new terms and effective dates, a reason
and timestamp; the current period must not overlap another agreement for the
same property. Creation retries compare against the original values after
amendments. `AgreementRevocations` permanently end coverage before an
effective date while retaining the original terms and prior coverage. New or
amended agreements may occupy the released period, but cannot overlap remaining
coverage. Revocations are not backdated or reversible, and their operator is
self-reported. Neither crop nor agreement amendment attribution is authenticated.
`SupplyObservations` are historical total supply measurements, not additive
reservoir inventories. `Reservoirs` and `ReservoirReadings` separately retain
individual storage observations, bounded by the registered capacity; they do
not automatically determine available supply or allocation.
`ReservoirReadingCorrections` retain prior and revised storage, a reason,
self-reported operator and timestamp; retrying the original observation checks
its original storage, even after correction.
`ChannelMeasurements` retain daily measured inflow,
total outflow, observer and source note. Dated water-use reports show posted
member deliveries separately from apparent inflow-minus-outflow balances,
report measurement coverage and do not sum potentially connected channels.
`ChannelMeasurementCorrections` retain prior and revised volumes, a reason,
self-reported operator and timestamp; current report calculations use the
latest volumes. Recording retries compare the original values even after
correction. These balances are not verified leakage and can reflect storage
change.
`PumpOutages` record unavailable windows. `WeatherCache`
contains contextual external model data, not business supply.
`IssuedDocuments` retain the content, number, policy, member, issue time and
approver for authorized certificates and member accounts. Reprints rebuild
from the saved content snapshot; the original PDF bytes are not retained.
`TariffApprovals` link new future-effective rates to an approver and timestamp.
`SeasonRegistrations` link newly created seasons to their approver and operation
identifier; the seeded legacy season predates this audit.
`ApproverEvents` retain the actor, target, action, reason and timestamp for
account changes, never passwords. All enabled approvers have equal authority;
the last enabled account cannot be disabled and password changes are
self-service. The initial bootstrap predates this audit.
The synthetic starting tariffs predate that audit and are explicitly labeled.
To avoid retroactively changing posted charges, a new tariff is rejected if
any delivery is already posted on or after its effective date.

The `AllocationScenario` class is read-only and calculates whole kL, with
deterministic residual distribution. The operator may enter an additional
volume withheld for operational constraints and must provide its basis.
This is separate from reserves, is not derived automatically from network
restrictions or reservoir readings, and must not double-count a reserve.
`Policy_Commit` snapshots the amount and basis; legacy null values mean zero.
It recomputes a preview,
checks the expected revision and current obligations, then creates the policy
and all member snapshots in one transaction. Booking checks the maximum
simultaneous channel flow and shared-pump flow at interval boundaries, as well
as restrictions, outages and member obligations. Delivery posting replaces a
scheduled volume with actual metered volume for balances; corrections append
revisions. The stored charge is the rounded product of actual kL and the
effective cents-per-ML rate divided by 1,000. A measured over-allocation is
retained and flagged instead of being suppressed.

The channel capacity plan partitions a day at all relevant booking,
restriction and shared-pump outage boundaries. It shows the minimum remaining
channel and pump flow and flags existing overcommitment; it is read-only and
does not replace the booking service's checks.

Dispatch does not release the reserved capacity or alter the booked volume.
After dispatch the operator must post the actual meter reading rather than
cancel the booking; interruptions require a reason and may be resumed.

Services use a common global semaphore and entity locks to serialize
cooperating operations; they do not prevent arbitrary direct database writes.
Operation identifiers protect retries, and transactions protect multi-record
state changes. Account operation identifiers instead reject duplicates and
require the user to verify the resulting state. Local approvers use 4D password
hashing, but there is no role segregation, recovery or production security
assessment.
Season reconciliation and water-use reports are generated from current records;
loss is explicitly unavailable without upstream measurements.

## Implementation boundary

The business model above is the intended model, not a claim that every entity
or workflow is implemented. Refer to the README for missing features,
deployment limitations and validation evidence.
