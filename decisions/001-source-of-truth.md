# ADR 001: Keep financial authority external

## Context

Operators need financial context while coordinating a service job, but the
accounting system remains responsible for the financial record. A local copy
can become stale or be mistaken for authority.

## Alternatives

- Duplicate the complete financial model in FieldOps.
- Require operators to coordinate all job work inside the accounting system.
- Split authority by keeping operational work local and financial facts
  external.

## Decision

FieldOps owns requests, jobs, and work events. It stores typed references to
external financial records and an explicitly observed status. Reconciliation
refreshes the observation; it does not promote the local reference into a
ledger.

## Tradeoff

The model avoids competing financial truth and keeps operational concepts
small. In exchange, provider availability, stale observations, and
reconciliation are first-class concerns.

## Failure mode

A successful local job transition can be mistaken for a successful external
financial transition. Cached external status can also outlive the fact it
describes.

## Verification

Contract checks should prove reference shape and error handling. Reconciliation
checks should compare local observations with provider read-back. A live claim
requires live evidence; the synthetic schema in this repository proves only
that the representative local model is executable.

## Current limitation

This public case study cannot inspect or prove the private runtime boundary. It
documents the intended ownership rule and a synthetic implementation shape.
