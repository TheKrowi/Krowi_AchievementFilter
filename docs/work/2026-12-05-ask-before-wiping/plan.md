# Plan: Clear all, Include all and the Profiles page ask before they wipe
Brief: [brief.md](brief.md). Status: done

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Options/Profiles.lua`: the two profile sets, made once, on `addon.Settings`: `List` (`Profiles`), `Current` (`CurrentProfile`), `Switch` (`SetProfile`), `Copy` (`CopyProfile`), `Delete` (`DeleteProfile`), `Reset` (`ResetProfile`); `Id` `profiles.Options` / `profiles.Filters`; `NeedsReload` for the settings set only. `profiles.Elements(database)` gives `{ { Kind = "Profiles", Profiles = set } }`.
- `Options/Window/Map.lua:198-201`: the two groups become `Kind = "Elements"` groups with their headers, `Elements = function() return profiles.Elements("Options") end`.
- `Options/Window/Source.lua`: `Custom` and `ProfileOptions` (`:278-328`) out; the `Profiles` branch of `AddGroup` (`:515-518`) and the element comment (`:346`) follow; `NewOption` gives an option a `Confirm` only when its node has AceConfig's `confirm` (a function giving the question, or `true` with `confirmText`).
- `Options/Window/Model.lua:85-88`: the dead `Profiles` branch of `Coverage` out; the comments at `:139` and `:178` follow.
- `Options/Layout.lua:89-94, 203-208`: `confirm` on Clear all (two questions by `categories.watchList.characterSpecific`) and Include all.
- `Localization/*.lua` (11): the three D1 phrases directly below the `Exported at` line (`.claude/rules/localization.md`); the seven retired phrases out.
- `Tests/Options.lua`: the scenarios `wipe-questions` and `profiles-element`; the live step `wipe-asks`; `.claude/tools/headless/run-tests.lua` if the headless model needs it.
- `_Packaging/Changelog.md` (107.2, Changed), `docs/backlog.md` (item 1), `docs/codebase-analysis.md` (row 35).

## Order of work
1. **Before-run:** `Deploy.ps1 -WhatIf`, deploy this worktree (still `main`'s code) to Retail, `Run-GameTests.ps1 options` on Retail. Green before step 3. `Send-GameInput.ps1 -State` first.
2. **Scenarios first** (one commit): `wipe-questions` (Recorded `clear-all=none include-all=none`) and `profiles-element` (Recorded today's `Custom` rows: kinds, ids, which ask), headless `options` green with both open.
3. **The change** (one commit): `Profiles.lua`, `Map.lua`, `Source.lua`, `Model.lua`, `Layout.lua`, the enUS phrases; `Recorded` set to `Target`; the live step `wipe-asks`.
4. **Texts** (one commit): the three phrases in the 10 other locale files, the seven retired ones out of all 11.
5. **Docs** (one commit): changelog, backlog, row 35.
6. `Check-Repo.ps1` (whole tree), headless `options` and `help` on both clients; `krowi:taint-reviewer`; `/code-review`.
7. **Look gate:** deploy to Retail, open the Watch List with Clear all asking, and the Profiles page with Reset asking; Krowi looks.
8. `Run-GameTests.ps1 options` on Retail and Mists, `Read-GameErrors.ps1`.
9. PR, merged by the session; CurseForge export (standing permission); the seven phrases' deletion on Krowi's OK.

## Progress
- 2026-12-05: step 2 committed (a5571e6b), both scenarios open headlessly on Retail and Classic.
- 2026-12-05: **departure from the order:** the change (step 3, 035f6613) was built before the before-run, because the Retail client was in use by the session "Event reminder schedules" (Krowi looking at its build). The before-run runs on `main`'s unchanged code from the main checkout once the client is free, which gives the same baseline. Texts went into the same commit as the change; docs in aea59997.
- 2026-12-05: headless `options` 32/0 and `help` 6/0 on Retail and Classic; `Check-Repo.ps1 -ChangedOnly` clean. `krowi:taint-reviewer`: no hazard. `/code-review` (high): three minor findings fixed (this record, cleanup in `profile-rows-act`, a note on the Reset count); two older translation gaps listed in the PR and `docs/codebase-analysis.md` (zhCN/zhTW call Include all "Clear all"; Clear all and Include all untranslated in esES, esMX, itIT, ptBR).
- 2026-12-05: before-run on `main` (267fdd54) in Retail 12.1.7: `options` 38 passed, 0 failed, 1 skipped (y-on-new-install, headless only).
- 2026-12-05: look gate on Retail ([screenshots](https://claude.ai/artifact/FCP4JvNpd9pogY25xAvhbB)): Clear all and Reset Profile ask in the header bar, No changes nothing, search still finds Copy From. Krowi: "looks ok".
- 2026-12-05: `options` in game on this branch: Retail 12.1.7 43 passed, 0 failed, 2 skipped; Mists 5.5.4 43 passed, 0 failed, 2 skipped (y-on-new-install and profile-rows-act, both headless only). `live-wipe-asks` passed all three cases on both; no Lua error from the addon (BugGrabber).
- 2026-12-05: [#465](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/465) merged ([9c74aaa0](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/9c74aaa0d410f5c1028f88fab600f9037d2a7733)). CurseForge export from `main`: "CurseForge now has every enUS phrase of enUS.lua (3 added, 0 changed)", and "CurseForge has them all" for each of the 10 languages. The seven retired phrases deleted on CurseForge on Krowi's OK ("7 deleted"); the report after it shows nothing on CurseForge only.
- Nothing left: every Done when is proven, no follow-up.

## Risks
- **Every dropdown asking:** a `Confirm` on the option class would reach every select (`RowMixins.lua:404, 466`). `NewOption` sets it per instance, only from a node's `confirm`; the `wipe-questions` scenario also counts how many options have a `Confirm` (two expected).
- **A redraw on every refresh:** a new set table per draw. The sets live in `Options/Profiles.lua`, made at file load.
- **The settings store not loaded** when a set's function runs: the page is drawn only after `ADDON_LOADED`, where the store loads first; `List` and `Current` run only when the page is drawn or searched.
- **Real data in game:** the live step clicks No only; Yes is proven headlessly on throwaway profiles (`profiles-element`), and the two buttons' `func`s do not change.
- **Search:** the library's search reads the Profiles element's rows (its own Structure snapshot); KAF's search of "Copy From" keeps finding the row, checked in game at the look gate.
- **Conflicts with "Event reminder schedules"** in the locale files, `Map.lua` or the changelog: merged at the PR.

## Proof
- Done when 1: headless `run-tests.lua "$PWD" options` (`wipe-questions` met); `Run-GameTests.ps1 options` (`live-wipe-asks` PASS: the question read, No clicked, the Watch List's and the excluded list's counts unchanged).
- Done when 2: `profiles-element` met headlessly and in game; `live-wipe-asks` reads Reset Profile's question and the profile's settings unchanged after No.
- Done when 3: the diff; `Check-Repo.ps1` 0 errors.
- Done when 4: the locale files; the export's two lines after the merge.
- Done when 5: the runs on Retail and Mists, `Read-GameErrors.ps1` without a new row.
- Done when 6: Krowi's answer at the look gate.
- Done when 7: the diff.

## Follow-ups
None: everything is proven before the merge, the CurseForge export right after it.