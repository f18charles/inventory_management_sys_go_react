# ADR Index

Architecture Decision Records for this project. Git is the source of truth; this index plus `check.sh` are the structural gate.

## Rules

- New decisions get the next free number, created from `TEMPLATE.md`, status `proposed`.
- `check.sh` validates structure (headings, statuses, length, this index); run it in both modes:
  - `docs/adr/check.sh` — validate present files; missing = warnings
  - `docs/adr/check.sh --complete` — additionally assert all of 0001–0016 exist

## Statuses and transitions

- `proposed` → `accepted` or `withdrawn`.
- `accepted` / `accepted (retroactive)` → `superseded by NNNN` or `deprecated`.
- Once accepted, the body of an ADR is not rewritten. Only the Status line and Related links change. A changed decision gets a new ADR that supersedes the old one, and the old ADR is updated to point at it.
- Ratifying a forward ADR is a PR that fills in the final Decision, flips the status, records the date, and updates this README. It closes that ADR's issue.
- Withdrawing is the same PR with `withdrawn` and a one-line reason. A withdrawn ADR stays in the repo.

## Keeping ADRs alive

- **PR citation rule** (in `WORKFLOW.md` §6): a PR that changes behavior governed by an ADR includes an `ADR: NNNN` line in its description. If the PR contradicts an ADR, it must also supersede it.
- **Gate items:** every milestone or Learning Track step named in a forward ADR's `Ratify at` field contains a work item "ratify or withdraw ADR-NNNN". The Roadmap lists it explicitly.
- **Overdue flag:** a forward ADR whose `Review by` milestone is closed and whose status is still `proposed` is marked **OVERDUE** in this table and must be resolved by the next milestone's plan.

## Index

| # | Title | Status | Confidence / Ratify at | Summary |
|---|---|---|---|---|
| 0001 | Go + Gin + GORM backend | accepted (retroactive) | reconstructed | Go + Gin + GORM + zerolog; single binary; rules codified later in AGENTS.md |
| 0002 | PostgreSQL as sole data store | accepted (retroactive) | documented-later | One Postgres 16+ node for OLTP + reporting; analytics mechanism is 0012 |
| 0003 | Single-tenant data model | accepted (retroactive) | documented-later | No tenant column anywhere; deployment boundary = tenant boundary; highest reversal cost |
| 0004 | Money as int64 minor units | accepted (retroactive) | reconstructed | All currency `int64` cents; totals recomputed server-side, never trusted from client |
| 0005 | Zero-negative stock | accepted (retroactive) | reconstructed | `CHECK (quantity >= 0)` + conditional atomic decrement; `ErrInsufficientInventory`; design-only for the decrement |
| 0006 | Domain packages, acyclic DAG | accepted (retroactive) | documented-later | `internal/<domain>` packages; cross-domain deps form a strict DAG; shared types in `internal/models` |
| 0007 | Handler/Service/Repository layering | accepted (retroactive) | reconstructed | No GORM in handlers, no `*gin.Context` in services, no business logic in repositories |
| 0008 | golang-migrate SQL only | accepted (retroactive) | reconstructed | Numbered `.up.sql`/`.down.sql` via external CLI; GORM AutoMigrate forbidden |
| 0009 | Stateless JWT + RBAC | accepted (retroactive) | documented-later | bcrypt + signed JWT; `RequireRole` middleware; no token revocation in v1 |
| 0010 | TanStack Query vs Zustand | accepted (retroactive) | documented-later | Server state in TanStack Query hooks; session/UI state in Zustand; axios client with interceptors |
| 0011 | v2 deferrals index | accepted (retroactive) | documented-later | Six deferred technologies with one-line "why not now" + revisit trigger each |
| 0012 | Data topology (single-Postgres mechanism) | proposed | Ratify at: Learning Track BI step | MVs + monthly partitioning on one node; second engine last resort, gated by latency budget |
| 0013 | Event transport (Redis Streams vs Kafka) | proposed | Ratify at: Learning Track event step | Decide Redis Streams vs Kafka at the event step; in-DB outbox fallback noted |
| 0014 | Python analytics worker | proposed | Ratify at: start of Step G | Python event consumer → aggregate tables for BI; Step G first work item |
| 0015 | POS boundary | proposed | Ratify at: M7 | Build POS in-system (PRD position) vs integrate an existing register |
| 0016 | Read-replica timing | proposed | Ratify at: M10 | No replica until report load measurably degrades transactional latency |
