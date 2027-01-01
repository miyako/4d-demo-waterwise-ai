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

## Implementation boundary

The domain above is the intended model, not a claim that every entity or
workflow is implemented. Refer to the README for the current executable scope
and validation evidence.
