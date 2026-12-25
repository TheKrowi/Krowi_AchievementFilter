# Plan: Achievement guides as a feature that switches off
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/AchievementGuides/` (new): `AchievementGuides.lua` (registration, `Start`, the NPC names after the data load), `Api.lua` (the data kind and `KrowiAF.AddGuideData`), `Steps.lua`, `Content.lua`, `Panel.lua`, `MenuEntry.lua` (were `Gui/Guide/`, the first `Guide.lua`), `Tooltip.lua` (was `Gui/AchievementTooltip/Guide.lua`), `RowIcon.lua` (from `AchievementButtonExtraIconFactory.lua`), `Options.lua`, `Help.lua`, `Files.xml`.
- `Gui/Waypoint.lua` (was `Gui/Guide/Waypoint.lua`): the core's, used by the feature and by the event timeline.
- `Slots.lua`: `RowBlocks` and `TooltipSections`; `AchievementButtonMixin.lua`, `AchievementTooltip.lua` and `DebugInfo.lua` use them.
- `Features.lua`: `Hosts` and `IsHostOn`; the three rows that act only through the right-click menu.
- `Api/GuideDataBuilder.lua`: a bare entry, as every other kind; `Data/DataLoader.lua`: the kind leaves the core's list, and an entry another addon added late gets its function when its kind is queued.
- `Guide Waypoint Desc` in all 11 languages; the changelog.
- The suites `features`, `guide`, `help`, `options`, `settings`, `loader`, `isolation`, `timeline`; `docs/architecture.md`, `docs/backlog.md`, `Tests/README.md`, `.claude/rules/`.

## Order of work
1. The slots and the waypoint code in the core, then the feature, then the new checks and the deliberate count changes: one option, one section, one setting, the kinds' order.
2. Documents, lint with the snapshots, the reviews, the pull request.
3. The game test, then the merge.

## Risks
- **The event timeline loses its waypoints with guides off:** `timeline` `without-guides/map-pins`.
- **A saved guide setting changes:** no key moves; the old file's values are compared by option (`old-file-same-values`, `renames-by-option`, which follow the rows to their new place).
- **The tooltip's order changes:** the slot comes after the core's sections, the debug lines last in it (`features` `-tooltip`).

## Proof
- Headless, both clients: every suite passes in the lint (`Check-Repo.ps1`, whole tree), and the snapshots are unchanged. Its one error, the unused text "Report Achievement" (`Localization/enUS.lua`), is `main`'s own.
- decided: the suites and matrix steps `Get-AffectedSuites.ps1` prints and no more: what it leaves to the session is the load order and the shared load, which those suites run through, and the icon's hover and click, the panel and the help page's Show me, which the look covers.
- In game (2026-12-25, Retail 12.1.7 and Mists 5.5.4): the affected suites pass, and the matrix in five parts of two steps each: Retail 2,998 passed, Mists 2,492 passed, 0 failed, no error of the addon.
- Looked at on Retail: the icon, the panel beside the reward preview, the block under the selected achievement, the tooltip, the submenu, Show me, the greyed rows with the guides off and with the right-click menu off; with the guides off none of it is there and the reward preview still is. On Mists the options section and its help page. The guides' data is about 4 KB of the addon's 49 MB, so the switch does not save memory a player would notice.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review: no findings | - | none: nothing to learn from |
| Code review: no bug in the shipped code | - | none: nothing to learn from |
| Code review: nothing tests that the selected row calls the block slot (`AchievementButtonMixin.lua`) | `-rowblock` runs the row's own `DisplayObjectives` | `Tests/README.md` |
| Code review: the reward preview was not checked with only guides off | the `without-AchievementGuides` boot | `.claude/tools/headless/run-tests.lua` |
| Code review: the pictures run fails on the guide step with guides off | `SwitchedStep` | `Tests/Pictures.lua` |
| Code review: stale names in three comments; the changelog left out the selected achievement and the greyed settings | the comments, the changelog | none: wording |
| Code review: `OPTIONS.md` names the old place of the guide rows | the rows, and the switch | none: one page |
| Code review: `map-pins` with guides off runs on a stand-in for the waypoint code | in game on Retail with guides off, the timeline's tooltip offers the map pin and TomTom for the Curse Surge through the real code; the Shift click itself was not made, the input tool has none | none: seen in the game |
| Code review: the `memory` suite has two open targets on Retail | - (the same two on `main`) | none: not this change's |