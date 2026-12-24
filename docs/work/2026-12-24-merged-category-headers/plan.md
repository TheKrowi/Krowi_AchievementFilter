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
5. The game turn, once given: the before-run of the window suites on the commit that adds the suite (old code; `recount`, `ignore-filters` and `window-wheel` came later and are not in it), the look at the headers, then `merged` and the affected suites on Retail (normal and compact rows) and Mists, then the four plugins.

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
- `ScrollToNearest` never scrolls (older than this change): in `docs/backlog.md`.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| A list that starts with a header could set the mouse wheel's step to 24 instead of a row's height, for the rest of the session: Blizzard keeps the first element's height | `AchievementsFrameMixin.lua`, `SetPanExtent`, and `Plugins/GW2_UI/GW2_UI.lua`, whose rows are higher. `window-wheel` checks the value, not the cause: without the fix it fails only when the session's first list that scrolls starts with a header | none: one view with rows of two heights, the reason stands at the call |
| `real-tree` compared the list with the merge's own tables, under the player's filters, and did not check the headers' names | `Tests/Merged.lua`: against the tree, every filter letting through, names and groups | none: this suite's own check |
| No scenario for a second count or the category's filter exceptions | `recount`, `ignore-filters` | none: added |
| The in-game run left the player on the Expansions tab | `Tests/Merged.lua`, as `Tests/Earned.lua` does it | none: the pattern was there |
| ElvUI, GW2_UI and EllesmereUI's header handling has no headless proof | the game turn, point 8 | none: those skins have no headless model |
| Taint: nothing found | - | none |
| Older than this change: `ScrollToNearest` looks an achievement up among frames and never scrolls | not fixed here; `docs/backlog.md` | none: a line of its own |