# 0011. v2 deferrals index

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

PRD §5 (the learning track) + §6 (out-of-scope) (`f16104a`): Redis, Kafka, Sentry, PostHog, Metabase, AWS are all deferred from v1. An ADR per deferral would bloat M0; this index form keeps focus.

## Decision

Six technologies are deferred from v1: one-line "why not now" + one revisit trigger each.

| Technology | Why not now | Revisit trigger |
|---|---|---|
| **Redis** | No measured caching/rate-limit need yet | Catalog reads measured hot, or logout revocation required (see 0009) |
| **Kafka** | Single audit consumer; Redis Streams or in-DB outbox adequate | Second consumer planned, or async fan-out needed (see 0013) |
| **Sentry** | v1 error surface is local zerolog logs | Production deploy (AWS step 6) |
| **PostHog** | No pre-release user-analytics need | v1 is live and stable |
| **Metabase/BI** | Report domain covers v1 analytics via MVs | BI step requires a second engine (see 0012) |
| **AWS** | Docker Compose suffices for v1 | Multi-service production operations demand it |

## Alternatives considered

- **Adopt one now** — rejected: scope creep at unproven v1 scale.
- **No record of the deferral** — rejected: the decision gets re-litigated forever.

## Consequences

- **Positive:** v1 scope stays small; each deferral has an owner-free revisit trigger.
- **Negative:** every trigger reopens a decision later; the index must be kept in sync with new ADRs.

**This is the wrong call when:** any trigger above fires — at that point split into a per-technology ADR.

## Implementation state

N/A — scoping statement (`f16104a`), never a separate record.

## Related ADRs

0009, 0012, 0013, 0016