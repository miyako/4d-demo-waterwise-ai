## 11. Waterwise --- irrigation cooperative and water allocation

**Business:** Valley Water Cooperative distributes irrigation water to
farms through a network of reservoirs, canals, pumps, and metered
delivery points. During dry periods, allocation rules and delivery
records must be transparent to members.

**Product objective:** Build a water operations application that
connects member entitlements, seasonal allocations, available supply,
delivery bookings, meter readings, infrastructure constraints, and
billing.

**Core users:** Water operations manager, allocation officer, field
operator, meter reader, member services officer, finance clerk.

**Principal workflows:** 1. Maintain members, properties, delivery
points, water rights/entitlements, crop plans, and service agreements.
2. Configure a season with source volumes, reserves, allocation policy,
restrictions, and effective dates. 3. Calculate member allocations from
entitlement and approved seasonal policy; preserve the calculation
basis. 4. Record reservoir and channel supply observations and
operational restrictions. 5. Accept delivery requests with requested
volume, time window, route/channel, and delivery point. 6. Schedule
deliveries against channel capacity, pump availability, flow limits, and
competing bookings. 7. Record dispatch, meter readings, actual delivered
volume, interruptions, and operator notes. 8. Reconcile member balances
and calculate charges from approved tariffs and actual delivery records.
9. Model shortage scenarios using alternative allocation policies
without writing operational records. 10. Issue member statements and
seasonal allocation certificates.

**Rules the application must enforce:** - Allocations cannot exceed the
season's distributable supply after reserves and constraints. - A
delivery booking cannot exceed the member's remaining allocation or the
channel's capacity. - A simulation is read-only; committing a policy
requires authorisation and records the policy version and impact. -
Meter corrections require reason, original value, corrected value, and
approver. - Charges are derived from posted deliveries and the tariff
version effective at the time. - A supply restriction must identify
affected members and bookings and must not silently delete commitments.

**Key screens and outputs:** Season dashboard; supply ledger; member
entitlement register; allocation calculator; shortage simulator;
delivery schedule; channel capacity plan; meter-reading desk; member
account; seasonal certificate; water-use and loss reports.

**Demonstration scenario:** Available supply is reduced after a
reservoir inspection. The allocation officer compares proportional and
priority-based shortage policies, commits one policy with approval, and
the system recalculates remaining member allocations while retaining the
prior allocation version.

**Acceptance evidence:** Supply and allocation reconciliation; capacity
constraints; read-only simulation; policy versioning; meter correction
audit; tariff effective dating; restriction impact; restart persistence.
