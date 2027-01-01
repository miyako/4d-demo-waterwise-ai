# Waterwise

**Status: incomplete operational prototype. Do not use for real water decisions.**

Waterwise is a native 4D desktop exploration of seasonal irrigation supply,
allocation and delivery. A synthetic cooperative has 12 members and properties,
crop plans and agreements, two reservoirs, three channels and pumps, delivery points and
effective-dated tariffs.

![Native 4D season workspace showing a priority allocation scenario](site/public/images/season-runtime.png)

The image is a real 4D form capture using synthetic test data, composited onto
a light background. [Dark appearance](site/public/images/season-dark-runtime.png),
[delivery schedule](site/public/images/schedule-runtime.png),
[channel capacity plan](site/public/images/capacityplan-runtime.png),
[reservoir desk](site/public/images/reservoir-runtime.png),
[reservoir correction](site/public/images/reservoircorrection-runtime.png),
[season selector](site/public/images/seasonpicker-runtime.png),
[approver accounts](site/public/images/approverdesk-runtime.png),
[meter desk](site/public/images/meterdesk-runtime.png) and
[field log](site/public/images/fieldlog-runtime.png),
[property desk](site/public/images/propertydesk-runtime.png),
[property name history](site/public/images/propertyhistory-runtime.png),
[property transfer](site/public/images/propertytransfer-runtime.png) and
[crop plans and agreements](site/public/images/farmdesk-runtime.png),
[crop amendments](site/public/images/cropamend-runtime.png),
[agreement amendments](site/public/images/agreementamend-runtime.png),
[agreement revocation](site/public/images/agreementrevoke-runtime.png),
[water-use desk](site/public/images/channelbalance-runtime.png),
[channel corrections](site/public/images/channelcorrection-runtime.png),
[issued-document history](site/public/images/documenthistory-runtime.png) and
[tariff desk](site/public/images/tariffdesk-runtime.png)
captures are also available. They are not evidence of mouse-driven acceptance testing.

## Run and explore

Open `Project/Waterwise.4DProject` in 4D 21.3 LTS and create a **new data
file**. On first launch the app seeds synthetic data only when business tables
are empty; it never resets an existing store. Create the first local approver
when prompted and retain the credentials: account recovery is not implemented.
**Accounts** lets an enabled approver create, disable or re-enable accounts and
change their own password; each change requires a reason. Every enabled
approver has the same account-management authority.

1. Use **Change season** to select a season or register one with approver
   credentials and inclusive dates. New seasons require an approved policy
   before bookings. Use **Walkthrough** in the season workspace for the demonstration. Preview
   proportional and priority allocations; previews are read-only. Enter any
   additional withholding in ML and explain its basis before previewing.
   This manual deduction is separate from reserves: do not enter the same
   volume twice. Approve a
   preview with the local approver to save a policy revision and allocation
   snapshots, including the withholding and its basis. **Policy history**
   displays earlier revisions. Changing seasons resets the scenario withholding
   to zero; re-enter it when needed.
2. Record an observation in **Supply ledger** and copy it to a scenario.
   The ledger's **Reservoir readings** desk separately registers reservoirs
   and records their measured storage. Correct a selected reading with an
   operator and reason; the previous storage is retained. An individual reading is not treated
   as total available supply. Approval is a separate action. Use **Delivery schedule** to book against
   remaining allocation, concurrent channel and shared-pump capacity, pump
   outages and channel restrictions. **Capacity plan** shows the selected
   channel's interval-by-interval headroom, overcommitments and bookings.
   It is a read-only snapshot; booking rechecks all constraints.
3. Select a delivery and open the meter desk. Its field log records dispatch,
   interruptions and resumption with operator notes; post readings or approve a
   correction at the desk. A tariff effective on the delivery date determines
   the charge. **Tariffs** in the schedule lets an approver add a future rate;
   the preloaded demonstration rates have no approval record.
   Restrictions snapshot affected members and scheduled bookings; cancellation
   requires a reason and retains both the booking and its impact history.
   The schedule's **Water use & loss** desk records measured daily channel
   inflow and total outflow, compares their apparent balance and exports a
   dated report alongside actual member deliveries. Select a measurement to
   correct its volumes with a reason and retained correction history; recalculate
   the report to use the current values.
4. Search the persisted **Members & reports** register, create or rename a
   member, register properties and their delivery points, rename properties
   with retained name history, transfer a property and its points, and record or amend crop plans
   or service agreements. **Revocation** records an effective date, operator
   and reason while retaining the agreement and its prior coverage. A new member begins with zero entitlement; an
   approver must change rights and approve a new allocation before booking.
   Issue an allocation certificate or member account with approver credentials;
   the application retains a numbered content snapshot for later reprinting.
   If PDF export fails, the issued document remains available in **Issued
   documents**. Season reconciliation and water-use PDFs use current data.
   Exports go to the user's Documents folder. **Appearance** saves light, dark
   or inherited settings outside business data.

The **Weather** action fetches illustrative current conditions for the
Shepparton area from [Open-Meteo](https://open-meteo.com/) with 4D's HTTP
client. It stores retrieval time and source, reuses successful results for the
local calendar day, and labels older cached data if a later request fails.
Weather is contextual and never changes allocations. Open-Meteo data is
attributed under [CC BY 4.0](https://open-meteo.com/en/licence); the free
endpoint is for non-commercial use under its [terms](https://open-meteo.com/en/terms).

## Evidence and validation

4D 21.3 LTS build 100719 compiled the project:
[compile result](docs/evidence/compile-4d-21-3.json).
[Fresh-data](docs/evidence/acceptance-fresh.json) and
[reopened-data](docs/evidence/acceptance-reopened.json) interpreted tests, and
[fresh](docs/evidence/acceptance-compiled-fresh.json) and
[reopened](docs/evidence/acceptance-compiled-reopened.json) compiled-mode
tests, cover
calculations, season registration and date bounds, approval and rollback, capacity and its interval plan, restrictions, meter correction,
tariff approval and effective dates, supply and reservoir observations and corrections, cancellation, entitlement changes, field-event
transitions, member and property registration, rename and transfer history, crop and
agreement amendments and revocations and their retained histories,
measured channel balances, channel corrections and latest-revision delivery totals,
issued-document snapshots and reprints, approver changes, report calculations, search and
preference persistence. These are
**targeted automated tests**, not the full business acceptance suite. They
include a reduced-inspection scenario with a 25 ML additional withholding: approve a baseline, record reduced
supply, compare both read-only policies, approve the new policy and verify
the original allocation snapshot remains unchanged. The live weather request and subsequent cache reuse
were exercised separately. Native PDF output was opened and inspected; a
42-line pagination check with a 100-character unbroken value produced two
pages with all numbered lines and characters present.
One additional 4D process held the shared guard while an approval was
attempted; the approval was rejected without writing a policy. This is not a
comprehensive concurrency test.
Existing pre-season-schema and pre-revocation-schema test data files were
also opened with newer schemas and retained their prior records. A
[pre-withholding data file](docs/evidence/constraint-legacy.json) was opened
with the newer schema; its null withholding is interpreted as zero.
[A separate fresh-data check](docs/evidence/approver-last.json) confirms that
the last enabled approver cannot be disabled.

Sample native PDFs generated from synthetic persisted records:
[allocation certificate](docs/evidence/sample-pdfs/allocation-certificate.pdf),
[member account](docs/evidence/sample-pdfs/member-account.pdf), and
[season reconciliation](docs/evidence/sample-pdfs/season-reconciliation.pdf),
and [water use and channel balance](docs/evidence/sample-pdfs/water-use-channel-balance.pdf).
The certificate and account are numbered issued snapshots; the other two
are live-data demonstration reports. Reprinting rebuilds a PDF from the saved
content, not the original PDF bytes, so identical future rendering is not
guaranteed.

To reproduce the automated tests with the installed macOS tool4d, use a
**disposable new data file**: the tests create approvals, bookings and
disposable approver accounts.

```sh
TOOL4D="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
mkdir -p Data
rm -f compile.json test-report.json approver-last-report.json
"$TOOL4D" --project "$PWD/Project/Waterwise.4DProject" \
  --opening-mode=interpreted --startup-method=COMPILE_Check --dataless --skip-onstartup
"$TOOL4D" --project "$PWD/Project/Waterwise.4DProject" \
  --opening-mode=interpreted \
  --startup-method=TEST_Run --data "$PWD/Data/Acceptance.4DD" \
  --create-data --skip-onstartup
"$TOOL4D" --project "$PWD/Project/Waterwise.4DProject" \
  --opening-mode=interpreted \
  --startup-method=TEST_ApproverLast --data "$PWD/Data/ApproverLast.4DD" \
  --create-data --skip-onstartup
```

Inspect `compile.json`, `test-report.json` and `approver-last-report.json`; a
zero process exit or a stale report is not proof. To test reopening, remove
`test-report.json` and repeat the `TEST_Run` command without `--create-data`,
then inspect the newly generated report. `TEST_ApproverLast` requires a
separate fresh data file. To test compiled mode, first compile as above,
remove `test-report.json`, and run `TEST_Run` with `--opening-mode=compiled`
and a separate new data file, then remove the report and reopen that file.
Inspect `compiledMode` and `allPassed` in each newly generated report.
No GUI click test is claimed.

## Feature site and brochure

The supplementary [Astro feature site](https://miyako.github.io/4d-demo-waterwise-ai/)
and [illustrated brochure](site/public/waterwise-brochure.pdf) include an
original generated illustration and actual 4D form captures. The brochure is
a static overview, not one of the native business reports.

```sh
cd site
npm ci
npm run build
```

## Limitations

See [domain and architecture notes](docs/domain.md). Full member and
infrastructure maintenance, reservoir loss measurement, comprehensive analytics,
and production-grade identity and security controls are not
implemented. Pump outages overlapping scheduled deliveries are rejected until
the commitments are reviewed and cancelled; channel restrictions instead
retain an impact snapshot. Bookings and restrictions are same-day windows.
Restrictions are not yet editable or revocable. The sample dataset and
walkthrough are limited, and full interaction, concurrency, security and
cross-platform validation remain outstanding. Semaphores protect cooperating
services, not direct writes that bypass them. Appearance depends on the
platform's 4D theme support.

Additional withholding is an operator-entered volume, not an automatic
conversion of restrictions, pump capacity, outages or reservoir readings.
It must be assessed separately from reserves and revisited when conditions
change. Legacy policy versions predate this field and are reported as zero.

Approver administration is local and single-role: all enabled approvers can
create, disable and re-enable accounts. Password changes require the account's
current password and are self-service only. There is no account recovery,
rate limiting, separation of duties or security assessment. If all usable
credentials are lost, the application cannot recover access. Duplicate account
operation identifiers are rejected rather than replayed; refresh to verify state.

The capacity plan includes scheduled and posted bookings across seasons, as
the booking check does. Shared-pump flow includes other channels, while the
booking list shows only the selected channel. The plan does not reserve
capacity or establish member allocation; recalculate after operational changes.
New season dates bound delivery bookings, total-supply observations and
restrictions, but overlapping seasons are permitted and dates cannot yet be
amended. The original demonstration season and older data have no date bounds.
Reservoir readings retain storage observations, their self-reported observers
and correction histories, but do not calculate usable supply, reservoir loss
or transfers. Corrections change storage only; the date, original observer and
note cannot be amended. Reservoir capacity and readings cannot be removed,
and capacity cannot be amended. Reservoirs are seeded only in new stores;
register them manually in existing data files.

Field-event times are submission timestamps, not independently verified
occurrence times. Dispatch retains the booking's full capacity and allocation
reservation until the actual reading is posted; dispatched bookings cannot be
cancelled. Operator names are self-reported, not authenticated.
Crop plans and agreements are informational and do not enforce eligibility or
change allocations. Amendments retain their previous values and reason, but
operator attribution is not authenticated. Revocation ends coverage before its
effective date, which must be today or later and within the original period.
Revocations cannot be reversed or amended; their operator is self-reported.
Remaining agreement coverage for the same property cannot overlap. Older unlinked points can be linked when
registering a property, provided member and channel match. New properties
currently have one point. Transfers take effect immediately, move all linked
points and require all their bookings to be posted or cancelled first. Existing
bookings retain their original member; entitlements stay with their members,
while crop plans and informational agreements remain with the property. Review
those agreements separately. Transfer operators are self-reported, not
authenticated; scheduled transfers and member removal are unavailable.
Channel balances are apparent differences between operator-entered inflow and
**total** outflow, not verified leakage: storage changes and incomplete
measurements matter. Coverage is shown, missing data is not zero, and channel
totals are not summed across a potentially connected network. One measurement
per channel and date is supported; volumes can be corrected with retained
history, but the channel, date, original observer and note cannot be changed,
and measurements cannot be removed. Correction operator names are self-reported.
New tariffs start after the current date and are rejected if any delivery has
already been posted on or after the proposed effective date, even if a later
rate would supersede it. Tariffs cannot yet be amended or withdrawn.

## Work measurement

At 2027-01-01 18:07:54 JST, elapsed wall time since this session began at
15:49:29 was 2 hours 18 minutes 25 seconds. The local session usage log at that
boundary recorded 115,392,981 input tokens (including 114,186,299 cache-read
and 1,204,138 cache-write tokens) and 500,528 output tokens across 848 model
requests. These are cumulative request tokens, not unique context; later work
and separate image-generation usage are excluded. This is a snapshot, not a
complete final tally.
