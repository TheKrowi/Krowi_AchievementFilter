# Plan: three one-line client fixes, and the Watch List and Excluded options in every language
Brief: [brief.md](brief.md). Status: done

## Files that change

- `Tests/Navigation.lua`: `WindowScenarios`, three scenarios (`meta-row-height`, `other-frame-tab-switch`, `other-frame-tab-switch-titan`) and their game environment (`MetaRowHeight`, `SetTabOnOtherFrame`, `TitanTabSwitch`).
- `Tests/Menu.lua`: the `wowhead-link` scenario and `WowheadPath`, shared by both runs.
- `.claude/tools/headless/run-tests.lua`: navigation's model runs the real objectives loader and `Gui/BlizzardOverrides.lua` (`OverwriteFunctions`, `HookFunctions`), models `PanelTemplates_SetTab` (Mists' `AchievementFrame_UpdateTabs` calls it, Cata :113), watches every write of `ACHIEVEMENTBUTTON_METAROWHEIGHT`, and loads a second factory with the Wrath flag for the Titan scenario; menu's model loads `WowheadLink.lua` with the Mists flag on Classic.
- `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua`: the global's write goes (D1 A).
- `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua`: a file local of 28 for the meta rows (D1 A).
- `.claude/tools/Check-Repo.globals`: the `ACHIEVEMENTBUTTON_METAROWHEIGHT` line goes, so a write coming back fails the `globals` rule.
- `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua` and `Gui/BlizzardOverrides.lua`: both `PanelTemplates_SetTab` hooks return unless the frame is `AchievementFrame` (D2 A).
- `Features/RightClickMenu/WowheadLink.lua`: `mop-classic/` for Mists.
- `Localization/zhCN.lua`, `zhTW.lua`, `esES.lua`, `esMX.lua`, `itIT.lua`, `ptBR.lua`, `koKR.lua`: the 77 lines of D3 B and D4, below `AUTOGENTOKEN`.
- `Tests/README.md` (navigation and menu rows), `_Packaging/Changelog.md`, `docs/codebase-analysis.md` (rows 46, 47, 48, 58), `docs/backlog.md` (item 5).

## Order of work

1. Scenarios with `Recorded` = today's behaviour, headless green with the targets open (done: navigation 14/14 Retail with 2 open, 14/14 Classic with 3 open; menu 9/9 both, 1 open on Classic). Commit them alone.
2. The fixes, then `Recorded` set to `Target`.
3. The locale lines.
4. `Check-Repo.ps1`, the headless `navigation`, `menu`, `options`, `special` suites; `krowi:taint-reviewer`, `/code-review`.
5. The before-run, once Krowi frees the clients: from a worktree at step 1's commit, `Deploy.ps1 -WhatIf`, deploy, `Run-GameTests.ps1 navigation, menu` on Mists and Retail: the new scenarios must show the recorded buggy values in game too; a screenshot of an expanded meta achievement on Blizzard's own tab on Mists (row 46's before).
6. Deploy the fix to Mists: the after screenshot beside the before on one Artifact page; Krowi's look.
7. `Run-GameTests.ps1 navigation, menu, options` on Retail and Mists; `Read-GameErrors.ps1` on both.
8. Docs, PR, review findings, merge; the CurseForge export; back to `main`.

## Risks

- **The before-run comes after the fix is written:** the clients were busy (Krowi's own Retail session). Step 5 deploys step 1's commit from a separate worktree, so the in-game run still checks the old code against the scenarios before the fix reaches the game.
- **Navigation's model now runs `OverwriteFunctions` and `HookFunctions`:** the replaced `AchievementFrame_SetTabs` runs `ShowHideTabs` on every tab switch, as in game; the existing 11 scenarios stayed green on both clients.
- **The Titan scenario's second factory leaves a hook on `PanelTemplates_SetTab` in the model:** it runs last (`WindowScenarios` are the suite's last list).
- **`Excluded` is also the category's name** (brief, D4): the `special` suite reads the Excluded category; it runs headless in step 4.
- **The meta row offsets on KAF's own tabs:** the mixin's file local keeps 28, the value KAF wrote before; Krowi's look in step 6 covers Blizzard's tab, an expanded meta achievement on KAF's tab is in the same screenshot run.

## Proof

- Done when 1: `Check-Repo.ps1` clean with the globals line gone; `navigation/meta-row-height` PASS with `28 secure` (Retail) and `14 secure` (Mists), headless and in game; the before and after screenshots.
- Done when 2: `navigation/other-frame-tab-switch` PASS with `showhide=0 updates=0` on both; `navigation/other-frame-tab-switch-titan` PASS with `kept` headless (SKIP in game, off Titan); the other navigation scenarios unchanged.
- Done when 3: `menu/wowhead-link` PASS with `mop-classic` on Mists, `retail` on Retail, headless and in game.
- Done when 4: the locale diff; `Check-Repo.ps1` clean; after the merge `Sync-Localization.ps1 -Export` prints "CurseForge now has every enUS phrase" and "has them all".
- Done when 5: `Run-GameTests.ps1 navigation, menu, options` green on Retail and Mists; no new or bumped `Read-GameErrors.ps1` row.
- Done when 6: Krowi's answer on the Artifact page.
- Done when 7: the review findings fixed or listed in the PR.
- Done when 8: the diff of the docs.

## Results

- Steps 1 to 4 done: scenarios first (c7c6c7c7), the fixes and the 77 lines (72365fd1); headless `navigation`, `menu`, `options`, `special`, `features`, `tooltip` green on Retail and Classic, also after merging `main` (de0012c3); `Check-Repo.ps1` clean.
- Reviews: `krowi:taint-reviewer` found nothing (its one optional point, a named test frame, taken in 61407baa); `/code-review` four findings, none blocking: `en.wowhead.com/mop-classic/` answers 301 to Wowhead's Mists page (checked 2026-12-06), a skin's meta row height and the koKR category name left as signed, the Titan changelog line kept since the brief records it as inferred.
- **Steps 5 to 7 left to the release gate** (Krowi, 2026-12-06: "merge now, postpone tests for release gate"): no before-run, no screenshot of Blizzard's tab on Mists, no look, no in-game run of this branch. The gate runs every suite on Retail and Mists (`.claude/rules/release.md`), `navigation` and `menu` included.
- Merged through [#477](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/477) (6d7e97d4). The CurseForge export from `main` sent 16 translations each to esES, esMX and itIT, 14 to ptBR, 11 to koKR and 2 each to zhCN and zhTW; "CurseForge has them all" for each, and enUS had no phrase to add.

## Follow-ups

Check after: 2026-12-13 | Done when 1, 3, 5 | the release gate's in-game run of `navigation` and `menu` on Retail and Mists: `meta-row-height`, `other-frame-tab-switch` and `wowhead-link` PASS, and Blizzard's own Achievements tab on Mists shows an expanded meta achievement without the extra space | proven 2026-12-15 (108.0 gate, 108.0 build: `meta-row-height`, `other-frame-tab-switch` and `wowhead-link` PASS on Retail 12.1.7 and Mists 5.5.4; Mists' `meta-row-height` read `14 secure`, Blizzard's own row height untouched, which is the extra space's cause gone; no screenshot looked at)