# Brief: Quieter headers for merged categories
Asked by Krowi. Source: Krowi, 2026-12-25.
Status: draft

## What you want and why
The headers that Merge Small Categories puts in the achievement list (docs/work/2026-12-24-merged-category-headers) look out of place: too wide, heavy and large. Krowi compares three looks in the game and picks one. In the two new ones the player chooses where the name stands.

## Done when
1. Three looks can be compared in the game: **Statistics** (Blizzard's own header, name centered), **Lines** (a small gold name with a thin line that fades towards the edge) and **Bar** (a small light name on a slim bar in the art of the category buttons). Evidence: pictures of each, `merged` `window-looks`.
2. An option in Categories, under the merge threshold, puts the name left, center or right in Lines and Bar, center by default, at once and without a reload. It is greyed out in Statistics. Evidence: `window-looks`, a picture of the option.
3. Grouping, sorting, the mouse wheel and that a header can't be clicked stay as they are. Evidence: the `merged` suite's unchanged scenarios.
4. With ElvUI, GW2_UI and EllesmereUI the headers give no error and can be read. Evidence: a picture of each look with each skin.

## Second round
Krowi picked none of the three (2026-12-25): "i feel like there is a lot of visual stimulation still here, i don;t know how i feel about any of them. keep the work. explore more options". The three stay on the branch, and four calmer looks join them, switched with the same test command:
- **Quiet**: only the name, small and dim, with more space above it than below, left or center.
- **Gap**: only a space above each group; the name is in the achievement's tooltip.
- **Row**: no header and no space; the name stands small and dim on the achievement's own row.
- **Tooltip**: no header and no space; the name is in the tooltip only.

## Decisions
- **For Krowi: which look ships, and whether players may choose it.** Until then the look is switched with `/kafheaders`, a test command that needs debug mode, and lasts until a reload.
- Decided by the session: the row stays 24 high in every look, as Blizzard's; the look's own height leaves the space around it.

## Rollout
A pull request, merged only after Krowi's pick; the looks not picked and the test command go out first. Ships with a release on Krowi's go.

## Undo
Revert the merge commit. The option's saved value is then ignored.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the change stays in the addon's own list; no hook on a Blizzard frame or function.
- Retail and Mists: the art of the category buttons and the gradient call exist on both.
- Saved variables: one new setting, no migration.
- Every locale: the option's name, description and three choices in all 11 languages.

## Needs you
The pick of a look, and whether players may choose it.

## Out of scope
Headers in other lists, headers that fold.