# 0006. Domain packages with strict acyclic dependency DAG

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

The initial scaffold was flat (`ae9c8e4`: `internal/api/handlers`, `internal/services`, `internal/repositories`). Go fails to compile on import cycles, so the rule was codified at `f0a9eb7` (design.md §3.1) and implemented at `e8d3499` (refactor to domain packages for auth/user).

## Decision

Code is organized by domain (`internal/<domain>`), cross-domain dependencies form a strict DAG (sale → inventory → product → category; shared types only in `internal/models`), and cycles are compile errors.

## Alternatives considered

- **Layered packages (handlers/services/repositories across all domains)** — rejected: cross-domain logic scatters across layers.
- **No constraint** — rejected: cycles become compile-time surprises later.

## Consequences

- **Positive:** Compile-time cycle prevention, cohesive domains, predictable import graph.
- **Negative:** New domains must plan dependencies up front; a reverse edge is a refactor.

**This is the wrong call when:** two-way coupling between two domains becomes a design requirement — that's a domain-splitting problem, not a DAG violation.

## Implementation state

In code: auth/user domains exist (`e8d3499`, `73f2828`); remaining domains pending (M4–M7).

## Related ADRs

0007