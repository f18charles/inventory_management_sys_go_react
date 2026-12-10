# 0009. Stateless JWT authentication + RequireRole RBAC

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

Three roles (admin/manager/staff), app nodes stay stateless (design.md §1, §4 table). Built at `0c7a09a` (bcrypt + jwt/v5 utilities), `223ddbb` (JWTAuth + RequireRole middleware), `73f2828` (auth/user files). Implementation covers only the auth/user domains; other domains' routes are not yet registered.

## Decision

Auth = bcrypt password hash + signed stateless JWT (Bearer token). Authorization = a `RequireRole` middleware driven by the RBAC table in design.md §4.

## Alternatives considered

- **Session cookies** — rejected: stateful, harder to scale horizontally.
- **Per-route hardcoded checks** — rejected: drifts from the single RBAC table.

## Consequences

- **Positive:** Stateless, one RBAC table as the source of truth.
- **Negative:** No immediate token revocation (logout requires waiting for expiry or a future Redis blocklist, see 0011).

**This is the wrong call when:** immediate session revocation becomes a compliance requirement — add a blocklist (0011 → Redis).

## Implementation state

In code: auth/user route registration in `73f2828`.

## Related ADRs

0003, 0010, 0011