# 0007. Handler → Service → Repository layering

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** reconstructed

## Context

Reconstructed, uncertain. The scaffold had three layers but no prohibition rules; the ban is codified at `071bbfe` (AGENTS.md line 34: "a service must not know about HTTP status codes or `*gin.Context`") and enforced in the auth/user code (`a85c59c` services, `70b381d` handlers + tests).

## Decision

Each domain splits as Handler (HTTP only) → Service (business rules, no `*gin.Context`, no status codes) → Repository (persistence only, no business decisions). No skipping layers.

## Alternatives considered

- **Handlers calling GORM directly** — rejected: SQL leaks into transport layer, untestable.
- **No repository layer (service + GORM directly)** — rejected: mixed concerns, harder to swap persistence.

## Consequences

- **Positive:** Services unit-testable without HTTP; all SQL in one place per domain.
- **Negative:** Three files per domain; ceremony for trivial CRUD.

**This is the wrong call when:** a "domain" is pure pass-through CRUD — the service can be a thin validation shell, the rule still holds, just empty.

## Implementation state

In code for auth/user: grep confirms no GORM imports in handlers, no `gin.Context` in services.

## Related ADRs

0005, 0006, 0008