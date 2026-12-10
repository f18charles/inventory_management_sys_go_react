# WORKFLOW.md: Git Flow, Milestones, and Issues

Read this document before making any code change, and again before committing or pushing. It defines how work is branched, committed, and closed out in this repository. It complements `PRD.md` (what to build), `design.md` (architecture and schema decisions), and `AGENTS.md` (development ground rules).

Milestones and issues below define the planned delivery order. Every branch, commit, and pull request references the issue number it belongs to.

---

## 1. Branching Strategy

- `main` is always stable and deployable. No direct commits to `main`.
- Create one branch per issue, branched from `main`:
  ```
  <type>/<issue-number>-<short-slug>
  ```
  Example: `feat/27-category-crud`, `fix/7-product-sku-uniqueness`, `test/28-product-service-tests`.
- `<type>` matches the commit type table in §2.
- Keep each branch strictly scoped to its assigned issue. If extra scope is discovered, open a new issue and branch separately.

---

## 2. Commit Message Format

Follow Conventional Commits with an explicit issue reference:

```
<type>(<scope>): <short summary> (#<issue-number>)
```

| Type | Purpose |
|---|---|
| `feat` | New feature or endpoint |
| `fix` | Bug fix or calculation error correction |
| `chore` | Dependency updates, tooling, or configuration changes |
| `docs` | Documentation or Swagger annotation updates |
| `refactor` | Code restructuring without behavior or API changes |
| `test` | Adding, updating, or fixing tests |
| `style` | Formatting or lint cleanups |

### Commit Rules
- One logical change per commit.
- Use the imperative mood in the summary ("add user repository", not "added user repository").
- Include the issue number in every commit: `feat(category): add category repository (#27)`.
- Use the commit body to explain the architectural rationale for non-obvious choices.

---

## 3. Pull Request Format & Closing Keywords

Before pushing a finished branch, organize its commits chronologically and prepare the PR description block:

```markdown
## Issue #<N>: <Issue Title>

- <type>(<scope>): <summary> (#<N>)
- <type>(<scope>): <summary> (#<N>)

---
Closes #<N>

<1-2 sentences summarizing the change and confirming passing tests.>
```

Use `Closes #<N>` for feature PRs and `Fixes #<N>` for bug fix PRs.

---

## 4. Pre-Commit Checklist

- [ ] Branch name matches `<type>/<issue-number>-<short-slug>`.
- [ ] Code compiles without errors.
- [ ] Tests covering modified logic pass.
- [ ] Every commit message follows the format in §2.
- [ ] The `AGENTS.md` Definition of Done items pass for all touched files.
- [ ] The PR description block is ready with the closing keyword.

---

## 5. Project Milestones & Issues

Git is the source of truth. GitHub milestones (M0–M11) and the Projects kanban board are views of it, mirrored per §6 and `docs/Roadmap.md`.

### Milestone ↔ issue mapping (real GitHub numbers)

| Milestone | GitHub issues |
|---|---|
| M0: ADRs & Active GitHub Project | S1 #8 · S2 #9 · S3 #10 · ADR-0001 #11 · 0002 #12 · 0003 #13 · 0004 #14 · 0005 #15 · 0006 #16 · 0007 #17 · 0008 #18 · 0009 #19 · 0010 #20 · 0011 #21 · 0012 #22 · 0013 #23 · 0014 #24 · 0015 #25 · 0016 #26 |
| M1–M3 (Database / Backend / Auth) | none — completed before issue mapping existed; git evidence: PRs #1–#6 |
| M4: Product & Category Management | #7 (adopted as-is) · #27 (category CRUD) · #28 (product CRUD + SKU uniqueness) · #29 (search & filtering) |
| M5–M11 | created at each milestone's own GitHub sync step, when that milestone starts |

**Docs-only batching note (M0 deviation):** M0's docs-only work ran on three purpose-named branches (`docs/m0-adrs-retro`, `docs/m0-adrs-forward`, `docs/m0-setup`) with one commit per ADR, instead of one branch per issue. One-branch-per-issue (§1) resumes at M4.

**M5–M11 note:** M5–M11 work-item issues are not yet on GitHub; each is created at its milestone's own GitHub sync step when the milestone starts. This is a deliberate deviation from "all issues exist from day one", recorded here rather than silently.

### Work items per milestone (descriptive; issue numbers assigned at sync time)

**M4: Product & Category Management**
- Category repository, service, CRUD endpoints (`GET`/`POST`/`PUT`/`DELETE /api/v1/categories`)
- Product repository, service, CRUD endpoints with SKU uniqueness checks
- Product search by name/SKU; filtering by category

**M5: Inventory Control & Low Stock Tracking**
- Inventory repository + stock adjustment service
- Low-stock detection query and endpoint
- Manual stock adjustment endpoint with role checks and audit logging

**M6: Supplier & Purchase Order Management**
- Supplier repository, service, CRUD endpoints
- Purchase order creation with line items and cost totals
- Receiving workflow: atomic inventory increment + status → `received`

**M7: Customer & Sales Order Management**
- Customer repository, service, CRUD endpoints
- Sale creation with server-side price recalculation and stock validation
- Sale completion transaction (atomic inventory decrement)
- Refund / cancellation workflow

**M8: API Documentation & Developer Experience**
- Swaggo annotations across `/api/v1` handlers; generated OpenAPI in `backend/docs`
- Swagger UI in development; `make swagger` target

**M9: Frontend Architecture & User Interfaces**
- Vite + React + Tailwind + TanStack Router/Query setup
- Authentication flow + Zustand session store
- App layout, navigation, role-based route guards
- Catalog, inventory, POS, purchases, dashboard screens

**M10: Production Readiness & Quality Assurance**
- End-to-end integration test suite against a PostgreSQL test database
- CI pipeline: Go tests, lint, Swagger validation, frontend build
- Multi-stage Dockerfile + Docker Compose deployment

**M11: Technology Learning Track**
- Step A Redis · B events · C Sentry · D PostHog · E BI · F AWS
- Step G Python analytics worker — gated: starts only when ADR-0012 and ADR-0013 are accepted (ADR-0014 is its first work item; see `docs/Roadmap.md`)

---

## 6. ADR Citation Rule

A PR that changes behavior governed by an ADR includes an `ADR: NNNN` line in its description. If the PR contradicts an ADR, it must supersede it: open a new ADR (`proposed`), and the superseding PR flips the old ADR's status to `superseded by NNNN` and updates `docs/adr/README.md`, per the lifecycle in that file.

**Gate items:** every milestone or Learning Track step named in a forward ADR's `Ratify at` field contains a work item "ratify or withdraw ADR-NNNN". The Roadmap lists each gate explicitly.

**Overdue rule:** a forward ADR whose `Review by` milestone is closed and whose status is still `proposed` is marked **OVERDUE** in the `docs/adr/README.md` index and must be resolved by the next milestone's plan.
