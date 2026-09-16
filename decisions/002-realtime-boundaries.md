# ADR 002: Treat realtime delivery as a hint

## Context

Operators benefit from prompt updates, but delivery channels can disconnect,
duplicate a message, or reorder messages. A transient channel is a poor source
of truth.

## Alternatives

- Make each delivered message the authoritative state transition.
- Poll every provider and local record continuously.
- Persist local state first, then emit a hint that causes consumers to refetch.

## Decision

FieldOps persists the work event and resulting job state before attempting a
realtime hint. The hint identifies the affected job but does not contain the
only copy of the state. A consumer refetches the durable record and handles a
duplicate hint safely.

## Tradeoff

This design tolerates missing and repeated hints, but clients need refetch and
reconciliation behavior. The interface may briefly show an older state while a
hint or refresh is delayed.

## Failure mode

If a hint is emitted before the durable write, a consumer can refetch an older
record and falsely conclude that it is current. If the hint carries authority,
different consumers can disagree after reconnecting.

## Verification

Integration checks should delay, duplicate, drop, and reorder hints while
asserting that durable state remains authoritative. Operational verification
should read back the stored event and the consumer-visible state rather than
accepting an acknowledgement alone.

## Current limitation

The public workflow fixture describes transitions but does not implement a
realtime transport. It therefore demonstrates the boundary, not transport
reliability.
