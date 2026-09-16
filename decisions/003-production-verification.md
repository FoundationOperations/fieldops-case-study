# ADR 003: Separate code, deployment, and live verification

## Context

Automated checks can prove code-level properties without proving that the
intended release is deployed or that an external boundary works in its live
environment.

## Alternatives

- Treat a green test suite as sufficient production evidence.
- Verify only through manual operation.
- retain automated gates while recording deployment identity and targeted live
  read-back separately.

## Decision

Use distinct evidence for distinct claims. Code and schema checks support local
behavior. Integration checks support boundary behavior under controlled
conditions. Deployment identity supports what was released. Targeted live
read-back supports current operational claims.

## Tradeoff

The evidence is more honest and diagnosable, but release review has more than
one checkpoint. Some live checks also require access that a public repository
must not contain.

## Failure mode

A test can stay green while a private configuration, provider response, or
deployed revision differs from the tested condition. Documentation can then
repeat an intended design as though it were observed reality.

## Verification

For each claim, record the artifact and boundary that can actually prove it.
Compare the deployed identity with the reviewed revision, then perform a narrow
read-back for the live behavior being claimed. Avoid turning a provider
acknowledgement into proof of end-to-end completion.

## Current limitation

This repository has no production access and intentionally performs no live
check. Its local verification covers only the synthetic public artifacts.
