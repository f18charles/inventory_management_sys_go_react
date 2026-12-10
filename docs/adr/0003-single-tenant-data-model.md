# 0003. Single-tenant data model

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

PRD §1: the tool is for SMBs, "single-tenant deployment per instance in v1" (PRD §6, AGENTS rule 11, `f16104a`). No table carries a tenant/organization key; the deployment boundary is the tenant boundary. This is the highest reversal-cost decision in the system.

## Decision

v1 is single-tenant: no tenant key on any table; auth, data, and RBAC all assume one business per deployment.

## Alternatives considered

- **Row-level multi-tenancy from day one** — rejected: schema/auth/permission complexity with zero v1 demand.

## Consequences

- **Positive:** Simpler schema, queries, auth, and backup story.
- **Negative:** Adding tenancy later means migrating every table plus changes to auth and permissions: high reversal cost.

**This is the wrong call when:** two different businesses must share one deployment — an organization-switch requirement or multi-location with separate P&L.

## Implementation state

In code: no tenant column on any table (all migrations `000001–000011`).

## Related ADRs

0002, 0009