# Plan: how we work in Krowi_AchievementFilter
Brief: [brief.md](brief.md). Status: done (accepted by Krowi, 2026-12-02)

Harness work: waited for Krowi's OK before the build (kit, *Stricter rules*). Written in `docs/briefs/` and moved here with the brief in step 3.

## Files that change

- `.claude/tools/WorkItems.ps1` (new): the `work-items` rule as a function, `Get-WorkItemFindings <workRoot>`, so fixtures can run it. Two shapes:
  - **new** (a `brief.md`): `# Brief: ` title; `Status: draft | signed (...) | done`; the headings `What you want and why`, `Done when`, `Decisions`, `Rollout`, `Undo`, `Areas of concern`, `Needs you`, `Out of scope`. Optional `plan.md`: `# Plan: ` title, a status line, `Files that change`, `Order of work`, `Risks`, `Proof`, `Follow-ups`.
  - **old** (an `intent.md`): today's checks, unchanged.
  - A folder with neither file, or with both, fails. Messages name the global skill's `templates/` for the new shape, and the existing folders for the old one.
- `.claude/tools/Check-Repo.ps1`: dot-sources `WorkItems.ps1` in place of the inline rule; help text updated.
- `.claude/tools/Test-WorkItems.ps1` and `.claude/tools/fixtures/work-items/` (new): one passing and one broken folder of each shape. The test exits 1 on any mismatch.
- `.claude/tools/README.md`: the rule's row and the test.
- `docs/sdlc-playbook.md`: rewritten in the global template's shape.
  - *Builds on* `krowi:process-issue`, then *Project adaptation* (9 items) and *Stricter rules*.
  - *Stricter rules*: test first as `Recorded`/`Target`; the in-game before-run on GUI work; undo for a saved-variable migration; the review passes; non-routine work as a brief decision.
  - *Rules nothing enforces*: the brief's table.
  - The old 118 lines go: the stages, the play table and *Measuring it* are now the global and kit layers'.
- `CLAUDE.md`:
  - *Work items and GitHub*: one line pointing to `krowi:process-issue` and the playbook.
  - Removed: "Gate log: enrolled" and "Merge only when the maintainer says so".
  - *Which suites to run* moves to the playbook; a one-line pointer stays.
  - *Releasing* names `.claude/release-gate.ps1`. `--stability stable` and the `gh` line stay.
- References to intent/spec that a new folder no longer has, each to "brief.md (older folders: intent.md, spec.md)":
  - `REVIEW.md` items 1, 3 and 6;
  - `.claude/rules/taint.md` line 15;
  - `CONTRIBUTING.md` lines 84 and 88;
  - `.github/pull_request_template.md` line 5.
- `docs/work/2026-11-30-way-of-working/`: `brief.md` and this `plan.md`, moved from `docs/briefs/` (which then goes), plus:
  - `test-gating-handoff.md`, the phase 1 handoff from memory, with local user paths removed;
  - `ccn.lua`, the complexity scanner it names. `docs/` is outside the addon's Lua lint and never ships.
- Follow-ups, in the kit's format. The SessionStart hook reads only `main`'s `docs/work/*/plan.md`, so each parked item's folder must be on `main`:
  - `docs/work/2026-11-21-patch-12-1-7/plan.md`: a `## Follow-ups` section with the live recheck, dated 2026-12-01, already due.
  - `docs/work/2026-11-02-bleeding-bloodhoof/` (intent, spec, plan), copied unchanged from its branch, plus the parked build, dated 2026-12-02: resume from plan step 2 on branch `fix/2026-11-02-bleeding-bloodhoof`.
  - `docs/work/337-handynotes-categories/` (intent, spec, plan, gates), copied from `fix/337-loader-hardening`, plus the reporter's answer, dated 2026-12-09: Krowi has the reply, or decides to ship the loader hardening without it.
  - Lines quoted elsewhere never carry the `Check after:` prefix, which the kit's reader counts wherever it stands.
- Memory, outside the repo:
  - delete `patch-12-1-7-open.md`, `bleeding-bloodhoof-parked.md`, `issue-337-parked.md`, `test-gating-phases.md` and `test-gating-ccn.lua`, and their index lines;
  - trim `autonomy-plan-2026-11-30.md` to the plan steps not yet in a work folder.

## Order of work

1. Test first: the fixtures and `Test-WorkItems.ps1` against a stub. The new-shape fixtures fail, then build `WorkItems.ps1` until all four pass; then switch `Check-Repo.ps1` over. A full `Check-Repo.ps1` shows the same work-items findings as before on today's folders.
2. Write the playbook and edit `CLAUDE.md` and the reference files.
3. Move the brief and plan into the work folder; add the handoff and the scanner.
4. Follow-ups: add the 12.1.7 section; copy the two parked folders and add their lines; then the memory changes.
5. Commit per step, by path. Push, open the PR (`Get-ChangeClass.ps1`: harness), `/code-review`, then `gh pr merge <n> -R TheKrowi/Krowi_AchievementFilter --merge`, which the guard turns into your prompt.
6. Closing: set the brief to `done`, delete the branch, and remove the worktree in the next session.

## Risks

- **Add/add conflict.** A parked branch later merging over the copied folder conflicts on `plan.md`, since both sides added it. Guard: each follow-up line says to merge `main` into the branch first; the resolution is keeping both.
- **A warning becomes an error.** A lint rewrite that changes old-folder findings would turn warnings into errors for whoever next touches a folder. Guard: step 1 compares the full run before and after.
- **Instruction budget.** `CLAUDE.md` only shrinks; `Check-Repo` `instructions` must pass.
- **Public repo.** Copied memory text loses local user paths and anything not about the work.

## Proof

- Done when 1: the diff; `Check-Repo.ps1` (whole tree) with `instructions` clean and 0 errors.
- Done when 2: `Test-WorkItems.ps1` passes 4 of 4; the full run's work-items findings on existing folders are unchanged.
- Done when 3: `git log --follow docs/work/2026-11-30-way-of-working/brief.md`.
- Done when 4: the memory index without the four lines. `KROWI_TODAY=2026-12-09` with the kit's `Get-RepoDueFollowUps` on this checkout lists the three lines; after the merge, the next session start on `main` lists them.

## Where the build departed

- **Late old-shape folders fail.** An old-shape folder dated 2026-11-30 or later fails the rule (a `/code-review` finding). No branch, local or remote, holds such a folder, checked 2026-12-02.
- **More fixtures.** Four more fail fixtures (neither file, both shapes, a bad name, a late old shape) and a check that the pass fixtures exist (`/code-review`).
- **The `gh` line in `CLAUDE.md`** now says merging follows `krowi:process-issue` stage 5, in place of "merging is not among them".
- **The playbook's release item** points to `.claude/rules/release.md` instead of listing the gate's runs (`/code-review`: the list left out the matrix run).
- **Quoted follow-up lines.** The lines quoted in this plan lost their `Check after:` prefix, which the kit's reader counts wherever it stands.
- **`docs/harness-roadmap.md`** keeps its references to the playbook's old stages as history.

## Results

- `Test-WorkItems.ps1`: PASS, with 2 pass and 6 fail fixtures. The new rule gives 0 findings on today's folders, as the old one did.
- `Check-Repo.ps1`, whole tree: 0 errors, 0 warnings (`instructions` included).
- The kit's `Get-RepoDueFollowUps` on this branch, dated 2026-12-09: exactly the four `Check after:` lines.
- `/code-review` (medium): six nits, all fixed in `feb0094f`.

## Follow-ups
Check after: 2026-12-03 | Done when 4 | a session opened on main after the merge shows the 12.1.7 and Bleeding Bloodhoof lines from the SessionStart hook | proven 2026-12-02: a headless session started in the main checkout on 725d054 named both plan.md files from the hook