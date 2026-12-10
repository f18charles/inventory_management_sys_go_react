# 0014. Python analytics worker (event consumer → aggregate tables)

**Status:** proposed  
**Date:** 2026-12-10  
**Ratify at:** start of Step G  
**Revisit if:** SQL aggregates/materialized views stop covering the analytics need, or the learning goal changes  
**Review by:** Step G

## Context

Polyglot learning goal: a Python service consuming domain events → writing aggregate tables for BI; Go remains the API language. Gate: Step G may not start until 0012 and 0013 are accepted; 0014 is Step G's first work item. No Python code before that decision.

## Proposal

Python consumer (FastAPI if queryable, plain script if not) reads events from 0013's transport and writes to aggregate tables for downstream BI queries.

## Alternatives considered

- **Go worker** — loses the polyglot lesson (two languages: Go + Python).
- **In-DB views only** — no second-language practice, no decoupled processing.

## Consequences

- **Positive:** Language-per-job lesson, decoupling of OLTP from analytics.
- **Negative:** Second codebase/CI/deployable; event contract maintenance between services.

**This is the wrong call when:** SQL aggregates + MVs satisfy the analytics need; in that case withdraw this ADR and drop Step G.

## Implementation state

N/A — proposed. Implementation will bind to M4–M7 event publication and M8 event consumer.

## Related ADRs

0012, 0013, 0011 (deferral index)
