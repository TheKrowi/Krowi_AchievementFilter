# Plan: The looks on the change signal
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/Changes.lua`: the kinds "Looks" and "Summary".
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`.
- `Options/Layout.lua`, `Features/AchievementGuides/Options.lua`, `Features/RewardPreview/Options.lua`.
- `Tests/Tests.lua` (`SetAtOnce`), `Tests/Window.lua`, `Tests/Merged.lua`, `Tests/Pictures.lua`, `.claude/tools/headless/run-tests.lua`.
- `.claude/tools/Check-Repo.ps1` (`window-refresh`), `Check-Repo.dropped-layers`, `README.md`.

## Order of work
1. The scenarios, recorded on the build of step 4.
2. The looks on the signal; results file.
3. The lint rule, with a planted call.
4. Reviews, the game.

## Risks
- **A look that is not drawn.** The marks were set by name; a kind missing in a frame's `ChangeKinds` would leave it old. Held by the `look-*` and `latest-*` scenarios.

## Proof
**Outside the game (2026-12-26).** Results file: 226 of 226 sections equal to step 4. `window` 65 scenarios on each client; with the width firing nothing, `width-onsummary` fails. `settings` `profile-switch-window` 29 of 29 for switch, copy and reset. A call of `ForceUpdate` planted in `Filters.lua` fails `window-refresh`.

decided: `merged` and `pictures` too, because their steps set a look and then scroll; the rest of what `Get-AffectedSuites.ps1` lists is the shared load.

**In the game.** To be filled in.

## Follow-ups
- The reward icon's two settings on `Settings.OnChange` (brief, Out of scope): with step 8, which touches the settings.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Two settings only the Summary shows redrew the achievement list too, which scrolls it to its top | The kind "Summary"; `latest-shown`, `width-shown` | `Tests/Window.lua`: a scenario says what must not be redrawn as well |
| Steps of `merged` and `pictures` scrolled before the delayed redraw | `addon.Tests.SetAtOnce` | `Tests/Tests.lua`: the helper says when it is needed |
| A row of the Summary out of view could keep its old color or star | Every row in view is drawn anew, as before this step | none: found by reading, the headless model draws no rows |
| `window-refresh` misses a call on the Summary's own list, and calls through an alias | The first is matched, the second named in the README | `.claude/tools/README.md`: what the rule does not see |
| Five sentences of the brief said more than the code does | The brief | none: wording |
| Second review: with Merge Small Categories off, the threshold redrew the list and scrolled it to its top for nothing | `Options/Layout.lua`; `threshold-unmerged-shown`, seen failing first | [Tests/Window.lua](../../../Tests/Window.lua): `threshold-unmerged-shown` |
| Second review: the setup of the `merged` suite set a look without waiting for its redraw | `Tests/Merged.lua` (`SetupWindow`) | none: the helper was there, one use was missed |
| Second review: rows out of use keep an old look in the achievement list and in the calendar's day list; older than this step | [docs/backlog.md](../../backlog.md) | none: found by reading, the headless model draws no rows |