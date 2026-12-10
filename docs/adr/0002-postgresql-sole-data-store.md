# 0002. PostgreSQL as the sole data store

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

v1 targets a single-tenant SMB (PRD §1/§6, `f16104a`). What is needed is ACID, row locks, CHECK constraints for the zero-negative-stock invariant (ADR-0005), and no measured analytics scale yet. All DDL lands as migrations `000001–000011` on a single Postgres 16+ node; the Postgres driver entered at `84d4a9c`. PRD §5 defers all BI/replica topics to v2. The mechanism for analytics on top of a single node is recorded separately in 0012.

## Decision

PostgreSQL 16+ is the sole data store for v1: OLTP and all derived reporting on one engine; no second database.

## Alternatives considered

- **An OLAP engine from day one (e.g., ClickHouse)** — rejected: no measured need; dual-write complexity at unproven scale.
- **SQLite** — rejected: no concurrent multi-writer / row-lock story for POS.

## Consequences

- **Positive:** One backup story, one permissions model; MVs/partitioning available later without a new engine.
- **Negative:** Analytics competes with OLTP for a single node's resources; mitigated by 0012 (MVs/partitioning) and 0016 (replica timing).

**This is the wrong call when:** measured report queries exceed the latency budget agreed at ratification, or a second consumer needs replayable event storage (ratify via 0012).

## Implementation state

In code: all tables are Postgres DDL in migrations `000001–000011`, driver at `84d4a9c`.

## Related ADRs

0003, 0005, 0012, 0016