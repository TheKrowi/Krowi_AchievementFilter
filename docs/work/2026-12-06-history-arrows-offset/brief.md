# Brief: the history arrows stay clear of a wider categories list
Asked by Krowi (maintainer), 2026-12-06, found in game on Retail while looking at [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469). Source: in-game report with a screenshot.
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "sign, i test ingame"; Krowi does the in-game steps, so the session drives no client: it deploys, Krowi types `/reload` and `/kaftest navigation` and looks, the session reads the results)

## What you want and why
On Retail, with **Categories width offset** (Options, Layout) at 157, the browsing history's back and forward arrows are drawn on top of the categories list, inside the selected "Summary" row near its right edge. The arrows should keep their place next to the list, above the achievements, however wide the list is set, and never cover it.

## Done when
1. On Retail, at every Categories width offset (-125, 50, 157, 250 tested), the back arrow's left edge sits 3 px right of the categories list's right edge, the gap it has today at the default 50. Evidence: new `navigation` scenarios measuring that gap (`GetLeft` against `GetRight`), headless on Retail and in game on Retail.
2. The gap holds whether the width changes while the window is open (the slider, a profile switch through #469's listener) or before it opens (a `/reload`). Evidence: one scenario of each kind in 1.
3. At the default 50 the arrows are where they are today. Evidence: the offset-50 scenario recorded 3 before the fix and still 3 after.
4. Classic (Mists) is unchanged: its arrows sit next to the points in the header and get no new anchor. Evidence: `navigation` headless on Classic, the layout scenarios reporting SKIP (no HeaderDetails strip there).
5. Blizzard's tabs keep showing only Back, no arrows (#325). Evidence: the existing `navigation` scenarios stay PASS, headless on both clients and in game on Retail.
6. `Check-Repo.ps1 -ChangedOnly` 0 errors; no new `Read-GameErrors.ps1` row on Retail after the run.

## Root cause
- On Retail the arrows hang off Blizzard's `HeaderDetails` strip: `Gui/BrowsingHistory/BrowsingHistory.lua:103`, `PrevAchievementButton:SetPoint("LEFT", AchievementFrame.HeaderDetails, "LEFT", 30, 0)`, since the 12.1.0 layout support (cb72abbfe, 2026-08-03).
- Blizzard anchors that strip's left edge to its own categories frame: `TOPLEFT` to `$parentCategories` `TOPRIGHT`, x 23 (`wow-ui-source\live\Interface\AddOns\Blizzard_AchievementUI\Mainline\Blizzard_AchievementUI.xml:1694`). That frame keeps Blizzard's width.
- KAF's own list is wider by the offset: `KrowiAF_CategoriesFrame` is anchored `RIGHT` of `AchievementFrameCategories` plus `window.categoriesFrameWidthOffset` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:34`).
- So the arrows always sit 53 px past Blizzard's edge: 3 px clear of the list at the default 50, overlapping from about 53, and 104 px inside it at 157, as in the screenshot. Not caused by #469; it shows after a `/reload` as well.

## Decisions
- **Where the arrows go** (to Krowi): (a, recommended) they keep today's default look, 3 px right of the list, at every width: at the default nothing moves; (b) they keep their spot over Blizzard's strip and only move when they would cover the list: two behaviours to explain, and at offsets below 50 they float away from the list. Recommend (a): one rule, and the default stays exactly as players know it. Answer (Krowi, 2026-12-06): "always next to the list. they should move like search and filter do when we change the categories offset width": (a); a change of the offset moves the arrows by the same amount, as it moves the search box and the filter button.
- **How** (decided by the session): the arrows' sub frame, which KAF already owns, is anchored with its left edge on `KrowiAF_CategoriesFrame`'s right edge and its top and bottom on Blizzard's strip; the back arrow hangs off that sub frame at x 3. Blizzard's `HeaderDetails` itself is not touched (no re-anchoring a Blizzard frame). Skins that place the arrows themselves (ElvUI next to the filter button) keep doing so, since they anchor the buttons, not the sub frame.

## Rollout
1. Test first: the layout scenarios in `Tests/Navigation.lua` and their headless model in `.claude/tools/headless/run-tests.lua`, `Recorded` = today's gaps, `Target` = 3.
2. The before-run: deploy to Retail, `Run-GameTests.ps1 navigation`, `Recorded` confirmed in game.
3. The fix in `Gui/BrowsingHistory/BrowsingHistory.lua`; `Recorded` set to `Target`; changelog line.
4. Headless `navigation` on both clients, `Check-Repo.ps1`, `krowi:taint-reviewer`, `/code-review`.
5. Deploy to Retail, in-game `navigation` run; Krowi's look at offset 157 (gated: GUI work).
6. PR, merge.

## Undo
Revert the PR. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint: only addon frames are anchored (the sub frame on KAF's list and on Blizzard's strip, which reads the strip and changes nothing on it); no hook, no field on a Blizzard frame. `krowi:taint-reviewer` checks it.
- Retail, Mists and Forever: Retail only (the HeaderDetails branch); Mists keeps the old header path; KAF does not load on Forever yet.
- Plugins and skins: ElvUI re-anchors the arrows next to the filter button (`Plugins/ElvUI.lua:431`), unaffected; EllesmereUI and GW2_UI only restyle them.
- Saved variables and migrations, locales, data snapshots, background jobs: none.

### Rules nothing enforces
- The in-game before-run and Krowi's look before the merge (repo playbook).
- Asking Krowi before a client run while there was input in the last 5 minutes.

## Needs you
- The signature, with decision (a) or (b).
- The in-game runs on Retail (the before-run and the after-run, about 2 minutes each) need the PC: Krowi has Retail open, so the session asks before each, unless Krowi says the PC is free.
- Krowi's look at offset 157 before the merge.
The signature covers: the branch `fix/2026-12-06-history-arrows-offset`, the files above, the headless suites and lint, deploys to Retail (replacing the build there), the push, the PR and its merge.

## Out of scope
- Blizzard's strip art (`HeaderDetails` background) and Back staying at Blizzard's width.
- The arrows' look under skins.