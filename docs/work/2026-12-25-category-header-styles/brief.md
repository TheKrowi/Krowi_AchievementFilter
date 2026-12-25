# Brief: Header styles for merged categories
Asked by Krowi. Source: Krowi, 2026-12-25.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The headers that Merge Small Categories puts in the achievement list (docs/work/2026-12-24-merged-category-headers) looked out of place: too wide, heavy and large. Krowi compared seven looks in the game and chose: "Keep all of them, including the original ones. That makes 7 options and 3 alignments. Use d center by default."

## Done when
1. Options, Categories has **Merged Category Header Style** with seven choices, Small text by default. Evidence: `merged` `look-*`, a picture of the options.

| Letter in the comparison | Choice | What the list shows |
|---|---|---|
| A | Large bar | the header of Blizzard's Statistics tab |
| B | Thin lines | a small gold name with a fading line on each free side |
| C | Slim bar | a small light name on a bar of the category list's art |
| D | Small text | only the name, small and dim |
| E | Space only | a space above the group; the name is in the achievement's tooltip |
| F | On the achievement | no header; the name stands small on the row, and in the tooltip |
| G | Tooltip only | nothing in the list; the name is in the tooltip |

2. **Merged Category Header Alignment** puts the name left, center or right, center by default. It works for Thin lines, Slim bar and Small text, is greyed out for the others, and its description names the three. Evidence: `look-*-left`, `-center`, `-right`, a picture of the greyed option.
3. Changing either updates the open window at once. Evidence: the `look-*` steps change only the setting.
4. Every style can be read on the normal look, ElvUI, GW2_UI and EllesmereUI, in compact and normal rows. Evidence: a picture of each, looked at.
5. Grouping, sorting, the mouse wheel and that a header can't be clicked stay as they are. Evidence: the `merged` suite's other scenarios.

## Decisions
- **All seven stay, as an option; Small text in the center is the default** (Krowi, 2026-12-25).
- Large bar stays centered: in the first round Krowi asked for the statistics look "with a center text".
- Decided by the session: a header's row stays 24 high, as Blizzard's; Space only is 12.
- Decided by the session: the name is in the tooltip of the list's own rows only, so the same achievement in the summary, a search or a pop-out has no line that depends on what the list shows.
- Decided by the session: on ElvUI's light page Thin lines and Small text are written dark, instead of the colors in the table.
- Decided by the session, On the achievement: every row of a merged group in the list carries the name, on the title's line, between the plus sign and a centered title or after a title on the left; a name without room is left out and stays in the tooltip. Rows elsewhere (summary, pop-out) never carry it.
- Decided by the session: the tooltip names the category only in Space only, On the achievement and Tooltip only, in the tooltip a row already shows.
- Decided by the session: both options stay enabled while Merge Small Categories is off, as its threshold does. A greyed alignment still shows the saved choice, and its description names the three styles it works for.
- Decided by the session: the choices stand in the order of the table. On the left or right the name keeps a small distance from the edge.
- Decided by the session: a change redraws the list as the other options for its look do: the selected achievement stays selected and in view, and without one the list starts at its top; a profile switch or reset counts as a change.
- Decided by the session: the skins are looked at on Retail; Mists runs the same tests without a skin.

Brief check: 2026-12-25, Sonnet, 47 cases, 2 conflicts, 13 gaps: all settled in the decisions above.

## Rollout
A pull request with a merge commit. Ships with a release on Krowi's go.

## Undo
Revert the merge commit. The two saved values are then ignored.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the change stays in the addon's own list, rows and tooltip; no hook on a Blizzard frame or function.
- Retail and Mists: the art and the gradient call exist on both.
- Saved variables: two new settings, no migration.
- Every locale: both options and their choices in all 11 languages.

## Needs you
Nothing: the choice is made.

## Out of scope
Headers in other lists, headers that fold.