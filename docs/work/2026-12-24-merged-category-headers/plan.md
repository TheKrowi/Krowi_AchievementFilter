# Plan: Merged small categories under their own headers
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Objects/Category.lua`: `category:MergeCategory(cat)` keeps the merged categories in order (`MergedCategories`) beside the flat `MergedAchievements`; `GetAchievementNumbers` hands the parent the category and then the ones merged into it; `UnMergeAchievements` clears both.
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`: `GetListElements` builds the rows group by group; the view picks a row's template with `SetElementFactory`; the extent calculator knows the header.
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml`, `AchievementsFrameHeaderMixin.lua` (new): the header's template and mixin.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua`, `Plugins/ZygorGuidesViewer.lua`: each reads the list's rows; a header (`IsHeader`) is skinned plainly or skipped.
- `Tests/Merged.lua` (new), `Tests/Files.xml`, `Tests/README.md`, `.claude/tools/headless/run-tests.lua`, `.claude/tools/Get-AffectedSuites.reach`, `.claude/release-gate.ps1`: the `merged` suite. `suites.plugins` in the runner gets a header among its rows.
- `_Packaging/Changelog.md`, `docs/rebuild-suggestions.md`. (`Options/Window/Changelog.lua` is generated at release time.)

## Order of work
1. The `merged` suite, recorded on the old code (headless).
2. The nested merge (point 5) as its own commit.
3. The headers, then the plugins.
4. Lint, affected suites, the two review passes, the pull request.
5. The game turn, once given: the before-run of the window suites on `main`'s build, the look at the headers, then `merged` and the affected suites on Retail (normal and compact rows) and Mists, then the four plugins.

## Risks
- **Code that takes every row for an achievement:** every reader of the list's frames and elements was looked up (`GetFrames`, `ScrollTarget`, `OnAcquiredFrame`, `OnInitializedFrame`, `ScrollToElementData`, `FindElementData`); the four plugins were the ones that broke.
- **Rows of two heights:** the extent calculator answers for headers from the template's own height, read once.
- **A list without merged categories** goes through the same filter and sort calls as before (`unmerged`, `merge-off`).

## Proof
- `run-tests.lua "$PWD" merged` and `plugins`: every scenario PASS and met, Retail and Mists (points 1 to 6, Zygor's half of 8).
- `Check-Repo.ps1 -ChangedOnly`: clean.
- In game, not run yet: `/kaftest merged` (7) and the skins (8).
- Suites (`Get-AffectedSuites.ps1`, 2026-12-24): Retail `merged, earned, progress, special, plugins, features, filters, help, options, popups, timeline`; Mists the same without `plugins`; no matrix. decided: none beside these, because `merged`'s window steps run the list's own functions in game and each skin is looked at with its addon on (point 8).

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|