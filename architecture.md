# Representative architecture

This architecture separates operational coordination from external systems of
record. It is intentionally generic and does not describe a production network,
deployment, or access path.

```mermaid
flowchart LR
    Requester[Requester] -->|submits request| Workspace[FieldOps workspace]
    Operator[Operator] -->|reviews and records work| Workspace
    Workspace -->|durable work events| EventLog[Operational event history]
    Workspace <-->|reference and reconcile| Accounting[Accounting authority]
    Workspace <-->|status reference| Payment[Payment authority]
    Workspace <-->|delivery request and status| Messaging[Messaging provider]
    Workspace <-->|case reference| Warranty[Warranty authority]
```

## Text equivalent

A requester submits a service request to the FieldOps workspace. An operator
reviews the request and records job work in that workspace. The workspace
writes a durable operational event history. It exchanges references and
reconciliation data with an external accounting authority, observes status
from a payment authority, asks a messaging provider to deliver communications,
and may retain a reference to a warranty case. The external systems remain
authoritative for their own records.

## Ownership boundaries

| Record | Authority | Local responsibility |
| --- | --- | --- |
| Service request | FieldOps | Validate intake and retain operational context |
| Service job | FieldOps | Track accepted scope and current work state |
| Work event | FieldOps | Preserve an append-only account of transitions |
| Financial record | External accounting system | Retain a reference and reconcile observed state |
| Payment state | External payment system | Retain an observed status without inventing settlement |
| Message delivery | External messaging system | Record the request and provider reference |
| Warranty case | External warranty system | Link the case without duplicating its authority |

## Trust and failure boundaries

External status can be missing, stale, duplicated, or delivered out of order.
FieldOps represents those conditions explicitly. A provider acknowledgement is
not treated as local job completion, and a local transition does not rewrite an
external financial fact.

The workflow writes local state before emitting a realtime hint. Consumers use
the hint to refetch durable state, so a dropped or duplicated hint does not
become the record. This choice is discussed in
[ADR 002](decisions/002-realtime-boundaries.md).

## What this diagram does not claim

The diagram is a representative design, not deployment evidence. It omits
private infrastructure, network relationships, authentication details,
customer data, and provider-specific APIs. The prose is the accessible
equivalent of the Mermaid diagram; no meaning depends on rendering the image.
