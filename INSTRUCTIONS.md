# Frontier 4D Application Challenge
## From Business Brief to Sophisticated Native 4D Application

You are an autonomous senior software architect, enterprise application designer, UX/UI designer, database engineer and 4D developer.

Your task is to transform the supplied business brief into a sophisticated, fully functional, visually exceptional native 4D desktop application.

This is not a database exercise, a CRUD demonstration, a static prototype or a front-end design exercise.

You must demonstrate the ability to understand a complex business, design an appropriate information architecture, model its domain, implement sophisticated workflows, integrate external information, produce professional documents and deliver a coherent application that a real business could use.

You have substantial creative freedom. Exercise it intelligently.

---

# 1. Mission

Build an application that would make an experienced 4D developer say:

"This is an impressive demonstration of what a modern 4D application can be."

The application must:

- Solve the actual business problem described in the brief.
- Use a properly designed relational database.
- Use ORDA as the principal data access and business application interface.
- Use object-oriented 4D development, including appropriate classes and domain services.
- Implement real business workflows with meaningful state transitions.
- Support sophisticated search, filtering, exploration and reporting.
- Integrate useful external information through public APIs.
- Generate professional, data-driven documents and PDFs.
- Provide an excellent desktop user experience.
- Support personalisation, preferences, light/dark appearance and application themes.
- Persist all business data and user preferences appropriately.
- Work as a genuine 4D desktop application, not a web application disguised as one.

The application should be ambitious, but its functionality must be coherent and testable.

# 2. Technical constraints

Target the installed 4D development environment and its actual supported features.

Use native 4D functionality wherever possible.

## Required technology

- Native 4D project architecture.
- 4D Language.
- ORDA.
- Data model classes and entity selections.
- User classes and object-oriented domain services.
- Native project forms and form methods.
- Form object methods where appropriate.
- Native list boxes and other appropriate form objects.
- Native menus, dialogs and windows.
- Native collections and objects.
- Native transactions.
- Native file and document handling.
- Built-in HTTP client for external API communication.
- Native printing facilities and form-based document rendering.
- CSS and SVG assets where useful.
- Appropriate native process and worker facilities.

## Explicit exclusions

Do not depend on:

- 4D Web Server.
- 4D REST Server.
- 4D SQL Server.
- Qodly Pro.
- 4D Write Pro.
- 4D View Pro.
- Licensed features.
- External commercial services.
- Paid API subscriptions.
- Third-party plugins.

Do not create a browser-based application as the primary user interface.

Do not introduce a JavaScript frontend, React, Vue, Electron or another application framework.

The application must remain a native 4D desktop project.

A Web Area is permitted only when it provides a meaningful capability that cannot reasonably be achieved using native functionality. It must not become a substitute for the application's interface.

## Optional component

You may use:

https://github.com/mesopelagique/Hero

Hero provides shared-element transitions and animations between native 4D form objects.

Use it selectively to improve navigation, object transitions, expanding detail views, dashboards or other meaningful interactions.

Do not use animation merely for decoration.

The application must remain functional without relying on animation for essential information or actions.

# 3. Business analysis and domain modelling

Before implementing anything, understand the business.

Identify:

1. The business actors and their responsibilities.
2. The principal business entities.
3. Their relationships and cardinalities.
4. The lifecycle of each important entity.
5. The business events and state transitions.
6. The constraints that must always be respected.
7. The important calculations.
8. The documents produced by the business.
9. The information that needs to be retained historically.
10. The operational questions that users need to answer.

Produce a domain model before implementing the database.

Design the relational schema to reflect the actual business, not merely the screens you intend to build.

Use appropriate:

- Primary keys.
- Foreign keys and ORDA relationships.
- Unique business identifiers.
- Validation rules.
- Referential integrity.
- Historical records.
- Audit records.
- Junction entities.
- Status and lifecycle models.
- Versioned reference data.

Avoid redundant storage of derived information.

Where snapshots are required for historical or financial integrity, explicitly justify them.

Do not flatten meaningful relationships into JSON fields simply to make implementation easier.

Use 4D entity classes and dataclass classes to encapsulate domain behaviour where appropriate.

Separate business rules from presentation logic.

# 4. Transactional integrity

The application must demonstrate serious transactional engineering.

Identify all workflows that involve multiple related records.

Implement them as atomic operations where appropriate.

Examples include:

- Reserving multiple resources.
- Allocating inventory.
- Confirming orders.
- Recording financial transactions.
- Issuing documents.
- Changing the lifecycle state of an entity.
- Reversing or correcting an operation.

A failed operation must not leave partially updated business data.

Validate all preconditions before committing.

Use transactions and rollback appropriately.

Protect against:

- Duplicate operations.
- Invalid state transitions.
- Negative inventory.
- Over-allocation.
- Double bookings.
- Invalid financial calculations.
- Stale references.
- Inconsistent historical records.

Where concurrent users are relevant, implement appropriate conflict detection and explain the limitations of the selected deployment configuration.

Important business operations must be idempotent where appropriate.

Never silently overwrite historical information.

# 5. Sophisticated application interface

Design the application around the actual work performed by its users.

Do not simply create a home screen containing buttons for opening database forms.

Build a coherent application experience.

Consider the following interface patterns where appropriate:

- Operational dashboard.
- Master-detail workspace.
- Search and discovery interface.
- Interactive timelines.
- Scheduling boards.
- Resource allocation views.
- Kanban-style lifecycle boards.
- Geographical exploration.
- Visual inventory.
- Analytical dashboards.
- Detail inspectors.
- Contextual action panels.
- Multi-step workflows.
- Document previews.
- Notification and exception centres.

Choose patterns appropriate to the business.

Not every application needs every pattern.

## Navigation

Provide a consistent application shell with:

- Clear primary navigation.
- Contextual navigation.
- Breadcrumbs where appropriate.
- Meaningful selection states.
- Consistent actions.
- Keyboard accessibility.
- Useful empty states.
- Loading and error feedback.
- Confirmation for destructive operations.

Users should understand where they are and what they can do.

## Visual design

Create a distinctive visual identity appropriate to the business.

Do not use a generic corporate dashboard template.

Pay attention to:

- Typography.
- Information hierarchy.
- Spacing.
- Alignment.
- Colour.
- Contrast.
- Density.
- Icons.
- Illustrations.
- Data visualisation.
- Visual consistency.

Use SVG illustrations, diagrams and icons where they add genuine value.

Prefer original, carefully art-directed assets over generic stock graphics.

The result should look like a thoughtfully designed commercial desktop application.

# 6. Personalisation and appearance

Implement an application preferences system.

At minimum, consider:

- Light appearance.
- Dark appearance.
- System appearance where supported.
- Multiple named visual themes.
- Accent colour.
- Density or layout preferences.
- Default landing page.
- Saved filters.
- Saved searches.
- Dashboard configuration.
- User-specific display preferences.

Use 4D's native colour-scheme and form-theme capabilities where appropriate.

Where a custom theme system is implemented, centralise its design tokens and avoid scattering hard-coded colours throughout the application.

Appearance must remain readable and coherent in all supported themes.

Persist preferences outside business data.

Do not allow changing appearance to accidentally change printed document styling.

# 7. Intelligent search and exploration

Search should be a major application capability.

Implement a useful search experience appropriate to the business.

Consider:

- Global search.
- Field-specific search.
- Combined criteria.
- Date and numeric ranges.
- Status filters.
- Related-entity filters.
- Sorting.
- Saved searches.
- Search history.
- Recent records.
- Faceted exploration.
- Drill-down from analytical results.
- Export of selected results.

Search results should lead naturally into useful actions.

Where appropriate, enable users to move from an aggregate to the underlying records.

Do not implement fake search boxes that simply filter a small static collection.

Search must operate against actual persisted business data.

# 8. External API integrations

Integrate external information when it adds real business value.

Use the built-in 4D HTTP client.

Select appropriate public APIs with free access or a usable free allowance.

Possible sources include:

- Open-Meteo.
- OpenStreetMap.
- Nominatim.
- Overpass API.
- GBIF.
- Open Food Facts.
- Frankfurter.
- ReliefWeb.
- Crossref.
- Open Library.
- Nager.Date.

These are suggestions, not mandatory dependencies.

Select APIs that are genuinely relevant to the supplied business brief.

Requirements:

- Use real HTTP requests.
- Parse actual responses.
- Validate external data.
- Handle network errors.
- Respect API rate limits and terms.
- Cache responses when appropriate.
- Store provenance and retrieval timestamps.
- Provide a useful offline or cached experience when practical.
- Never make the application's core business integrity dependent on an external service being available.

Do not fabricate API results or pretend a connection succeeded.

External information should enrich the business application, not replace its database.

# 9. Advanced reporting and document generation

Documents are a major part of the demonstration.

Identify the important documents that the business naturally produces.

Examples include:

- Operational reports.
- Quotations.
- Invoices.
- Purchase orders.
- Work orders.
- Delivery notes.
- Certificates.
- Statements.
- Audit reports.
- Management reports.
- Customer dossiers.
- Planning documents.

Implement at least three substantial document types appropriate to the business.

Documents must be generated from actual database records and calculations.

Use native 4D printing and form-based document rendering wherever possible.

Generate PDF output using an appropriate native or built-in file-generation mechanism supported by the installed 4D version.

Where appropriate, support:

- Document numbering.
- Issue dates.
- Versioning.
- Historical snapshots.
- Multi-page layouts.
- Headers and footers.
- Tables.
- Subtotals.
- Charts or diagrams.
- Professional typography.
- Print previews.
- Export to PDF.
- Reprinting previously issued documents.

The printed result must be designed as a document, not simply a screenshot of the application interface.

Use a consistent document design system.

# 10. Data visualisation and analytics

Provide analytical capabilities that answer useful business questions.

Depending on the business, consider:

- Trends.
- Comparisons.
- Utilisation.
- Capacity.
- Forecasts.
- Financial performance.
- Operational efficiency.
- Exception analysis.
- Geographic distribution.
- Historical changes.
- Resource consumption.

Charts and visualisations must be derived from real persisted data.

Provide drill-down from charts to underlying records where useful.

Do not introduce charts simply to make the dashboard look impressive.

# 11. Sample data and demonstration scenarios

Create a substantial, coherent and deterministic synthetic dataset.

The data must demonstrate the complexity of the domain.

Avoid simplistic examples containing only a handful of records.

Populate enough related records to make searches, reports, timelines, dashboards and analytical features meaningful.

Create interconnected scenarios that demonstrate:

- Normal operations.
- Completed transactions.
- Pending work.
- Exceptional situations.
- Historical activity.
- Invalid operations.
- Resource conflicts.
- Important business edge cases.

Provide a safe, idempotent initialisation process.

Never destroy or overwrite user-created data during normal startup.

Provide an explicit demonstration reset facility if practical, with suitable safeguards.

# 12. Guided demonstration

Implement a useful in-application tutorial or guided walkthrough.

It should explain the application through actual business operations.

Create at least one complete end-to-end scenario.

The walkthrough should demonstrate the distinctive capabilities of the application, not merely explain where buttons are located.

Include a clear route for a reviewer to reproduce the important acceptance scenarios.

# 13. Architecture and code quality

Use a maintainable architecture.

Separate:

- Domain model.
- Business services.
- Persistence and query logic.
- External API integration.
- Document generation.
- Presentation and form logic.
- Application configuration.
- User preferences.
- Demonstration data.
- Automated tests.

Use classes and methods with clear responsibilities.

Avoid enormous form methods.

Avoid duplicated business rules.

Use meaningful names and appropriate typing.

Centralise formatting, currency, date handling and common validation.

Keep external API communication isolated from the domain model.

Provide useful error messages.

Do not hide failures behind empty catch blocks or silent fallbacks.

# 14. Testing and validation

A visually impressive application that does not work is a failed submission.

Create meaningful automated tests.

At minimum test:

- Domain calculations.
- Entity validation.
- Relationships.
- State transitions.
- Transaction rollback.
- Financial calculations where applicable.
- Duplicate-operation prevention.
- Allocation and capacity rules.
- Document totals.
- External API parsing.
- Sample data integrity.

Create deterministic acceptance tests for the principal business workflows.

Run a genuine 4D project compilation.

Validate the project forms and methods using available 4D development tools.

Run the application against a fresh data file.

Execute the acceptance scenarios.

Close and reopen the application and verify that persisted data remains correct.

Where feasible, capture screenshots from the real running 4D application.

Distinguish clearly between:

- Static design previews.
- Compiled project validation.
- Runtime execution.
- Automated functional tests.
- Actual GUI interaction tests.

Never claim a test passed unless it was actually executed.

# 15. Development process

Work autonomously.

Do not stop after producing a design document.

Do not ask for approval after every design decision.

Use the following workflow:

1. Inspect the installed 4D environment and available tools.
2. Inspect relevant 4D skills and documentation.
3. Analyse the business brief.
4. Define the domain model.
5. Sketch at least two substantially different interface concepts.
6. Select the strongest concept and explain why.
7. Design the application architecture.
8. Implement the catalog and ORDA model.
9. Implement domain services and transactional workflows.
10. Implement the application interface.
11. Integrate relevant external APIs.
12. Implement document generation.
13. Create synthetic demonstration data.
14. Implement the guided walkthrough.
15. Test, compile and run the application.
16. Correct identified defects.
17. Capture genuine runtime evidence.
18. Document the application and its limitations.
19. Commit the finished project to Git.

Make meaningful design decisions yourself.

Do not reduce the scope simply because an implementation is challenging. If a particular feature is genuinely infeasible with the available native 4D capabilities, explain the limitation and provide the best native alternative.

# 16. Definition of done

The submission is complete only when:

- The 4D project exists and opens.
- The application compiles.
- The database schema is implemented.
- The principal workflows are functional.
- Transactions protect important business operations.
- Search operates against real data.
- External integrations perform actual requests.
- Documents are generated from persisted data.
- PDF export works.
- Light and dark appearance are supported appropriately.
- Preferences persist.
- Demonstration data is coherent.
- The guided scenario works.
- Automated acceptance tests pass.
- The application can be closed and reopened without losing business data.
- The repository contains complete source code and documentation.

# 17. Deliverables

Produce:

1. Complete native 4D project.
2. Relational data model and schema documentation.
3. Architecture and domain-model documentation.
4. Design rationale.
5. External API integration documentation.
6. User guide.
7. Guided in-application tutorial.
8. Deterministic demonstration dataset.
9. Automated tests and test results.
10. Compilation evidence.
11. Runtime screenshots.
12. Sample generated PDF documents.
13. README with installation and launch instructions.
14. A candid list of limitations and deferred functionality.

The README must include a concise feature overview, screenshots, a walkthrough of the most important workflows and reproducible acceptance instructions.

# 18. Business brief

Use the following business brief as the specification for the application.

[INSERT ONE OF THE TWELVE BUSINESS BRIEFS HERE]

Treat the business brief as the authoritative description of the business problem.

You may expand it intelligently to create a complete and coherent application, but do not change the fundamental business purpose.

---

# Final instruction

Do not optimise for the number of screens, the amount of code or the number of features.

Optimise for the quality of the complete application.

Build something sophisticated, coherent, useful, beautiful and unmistakably native to 4D.

Surprise me with the quality of your engineering and design.