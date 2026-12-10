# 0004. Money as int64 minor units

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** reconstructed

## Context

Reconstructed, uncertain. Floating-point currency produces rounding drift and client-tamperable totals. The DDL (BIGINT + CHECK >= 0) lands at `74c4593`/`75235b3`; Go models use `int64` from `100e6a6`. The rule is codified in the original `AGENTS.md` (`071bbfe` line 81) and rule 4 of the current version.

## Decision

All monetary amounts are stored as `int64` in the smallest currency unit (cents/minor units). Subtotals and totals are recomputed server-side from database prices; the client's numbers are never trusted.

## Alternatives considered

- **`float64`** — rejected: rounding errors, precision loss at scale, potential for `0.1 + 0.2 != 0.3` surprises.
- **`NUMERIC(10,2)`** — rejected: fixed-point decimals with ORM friction; `int64` is simpler and equally exact at SMB scale.

## Consequences

- **Positive:** Exact arithmetic, cheap CHECK constraints, tamper-proof totals.
- **Negative:** Every display divides by 100; every new money column has to follow the rule.

**This is the wrong call when:** sub-cent fractional pricing (commodity-level pricing) becomes a requirement.

## Implementation state

In code: DDL at `74c4593` and `75235b3`, `int64` models from `100e6a6`.

## Related ADRs

0005, 0007