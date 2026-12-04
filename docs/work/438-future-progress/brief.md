# Brief: Achievements that come back later in orange on the progress bars
Asked by Krowi (maintainer). Source: [issue #438](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/438).
Status: done (merged in da714639, PR #456; texts exported to CurseForge 2026-12-04)

## What you want and why
The category progress bars and their tooltips put every achievement the player cannot earn right now into one red part, for example `12 (+8) / 40`. Achievements gone for good (Past) and achievements that come back or arrive later (Future: a holiday out of season, a later season, a Classic phase not yet out) look the same, so a player cannot tell "missed it" from "wait for next time".

The outcome: the red part splits in two. Future in orange, Past stays red, for example `12 (+3) (+5) / 40`, on:
- the category tooltip (hovering a category in the list);
- the Summary's category bars and its total bar;
- the world map button's tooltip.

What turns orange, as the data stands (`Data/TemporaryObtainable.lua:102-168`, `docs/obtainability.md`):
- the 730 data lines `Obtainable("Event", id)`, mostly holiday achievements, are orange out of season **once the calendar has given the event's next occurrence**; the addon reads 13 months ahead (`Data/EventData.lua:80-106`). An event with no occurrence in that window reads Past and stays red (`docs/obtainability.md:96`); that is the state's rule today and this brief does not change it;
- a season, version, date or reset start that has not come yet (a PvP or Mythic+ season ahead, a Classic patch not yet out).

## Done when
1. **The counts split** (test first): `addon.GetAchievementNumbers` (`Globals.lua:64-83`) and `category:GetAchievementNumbers` (`Objects/Category.lua:137-209`) count Past and Future apart; a category's counts add its children's and stay 0 when merged away, as today. Evidence: a new `progress` suite (`Tests/Progress.lua`, its model in `.claude/tools/headless/run-tests.lua`) on fake achievements (earned, Current, Future, Past, none), headless on Retail and Classic; `Recorded` is today's one red count before the change, `Target` the split, equal after.
2. **The category tooltip** shows three parts in the order green, orange, red, and its text per decision 1. Evidence: the `progress` suite in game reads the tooltip bar's values and text for a category with all three.
3. **The Summary** category bars and total bar do the same. Evidence: the `progress` suite reads the bars' values and texts.
3a. **The Summary's bars show the category tooltip on hover**, each category bar and the total (asked by Krowi at the look, 2026-12-04). Evidence: `progress/summary-tooltip` in game.
4. **The world map button's tooltip** does the same. Evidence: the `progress` suite on a map with a Future achievement, and the `worldmap` suite still green.
5. **The setting** per decision 2: switched off, neither the orange nor the red part shows and the text is `12 / 40`, as today. Evidence: the `progress` suite with the setting off, put back after.
6. **Skins:** under ElvUI, GW2_UI and EllesmereUI the orange part has a colour of the skin's palette, not black. Evidence: each skin's `SetColors` call passes three colours (diff), and a look with ElvUI only if Krowi ticks it (optional).
7. **Texts** say what the colours mean, in every locale: the setting's description ("in red on the progress bar") and the Summary's help ("Green is earned, red can no longer be earned."), in all 11 languages in the same change; exported to CurseForge with Krowi's go.
8. A `### Changed` line under 107.2: "Progress bars now show achievements that come back later in orange, apart from those gone for good in red".
9. `Check-Repo.ps1 -ChangedOnly` 0 errors; `krowi:taint-reviewer` on the diff finds nothing; `/code-review` findings fixed or listed in the PR.
10. **Krowi's look** in Retail before any full run (decision 1 is judged there).
11. In game, Retail and Mists: `/kaftest progress, earned, worldmap` green and `Read-GameErrors.ps1` without a new row.

## Decisions
**1. How the two counts read in the text** (the issue's first open question). Two `(+n)` side by side are hard to tell apart.
- **A. (Recommended) Each count in its part's colour:** `12 (+3) (+5) / 40`, with `+3` orange and `+5` red, the rest white as today. The numbers point at their part of the bar. Cost: coloured digits over a coloured bar may read badly where the text sits on that colour; that is what the look checks.
- **B. Plain, as the 2024 prototype:** `12 (+3) (+5) / 40` all white, orange's count first as on the bar. Cost: the player has to know the order.
- **C. B on the bars, plus two lines under the tooltip's bar** ("3 come back later" in orange, "5 no longer obtainable" in red; the category and world map tooltips only, the Summary has no room). Cost: two new texts in 11 languages, a taller tooltip.

Without a decision the build cannot write the text. Recommendation: build A and B behind a temporary debug switch, deploy to Retail, and you pick by looking (your way for visual choices); C only if neither reads well.

Answered by Krowi, 2026-12-04: "Look of all 3": A, B and C are built behind the debug switch and Krowi picks in Retail. C's two texts are written in all 11 languages only once C is picked.

Picked by Krowi, 2026-12-04, from [the screenshots](https://claude.ai/artifact/SmJDe4AiYCNUGWE6rbyXLC): "For categories I'd lean to C. For summary B", which is C as built (the Summary has no room for lines and reads as B). Decided by the session: the lines say "{count} can be earned later" and "{count} can no longer be earned" instead of the prototype's "come back later" and "no longer obtainable", since Future also holds achievements that were never out yet, and to match the setting's description and the help.

**2. Which setting switches the orange part** (the issue's second open question).
- **A. (Recommended) The existing Show Not Obtainable** (Layout > Categories > Tooltip, on by default) switches both parts. Players who turned red off see no orange either. Cost: its description changes in every locale, which point 7 needs anyway.
- **B. A setting of its own,** Show Future (name to be fixed), under the same group. Players can keep red and drop orange, or the other way. Cost: a declaration, an options row, two texts in 11 languages, and the headless settings fixtures regenerated (harness files, whose plan the signature would cover).

Recommendation A: the smallest change; nobody has asked to switch them apart.

Answered by Krowi, 2026-12-04: **A**.

**Decided by the session:**
- The 2024 prototype (`7bbe0560`, branch `finercategoryprogressbar`) is a guide, not cherry-picked: it predates `ignoreFilters`, the settings store and the Lua style, and has slips (a `state == false` branch that never runs, a nil text in the total bar).
- `NumOfNotObtAch` becomes Past only; a new `NumOfFutureAch` (category, category button, world map button) holds Future. The `earned` suite's count snapshot (`Tests/Earned.lua:339-402`) reads the new field too. `addon.GetAchievementNumbers` takes the Future count after the Past one; its two callers (`Objects/Category.lua`, `Gui/WorldMapButton/WorldMapButtonMixin.lua`) change with it. No plugin API exposes these counts (`Api/` checked).
- Order on the bar and in the text: green, orange, red (as the issue's example). Orange is `addon.Util.Colors.OrangeRGB` from the embedded Krowi_Util (Blizzard's "very difficult" quest colour, the one the obtainable tooltip already uses for "will be", `Data/TemporaryObtainable.lua:236`); the Summary bars swap their literal colours for the same constants. No library change: `Krowi_ProgressBar` already takes four values and colours.
- Skins: ElvUI and GW2_UI get a muted orange next to their muted red; EllesmereUI's shim (`Plugins/EllesmereUI.lua:62-89`) passes a third colour from its palette.
- The tests go into a new `progress` suite (counts, tooltip, Summary, world map), not into `obtainable`, which is about the state itself.

## Rollout
1. Branch `feature/438-future-progress` (worktree), this folder, the brief signed.
2. The before-run: deploy `main` to Retail, `/kaftest earned, worldmap` green before any code.
3. Test first: the `progress` suite with `Recorded` = today, headless red on the split.
4. The counts, the three places, the setting per decision 2, the skins, the texts in 11 languages, the changelog line; for decision 1 A, B and C behind a debug switch (C's texts in English until picked).
5. Deploy to Retail; **Krowi looks and picks** (decision 1). The switch goes, the pick stays.
6. Headless suites, lint, taint review, `/code-review`; in game `/kaftest progress, earned, worldmap` on Retail and Mists, `Read-GameErrors.ps1`.
7. CurseForge export of the changed texts (Krowi's go).
8. PR into `main` (`Closes #438`), merged by the session; back to `main`, worktree removed.

## Undo
Revert the merge commit. Nothing is saved differently (decision 2 A adds no setting). The CurseForge strings go back with the next export.

## Areas of concern
- Data leaving the machine: the CurseForge export of the changed texts, with Krowi's go. Money, live devices, anything irreversible: none.
- Taint and secret values: none expected; only the addon's own frames (category list, Summary, `Krowi_ProgressBarTooltip`, the world map button's tooltip), no hook, no Blizzard frame touched. The obtainable state already reads the calendar cache, which handles secret values (`Data/EventData.lua:102-105`). The taint reviewer checks the diff.
- Retail, Mists and Forever: the same code on Retail and Mists; the suites run on both. Forever does not load KAF.
- Plugins and skins on the frames involved: ElvUI, GW2_UI and EllesmereUI recolour these bars with two colours; without a change the orange part is black under them (`Krowi_ProgressBarMixin:SetColors` fills a missing colour with black). Covered in Done when 6.
- Saved variables and migrations: none (decision 2 A).
- Every locale: two changed texts, and two new ones if decision 1 lands on C, all 11 languages in the same change.
- The data snapshots and the headless pipeline: snapshots unchanged (no data change); `run-tests.lua` gains the `progress` model.
- Background jobs that allocate: none added; the world map button's refresh adds a number, no table.

### Rules nothing enforces
- Only the suites the change can affect run (`progress`, `earned`, `worldmap`).
- Krowi's look before the full runs and the merge.
- The style of the changelog line and the setting texts (`REVIEW.md` at review).

## Needs you
- The signature (decision 2 is answered; decision 1 is settled at the look).
- The look in Retail (decision 1's pick), with a link to a page of screenshots.
- The CurseForge export of the changed texts.
- Optional: ticking ElvUI on your own character for one skin look.

The signature covers: this branch and worktree, the edits to the files above, the new `Tests/Progress.lua` and its model in `run-tests.lua`, the locale files, the changelog line, deploys and `/kaftest` runs on Retail and Mists (asking first when the PC was in use in the last 5 minutes), pushing this branch, the PR and its merge.

## Out of scope
- When an event achievement reads Future (an event with no cached occurrence stays Past): a change to the obtainable state, its own item if wanted.
- Orange anywhere else: the achievement rows' borders (Future uses its own border, `AchievementButtonMixin.lua:23-30`) and the achievement tooltip's icons.
- A release (107.2 goes through `krowi:release` on Krowi's go).