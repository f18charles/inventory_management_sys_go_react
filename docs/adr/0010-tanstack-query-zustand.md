# 0010. TanStack Query (server state) vs Zustand (client state)

**Status:** accepted (retroactive)  
**Date:** 2026-12-10  
**Confidence:** documented-later

## Context

Frontend state splits into server data (needs cache + revalidation) and client state (session/UI); one store for both becomes ad-hoc. Codified at `f0a9eb7` (design.md §1 row) and in the frontend section of original `AGENTS.md` (`071bbfe`). The actual `npm install` is deferred to v2 Milestones.

## Decision

TanStack Query owns server state (defined in `src/hooks/` via `docs/superpowers/reference/query-hook.template.js`); Zustand owns session and UI state (`docs/superpowers/reference/zustand-store.template.js`); axios is the HTTP client with interceptors for JWT and envelope unwrapping.

## Alternatives considered

- **Redux** — rejected: boilerplate beyond what state surface requires.
- **Ad-hoc fetch in components** — rejected: no cache/revalidation; exactly the drift the rules forbid.

## Consequences

- **Positive:** One mental model per state class, automatic cache invalidation.
- **Negative:** Two libraries to learn; discipline required (no server data in Zustand).

**This is the wrong call when:** client state grows into shared application logic — extract to a Zustand slice rather than graft server data into a UI store.

## Implementation state

Paper decision: `frontend/package.json` still lacks TanStack, Zustand, axios dependencies. Recorded as "chosen per design.md", not "adopted in code".

## Related ADRs

0001