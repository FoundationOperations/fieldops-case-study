# FieldOps engineering case study

FieldOps is a public engineering case study about coordinating work for an
independent service business. The workflow, names, records, and schema in this
repository are fictional. They illustrate design decisions; they are not a
deployable copy of a private system.

This is a public edition describing lessons from an internally used private
tool, not a republished or sanitized copy of that tool.

Published by Eric Diaz through Foundation Operations LLC.

## Walkthrough · When can a job close?

A technician has finished a repair, but a warranty provider has yet to
confirm a claim. In this fictional example, the operator records the claim
reference and marks its status unknown. The job waits for evidence.

```mermaid
flowchart TD
    A[Work in progress] -->|Missing external fact| B[Awaiting external]
    B -->|Record observed status| A
    A -->|Planned work recorded| C[Ready for review]
    C -->|Closure checks pass| D[Closed]
```

Once the reconciler records the provider's response, work resumes. The
operator records the completed work and requests review. A reviewer can
close the job when the checks pass. The provider still owns the claim,
and closing the job says nothing about financial settlement.

[Follow the transitions](samples/workflow.json) · [Inspect the schema](samples/schema.sql)

## Service-business scope

The case study follows a service request from intake through review, job work,
external financial references, optional warranty follow-up, and closure. Its
focus is the boundary between an operational workspace and systems that remain
authoritative for accounting, payment, messaging, or warranty records.

Maintenance status: the narrative and synthetic samples are maintained as a
small portfolio artifact. They may be clarified when a design lesson changes,
but they are not a product roadmap or support promise.

## Eric's role

Eric Diaz was the product, engineering, and operations owner for the private
work that informed this case study. He directed requirements and architecture,
implemented portions of the system, made tradeoff decisions, reviewed changes,
and was accountable for deployment, verification, and operation.

The private implementation was collaborative and AI-assisted, and its history
contains multiple human and automated contributors. This repository does not
claim that Eric alone authored that implementation. The public narrative,
diagram, workflow fixture, and schema are newly written synthetic material,
created with AI assistance under Eric's direction and review.

## Problem

Service work crosses several kinds of records: what a customer asked for, what
the team accepted, what happened during the job, and what external systems say
about financial or warranty state. Treating every provider as one application
creates brittle coupling. Copying every provider record locally creates
competing sources of truth.

The design question is therefore: how can an operational workspace coordinate
the job while making authority and uncertainty explicit?

## Boundaries

FieldOps owns the request, job, work-event history, and references needed for
operators to understand the next action. It does not become the financial
ledger, payment processor, communications archive, or warranty authority.

The [architecture note](architecture.md) describes these boundaries without
revealing production topology, access paths, customer data, or vendor-specific
implementation details.

## Selected workflow

A representative request moves through review, acceptance, active work,
external follow-up when needed, final review, and closure. Every transition
records an operational event. External facts are stored as typed references
with an observed status, not copied as locally authoritative financial facts.

The [fictional workflow](samples/workflow.json) makes the state transitions
machine-readable. The [representative schema](samples/schema.sql) shows the
small local data model. Both were written from a blank page for this case study
and use reserved example identities.

## Measured outcomes and limitations

No measured business outcome is published. The proposed outcome claim known as
PGP-005 remains blocked because there is no approved baseline, measurement
method, sample, or publication authority. The same boundary applies to every
quantitative business result.

This repository supports claims about design intent, representative workflow,
and verification approach only. It does not prove production performance,
customer impact, adoption, reliability, or business value.

## Tradeoff

The central tradeoff is keeping financial authority outside the operational
model. That avoids a second financial truth and keeps the job model focused,
but it makes reconciliation and provider unavailability visible concerns.
Operators need clear unknown and stale states rather than a reassuring local
copy that may be wrong. See [ADR 001](decisions/001-source-of-truth.md).

## Failure and lesson

A recurring failure mode is drift: architecture prose, local state, and live
provider behavior can disagree. Another is treating green automated checks as
proof that a deployed workflow works at its real boundary.

The lesson is to name each source of truth and verify at the level of the claim.
Schema checks support schema claims; integration checks support boundary
claims; deployment evidence supports release claims; live read-back supports
operational claims. Current review controls improve that discipline, but they
did not govern every historical change. See [ADR 003](decisions/003-production-verification.md).

## Verification

Run the public repository checks locally:

```bash
bash tests/verify.sh
```

The command validates the repository structure, local links, disclosure text,
reserved example identities, JSON fixture, and executable SQL schema. It also
looks for credential-shaped text, private identifiers, and quantitative outcome
wording. It does not connect to private infrastructure or prove production
behavior.

GitHub Actions runs the same verification script on a GitHub-hosted runner with
read-only repository permission and no production credentials. Prerequisites
and support boundaries are in [SUPPORT.md](SUPPORT.md).

## Vendor boundaries

External providers own their platforms, records, and service behavior. Eric's
scope was the integration contract, local state boundary, review process, and
operational response. No provider interface, proprietary workflow, source code,
or documentation is reproduced here.

Individual private collaborators are not named because public attribution
authority was not established. Their omission is not a claim that they did not
contribute.

## Private-source disclosure

The production repository, history, customer records, interface, migrations,
topology, credentials, and access details remain private. Private material was
reviewed only to confirm high-level capability and decision evidence. No
private code, prose, migration, screenshot, interface, topology, access detail,
or Git history was copied into this repository.

The public samples use fictional identities and reserved example domains. The
[screenshot policy](screenshots/README.md) explains why no production captures
are included.

## Decision record

- [Source-of-truth boundary](decisions/001-source-of-truth.md)
- [Realtime boundaries](decisions/002-realtime-boundaries.md)
- [Production verification](decisions/003-production-verification.md)

## Licensing and participation

Documentation and diagrams are licensed under
[CC BY 4.0](LICENSE-DOCS). Original files in `samples/` and the local
verification script are licensed under the [MIT License](LICENSE). Private
source material is not included and is not covered by either license.

See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), and
[SUPPORT.md](SUPPORT.md) before proposing a change.
