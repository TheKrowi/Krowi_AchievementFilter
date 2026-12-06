# Plan: one error costs only itself
Brief: [brief.md](brief.md). Status: done (merged through [#476](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/476); Done when 10 at the next release gate)

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Data/AchievementCache.lua` (row 41): the per-id work under `xpcall` through file-level variables (`HandleCurrentId`, `OnIdError`); the first error to the handler, the rest counted and printed in debug mode at the walk's end; the finish and delay callbacks each protected the same way.
- `Features.lua` (row 42): `StartAll` runs each feature's body (switch read, `Start`, data fields) under one `xpcall`, `Starting` cleared on every path; a failed start drops its slot entries (`Slots.Drop`); `WireHelp` protected per feature and shows `Feature Failed Help` for a feature that is on and did not start.
- `Slots.lua` (row 42): `Slots.Drop(owner)`; `RowParts.Load` and `RowModifiers.Handle` call each entry protected, allocation-free; a `RowIcons.Set` the icon factory calls instead of its own loop.
- `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua` (row 42): the loop goes through `Slots.RowIcons.Set`.
- `Features/EventReminders/EventReminders.lua` (decision 1): `Start` registers its listener last.
- `.claude/rules/features.md` (decision 1): what a `Start` starts last.
- `Localization/*.lua` (decision 2): `Feature Failed Help` in the 11 base locale files.
- `Gui/AchievementTooltip/TransmogObjectives.lua` (row 43, row 30): the resume's result checked; an error reported with the coroutine's stack and the event released; an unknown set or source skipped.
- `Options/Window/Model.lua` (row 43): `ResetSection` reports a row whose check or reset errors; `GetNeedsReload` protected.
- `Features/EventReminders/Data/EventScheduler.lua` (row 43): `CallScheduler` prints a failed call in debug mode.
- `Options/Window/Source.lua` (row 43): `ComputeDefault` prints a failed get in debug mode, once per option.
- `.claude/tools/headless/run-tests.lua`, `Tests/README.md`: the `isolation` suite's further scenarios (row icons, row modifiers, Defaults, computed default, scheduler), `Recorded` set to `Target` with each fix; the runner's header names the suite.
- `_Packaging/Changelog.md`, `docs/codebase-analysis.md` (rows 30, 41, 42, 43), `docs/backlog.md` (item 4).

## Order of work
1. Row 41: the scenarios exist (`cache-error-*`); fix, see them FAIL with the target met, set `Recorded`. Commit.
2. Row 42: add `row-icon-error` and `row-modifier-error` scenarios recording today; fix registry, slots, icon factory, event reminders' order, the rule, the phrase in 11 locales. Commit.
3. Row 43: add scenarios for the Defaults reset and the computed default (and the scheduler where its model allows); fix the four sites. Commit.
4. Docs commit. `Check-Repo.ps1 -ChangedOnly`; headless `isolation`, `loader`, `features`, `options`, `events`, `tooltip`, `memory` on Retail and Classic; `/code-review`; `krowi:taint-reviewer`.
5. Push, open the PR; not merged until the owed in-game runs pass.

## Progress
- 2026-12-06: brief signed by Krowi (D1, D2, D3 all option 1). Rebased on `main` d45a2538, which holds #467 and the event timeline (#470): no conflict; event reminders' `Start` now also loads the timeline and adds an icon click, both before the listener.
- Row 41 (a5710f83): `cache-error-*` FAIL with the target met on the fix, then `Recorded` = `Target`. `loader` 17, `memory` 10/5 green.
- Row 42 (82fac447): `row-icon-error` and `row-modifier-error` added; every row-42 scenario run against HEAD's `Slots.lua` and `Features.lua` first, all `PASS` on the old `Recorded`; on the fix all met, `Recorded` = `Target`. Pop Out's `StartLog` moved after its slot entries too. `features` 65/65, `menu`, `options`, `events`, `tooltip`, `memory` green.
- Row 43 (5cfdb841): `transmog-error`, `defaults-reset-error`, `computed-default-error`, `scheduler-call-error` added, recorded against HEAD's four files, then met on the fix. The options suite's Defaults pass then reported a headless-only raise (the world map library's `SetPoints` with no button list, `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:41`), which the old `pcall` hid: `options-env.lua` now gives the library the list it has in game. `options` 32, `help` 6, `events`, `tooltip`, `memory`, `features`, `timeline` green on both clients.
- `isolation` 13/13 met on Retail and Classic.
- Reviews: `/code-review` (high) found 8. Fixed in 4d04e1b6: the cache report names the failing id, a Defaults row whose reset raises still checks its reload, the transmog section guards an owner without an achievement, the scheduler comment, two changelog lines reworded. Listed in the PR, not fixed here: a failed start runs no `OnNotStarted` cleanup (Reward preview's queue stays), and `CopyPrevTooltipLines` compares a table to `""` (both pre-existing). `krowi:taint-reviewer`: no taint or secret-value finding.
- 2026-12-06: Krowi: "merge now, postpone tests to release gate". Done when 10's in-game runs move to the release gate (`.claude/rules/release.md`: every suite and the `/kaftest matrix` on Retail and Mists since `Features/` last changed), so the PR merges on the headless proof. Departure from the playbook's in-game check before the merge, on Krowi's word.
- The branch was rebased onto `main` after its brief commits were pushed; the classifier refused the force push, so the old remote brief commits were merged back in (a3693792, same tree).

## Risks
- **A yield inside the protected call:** Lua 5.1 cannot yield across `xpcall`. Only the per-id work is protected; the `coroutine.yield()` stays outside.
- **Allocation on every row draw or walk step:** every protected call goes through file-level variables, never a closure (`memory` suite, `background-jobs` rule).
- **A feature counted as started with a broken help page:** help is wired in its own protected call after `started` is set.
- **The features suite's boot** reads `Slots.Owned` per feature: a started feature keeps its entries, only a failed one loses them.

## Proof
- Done when 1-7: `lua.exe .claude\tools\headless\run-tests.lua <checkout> isolation` on Retail and Classic: every line `PASS ... met`.
- Done when 8-9: the suites above green, `Check-Repo.ps1 -ChangedOnly` clean, review findings in the PR.
- Done when 10: the joint in-game batch (owed).

## Follow-ups
Check after: the next release gate | Done when 10 | `Run-GameTests.ps1` every required suite and `-Matrix` on Retail and Mists, memory with features off and on, no new `Read-GameErrors.ps1` row; watch the options suite's Defaults pass for setter errors the old pcall hid
Check after: the merge | Done when 12 | CurseForge export of `Feature Failed Help`