# Brief: Merged small categories under their own headers
Asked by Krowi. Source: Krowi's go on 2026-12-24.
Status: done, signed (agent, 2026-12-24)

## What you want and why
With Merge Small Categories on, a small category is folded into its parent, and the parent's list shows all of it as one flat list. The player can't see which achievements belong together. Each merged category gets a small header row with its name above its achievements, like the headers in Blizzard's Statistics tab.

"Merged category" below: a category the merge folded into the selected one. "Shown": an achievement the filters let through.

## Done when
1. The selected category's own shown achievements come first, without a header. Then, for each merged category in category order, a header with its name and its shown achievements. Evidence: `merged` scenarios `groups`, `no-own`.
2. The sort in use (reverse included) orders the achievements inside each group; the groups keep their order. Evidence: `sorted`, `sorted-reverse`, `default-reverse`.
3. A merged category with nothing shown gets no header; when nothing at all is shown, the list is empty with today's "This category has no achievements". Evidence: `empty-group`, `all-empty`.
4. A list without merged categories has the same rows in the same order as today and no header, also with Merge Small Categories off. Evidence: `unmerged`, `merge-off`.
5. A merged category that itself took in smaller ones loses none of them: in the category they all end up in, each gets its own header right after the category that took it in, before that one's next sibling (A takes in B and E, B had taken in C: B, C, E), and is counted and found there. Evidence: `nested-merge`, `nested-counts`, recorded on the old code first.
6. On the real categories, with every filter letting through, the list of a category that took in others holds its own achievements and everything the merge handed it, none lost or added; checked on the first 40 such categories per client. Evidence: `real-tree`.
7. A header can't be clicked, selected or hovered, and never counts as a selected row; selecting, scrolling to, refreshing and "go to" an achievement below a header work as today. Evidence: in game `window-headers`, `window-wheel`, `window-select`, `window-refresh`, on Retail and Mists, compact and normal rows.
8. With ElvUI, GW2_UI, EllesmereUI or Zygor's guide icons, the list with headers gives no Lua error and the headers can be read. Evidence: the `plugins` suite's row model with a header (Zygor); in game on Retail with each skin, in normal rows (screenshot and BugGrabber).

Points 7 and 8's in-game half run when the shared game turn is given; the PR stays open until then.

## Root cause
Of point 5: `Objects/Category.lua`, `GetAchievementNumbers`: a category that merges hands its parent only `self.Achievements`; what was merged into it before (`self.MergedAchievements`) stays behind on a category that now counts 0 and is hidden. No shipped category can reach it (2026-12-24, headless on both clients: 665 mergeable categories on Retail and 348 on Mists, none with children or under a mergeable parent), so no player sees it today; a category another addon registers could.

## Decisions
None for Krowi: the wanted look and order were given with the request. Decided by the session:
- **No option.** The headers come with Merge Small Categories, which already is a switch.
- **A merged row meets the filters as today,** with the selected category's own exceptions (`IgnoreFilters`), so the count beside the category stays the number the merge gives.
- **The merge keeps the flat list and adds the merged categories beside it.** Counts and "go to" keep reading the flat list, which now also gets the nested ones of point 5; only the list reads the groups.
- **A header is an object of its own in the list,** never the category: the list's selection writes on what it holds.
- **The header's look** is drawn with the same Blizzard texture as the Statistics headers in a template of our own, since Blizzard's templates register clicks and tooltips and differ per client. 24 high in both row sizes; a name too long for the row is cut off with dots.
- **With a skin** the header loses that texture and takes the skin's plain look.
- **An achievement listed both by the category and by one it merged** shows in both places, as today; the list treats the two rows as it does now (both selected, scrolled to the first).
- **Two merged categories with the same name** keep a header each.
- **Departure:** the playbook wants the suite green in game on the old code before GUI work starts. This session may not start a client yet, so that run comes first in the game turn, against `main`'s build.

Brief check: 2026-12-24, Sonnet, 50 cases, 4 conflicts, 6 gaps: all settled in the text above (what point 6 compares and how many, nested order and counts, the look at the headers as a merge condition, long names, skins, clients of the skin runs)

## Rollout
1. A pull request into `main`. It is merged once headless tests, lint, both reviews and the game test are clean and the headers have been looked at in game.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`; nothing saved changes shape. A local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the change stays in the addon's own list and frames; no new hook on a Blizzard frame or function, no Blizzard frame refreshed. `krowi:taint-reviewer`'s pass before the merge.
- Retail, Mists and Forever: the list's row factory with two templates exists on Retail and Classic (`wow-ui-source` `ScrollBoxListView.lua`, `SetElementFactory`).
- Plugins and skins: ElvUI, GW2_UI and Zygor read every row as an achievement; each gets a check for a header.
- Saved variables and migrations, data snapshots: none.
- Every locale: no new text; a header shows the category's own, translated name.
- Background jobs that allocate: none; the list is built only when it is drawn.

### Rules nothing enforces
- The look at the headers in the real client before the merge.
- The in-game before-run (above).

## Needs you
A look at the headers in game, when the game turn is given.

## Out of scope
- Headers that fold in and out, or in any other list (Summary, calendar, search results).
- Loading data later, or other parts of the structure plan.