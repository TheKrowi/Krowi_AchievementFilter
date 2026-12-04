# Plan: Achievements that come back later in orange on the progress bars
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Globals.lua`: `addon.GetAchievementNumbers(_filters, achievement, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch, ignoreFilters)`: Past adds to `numOfNotObtAch`, Future to `numOfFutureAch`; returns four counts.
- `Objects/Category.lua`: `GetFilteredAchievementNumbers` and `category:GetAchievementNumbers` carry the fourth count; `self.NumOfFutureAch`.
- `Gui/Gui.lua`: `gui.GetProgressBarParts(numOfAch, numOfCompAch, numOfFutureAch, numOfNotObtAch)` returns the text and the orange and red values, the setting applied; `gui.ShowStatusBarTooltip` uses it with green, orange, red and adds a coloured line per part (Krowi's pick C, 2026-12-04; texts `Progress Earned Later`, `Progress No Longer Earned` in all 11 languages). The temporary `/kaf438 a|b|c` switch of the look is gone.
- Asked by Krowi after the look, 2026-12-04: "The tooltips on the summary bars need to show like the categories." Each Summary category bar and the Achievements Earned total show the category tooltip on hover (`SummaryFrameMixin.lua`, 970b506c); the ElvUI skin no longer empties the bar buttons' OnEnter and OnLeave, it hides their border instead. Proof: `progress/summary-tooltip` (total bar and first category bar).
- Departures, done on the way: the before-run ran from `test/438-before` at `d183cd83` after the build (Krowi was playing; it is the commit before any code change, so it shows the old behaviour all the same: green, 0 differences from headless); `.claude/release-gate.ps1` lists `progress` and `.claude/rules/release.md` says 19 suites (not named in the brief; a new suite belongs in the gate); es, mx, it, ko and pt also got `Show Not Obtainable`, which they lacked.
- `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua`: copies `NumOfFutureAch`.
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`: three colours (the literal green and red kept, a literal orange `{1, 0.5, 0}` added: the Summary's colours are pure literals, not the tooltip's constants, and EllesmereUI's skin keys on those literals, so the brief's "swap for constants" is dropped as a look change nobody asked for); the bars and the total use `GetProgressBarParts`. In passing: the total bar no longer draws red with the setting off (today it ignores the setting, `SummaryFrameMixin.lua:280`).
- `Gui/WorldMapButton/WorldMapButtonMixin.lua`: the fourth count, `self.NumOfFutureAch`.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua`: a third colour (muted orange in each palette). The skins' tooltip-bar `SetColors` (ElvUI:72, GW2_UI:260) are overwritten by every `GameTooltipWithProgressBar:Show`, so only the Summary bars and EllesmereUI's shim matter.
- `Tests/Progress.lua` (new), `Tests/Files.xml`, `Tests/README.md` (row), `.claude/tools/headless/run-tests.lua` (`suites.progress`).
- `Tests/Earned.lua`: the count snapshots read `NumOfFutureAch` too.
- `Localization/*.lua` (11 languages): `Show Not Obtainable Desc` and `Help Summary Progress` say what orange means.
- `_Packaging/Changelog.md`: a `## 107.2` entry, `### Changed`.

## Order of work
1. The before-run: deploy `main` (this branch has only docs) to Retail, `/kaftest earned, worldmap`.
2. `Tests/Progress.lua` with `Recorded` = today, `Target` = the split; the headless model; headless run shows PASS on Recorded, targets open. Commit (`test:`).
3. The counts (Globals, Category, world map, category button), `Recorded` of the count scenarios set to `Target`.
4. `GetProgressBarParts`, the tooltip, the Summary, the variant switch; the tooltip scenarios' `Recorded` set.
5. The skins, the texts in 11 languages, the changelog.
6. Lint, headless suites (`progress`, `earned`, `worldmap`) on both clients.
7. Deploy to Retail, screenshots of A, B and C on one Artifact page, Krowi picks. Then the switch goes and the pick stays (C: its two texts into `addon.L`, 11 languages).
8. Taint review, `/code-review`, in game on Retail and Mists, `Read-GameErrors.ps1`, CurseForge export (Krowi's go), PR, merge.

## The `progress` suite
- Fake achievements (ids 999999200+) made the obtainable suite's way, with `Obtainable()` records on dates far in the past or future: earned (the addon's `GetAchievementInfo` wrapped for the scenario), Current, Future, Past, and one with no record.
- `counts-row`: the five through `addon.GetAchievementNumbers` with `{ Ignore = true }` filters (Filters.Validate returns at once). Label `total 5, earned 1, orange n, red m`.
- `counts-category`: a parent and a child fake category, the five in each, `addon.Filters.GetFilters` wrapped to return the ignore table; the parent's label.
- `tooltip`: `addon.Gui.ShowStatusBarTooltip` on a test frame with 40 / 12 / Future 3 / Past 5; the bar's values, colours (by name: green, orange, red, other, none) and text with the colour codes removed, from the progress bar in game and from the recorded `Show` call headlessly.
- `tooltip-off`: the same with the setting off (put back after).
- `summary-total` (game only): the Summary total bar's values equal the sums of its category bars.

## Risks
- `Earned.lua` wraps `addon.GetAchievementNumbers` with varargs: the new parameter passes through.
- A plugin or another addon reading `NumOfNotObtAch` sees Past only now. None in `Plugins/` or `Api/` reads it (grep).
- Text width: `12 (+3) (+5) / 40` is longer; `TextLeft:SetWidth` in the Summary already subtracts `TextRight`'s width.

## Proof
- `run-tests.lua <root> progress` and `earned`, `worldmap`, Retail and Classic: 0 FAIL, the progress targets met.
- `Check-Repo.ps1 -ChangedOnly`: 0 errors.
- In game: `Run-GameTests.ps1 progress, earned, worldmap` on Retail and Mists; `Read-GameTests.ps1`; `Read-GameErrors.ps1`.

## Follow-ups
None: every Done when was proven before the merge; the CurseForge export ran after it (2 phrases added, 2 changed, 4 or 5 translations per language, CurseForge has them all).