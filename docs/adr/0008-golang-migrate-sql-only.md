# 0008. golang-migrate SQL migrations only

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** reconstructed

## Context

Reconstructed, uncertain. Schema must be reviewable and replayable; GORM AutoMigrate generates DDL from structs — drift you can't review. The first migration lands at `d786a82`; the full set through `000011_seed_admin_user` at `032ea6c` (repaired at `9601b13`); the Makefile target that drives the migrate CLI at `e3df402`. Note: golang-migrate is an external CLI, not a go.mod dependency.

## Decision

All schema changes are numbered `.up.sql`/`.down.sql` files run via the golang-migrate CLI; AutoMigrate is forbidden; applied migrations are never edited.

## Alternatives considered

- **GORM AutoMigrate** — rejected: unreviewable drift, no reliable down migration path.

## Consequences

- **Positive:** Diffs you can review, down migrations, stable migration history.
- **Negative:** Hand-syncing DDL and struct (both must change together).

**This is the wrong call when:** struct/migration drift recurs — at that point add a test that generates the schema and diffs it.

## Implementation state

In code: `backend/internal/database/migrations/000001–000011`, Makefile target `migrate` (`e3df402`). golang-migrate is installed via package manager or Go tool, invoked with `migrate -path ... -database ...`.

## Related ADRs

0007