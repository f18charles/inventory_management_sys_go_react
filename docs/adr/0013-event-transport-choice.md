# 0013. Event transport: Redis Streams vs Kafka

**Status:** proposed  
**Date:** 2026-12-10  
**Ratify at:** Learning Track event step  
**Revisit if:** a second consumer of domain events is planned, or async fan-out becomes necessary  
**Review by:** event step

## Context

Domain events (`SaleCompleted`, `PurchaseReceived`, `StockAdjusted`) fuel audit + analytics consumers (0014). The transport choice was deferred; the mechanism for emitting/consuming is unrecorded.

## Proposal
- **Redis Streams** — light, fits the projected 1–3k writes/s in peak hours.
- **Kafka** — durable, replayable, heavier ops (ZK, retention, etc.).

## Alternatives considered
- **In-DB outbox + polling** — no new infra, but polling latency; good for low event volume.
- **No events (synchronous only)** — kills the audit/analytics decoupling goal.

## Consequences
- **Redis Streams:** simpler ops, sufficient for v1 scale.
- **Kafka:** durable/replayable event log; more moving parts, ops cost.

**This is the wrong call when:** the event volume or fan-out needs exceed the chosen transport's capabilities.

## Related ADRs

0011 (deferral index), 0012 (data topology), 0014 (Python worker)
