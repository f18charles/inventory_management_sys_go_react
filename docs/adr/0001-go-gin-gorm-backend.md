# 0001. Go + Gin + GORM backend

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** reconstructed

## Context

Reconstructed, uncertain. The choice preceded any design document: GORM enters `go.mod` at `100e6a6` (2026-06-29); Gin, zerolog, and the Postgres driver land at `84d4a9c` (issue #4, 2026-09-07). The rationales were later codified in `design.md` §1 (`f0a9eb7` "Chore/project agentification") and the original `AGENTS.md` (`071bbfe` line 19: "Gin only, no Echo/Fiber/Chi"). Driving factors visible in history: solo learner project, single deployable binary, throughput-oriented API for POS writes.

## Decision

The backend is written in Go on Gin; GORM handles persistence; zerolog provides structured logs. One binary serves both API and future workers.

## Alternatives considered

- **Node/TypeScript** — shares the frontend language, fastest CRUD DX; rejected: weaker concurrency model (goroutines vs event loop), and the learning goal is Go.
- **Java/Spring** — enterprise ecosystem, batteries included; rejected: heavyweight for solo project, slower edit-compile-run loop.

## Consequences

- **Positive:** High throughput, low memory footprint, single-binary deploy, typed error handling, clear middleware pipeline.
- **Negative:** A second language ecosystem alongside React; Go learning curve; fewer off-the-shelf features than Spring.

**This is the wrong call when:** team skills lean strongly toward JVM or Node with Go remaining a liability, or in-process heavy-CPU/ML workloads become first-class (Python's ecosystem wins; see ADR-0014).

## Implementation state

In code: auth/user domains, middleware, router at `84d4a9c` and `73f2828`.

## Related ADRs

0010 (frontend counterpart), 0014 (future non-Go worker)