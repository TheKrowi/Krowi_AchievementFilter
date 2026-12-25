# Plan: Quieter headers for merged categories
Brief: [brief.md](brief.md). Status: draft

## Files that change
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml`, `AchievementsFrameHeaderMixin.lua`: the looks and their layout.
- `Settings/Enum.lua`, `Settings/Declarations.lua`, `Options/Layout.lua`, `Options/Window/Map.lua`, `Localization/`: the option.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua`: hide the art through the header itself, so the lines stay.
- `Tests/CategoryHeaders.lua` (new): `/kafheaders`. `Tests/Merged.lua`: `window-looks`. The option counts in `Tests/Options.lua` and the runner.

## Order of work
1. The looks, the option, the test command; headless tests and lint.
2. Pictures in the game, flaws fixed, then Krowi's pick.
3. The looks not picked go, reviews, the affected suites, the merge.

## Second round
- `AchievementsFrameHeaderMixin.lua`: one table with everything a look sets, since the list reuses its header frames; the header's height, whether there is a header, and the names for the row and the tooltip.
- `AchievementsFrameMixin.lua`: asks the header's height per row of the list. `Gui/AchievementTooltip/MergedCategory.lua` (new): the name in the tooltip, without a text of its own to translate.
- `Tests/CategoryHeaders.lua`: `many`, `tip` and `check`.
- In every look the achievements stay sorted within their group, also where nothing separates the groups.

## Risks
- **The list gives a row its width after the row is filled:** the header lays itself out again when its size changes.
- **A skin that strips every texture** would take the lines too, so the skins hide the art through the header.

## Proof
- In game (2026-12-25, Retail 12.1.7): `merged` 22 passed, 0 failed, `window-looks` with all seven looks among them; no error of the addon.
- Every look seen in Stormwind City in compact rows, Lines and Bar in normal rows too, and all three with ElvUI, GW2_UI and EllesmereUI. Statistics has the art, height and font of Blizzard's own tab. The bar's art hung 2 below the name's middle: fixed (y -1).
- Second round (2026-12-25, Retail 12.1.7): the four looks seen in Stormwind City and Eastern Plaguelands in compact rows, no error of the addon. Row's name (`/kafheaders check`): 973 names in the 162 categories of the Expansions tab with merged ones, in English and with centered titles: none touches another part of its row, is cut off or hidden. Row in normal rows, with titles on the left and in longer languages is not measured.
- Mists and the affected suites follow the pick.

## Open until the pick
- `main` has moved on (#556): the branch conflicts in the locale files, `Options/Layout.lua`, `Tests/Options.lua`, `run-tests.lua` and the changelog. It is brought up to `main` after the pick, when the other looks and their texts are out.
- Lines with ElvUI: the gold name is hard to read on the light page ElvUI leaves there. If Lines is picked, `Plugins/ElvUI.lua` has to give it contrast.
- The branch conflicts with `main` since the pet battle links went in (changelog, option counts): resolved with the trim.
- The skin addons change the game's own settings (`damageMeterEnabled`, `nameplateShowSelf`, nameplate names and distance). Switch one on for a test only with a way to keep those, such as putting them back in the game before it closes.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|