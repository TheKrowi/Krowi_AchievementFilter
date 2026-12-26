# Plan: The looks on the change signal
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/Changes.lua`: the kinds "Looks" and "Blizzard".
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`.
- `Options/Layout.lua`, `Features/AchievementGuides/Options.lua`, `Features/RewardPreview/Options.lua`.
- `Tests/Window.lua`, `Tests/Pictures.lua`, `.claude/tools/headless/run-tests.lua`.
- `.claude/tools/Check-Repo.ps1` (`window-refresh`), `Check-Repo.dropped-layers`, `README.md`.

## Order of work
1. The scenarios, recorded on the build of step 4.
2. The looks on the signal; results file.
3. The lint rule, with a planted call.
4. Reviews, the game.

## Risks
- **A look drawn over by nothing.** The marks were set by name; a kind missing in a frame's `ChangeKinds` would leave it old. Held by the `look-*` and `latest-*` scenarios.

## Proof
**Outside the game (2026-12-26).** Results file: 226 of 226 sections equal to step 4. `window` 61 scenarios on each client. `settings` `profile-switch-window` 29 of 29 for switch, copy and reset. A call of `ForceUpdate` planted in `Filters.lua` fails `window-refresh`.

**In the game.** To be filled in.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|