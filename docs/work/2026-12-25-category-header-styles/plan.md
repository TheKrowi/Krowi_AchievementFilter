# Plan: Header styles for merged categories
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameHeaderMixin.lua`: one table with everything a look sets, since the list reuses its header frames; the header's height, whether there is one, and the names for the row and the tooltip. `AchievementsFrame.xml`: the art. `AchievementsFrameMixin.lua`: asks the height per row of the list.
- `Gui/AchievementTooltip/MergedCategory.lua` (new): the name in the tooltip, under the game's own word for category.
- `Settings/Enum.lua`, `Settings/Declarations.lua`, `Options/Layout.lua`, `Options/Window/Map.lua`, `Localization/`: the two options.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua`: hide the art through the header itself, so the lines stay.
- `Tests/Merged.lua`: `style-*` (headless), `look-*` (in game). The option counts in `Tests/Options.lua` and the runner.

## Order of work
1. Two rounds of looks behind a test command, pictures in the game, Krowi's choice (done; the test command is gone).
2. Up to `main`, the options, the tests, reviews.
3. In game: Retail in compact and normal rows, with titles centered and on the left, the three skins, Mists. The merge.

## Risks
- **The list gives a row its width after the row is filled:** the header and the name on a row lay themselves out again when the size changes.
- **A skin moves the row's parts** (GW2_UI: title on the left, date below, shield on the left): the name on a row is placed from where the title and the other parts are, never from the option.
- **The skin addons change the game's own settings** (`damageMeterEnabled`, `nameplateShowSelf`, nameplate names and distance): the settings folder is copied before a skin run and put back after it, with the client closed.

## Proof
In game, 2026-12-25, Retail 12.1.7 and Mists 5.5.4, no Lua error in any run. The nine suites and GW2_UI ran on `dfd8a1aa`; after the last two fixes (`8976e32b`) `merged` ran again on the normal look, ElvUI, EllesmereUI and Mists, 39 of 39 in each:
- **Done when 1, 2:** the options page shows both rows; one click on the style's arrow greyed the alignment, one back made it usable again. `options/header-alignment`: greyed, usable three times, greyed three times.
- **Done when 3:** `merged` `look-*` change only the setting. With the style's redraw taken out, 7 steps fail.
- **Done when 4:** `merged` passes on the normal look, ElvUI, GW2_UI and EllesmereUI, each in compact and normal rows with titles centered and on the left, and on Mists. The pictures were looked at, which found the last four flaws in the table below. `look-row-names`: up to 973 names in 162 categories, none over another part of its row.
- **Done when 5:** the other scenarios of `merged` pass in each of those runs.
- `help`, `options`, `window`, `features`, `filters`, `popups`, `special` and `timeline` pass on both clients.
- decided: merged, because it is the suite that draws the list, its rows and their tooltips; the skins' files run only with their addon, so `merged` ran under each of the three.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| On the achievement: with GW2_UI the name lay over the title and the shield block | `LayoutRowName` reads the title's place | none: `LayoutRowName` reads the frame, and `look-row-names` ran under each skin |
| On the achievement: with GW2_UI and titles on the left, no name at all | the line's end is the first part on the title's line | none: as the first line |
| On the achievement: after Center Header is changed and before the reload, the name lay over titles | as the first line | none: as the first line |
| The list asked the style for a header's height; a hidden list still holds headers after a change to a style without them, and Blizzard's list code then stops on an error until a reload | the height is kept with the header in the list, `style-height` | none: `style-height` holds it |
| EllesmereUI: the name was measured before the skin changed its font | the skin lays the header out again | none: the order stands in `Plugins/EllesmereUI.lua` |
| `look-*` passed with every name on the rows left out | both steps look at the name's alpha | none: this suite's own check |
| An interrupted run (a reload in the middle) leaves the test's style in the player's settings | not fixed: the suite's merge setting has the same limit, and a run is not interrupted by itself | none: a limit the suite already had |
| In game: On the achievement, compact rows, titles on the left: the name lay over the tracking check, which stands at the end of the title's box beside the date | the check is one of the parts a name ends at, and tracking lays the name out again; `look-on-achievement` draws the check itself | none: `look-on-achievement` now draws it |
| In game: On the achievement: the dim name was hard to read on the blue and tan of a title line | a lighter color on the row | none: only a picture shows it |
| In game, EllesmereUI: Large bar showed its name small, since the size the skin set for the look before it stays | the skin asks the header for the look's size; `look-*` check the size | none: `look-*` check the size under each skin |
| In game, ElvUI: the dark name was weak on the darker left edge of its light page | nearly black | none: only a picture shows it |
| On the achievement, normal rows, titles on the left: the name hung on the date's line under the title | the same | none: the brief's point 4 asks for both row sizes |