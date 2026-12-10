# 0016. Read-replica timing: add only when report pressure is measured

**Status:** proposed  
**Date:** 2026-12-10  
**Ratify at:** M10  
**Revisit if:** report queries measurably degrade transactional latency  
**Review by:** M10

## Context

Peak-hour report load on the OLTP node. A read replica offloads reads, but costs money (AWS RDS replica) and replication-lag complexity. MVs/partitioning (0012) are cheaper first steps.

## Proposal

No read replica until measurement proves it necessary: monitor report query latency; if it measurably degrades transactional latency, add a read replica at that point. Prefer MV/aggregation tables first (covered by 0012).

## Alternatives considered

- **Replica now** — cost without measured need.
- **Never add a replica** — allows peak contention to continue; the problem this solves.

## Consequences

- **Deferred:** Cheaper v1; reports stay on primary until they become a problem.
- **Early:** More operational cost; adds replication lag considerations for read consistency.

**This is the wrong call when:** report queries measurably degrade transactional latency — add a read replica with a configured lag budget.

## Implementation state

N/A — proposed. Implementation will bind to M10 (Production Readiness) and the BI step (E).

## Related ADRs

0002 (sole engine), 0012 (data topology), 0011 (deferral index)
