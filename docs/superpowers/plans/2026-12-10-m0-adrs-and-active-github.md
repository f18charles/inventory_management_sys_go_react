# M0: ADRs + Active GitHub Project — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the repo an active GitHub project (milestones + kanban board) and land Milestone 0: 16 ADRs (11 retroactive + 5 forward), a rewritten `docs/Roadmap.md`, updated `WORKFLOW.md`, and `check.sh` structural gate.

**Architecture:** GitHub objects are created *before* any commit references them; real issue numbers are captured once in a symbolic→number map and that map drives branch/commit/PR text. Three docs-only branches, merged in order retro → forward → setup so `check.sh` finds all 16 files when it lands.

**Tech Stack:** git, GitHub CLI (`gh`, scopes `repo` + `project`), POSIX shell (grep/awk/sed), markdown. No Go/JS code touched.

**Spec:** `docs/superpowers/specs/2026-12-10-m0-adrs-and-active-github-design.md` (v2, accepted 2026-12-10). This plan implements it; where the plan deviates it says so in one line.

## Global Constraints

- No changes under `backend/` or `frontend/`; no new entry in `go.mod`, `package.json`, or lockfiles.
- Conventional Commits, one logical change per commit, every commit references its issue: `docs(adr): add ADR-0004 money as int64 minor units (#<n>)`.
- PR bodies use the `WORKFLOW.md` §3 format; `Closes #n` repeated once per issue closed by that PR.
- ADR PRs carry an `ADR: NNNN` line (self-citation; the citation rule being installed).
- Branches: `docs/m0-adrs-retro`, `docs/m0-adrs-forward`, `docs/m0-setup` (named by purpose, per spec v2). Created from `main`. No worktree needed: docs-only, no build conflicts.
- ADR length: retroactive ≤ ~50 lines, forward ≤ ~30 lines of markdown body.
- `check.sh`: POSIX shell, grep/awk/sed only, no external dependencies.
- Forward ADRs stay `proposed`; none is accepted in M0 (owner call #4 default).

## Review Focus

Failure modes the spec implies but no task's check exercises:

1. **gh scope loss mid-run** — `gh project`/`gh auth refresh` state changes between Task 1 and Task 4. *Pinned in Task 1:* scope assertion step; *re-checked in Task 4:* `gh auth status` before issue creation.
2. **Stale number map** — a concurrent issue/PR consumes numbers after Task 4 capture. *Pinned in Task 7:* WORKFLOW.md mapping commit happens after a fresh `gh issue list` re-query; mismatch = redo the map, not patch it.
3. **check.sh / TEMPLATE drift** — template edited, gate not updated. *Pinned in Task 7:* a step asserts "TEMPLATE.md and check.sh changed in the same commit or neither"; *in Task 9:* `--complete` run.
4. **Forward ADRs going stale silently** — review-by milestone closes with ADR still `proposed`. *Pinned in Task 9:* overdue scan step (README flag logic is implemented in Task 7's README).
5. **Reconstructed rationale asserted as fact** — a cited commit hash doesn't exist or doesn't show what the ADR claims. *Pinned in Tasks 5/6:* `git rev-parse --verify` each cited hash before the branch's PR opens.

---

## Symbolic IDs (used by all tasks; real numbers captured in Task 4)

| ID | Title (issue) |
|---|---|
| S1 | Roadmap rewrite + WORKFLOW.md mapping and ADR citation rule |
| S2 | ADR template, README index and lifecycle, check.sh |
| S3 | GitHub milestones + project board + M4 issue sync |
| ADR-0001 | ADR-0001 Go + Gin + GORM backend |
| ADR-0002 | ADR-0002 PostgreSQL as sole data store |
| ADR-0003 | ADR-0003 Single-tenant data model |
| ADR-0004 | ADR-0004 Money as int64 minor units |
| ADR-0005 | ADR-0005 Zero-negative stock |
| ADR-0006 | ADR-0006 Domain packages, acyclic DAG |
| ADR-0007 | ADR-0007 Handler/Service/Repository layering |
| ADR-0008 | ADR-0008 golang-migrate SQL only |
| ADR-0009 | ADR-0009 Stateless JWT + RBAC |
| ADR-0010 | ADR-0010 TanStack Query vs Zustand |
| ADR-0011 | ADR-0011 v2 deferrals index |
| ADR-0012 | ADR-0012 Data topology (single-Postgres mechanism) |
| ADR-0013 | ADR-0013 Event transport (Redis Streams vs Kafka) |
| ADR-0014 | ADR-0014 Python analytics worker |
| ADR-0015 | ADR-0015 POS boundary |
| ADR-0016 | ADR-0016 Read-replica timing |
| M4-* | M4 work items: adopt #7 as-is; one issue each for WORKFLOW M4 items (Category CRUD, Product CRUD + SKU, Product search/filter) — titles from `WORKFLOW.md` §5 M4 |

## Task 1: Prerequisites & ground truth

**Files:** none (state capture only).

- [ ] **Step 1: Owner runs scope refresh (interactive, cannot be automated)**

Run (owner's terminal, browser flow):
```bash
gh auth refresh -s project
```
- [ ] **Step 2: Assert scope + capture ground truth**

```bash
gh auth status
gh issue list --state all
gh pr list --state all
gh project list --owner f18charles
```
Expected: token scopes include `project` (or `read:project,write:project`); existing open issues = #7 "Product management" only; no existing projects. Record: next free issue number = `max(existing issue/PR numbers) + 1`. If a project already exists, reuse it — say so in the PR notes.

- [ ] **Step 3: Confirm #7 adoption with owner**

Ask once: "Adopt issue #7 as-is under M4, or retitle?" Default per spec: as-is. If retitle chosen, `gh issue edit 7 --title "..."` *before* Task 4 (numbers are already spent; only title changes).

## Task 2: Milestones M0–M11

**Files:** none (GitHub objects).

- [ ] **Step 1: Create 12 milestones via `gh api` (no first-class subcommand)**

One call per milestone, names mirroring `WORKFLOW.md` §5 titles prefixed with M-number:
```bash
gh api repos/f18charles/inventory_management_sys_go_react/milestones -f title="M0: ADRs & Active GitHub Project" -f description="Architecture Decision Records first; active project structure (spec 2026-12-10)"
# M1: Database Foundation & Schema Setup (completed)
# M2: Backend Architecture & Core Middleware (completed)
# M3: Authentication & User Management (completed)
# M4: Product & Category Management
# M5: Inventory Control & Low Stock Tracking
# M6: Supplier & Purchase Order Management
# M7: Customer & Sales Order Management
# M8: API Documentation & DX
# M9: Frontend Architecture & UIs
# M10: Production Readiness & QA
# M11: Technology Learning Track
```
- [ ] **Step 2: Close M1–M3 (mirror git history)**

```bash
gh api repos/f18charles/inventory_management_sys_go_react/milestones/<n> -X PATCH -f state=closed
```
- [ ] **Step 3: Verify**

Run: `gh api repos/f18charles/inventory_management_sys_go_react/milestones?state=all`
Expected: 12 rows; M1–M3 closed; M0, M4–M11 open.

## Task 3: Kanban board

**Files:** none (GitHub objects + one owner UI step).

- [ ] **Step 1: Create owner-level project**

```bash
gh project create --owner f18charles --name "Inventory Mgmt — M0"
```
Note the project number. Default Status options (Todo/In progress/Done) exist.

- [ ] **Step 2: Owner UI step — Status options + Milestone field (CLI cannot edit built-in options)**

Owner, in web UI: add `Backlog` Status option; ensure board view shows the built-in `Milestone` field column. Confirm the project number is reachable via `gh project view <number> --owner f18charles`.

- [ ] **Step 3: Verify**

Run: `gh project view <number> --owner f18charles`
Expected: project resolves; columns visible. (Column contents verified in Task 9 — issues aren't on it yet.)

## Task 4: Create issues, capture the number map

**Files:** none (GitHub objects). Deviation from spec Step 3 (one line): M4 issues are created here, not at close-out, so the WORKFLOW.md mapping (Task 7) contains real numbers and no fourth branch is needed.

- [ ] **Step 1: Re-check scope + next free number**

```bash
gh auth status   # expect project scope present
gh issue list --state all | tail -1
```
- [ ] **Step 2: Create the 19 M0 issues**

Each: `gh issue create --title "<title from Symbolic IDs table>" --milestone "<M0 title>" --body "<2-line purpose; ADR issues link the ADR file name that will implement them>"`. S1–S3, then ADR-0001…ADR-0016.

- [ ] **Step 3: Create the M4 issues**

Adopt #7 as-is (confirm body/milestone: `gh issue edit 7 --milestone "<M4 title>"`); create one issue per remaining M4 work item in `WORKFLOW.md` §5 (Category CRUD, Product CRUD + SKU uniqueness, Product search/filter), each `--milestone "<M4 title>"`.

- [ ] **Step 4: Add all new issues to the board**

```bash
gh project item-add <number> --owner f18charles "https://github.com/f18charles/inventory_management_sys_go_react/issues/<n>"
```
(one call per issue; Backlog status)

- [ ] **Step 5: Capture the number map (the only place numbers are recorded)**

Table `symbolic ID → GitHub #`, pasted verbatim into Task 7's WORKFLOW.md mapping. Store the table in the PR body of the first ADR PR as the interim record.

- [ ] **Step 6: Verify**

Run: `gh issue list --milestone "<M0 title>"` → 19 issues; `gh issue list --milestone "<M4 title>"` → #7 + 3 new; `gh project item-list <number> --owner f18charles` → 23 rows.

## Task 5: Branch `docs/m0-adrs-retro` — ADRs 0001–0011

**Files:**
- Create: `docs/adr/0001-go-gin-gorm-backend.md` … per the file list below (11 files).

**Per-ADR pinning (executor writes bodies to TEMPLATE.md retroactive form; content source: git archaeology dossier — commits cited below; confidence may be downgraded, never upgraded without evidence; reconstructed context must say "reconstructed, uncertain"):**

| File | Confidence | Implementation state | Key evidence (verify each hash with `git rev-parse --verify`) | Alternatives to record (≥1) |
|---|---|---|---|---|
| `0001-go-gin-gorm-backend.md` | reconstructed | in code | `100e6a6` (GORM in go.mod), `84d4a9c` (Gin+zerolog+pg driver), `f0a9eb7` (design.md §1), `071bbfe` (AGENTS Gin-only) | Node/TS (shared lang w/ frontend, weaker concurrency); Java/Spring (heavy for solo) |
| `0002-postgresql-sole-data-store.md` | documented-later | in code | `84d4a9c`; migrations `000001–000011`; `f16104a` (PRD §5 defers BI) | Second engine for analytics up front (rejected: v1 workload unproven; mechanism is new → see 0012) |
| `0003-single-tenant-data-model.md` | documented-later | in code | `f16104a` (PRD §6), AGENTS rule 11 | Multi-tenant SaaS v1 (rejected). "Wrong call when" must name the tenancy trigger: a second business on one deployment / org-switch requirement. Most expensive-to-reverse retro call — say why |
| `0004-money-int64-minor-units.md` | reconstructed | in code | `74c4593`/`75235b3` (BIGINT CHECK DDL), `100e6a6` (int64 models), `071bbfe` (AGENTS currency rule) | float64/NUMERIC decimals (rejected: rounding drift, tamperable totals) |
| `0005-zero-negative-stock.md` | reconstructed | design-only for decrement; `CHECK` + `ErrInsufficientInventory` in code; binds enforcement to M5/M7 | `75235b3` (`000006` CHECK), `788bcac` (sentinel), design.md §6.1 | Optimistic read-then-write (rejected: race); app-side locking (rejected: bypassable) |
| `0006-domain-packages-acyclic-dag.md` | documented-later | in code (2 domains) | `e8d3499` (domain refactor), `f0a9eb7` (§3.1 DAG), AGENTS rule 2 | Flat `handlers/services/repos` scaffold (`ae9c8e4`) — kept layout, added the DAG constraint |
| `0007-handler-service-repository-layering.md` | reconstructed | in code (auth/user) | `ae9c8e4` (flat scaffold), `a85c59c`+`70b381d` (services+handlers), `071bbfe` (layer ban text) | Handlers calling GORM directly (rejected: untestable, SQL leak); single service-per-domain without repository split (rejected: mixed persistence+business logic) |
| `0008-golang-migrate-sql-only.md` | reconstructed | in code; golang-migrate = external CLI (Makefile target), not a go.mod dep | `d786a82` (first migration), `032ea6c`+`9601b13` (full set + seed fix), `e3df402` (Makefile) | GORM AutoMigrate (rejected: unreviewable schema drift); schema-only ORM migrations (rejected: same) |
| `0009-stateless-jwt-rbac.md` | documented-later | in code (auth/user routes) | `f0a9eb7` (jwt in go.mod), `0c7a09a` (bcrypt+JWT utils), `223ddbb` (middleware), `73f2828` (files), design.md §4 | Session cookies (rejected: stateful, harder to scale/split); per-route hardcoded checks (rejected: drift from the RBAC table) |
| `0010-tanstack-query-zustand.md` | documented-later | paper decision — `frontend/package.json` has none of these deps; record as "chosen per design.md" | `f0a9eb7` (design.md §1 rows), `071bbfe` (AGENTS frontend section + skill templates) | Redux (rejected: boilerplate vs Zustand at this state size); ad-hoc fetch in components (rejected: no cache/revalidation — the exact drift the rule bans) |
| `0011-v2-deferrals-index.md` | documented-later | n/a (scoping statement) | `f16104a` (PRD §5/§6) | Index form: one "why not now" + one revisit trigger per item; Redis/Kafka → 0013; BI/Metabase → 0012; Sentry/PostHog/AWS own triggers. Must not pass ~50 lines or it is several decisions — split |

- [ ] **Step 1: Create branch + write ADR-0001…0004**

`git checkout -b docs/m0-adrs-retro main`. One file per ADR, TEMPLATE retroactive form (title, Status/Date/Confidence, Context, Decision, Alternatives ≥1, Consequences + "This is the wrong call when:", Implementation state, Related). Each `git rev-parse --verify <hash>` for every cited commit first.
- [ ] **Step 2: Commit 0001–0004**

```bash
git add docs/adr/0001-go-gin-gorm-backend.md
git commit -m "docs(adr): add ADR-0001 go gin gorm backend (#<ADR-0001 number>)"
# repeat per ADR: 0002 (#<n>), 0003 (#<n>), 0004 (#<n>)
```
- [ ] **Step 3: Write ADR-0005…0008, one commit each** (same pattern; 0005 and 0006 cross-reference each other under Related ADRs — spec note)
- [ ] **Step 4: Write ADR-0009…0011, one commit each**
- [ ] **Step 5: Verify structure manually (check.sh not yet landed)**

```bash
for f in docs/adr/000*.md; do grep -L "This is the wrong call when:" "$f"; done   # expect empty
for f in docs/adr/000*.md; do awk 'END{print FILENAME": "NR}' "$f"; done        # all ≤ ~50 body lines
```
- [ ] **Step 6: Open PR**

Branch `docs/m0-adrs-retro`, PR body per `WORKFLOW.md` §3, one `Closes #n` per ADR-0001…0011 issue, plus `ADR: 0001–0011` line. Wait for merge gate (Task 8).

## Task 6: Branch `docs/m0-adrs-forward` — ADRs 0012–0016

**Files:** Create 5 files (from `main`, after Task 5 branch exists — independent content):

| File | Ratify at | Revisit if | Review by | Alternatives (≥2, real) |
|---|---|---|---|---|
| `0012-data-topology-single-postgres.md` | Learning Track BI step | measured report query exceeds agreed latency budget, or owner approves a second engine | BI step | MV+partitioning (proposed); separate OLAP engine now (ClickHouse) — rejected at v1 scale; raw-table reporting — rejected (peak contention) |
| `0013-event-transport-choice.md` | Learning Track event step | second consumer planned, or async fan-out needed | event step | Redis Streams (lighter, covers 1–3k writes/s); Kafka (durable/replayable, heavier ops); in-DB outbox table (no new infra, polling latency) |
| `0014-python-analytics-worker.md` | start of Step G | SQL aggregates/MVs stop covering need, or learning goal changes | Step G | Python event consumer → agg tables (proposed); Go worker (loses the polyglot lesson); in-DB views only (no second-language practice) |
| `0015-pos-boundary.md` | M7 (Sales) | payment-hardware or multi-till requirement appears | M7 | Build POS in-system (proposed for v1); integrate existing register via API (less peak write load, more integration work); both (premature) |
| `0016-read-replica-timing.md` | M10 | report queries measurably degrade transactional latency | M10 | Add replica now (cost with no measured need); MV/agg tables first (cheaper, same engine — preferred); queue reports to off-peak cron (buy time) |

- [ ] **Step 1: Create branch + write 0012–0013, one commit each**

`git checkout -b docs/m0-adrs-forward main`. Forward form: lighter (Context, current proposal, ≥2 alternatives, "wrong call when", metadata `Ratify at` / `Revisit if` / `Review by`, Date 2026-12-10). Commits: `docs(adr): add ADR-0012 data topology single postgres (#<n>)` etc.
- [ ] **Step 2: Write 0014–0016, one commit each**
- [ ] **Step 3: Verify (manual, as Task 5 Step 5)** — all 5 files have the three forward metadata fields; each ≤ ~30 body lines.
- [ ] **Step 4: Open PR** — `Closes #n` ×5, `ADR: 0012–0016` line, note: all stay `proposed` per owner call #4 default.

## Task 7: Branch `docs/m0-setup` — Roadmap, WORKFLOW, template, index, check.sh

**Files:**
- Modify: `docs/Roadmap.md` (full rewrite), `WORKFLOW.md` (§5 mapping + new §6)
- Create: `docs/adr/TEMPLATE.md`, `docs/adr/README.md`, `docs/adr/check.sh` (chmod +x)

- [ ] **Step 1: Re-query issues; paste the Task 4 number map**

`gh issue list --state all` → confirm the map still holds; it is the only source of numbers in this task.

- [ ] **Step 2: Rewrite `docs/Roadmap.md`**

Structure, pinned:
```
# Roadmap
(single-line rule: git is source of truth; GitHub milestones/kanban are views, mirrored per WORKFLOW.md §5-6)
## M0: ADRs & Active GitHub Project  [active]
  S1 Roadmap rewrite + WORKFLOW mapping + citation rule
  S2 ADR template, README index/lifecycle, check.sh
  S3 GitHub milestones + kanban + M4 issue sync
  ADR-0001…0016 (one line each: title + status)
## M1–M3: done [mark with git evidence: PRs #1–#6, Roadmap phases 1–3]
## M4: Product & Category Management
  learning objective: split CRUD endpoints from query endpoints (search/filter is a service concern, not a handler filter)
  work items: adopted #7 + 3 new issues (numbers from map)
## M5: Inventory Control & Low Stock
  learning objective: invariants live where they can't be bypassed (DB CHECK + service rule, per ADR-0005)
## M6: Supplier & Purchase Orders
  learning objective: state-machine transitions are idempotent (pending→received once)
## M7: Customer & Sales
  learning objective: multi-record writes in one transaction; prices recomputed server-side (ADR-0004)
  gate: ratify or withdraw ADR-0015 (POS boundary)
## M8: API Documentation & DX
  learning objective: the API contract is a generated document, CI-checked
## M9: Frontend
  learning objective: client state (Zustand) vs server state (TanStack Query) — ADR-0010
## M10: Production Readiness & QA
  learning objective: production-readiness beyond "it compiles" (test pyramid, CI, Docker, monitoring)
  gate: ratify or withdraw ADR-0016 (read replica)
## M11: Technology Learning Track
  Step A Redis / B events (gate: ratify or withdraw ADR-0013) / C Sentry / D PostHog / E BI (gate: ratify or withdraw ADR-0012) / F AWS
  Step G Python analytics worker [PROPOSED] — starts only when ADR-0012 and ADR-0013 are accepted; ADR-0014 is its first work item; no Python before that decision (spec "Roadmap gating for Step G", verbatim logic)
```
- [ ] **Step 3: Update `WORKFLOW.md`**

Append/modify: (a) milestone↔issue mapping table with real numbers (M0: S1–S3 + 16 ADR issues; M4: #7 + 3 new — from the Task 4 map, re-queried in Step 1); (b) docs-only batching note: "M0 deviation: 3 branches for docs-only work, one commit per ADR, branches named by purpose; one-branch-per-issue resumes at M4"; (c) new §6 **ADR citation rule**: PRs changing behavior governed by an ADR include `ADR: NNNN`; a contradicting PR must supersede it (new ADR + status flip, per `docs/adr/README.md` lifecycle); (d) note: M5–M11 issues are created at each milestone's own GitHub sync step (spec deviation recorded here, not silently).
- [ ] **Step 4: Create `docs/adr/TEMPLATE.md`**

Pinned content = spec §"ADR Format and Lifecycle → Template" (8 numbered elements, retro/forward metadata variants). One page.
- [ ] **Step 5: Create `docs/adr/README.md`**

Pinned content: index table (16 rows: number, title, status, confidence-or-ratify-at, one-line summary — status must match each file's Status line); lifecycle rules verbatim from spec §"Statuses and transitions" + "Keeping ADRs alive"; overdue flag rule: "a forward ADR whose Review-by milestone is closed and whose status is still `proposed` is marked **OVERDUE** in this table and must be resolved by the next milestone's plan".
- [ ] **Step 6: Create `docs/adr/check.sh`**

POSIX, grep/awk/sed only. Two modes (design decision, pinned):
- default: validate *present* ADR files (headings in order, Status value valid, confidence/ratify metadata present, "This is the wrong call when:" non-empty, alternatives count ≥1/≥2, length ≤50/30, README row exists with matching status); missing files = warnings, exit 0.
- `--complete`: additionally assert exactly 16 files `0001–0016` exist → exit 1 on missing.
`chmod +x`. TEMPLATE.md and check.sh land in the same commit pair (drift rule, Review Focus #3).
- [ ] **Step 7: Commits (one per file, referencing S-issues)**

```bash
git add docs/Roadmap.md && git commit -m "docs(roadmap): rewrite as M0-first game plan with learning objectives (#<S1>)"
git add WORKFLOW.md && git commit -m "docs(workflow): issue mapping, ADR citation rule, docs batching note (#<S1>)"
git add docs/adr/TEMPLATE.md docs/adr/README.md && git commit -m "docs(adr): template, index and lifecycle rules (#<S2>)"
git add docs/adr/check.sh && git commit -m "docs(adr): structural check script, two-mode (#<S2>)"
```
- [ ] **Step 8: Run the gate**

Run: `bash docs/adr/check.sh` (default; all 16 files present at this point → zero warnings) and `bash docs/adr/check.sh --complete`.
Expected: both exit 0.
- [ ] **Step 9: Open PR** — `Closes #<S1>`, `Closes #<S2>`, `Closes #<S3>` (S3's board/milestones work was done pre-branch in Tasks 2–4; M4 sync done in Task 4 Step 3 — S3 closes here, per spec's "finishes at close-out" reading that the *record* of it lands in git).

## Task 8: Merge order

- [ ] **Step 1: Merge `docs/m0-adrs-retro` PR** (reviewer passes: structure manual checks + `git rev-parse` hashes all valid + `Closes` lines present).
- [ ] **Step 2: Merge `docs/m0-adrs-forward` PR.**
- [ ] **Step 3: Merge `docs/m0-setup` PR** — last, so `check.sh` lands with all 16 ADRs present (ordering decision, pinned: retro → forward → setup).
- [ ] **Step 4: Verify on main**

```bash
git log --oneline main | head -30          # three merged PRs' commits
git diff <main-before>..main -- backend/ frontend/ go.mod frontend/package.json   # empty
```

## Task 9: Close-out

- [ ] **Step 1: Structural** — `bash docs/adr/check.sh --complete` on main: exit 0.
- [ ] **Step 2: Overdue scan** — no forward ADR's Review-by milestone is closed → none overdue; README has no OVERDUE rows (expected clean).
- [ ] **Step 3: Quality checklist (spec "Quality")** — pass each: reconstructed rationales marked; 0005/0010 claim nothing beyond code; every "wrong call when" observable; 0011 is an index.
- [ ] **Step 4: GitHub objects**

```bash
gh api repos/f18charles/inventory_management_sys_go_react/milestones?state=all   # 12 rows, M1–M3 closed
gh project item-list <number> --owner f18charles                                  # 19 M0 + 4 M4 rows
gh issue view 7 --json milestone,title                                              # M4, title as adopted
```
- [ ] **Step 5: Close the M0 milestone**

```bash
gh api repos/f18charles/inventory_management_sys_go_react/milestones/<M0 number> -X PATCH -f state=closed
```
- [ ] **Step 6: Report** — link the three PRs, the number map, board URL; state M4 is next and its sync step is already done.

---

## Self-Review Notes (run by plan author, per skill)

- **Spec coverage:** Goals → T4 (issues/board), T2/T3 (milestones/board), T5–T7 (16 ADRs, README/TEMPLATE/check.sh, Roadmap/WORKFLOW), T9 (close-out). Non-goals enforced by Global Constraints + T8 Step 4 diff. Risks: manual-alignment → per-milestone sync note in T7 Step 3(d); archaeology gaps → confidence tags + T5/T6 rev-parse; forward-ADR aging → T7 Step 5 overdue rule + T9 Step 2; check.sh drift → T7 Step 6 same-commit pair + Review Focus #3. Deviations from spec, each one line: (1) M4 issues created in T4 not close-out; (2) check.sh two-mode; (3) merge order pinned retro→forward→setup; (4) S3 closes with the setup PR though its gh work predates it.
- **Step scan:** every step is one action with a checkable result; ADR bodies are not transcribed (pinned by the per-ADR tables instead); no "handle edge cases" lines.
- **Type consistency:** symbolic IDs used everywhere; real numbers appear only in T4 Step 5 map and are referenced as `#<n>` placeholders thereafter; file names identical in T5/T6 tables, T7 Step 5 index, and T8 diff.
- **Review Focus:** all five lines pinned to tasks (T1/T4 scope, T7 Step 1 stale map, T7 Step 6 drift, T9 Step 2 overdue, T5/T6 hash verification).
- **Proportion:** plan ≈ spec length; content lives in pinned tables, not in code blocks.
