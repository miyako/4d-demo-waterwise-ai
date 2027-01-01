# Waterwise

**Status: incomplete prototype. Do not use for operational water decisions.**

Waterwise explores a native 4D desktop application for an irrigation
cooperative. The current prototype creates a demonstration season and twelve
synthetic members, then calculates a **read-only proportional shortage
scenario** from persisted entitlements. It does not create approved allocations.

![Actual 4D runtime form capture, composited onto a light background](site/public/images/season-runtime.png)

The image is a capture of the native form in a running 4D instance, with its
transparent background composited onto light grey. It is not evidence of a
mouse-driven acceptance test.

## Run the prototype

Open `Project/Waterwise.4DProject` in 4D 21.3 LTS and create a new data file.
On the first launch, the application seeds an empty database with synthetic
records in a transaction. It will not seed over a partially populated store.
Choose **Simulate reduced supply** to see a proportional share for each member
using 700 ML source supply less 100 ML reserve. The result is a preview only;
values are rounded for display and no allocation is approved or saved. The
scenario supply is currently fixed in code.

The demonstration has 1,260 ML in entitlements, so the 600 ML scenario
distributes at 600/1,260 of each entitlement before display rounding. Close and
reopen the same data file to retain the seeded records.

## Evidence and validation

The project was compiled with 4D 21.3 LTS build 100719; the
[compile result](docs/evidence/compile-4d-21-3.json) reports success and no
errors. The [fresh-data test](docs/evidence/acceptance-fresh.json) and
[reopened-data test](docs/evidence/acceptance-reopened.json) check seed
idempotency, member count, the scenario's supply and entitlement totals,
invalid reserve rejection and unchanged member count. These are narrow
prototype checks, **not** acceptance tests for the full brief. No GUI click
test or compiled-mode execution was performed.

To reproduce with the installed macOS tool4d (use a new data-file path):

```sh
TOOL4D="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"
mkdir -p Data
"$TOOL4D" --project "$PWD/Project/Waterwise.4DProject" \
  --startup-method=COMPILE_Check --dataless --skip-onstartup
"$TOOL4D" --project "$PWD/Project/Waterwise.4DProject" \
  --startup-method=TEST_Run --data "$PWD/Data/Acceptance.4DD" \
  --create-data --skip-onstartup
```

Inspect `compile.json` and `test-report.json`; process exit alone is not a
test result. Run the second command again without `--create-data` to exercise
the same persisted records.

## Feature site and brochure

The supplementary [Astro feature site](https://miyako.github.io/4d-demo-waterwise-ai/)
includes the real 4D form capture and an original generated illustration.
The [illustrated brochure](site/public/waterwise-brochure.pdf) is a static
one-page overview rendered from the Astro brochure page, not a document
generated from 4D business data.

```sh
cd site
npm ci
npm run build
```

## Scope still missing

The [domain and design notes](docs/domain.md) describe the intended model.
The implemented catalog contains only members and seasons; it does not yet
model their full relationships. Policy comparison and approval, historical
allocation versions, restrictions and their impacts, delivery requests and
capacity constraints, meter correction audit, tariff effective dating,
billing, documents and native PDF export, external APIs, search, analytics,
preferences, themes, and an in-application tutorial are **not implemented**.
The required end-to-end acceptance scenarios, full relational model, runtime
interaction testing and production readiness remain outstanding.

## Work measurement

At 2027-01-01 15:56:46 JST, elapsed wall time since this session began at
15:49:29 was 7 minutes 17 seconds. The local session usage log at that
boundary recorded 4,307,975 input tokens (including 4,188,253 cache-read and
119,584 cache-write tokens) and 23,018 output tokens across 46 model requests.
These are cumulative request tokens, not unique context; later work and any
separate image-generation usage are excluded. This is a snapshot, not a
complete final tally.
