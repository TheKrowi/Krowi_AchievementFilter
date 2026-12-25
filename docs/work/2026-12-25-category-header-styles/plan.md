# Plan: Header styles for merged categories
Brief: [brief.md](brief.md). Status: accepted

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
Follows with the game run.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| On the achievement: with GW2_UI the name lay over the title and the shield block | `LayoutRowName` reads the title's place | A skin overrules an option that rows apply when made: read the frame, not the setting |
| On the achievement: with GW2_UI and titles on the left, no name at all | the line's end is the first part on the title's line | the same |
| On the achievement: after Center Header is changed and before the reload, the name lay over titles | the same | the same |
| The list asked the style for a header's height; a hidden list still holds headers after a change to a style without them, and Blizzard's list code then stops on an error until a reload | the height is kept with the header in the list, `style-height` | What a list holds must not depend on a setting read later |
| EllesmereUI: the name was measured before the skin changed its font | the skin lays the header out again | A width set by hand belongs after the last font change |
| `look-*` passed with every name on the rows left out | both steps look at the name's alpha | IsShown is true for a text with alpha 0 |
| An interrupted run (a reload in the middle) leaves the test's style in the player's settings | not fixed: the suite's merge setting has the same limit, and a run is not interrupted by itself | none |
| In game: On the achievement, compact rows, titles on the left: the name lay over the tracking check, which stands at the end of the title's box beside the date | the check is one of the parts a name ends at, and tracking lays the name out again; `look-on-achievement` draws the check itself | A part only some rows show is drawn by the test, not left to what the player tracks |
| In game: On the achievement: the dim name was hard to read on the blue and tan of a title line | a lighter color on the row | none |
| In game, EllesmereUI: Large bar showed its name small, since the size the skin set for the look before it stays | the skin asks the header for the look's size; `look-*` check the size | SetFont outlives a later SetFontObject |
| In game, ElvUI: the dark name was weak on the darker left edge of its light page | nearly black | Look at each alignment, a page's edges are darker than its middle |
| On the achievement, normal rows, titles on the left: the name hung on the date's line under the title | the same | Look at both row sizes: every earlier picture was in compact rows |