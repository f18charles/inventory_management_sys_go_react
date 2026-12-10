# TEMPLATE. <Title>

**Status:** proposed  
**Date:** YYYY-MM-DD  

<!-- retroactive: replace the three forward fields with this one -->
**Confidence:** documented-at-the-time | documented-later | reconstructed

<!-- forward: keep these three fields -->
**Ratify at:** <milestone or Learning Track step>  
**Revisit if:** <concrete condition>  
**Review by:** <milestone or step>

## Context

What was true when the decision was made. Retroactive ADRs mark reconstructed context explicitly: "reconstructed, uncertain". Never invent a confident-sounding rationale.

## Decision

One short paragraph. Forward ADRs state the current proposal (heading may read `## Proposal`).

## Alternatives considered

Each alternative with why it was not chosen. Minimum: 1 for retroactive, 2 for forward.

## Consequences

Positive and negative consequences, plus a required line:

**This is the wrong call when:** <concrete, observable condition>

## Implementation state

Retroactive ADRs only: in code, design-only, or paper decision — with the evidence (file, commit).

## Related ADRs

Numbers, with a one-word pointer to each.

---

Rules: length limits are about 50 lines for retroactive ADRs and about 30 for forward ones (`check.sh` enforces ≤50/≤30). The body of an accepted ADR is not rewritten; a changed decision gets a new ADR that supersedes it. Statuses and transitions: see `README.md`.
