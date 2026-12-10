# Design: M0 — ADRs as First Milestone + Active GitHub Project (v2)

Status: **accepted** · Date: 2026-12-10 · Supersedes: v1 of this spec

## What changed from v1

| Review finding | Resolution in v2 |
|---|---|
| Hardcoded issue numbers (#43–#60) contradicted "GitHub numbers are not controllable"; branch names disagreed with issue ranges | The spec uses symbolic IDs (S1–S3, ADR-0001…). GitHub objects are created first, real numbers are captured once in a map, and everything after uses that map. Branches are named by purpose, not number. |
| Counts did not reconcile | 16 ADRs + 3 setup issues = 19 M0 issues, stated once and checked in Verification. |
| Materializing ~32 M4–M11 issues was scope creep | Only M4's issues are created at M0 close-out. M5–M11 stay in the WORKFLOW.md registry until each milestone's own GitHub sync step. |
| Verification only checked that files exist | Added content checks (alternatives recorded, "wrong call" answered, confidence tag, ratify-at pointers match the Roadmap) via a dependency-free check script plus a manual review checklist. |
| Forward ADRs could go stale silently | Each carries a date, a "revisit if" trigger and a review-by milestone. The README flags overdue ones. New `withdrawn` status. |
| ADR 0010 bundled six deferrals | Becomes a short index ADR (0011): one line and one revisit trigger per deferral, pointing at forward ADRs for Redis/Kafka and BI. |
| "Ratified 2026-12-10" was ceremonial for old decisions | Replaced by a Confidence tag: `documented-at-the-time`, `documented-later`, or `reconstructed`. |
| No ADR lifecycle | Added status transitions, supersede rules, a PR citation rule, and an explicit ratify-or-withdraw work item per gated milestone. |
| Step G gating was circular | Step G is gated on ADR-0012 and ADR-0013 being accepted. ADR-0014 is decided as Step G's first work item. |
| 0002 bundled two decisions | Split into Postgres-only (0002) and single-tenant (0003). |
| Unverified tooling assumptions | Added prerequisites: gh needs the project scope, milestones go through `gh api`, the command is `gh project item-list`, Status options are edited in the web UI. |

## Intent & Why

The project's real goal is learning software design: knowing what fits where and when, not only shipping features. Two asks follow from that:

1. The repo becomes an **active GitHub project**. Native Milestones are the roadmap view and a Projects kanban board is the working view.
2. A new **Milestone 0 (M0): Architecture Decision Records** goes first. It records decisions already made ("now") and pre-places decisions still to come ("later"), so every future call has a written reason, a place to land, and a date by which someone must look at it again.

The single source of truth stays in git (`docs/Roadmap.md` and `docs/adr/`). The GitHub board and milestones are views, never the source.

## Goals

- `docs/Roadmap.md` becomes the single game plan: M0 first, M1–M3 marked done, M4–M11 each with a one-line learning objective, and each gated milestone listing its ratify-or-withdraw ADR item. Learning Track keeps Steps A–F and gains **Step G: Python analytics worker** (proposed, gated as described below).
- 16 ADRs in `docs/adr/`:
  - `0001`–`0011` retroactive, status `accepted (retroactive)`, each with a Confidence tag.
  - `0012`–`0016` forward, status `proposed`, each with a ratify-at pointer, a revisit-if trigger and a review-by milestone.
- `docs/adr/README.md` (index: number, title, status, confidence or ratify-at, one-line summary, plus the lifecycle rules) and `docs/adr/TEMPLATE.md`.
- `docs/adr/check.sh`: a POSIX shell script using only grep/awk/sed that enforces the structural rules below. Run by hand and cited in each PR.
- GitHub milestones M0–M11 (M1–M3 created then closed, mirroring git history).
- GitHub Projects kanban: owner-level project, Status options Backlog / Todo / In progress / Done, the built-in Milestone field shown in the board view, all 19 M0 issues on the board.
- 19 M0 issues: 3 setup issues and 16 ADR issues, each assigned to the M0 milestone.
- M4's work-item issues (plus adoption of existing issue #7) created at M0 close-out and linked to the M4 milestone.
- `WORKFLOW.md` updated: milestone-to-issue mapping using real GitHub numbers, a docs-only branch-batching note, and the ADR citation rule for PRs.

## Non-Goals

- No code changes in `backend/` or `frontend/`. M0 is documentation plus GitHub objects only.
- No editing of merged PRs #1–#6. Existing open issue #7 ("Product management") is adopted as an M4 work item; any retitle or relink is shown to the owner first, not assumed.
- Forward ADRs are proposals. None is accepted in M0 unless the owner explicitly says so (see Owner calls).
- No board-sync or milestone-sync automation. Manual `gh` commands only, listed in the implementation plan.
- No issues for M5–M11 in M0. Each milestone materializes its own at its GitHub sync step.

## Constraints

- `WORKFLOW.md` git rules: Conventional Commits with issue reference, one logical change per commit, `Closes #N` in PRs, `main` always deployable.
- M1–M3 are done per git history. M0 slots in before any M4 work.
- Remote is `f18charles/inventory_management_sys_go_react`; gh is authenticated as f18charles.
- Prerequisite: the current token has `repo` scope only. Projects v2 commands need the project scope, so the first step is `gh auth refresh -s project`.
- ADR length: retroactive ADRs at most about 50 lines of Markdown; forward ADRs at most about 30. Ten sharp records beat twenty shallow ones, and the same goes for sixteen.
- Project rules: no new external dependencies, no schema changes, nothing in `backend/` or `frontend/` touched. `check.sh` is repo tooling, not a project dependency.

## Approaches Considered

- **A. Repo roadmap + native GitHub milestones only.** Cheapest, no board. Owner rejected: wants the board too.
- **B. Kanban board only.** No versioned game plan; board state lives outside git and is unreviewable. Weak for the learning goal.
- **C. Both (chosen).** Git is the source of truth and learning artifact; milestones are the roadmap view; the kanban is the working view. Cost: three things kept aligned by hand. Mitigation: the Roadmap records which GitHub objects mirror it, and a "GitHub sync" step lives in every milestone's plan, not in CI.

## Decisions (owner calls already made)

- Both milestones and a kanban board (C).
- M0 = ADRs first, before M4. "Now and later" = retroactive records plus forward proposals.
- One issue per ADR for atomic tracking, plus 3 setup issues.

## ADR Format and Lifecycle

### Template (`docs/adr/TEMPLATE.md`)

Every ADR has, in this order:

1. Title line `# NNNN. Title`.
2. Metadata block: `Status`, `Date` (date recorded), and one of:
   - retroactive: `Confidence: documented-at-the-time | documented-later | reconstructed`
   - forward: `Ratify at`, `Revisit if`, `Review by` (a milestone or Learning Track step)
3. `Context`. Retroactive ADRs mark reconstructed context explicitly: "reconstructed, uncertain". Never invent a confident-sounding rationale.
4. `Decision`. One short paragraph. Forward ADRs state the current proposal.
5. `Alternatives considered`. Each with why it was not chosen. Minimum 1 for retroactive, 2 for forward.
6. `Consequences`. Positive, negative, and a required line starting **"This is the wrong call when:"** with a concrete, observable condition.
7. `Implementation state` (retroactive only): in code, design-only or paper decision, with the evidence (file, commit).
8. `Related ADRs`.

### Statuses and transitions

- `proposed` → `accepted` or `withdrawn`.
- `accepted` / `accepted (retroactive)` → `superseded by NNNN` or `deprecated`.
- Once accepted, the body of an ADR is not rewritten. Only the Status line and Related links change. A changed decision gets a new ADR that supersedes the old one, and the old ADR is updated to point at it.
- Ratifying a forward ADR is a PR that fills in the final Decision, flips the status, records the date, and updates the README. It closes that ADR's issue.
- Withdrawing is the same PR with `withdrawn` and a one-line reason. A withdrawn ADR stays in the repo.

### Keeping ADRs alive

- **PR citation rule** (added to `WORKFLOW.md`): a PR that changes behavior governed by an ADR includes an `ADR: NNNN` line in its description. If the PR contradicts an ADR, it must also supersede it.
- **Gate items:** every milestone or Learning Track step named in a forward ADR's `Ratify at` field contains a work item "ratify or withdraw ADR-NNNN". The Roadmap lists it explicitly.
- **Overdue rule:** if a forward ADR's `Review by` milestone is closed and the ADR is still `proposed`, the README index marks it overdue and the next milestone's plan must resolve it.

## The 16 ADRs

### Retroactive (0001–0011), status `accepted (retroactive)`

Expected confidence below comes from git archaeology. The builder confirms each against history and may downgrade it, never upgrade it without evidence.

| # | Decision | Expected confidence | Implementation state |
|---|---|---|---|
| 0001 | Go + Gin + GORM for the backend | reconstructed (code June–Sept 2026, rules codified later in AGENTS.md, `071bbfe`) | in code |
| 0002 | PostgreSQL as the sole data store in v1 (topology mechanism is a new decision; see 0012) | documented-later | in code |
| 0003 | Single-tenant data model in v1 | documented-later; flag as the decision most expensive to reverse | in code |
| 0004 | Money stored as int64 minor units, never floats | reconstructed | in code |
| 0005 | Zero-negative-stock via conditional atomic decrement + `CHECK (quantity >= 0)` | reconstructed | design-only for the decrement (sale/inventory domains not built); CHECK and `ErrInsufficientInventory` exist. Binds enforcement to M5/M7. |
| 0006 | Domain-based packages with a strict acyclic dependency DAG | documented-later (Sept 2026) | in code |
| 0007 | Handler → Service → Repository layering with layer bans | reconstructed | in code |
| 0008 | golang-migrate SQL migrations only; GORM AutoMigrate forbidden | reconstructed | in code; golang-migrate is an external CLI via a Makefile target, not a go.mod dependency |
| 0009 | Stateless JWT auth + RequireRole RBAC middleware | documented-later (Sept 2026) | in code |
| 0010 | Frontend: TanStack Query for server state, Zustand for client state | documented-later | paper decision: `frontend/package.json` lacks TanStack, Zustand and axios. Record as "chosen per design.md", not "adopted in code". |
| 0011 | v2 deferrals index (Redis, Kafka, Sentry, PostHog, Metabase, AWS): why not now | documented-later (PRD scoping statement, never a separate record) | n/a |

Notes:

- **0011** is an index, not an essay. One line of "why not now" and one revisit trigger per item. Redis and Kafka point to ADR-0013; Metabase/BI points to ADR-0012. Sentry, PostHog and AWS carry their own triggers. If it passes about 50 lines it has become several decisions and must be split.
- **0005 and 0006/0007.** 0006 (between packages) and 0007 (within a domain) are deliberately kept separate. They constrain different axes and have different reversal costs. Each must cross-reference the other under Related ADRs. See Owner calls.
- **0002 vs 0003.** Postgres-only can be revisited per workload (see 0012). Single-tenancy cannot be changed cheaply once data and auth carry no tenant key, so 0003's "wrong call when" must name the tenancy trigger concretely.

### Forward-proposed (0012–0016), status `proposed`

Forward ADRs use the same template in a lighter form: Context, current proposal, at least two real alternatives, a "wrong call when" line, and the three forward metadata fields. Each is dated 2026-12-10 so age is visible.

| # | Proposal | Ratify at | Revisit if | Review by |
|---|---|---|---|---|
| 0012 | Data topology: stay single-Postgres (materialized views + monthly range partitioning of sales/sale_items); a separate engine only on proven need | Learning Track BI step | a measured report query exceeds a latency budget agreed at ratification, or the owner approves a second engine | BI step |
| 0013 | Event transport for domain events: Redis Streams vs Kafka | Learning Track event step | a second consumer of domain events is planned, or async fan-out is needed | event step |
| 0014 | Analytics worker in Python (event consumer → aggregate tables); Go stays the API language | start of Step G | SQL aggregates/materialized views stop covering the analytics need, or the learning goal changes | Step G |
| 0015 | POS boundary: build in-system vs integrate an existing register (current proposal: in-system for v1) | M7 (Sales) | a payment-hardware or multi-till requirement appears | M7 |
| 0016 | Read-replica timing: add only when report pressure is measured, not before | M10 | report queries measurably degrade transactional latency | M10 |

0012 was effectively pre-approved in planning ("no two databases"). Default in this spec: it stays `proposed`. The owner can have it `accepted` in M0 instead; that is a one-line change to the status and an extra commit, noted in Owner calls.

## Roadmap gating for Step G

- Step G (Python analytics worker) is **proposed, not committed**.
- Step G may not start until **ADR-0012 and ADR-0013 are accepted**.
- **ADR-0014 is decided as Step G's first work item.** Accept it and proceed, or withdraw it and drop Step G. No Python is written before that decision.
- The Roadmap shows this order explicitly so the gate is not circular.

## Execution Shape

The order resolves the numbering problem: issues exist before any commit references them.

### Step 0: Prerequisites

- `gh auth refresh -s project`, then confirm with `gh auth status`.
- Determine the next free issue number from the repo (do not assume). Confirm existing issues and PRs with `gh issue list` and `gh pr list --state all`.
- Confirm with the owner how issue #7 is adopted (as-is under M4, or retitled).

### Step 1: Create GitHub objects first

- Milestones M0–M11 via `gh api repos/f18charles/inventory_management_sys_go_react/milestones` (there is no first-class milestone subcommand). Close M1–M3 after creating them.
- Projects v2 board (owner-level) via `gh project create`. Add Backlog and rename/adjust Status options in the web UI; the CLI cannot edit the built-in Status options. Turn on the built-in Milestone field in the board view (it is not a custom field).
- Create the 19 M0 issues with `--milestone`, add each to the project with `gh project item-add`.
- **Capture the real issue numbers in one table** (symbolic ID → number). This table is pasted into `WORKFLOW.md` in step 2 and is the only place numbers are recorded.

### Step 2: Three docs-only branches (batching deviation noted in WORKFLOW.md)

Branches are named by purpose, so they do not depend on issue numbers.

| Branch | Contents | Issues closed |
|---|---|---|
| `docs/m0-setup` | `docs/Roadmap.md` rewrite, `WORKFLOW.md` mapping + ADR citation rule + batching note, `docs/adr/TEMPLATE.md`, `docs/adr/README.md` (with lifecycle rules), `docs/adr/check.sh` | S1, S2, S3 |
| `docs/m0-adrs-retro` | ADR-0001 … ADR-0011 | ADR-0001 … ADR-0011 |
| `docs/m0-adrs-forward` | ADR-0012 … ADR-0016 | ADR-0012 … ADR-0016 |

Setup issues:

- **S1**: Roadmap rewrite + WORKFLOW.md mapping and citation rule.
- **S2**: ADR template, README index and lifecycle, check.sh.
- **S3**: GitHub milestones + project board + M4 issue sync (finishes at close-out).

Commit style: Conventional Commits, one commit per ADR (or per template/README/roadmap file), each referencing its issue, e.g. `docs(adr): add ADR-0004 money as int64 minor units (#<n>)`. A PR body lists one `Closes #n` per issue, because GitHub needs the keyword repeated for each.

### Step 3: Close-out

- Run `check.sh` and the manual checklist (see Verification).
- Create M4's work-item issues, link them to the M4 milestone and the board. Adopt #7 as agreed.
- Update the `WORKFLOW.md` mapping table with the M4 numbers.
- Close the M0 milestone.

## Verification

### Structural (automated by `docs/adr/check.sh`)

- Exactly 16 ADR files, `0001`–`0016`, filenames `NNNN-kebab-title.md`.
- Each file has the required headings in order and a valid Status value.
- Retroactive ADRs have a Confidence value and an Implementation state line.
- Forward ADRs have `Ratify at`, `Revisit if` and `Review by`.
- Every ADR contains a line starting "This is the wrong call when:" with non-empty text.
- Alternatives count is at least 1 (retroactive) or 2 (forward).
- Length limit (about 50 / 30 lines) not exceeded.
- README index has one row per file, and its status matches each file's Status line.

### Consistency (automated or scripted grep)

- Every forward ADR's `Ratify at` appears in `docs/Roadmap.md` as a "ratify or withdraw ADR-NNNN" item at that milestone/step.
- Roadmap Step G text matches the gating rule (0012 and 0013 accepted; 0014 first item).
- WORKFLOW.md mapping table contains only real, existing issue numbers (spot-check each with `gh issue view`).

### Quality (manual checklist, owner or reviewer)

- No retroactive ADR presents reconstructed rationale as fact; each "reconstructed, uncertain" is honest.
- 0005 and 0010 do not claim more than the code supports.
- Each "wrong call when" is observable, not generic ("if requirements change" fails).
- 0011 stays an index and does not duplicate 0012/0013.

### GitHub objects

- `gh api repos/f18charles/inventory_management_sys_go_react/milestones?state=all` shows 12 milestones; M1–M3 closed; M0 closed after close-out.
- `gh project item-list <number> --owner f18charles` shows the 19 M0 issues plus the M4 issues.
- Milestone names in GitHub match the Roadmap headings.
- Three PRs merged, each with `Closes #n` per issue, commits matching WORKFLOW.md.

### Scope

- `git diff main...<branch> -- backend/ frontend/` is empty for each branch.
- No new entry in `go.mod`, `package.json` or lockfiles.
- No issues exist for M5–M11 created by this milestone.

## Risks

- Manual alignment of three views (git, milestones, board). Mitigation: GitHub sync step per milestone; the Roadmap lists mirrored objects; mismatch is caught at the next milestone's sync.
- Archaeology gaps. Some original reasons are unrecoverable. Mitigation: the Confidence tag and the "reconstructed, uncertain" rule make gaps visible rather than papered over.
- Forward ADRs aging. Mitigation: dates, revisit-if triggers, review-by milestones, and the overdue flag.
- `check.sh` drifting from the template. Mitigation: it is cited in every ADR PR, and changes to `TEMPLATE.md` require a matching `check.sh` change in the same commit.

## Owner Calls to Review

1. Batching 19 issues into 3 branches with one commit per ADR. Convenience for docs-only work.
2. M1–M3 milestones created then closed. Cosmetic history mirroring.
3. 0006 and 0007 kept separate rather than merged. Merge them if you see them as one decision; the retro count drops to 10 and every later number shifts by one.
4. 0012 accepted at M0 or left proposed? Default: proposed, ratified at the BI step.
5. Adding `docs/adr/check.sh`. A small shell script that enforces ADR rules. Drop it and Verification falls back to the manual checklist only.
6. M4 issues created at close-out. Alternative: create none until M4 starts, which leaves the board with only M0 issues after M0.
7. How issue #7 is adopted (as-is under M4, or retitled).
8. Step G enters the roadmap as proposed, gated by 0012, 0013 and the 0014 decision.
