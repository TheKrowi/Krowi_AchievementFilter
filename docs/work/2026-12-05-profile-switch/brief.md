# Brief: a settings-profile switch applies the window's settings
Asked by Krowi (maintainer), 2026-12-05. Source: the 2026-12-04 deep dive's ranked finding 7 ([artifact](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe)); [docs/backlog.md](../../backlog.md), "From the deep dive" item 3 and "A profile switch leaves most layout settings unapplied until a reload"; row 51 of [docs/codebase-analysis.md](../../codebase-analysis.md).
Status: done (2026-12-06; signed by Krowi, 2026-12-05)

## What you want and why

A player switches the settings profile on the options window's Profiles page (or uses Copy From or Reset Profile there). The reload bar lights, as for every settings-profile action. Until the player reloads, the achievement window is a mix of both profiles:
- **Follows at once:** the header (centred or not), the tabs (order, visibility, spacing), the Watch List, Tracking and Excluded categories, the micro button's tab, everything the window reads each time it draws (compact rows, tooltips, colours).
- **Stays on the old profile:** whether the window can be moved, its width and height (the categories and achievements offsets, the height offset), the calendar button's place, the five mouse wheel speeds (search, summary, categories, achievements, calendar), the category indentation, the small-category merge threshold, and whether the minimap icon and the world map icon show.

- **Follows only at the window's next redraw** (a category click, a scroll, reopening): the faction, warband and temporarily obtainable icons and header colours, the guide options, the browsing-history arrows, the summary's number of achievements, the calendar's first weekday.

On Retail and on Mists alike. The wanted outcome (D1, D2): after a switch, copy or reset the window shows the new profile at once, all of it; the reload bar still lights, for the feature switches.

## Done when

1. **A scenario records the bug, then the fix.** In the headless `settings` suite, on a whole-addon boot with the achievement window loaded: after a settings-profile switch to a profile whose window values differ, which of the window's settings were applied to the frames; the same after Copy From and Reset Profile; and a switch before Blizzard's achievement window loads, which must not error. `Recorded` today: none of the 17 applied, and the later-redraw rows not redrawn; `Target`: each applied once, only where the value differs. Committed before the fix; after it `Recorded` equals `Target`. On Retail and Classic.
2. **The suites the change can reach are green headlessly on both clients:** `settings`, `options`, `popups`, `special`, `store`. `Check-Repo.ps1` clean.
3. **`krowi:taint-reviewer` and `/code-review`** ran on the diff; findings fixed or listed in the PR.
4. **The docs follow:** a 107.2 changelog line, the backlog's entry and item 3 marked, row 51 of `docs/codebase-analysis.md`.
5. **The PR is open on a pushed branch, not merged.** The game client is not available to this session.
6. *(after the merge, owed in game)* The before-run and the affected suites in game on Retail and Mists (`Run-GameTests.ps1 options, special, popups`), green, no new `Read-GameErrors.ps1` row; and one look on Retail: switch to a profile with another width and Movable off, and the window follows without a reload. Listed in `plan.md` as `Check after:` lines; the PR waits for them.

## Root cause

- An options-profile switch, copy or reset runs each options page's `OnProfileChanged` (`Settings/Store.lua:420-426` `After`; registered in `Options/Options.lua:31-33`). For the Layout and General pages that is `RefreshOptions` (`Options/Layout.lua:1513-1541`, `Options/General.lua:566-570`).
- `RefreshOptions` calls each setter with the new profile's own value, `Setter(_, addon.Settings.Get(key))`. By then the store already holds the new profile, so the first line of every guarded setter, `if addon.Settings.Get(key) == value then return end`, is always true, and the frame work after it never runs. Example: `OffsetsCategoriesFrameWidthSet` (`Options/Layout.lua:327-333`) never reaches `addon.Gui:SetAchievementFrameWidth()`.
- 15 setters in `Options/Layout.lua` (lines 295-586) and 2 in `Options/General.lua` (30-45) have that guard and frame work after it. A 16th, the date and time format (`Layout.lua:572`), has the guard but nothing to apply. The unguarded ones (the header, tabs, special categories, micro button) work, which is why the window half-follows.
- The store already fires a change event per value that differs between the two profiles (`Store.lua:393-423`, `Before`/`After`); nothing in the addon listens to one (`addon.Settings.OnChange` has no caller outside the tests).

## Decisions

**D1. After a settings-profile switch, does the window follow at once?**
- **A (recommended): apply live.** You notice: after a switch, copy or reset the window shows the new profile's size, movability, wheel speeds, calendar button and icons at once. The reload bar still lights, because a profile can turn features on or off, which needs the reload (`Options/Profiles.lua:15-17`). Cost: the 17 setters reworked, a taint review, the in-game runs on Retail and Mists.
- **B: keep asking for a reload, as today.** You notice: nothing changes; the window stays half on the old profile until the reload, as listed above. Cost: none; the backlog entry closes as accepted.
- Without a decision the window keeps half-following, which looks like a bug to a player who does not reload.
- **Precedent:** on 2026-11-12 you chose "reload prompt only" for the event reminders' pop-ups and side buttons after a profile action ([event-reminders spec](../2026-11-12-event-reminders/spec.md), requirement 13), and the feature split kept the core's partial live refresh "until the PR that moves its owner" ([feature-split spec](../2026-11-08-feature-split-poc/spec.md)). Under A the core window follows at once and the reminders keep waiting for the reload. A pure "reload only" for the core cannot make the window consistent: most settings are read when the window draws, so those follow anyway.
- Recommendation A: it is the only option where the window shows one profile, and the store already has the events for it.
- Also weighed in chat: **C**, a forced reload on every settings-profile action (Switch asking first), consistent and small but closing the options window behind a loading screen each time; and **D**, everything live with the reload bar lit only when a feature switch or a "Requires a reload" setting differs, plus the event reminders live again.
- **Answer: A** (Krowi, 2026-12-05), over C and D.

**D2. (only with A) Which settings follow at once?**
- **A (recommended): the 17 that `RefreshOptions` already tries and fails to apply** (the list under *What you want*). Cost: those 17 only.
- **B: also the rows whose set redraws something but which `RefreshOptions` never calls:** the browsing-history arrows, the faction, temporarily obtainable and warband icons and header colours, the guide options, the summary's number of achievements, the calendar's first weekday. Today these show the new profile at the window's next redraw (a category change, a scroll, reopening). Cost: about 12 more settings to rework and test.
- Recommendation A: it fixes what is broken; B changes when something redraws, not whether it is right.
- **Answer: A and B** (Krowi, 2026-12-05, "A+B"): every row of the Layout and General pages whose set does more than save follows at once. The exact list (from `Options/Layout.lua` and `Options/General.lua`, each row with a `set` of its own) is in `plan.md`; about 15 beyond the 17.

**Decided by the session** (with A):
- **The window listens to the store's change events** (`addon.Settings.OnChange`), one listener per setting, which does the frame work the setter did; the row keeps the plain set of `addon.Settings.Row`. So a click on the row and a profile action take the same path, and only what differs is applied. The other way, letting `RefreshOptions` apply every frame unconditionally, would recentre the window and the calendar on every switch where Remember Position is off (`Layout.lua:305-325` call `ResetPosition`), even when nothing changed. `Settings/Store.lua` does not change.
- **Each listener checks that its frame exists**, since a listener also fires before Blizzard's achievement window loads (a switch right after a `/reload`), where `RefreshOptions` returned early (`Layout.lua:1516`). A frame built later reads the profile when it is built, as today.
- **Remember Position (asked while building, after the taint review):** a profile action that turns it off leaves the window where it is; only a click on its row puts the window back in its place, as before. The place is kept account-wide (`KrowiAF_SavedData.RememberLastPosition`), so a reset from a switch would move it for every character and profile, and it loaded Blizzard's achievement window during the switch when it was not open yet. **Answer: A, leave it** (Krowi, 2026-12-06). So 29 settings follow at once, not 31.
- **The unguarded parts of `RefreshOptions` stay** (header, tabs, special categories, search previews, micro button): they work and are not part of this bug.

## Rollout

1. This branch and worktree (`fix/2026-12-05-profile-switch`); the work folder.
2. The scenario with `Recorded` today and `Target` the fix, committed first; then the change in `Options/Layout.lua` and `Options/General.lua`, the changelog, the backlog and row 51.
3. The checks: `Check-Repo.ps1`, the headless suites on both clients, `krowi:taint-reviewer`, `/code-review`.
4. Push and open the PR; it is not merged.
5. *(owed, needs the client)* The before-run, the look on Retail, the in-game suites on Retail and Mists; then the merge.

No release: 107.2 ships through `krowi:release` on your go.

## Undo

- Before the merge: close the PR and delete the branch.
- After the merge, before the release: revert the merge commit. No saved variable changes shape, so no migration.

## Areas of concern

- **Data leaving the machine:** the branch and PR on the public repo. No secrets.
- **Money, live devices, anything irreversible:** none.
- **Taint and secret values:** the listeners run inside the options window's click, as the setters do today, and call the same addon functions on the same frames (`MakeWindowMovable`/`Static`, the frame size functions, `wheelPanScalar` on the addon's own scroll boxes, the minimap and world map icons). No new hook or Blizzard call. `krowi:taint-reviewer` on the diff.
- **Retail, Mists and Forever:** both clients headlessly; in game owed. KAF does not load on Forever yet.
- **Plugins and skins on the frames involved:** skins (ElvUI, GW2_UI) restyle these frames; a resize or wheel speed set live is what the row does today. Checked in game with the owed runs.
- **Saved variables and migrations:** none; no shape changes.
- **Every locale:** none; no new text.
- **The data snapshots and the headless pipeline:** none.
- **Background jobs that allocate:** none; a listener runs only when a value changes.
- **Departures:** the in-game before-run cannot run before the fix (no client), so `Recorded` is verified headlessly only; the backlog itself says "not verified in game yet". The PR is not merged until the owed runs pass.
- **Other sessions:** "Event reminder schedules" and the filters session work in this repo; a conflict in the changelog or `run-tests.lua` is resolved at the merge.

### Rules nothing enforces

| Rule | Why nothing enforces it |
|---|---|
| The scenario is committed before the fix | Nothing reads the commit order. |
| Run only the suites the change can affect | No tool knows which suites a change reaches. |
| The in-game before-run before a GUI fix (owed here) | Nothing reads the run before the fix starts. |

## Needs you

1. D1, then D2 if A (answered: A, then A+B).
2. Your signature (given 2026-12-05). It covers this worktree and branch, its commits and its push, and opening the PR (not merging it).
3. Later, when the client is free: the owed in-game runs and your look on Retail, then the merge.

## Out of scope

- The reload bar lighting only when a profile's feature switches differ (it would need Krowi_Options to change).
- The event reminders' pop-ups and side buttons (your 2026-11-12 decision: reload only).
- The filters profile, which already follows at once (`Filters.lua:124`).
- The features' own options (`Features/*/Options.lua`): a feature is switched on or off by the reload; its settings are a work item of their own if they half-follow too.
- Rows that only save and are read when drawn (tooltips, compact, points format): they already follow.
- The other row 51 items (the migration runner, the failure record's stack, removed fields in an object's difference, `Load` trusting the saved shape).