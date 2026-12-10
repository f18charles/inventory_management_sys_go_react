# 0005. Zero-negative stock via conditional atomic decrement

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** reconstructed

## Context

Reconstructed, uncertain. Concurrent checkouts can oversell a hot SKU. The chosen pattern: `CHECK (quantity >= 0)` in the DDL, decrement via a conditional atomic UPDATE inside the sale's transaction, and fail with sentinel `ErrInsufficientInventory`. Evidence: constraint lands at `75235b3` (migration `000006`); sentinel at `788bcac`; design documented in `design.md` §6.1. Implementation is *design-only* for the decrement—the sale/inventory domains aren't built yet.

## Decision

Stock never goes negative: DB CHECK as the backstop + conditional atomic decrement (`UPDATE inventories SET quantity = quantity - n WHERE product_id = $1 AND quantity >= n`, returning rows=0 means insufficient stock) inside the sale transaction; zero rows affected → 409-class error, transaction rolled back.

## Alternatives considered

- **Read-then-write** — rejected: race under concurrent checkouts.
- **Application-level locking** — rejected: bypassable, no backstop.

## Consequences

- **Positive:** Overselling is impossible even under contention.
- **Negative:** Hot SKUs serialize on a row lock; insufficient stock must be a clean UX error, not a 500.

**This is the wrong call when:** concurrent checkouts on a hot SKU queue measurably past an acceptable latency — the answer is batching or queue-based writes, not more locking.

## Implementation state

Design-only for the decrement pattern (sale/inventory domains not built; binds enforcement to M5/M7). The CHECK constraint and `ErrInsufficientInventory` sentinel exist in code (`75235b3`, `788bcac`).

## Related ADRs

0004, 0007, 0015