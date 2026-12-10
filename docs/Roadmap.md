# Roadmap

Git is the source of truth; GitHub milestones and the Projects kanban board are views of it, mirrored per `WORKFLOW.md` §5–§6.

---

## M0: ADRs & Active GitHub Project [active]

Record why the system is shaped the way it is (retroactive ADRs) and pre-place the decisions that future milestones will have to make (forward ADRs), plus the active GitHub project structure (milestones + kanban + issues).

Setup issues:
- S1 (#8): Roadmap rewrite + `WORKFLOW.md` mapping and ADR citation rule
- S2 (#9): ADR template, README index and lifecycle, `check.sh`
- S3 (#10): GitHub milestones + project board + M4 issue sync

ADR records (one issue each, #11–#26):

| ADR | Title | Status |
|---|---|---|
| 0001 | Go + Gin + GORM backend | accepted (retroactive) |
| 0002 | PostgreSQL as sole data store | accepted (retroactive) |
| 0003 | Single-tenant data model | accepted (retroactive) |
| 0004 | Money as int64 minor units | accepted (retroactive) |
| 0005 | Zero-negative stock | accepted (retroactive) |
| 0006 | Domain packages, acyclic DAG | accepted (retroactive) |
| 0007 | Handler/Service/Repository layering | accepted (retroactive) |
| 0008 | golang-migrate SQL only | accepted (retroactive) |
| 0009 | Stateless JWT + RBAC | accepted (retroactive) |
| 0010 | TanStack Query vs Zustand | accepted (retroactive) |
| 0011 | v2 deferrals index | accepted (retroactive) |
| 0012 | Data topology (single-Postgres mechanism) | proposed |
| 0013 | Event transport (Redis Streams vs Kafka) | proposed |
| 0014 | Python analytics worker | proposed |
| 0015 | POS boundary | proposed |
| 0016 | Read-replica timing | proposed |

---

## M1–M3: done

- **M1: Database Foundation & Schema Setup** — done. Git evidence: PRs #1–#3 (old Roadmap phases 1–2: migrations `000001`–`000011`, GORM/migrate pipeline).
- **M2: Backend Architecture & Core Middleware** — done. Git evidence: PRs #3–#5 (router, response envelope, zerolog, middleware).
- **M3: Authentication & User Management** — done. Git evidence: PR #6 (bcrypt + JWT auth, user CRUD, `RequireRole`).

Milestones M1–M3 are closed on GitHub; git history is the record.

---

## M4: Product & Category Management

- **Learning objective:** split CRUD endpoints from query endpoints — search/filter is a service concern, not a handler filter.
- Work items (GitHub issues): adopted #7 "Product management" + #27 (category repository/service/CRUD), #28 (product repository/service/CRUD with SKU uniqueness), #29 (product search by name/SKU, filtering by category).
- Rule reminder: one branch per issue resumes here (docs-only batching was an M0 deviation — see `WORKFLOW.md` §5).

## M5: Inventory Control & Low Stock

- **Learning objective:** invariants live where they can't be bypassed — DB `CHECK (quantity >= 0)` + service rule (per ADR-0005), enforced in one atomic transaction.

## M6: Supplier & Purchase Orders

- **Learning objective:** state-machine transitions are idempotent — `pending → received` happens exactly once, even on retried receives.

## M7: Customer & Sales

- **Learning objective:** multi-record writes in one transaction; prices recomputed server-side (ADR-0004), stock validated atomically (ADR-0005).
- **Gate:** ratify or withdraw ADR-0015 (POS boundary) at M7 start.

## M8: API Documentation & DX

- **Learning objective:** the API contract is a generated document, CI-checked — Swaggo annotations + `swag init` in the pipeline, not hand-maintained prose.

## M9: Frontend

- **Learning objective:** client state (Zustand) vs server state (TanStack Query) — ADR-0010; no server data in UI stores.

## M10: Production Readiness & QA

- **Learning objective:** production-readiness beyond "it compiles" — test pyramid, CI, Docker, monitoring.
- **Gate:** ratify or withdraw ADR-0016 (read replica) at M10.

## M11: Technology Learning Track

Pick up one at a time after M10 is reasonably stable:

- **Step A:** Redis (caching / rate limiting; see ADR-0011 for the revisit trigger).
- **Step B:** events (gate: ratify or withdraw ADR-0013).
- **Step C:** Sentry.
- **Step D:** PostHog.
- **Step E:** BI (gate: ratify or withdraw ADR-0012).
- **Step F:** AWS.
- **Step G:** Python analytics worker [PROPOSED] — starts only when ADR-0012 and ADR-0013 are accepted; ADR-0014 is its first work item; no Python code before that decision.

---

## Notes

- Every forward ADR's `Ratify at` milestone carries a "ratify or withdraw" gate item above; overdue ADRs are flagged in `docs/adr/README.md` per its overdue rule.
- Don't introduce a Learning Track technology mid-way through a build milestone; finish the feature first.
- Every new technology wraps behind the existing architecture (a cache client sits behind a repository/service, not called ad hoc from a handler) — see `AGENTS.md`.
