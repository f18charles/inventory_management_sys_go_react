# 0012. Data topology: stay single-Postgres (materialized views + partitioning)

**Status:** proposed  
**Date:** 2026-12-10  
**Ratify at:** Learning Track BI step  
**Revisit if:** measured report queries exceed the agreed latency budget on the OLTP node, or the owner approves a second engine  
**Review by:** BI step

## Context

0002 fixed using Postgres; the *mechanism* for analytics on top of a single node was unrecorded. Peak hours (18:30–20:30) mean heavy report load competes with transactional writes on the same node.

## Proposal

Stay on single Postgres: materialized views for frequent report aggregates + monthly range partitioning of `sales`/`sale_items`; a separate engine is the last resort, gated by an agreed latency budget measured at ratification.

## Alternatives considered

- **ClickHouse/Arctic/etc. for analytics now** — rejected: operational cost without measured need.
- **Report directly on OLTP tables** — rejected: peak contention exactly the problem this solves.

## Consequences

- **Positive:** One engine, one backup story; MVs are cheaper than a second database.
- **Negative:** Materialized view refresh lag; partitioning requires careful maintenance.

**This is the wrong call when:** report queries measurably degrade transactional latency, or data volume makes monthly partitions insufficient.

## Implementation state

N/A — proposed. Implementation will bind to M5/M7 for transactional writes and M10 for the BI step.

## Related ADRs

0002 (sole engine), 0016 (read replica timing), 0011 (deferral index)