# Brief: Clear all, Include all and the Profiles page ask before they wipe
Asked by Krowi (maintainer), 2026-12-05. Source: the deep dive's work item 1 ([docs/backlog.md](../../backlog.md), "Ask before wiping data", its core part), row 35 of [docs/codebase-analysis.md](../../codebase-analysis.md); it waited for Krowi_Options 2.2 ([release](https://github.com/TheKrowi/Krowi_Options/releases/tag/2.2), [TheKrowi/Krowi_Options#19](https://github.com/TheKrowi/Krowi_Options/pull/19)), which KAF embeds since [ea6c6d1d](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/ea6c6d1d).
Status: done (2026-12-05, [#465](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/465))

## What you want and why

Four buttons in the options window throw away what a player built up, in one click and without a word:
- **Clear all** (Categories > Watch List) takes every achievement off the Watch List.
- **Include all** (Categories > Excluded) includes every excluded achievement again.
- **Copy From** (Profiles, both sets) overwrites the current profile with another one.
- **Reset Profile** (Profiles, both sets) sets every setting of the current profile back to its default.

Only Delete a Profile asks today. Krowi_Options 2.2 can now ask before a button runs, and draws a whole profile set that asks before Copy From, Delete a Profile and Reset Profile. This work puts KAF on both.

What a player sees, on Retail and Mists Classic:
- Clicking **Clear all** or **Include all** asks in the bar above the settings, where Defaults sits: Defaults turns into Yes, with No and the question (D1) beside it, as when Defaults or Delete a Profile asks (`Libs/Krowi_Options/WindowPage.lua:284`, `AskConfirm` at `:385`). Nothing changes until Yes; No leaves the list as it was.
- The **Profiles** page looks as it does now (Settings profile and Filters profile, five rows each). Choosing a profile in **Copy From**, or clicking **Reset**, asks first; **Delete a Profile** asks with the library's sentence ("Delete the Main profile?") instead of today's "Delete a Profile: Main?". Switching and making a new profile do not ask, as now; every settings-profile action still lights the reload bar, a filters-profile action does not.

## Done when

1. **Clear all and Include all ask**, with D1's question, and run only on Yes. Shown by: a scenario in the `options` suite (`Recorded` today's "runs at once", `Target` the questions; after the change `Recorded` equals `Target`), and an in-game step that clicks each button, reads the question in the bar above the settings and answers No, after which the Watch List and the excluded list are unchanged.
2. **The Profiles page is the library's `Profiles` element**, one per set, on KAF's settings store: the same ids as today (`profiles.Options.copy`, ...), the reload bar for the settings set only. Shown by: a headless scenario on the section's elements and on the set's six functions against throwaway profiles (switch, copy, delete, reset); an in-game step that opens the page, clicks Reset, reads the question and answers No, after which the profile is unchanged.
3. **KAF's own profile rows are gone**: `ProfileOptions` and `Custom` in `Options/Window/Source.lua`, the `Profiles` group kind there and in `Model.lua`, and their seven phrases in all 11 locale files (Current profile, New profile, Copy From, Choose a profile, Delete a Profile, Reset Profile, Reset; nothing else in KAF uses them, the library brings its own). Shown by: the diff; `Check-Repo.ps1` clean.
4. **D1's phrases are in all 11 locale files**, translated in this change. Shown by: the locale files in the diff; after the merge, the CurseForge export prints "CurseForge now has every enUS phrase" and "has them all" (after the merge).
5. **The test set passes**: the headless `options` and `help` suites; in game, `Run-GameTests.ps1 options` on Retail and Mists with no FAIL, and no new `Read-GameErrors.ps1` row.
6. **Krowi has seen a question in the Retail client** (the Watch List's and Reset Profile's) before the Mists run.
7. **The docs follow**: the changelog's 107.2 entry, the backlog's item 1 (the stale "not released" line and the core part marked done), row 35 of `docs/codebase-analysis.md`.

## Decisions

**D1. What do the Clear all and Include all questions say?**
Clear all empties only the list you see: this character's when Character Specific is on, else the account-wide one, which leaves the characters' own lists alone.
- **A (recommended): full sentences that say what is lost**, in the style the library chose for the profile questions:
  - Clear all, Character Specific on: "Take every achievement off this character's Watch List?"
  - Clear all, Character Specific off: "Take every achievement off the account-wide Watch List?"
  - Include all: "Include every excluded achievement again?"

  You notice: the question says which list goes. Cost: three new phrases, which the session translates into the 10 other languages here.
- **B: one sentence per button**, without saying which Watch List: "Take every achievement off the Watch List?" and "Include every excluded achievement again?". Two phrases; a player with Character Specific on is not told that only this character's list goes.
- **C: the button's name as a question** ("Clear all?", "Include all?"): one phrase ("{button}?"); it does not say what is lost.
- Without a decision the questions have no text.
- Recommendation A: the point of the work is that the player knows what Yes loses, and the Watch List has two lists behind one button.
- **Answer: A** (Krowi, 2026-12-05).

**Decided by the session:**
- **The question rides on AceConfig's `confirm`.** The two rows are AceConfig tables (`Options/Layout.lua`), so each gets a `confirm` function returning its question, the field AceConfig itself has for this; `Source.lua` gives an option a `Confirm` only when its node has one. Never on the option class: the library asks whenever an option has a `Confirm`, dropdowns included (`Libs/Krowi_Options/RowMixins.lua:404`, `:466`), so a class method would make every dropdown ask.
- **The two profile sets are made once**, in `Options/Profiles.lua`, which holds no options of its own since 2026-11-25: the library keeps a set's rows per set table (`Libs/Krowi_Options/Kinds.lua:221`), and a new table on each draw would redraw the page on every refresh. Each set's `Id` is `profiles.Options` or `profiles.Filters`, so the row ids stay; `NeedsReload` is on for the settings set only, as today (`Source.lua:313`). The map's two groups become `Elements` groups, the kind the Data Manager added (`Source.lua:501`), so no new group kind is needed.
- **The in-game steps answer No, never Yes.** The kit logs in on Krowi's own character, and Yes on any of these four wipes real data. Yes is proven headlessly, on throwaway profiles and on the unchanged `func`s of the two buttons.
- **The seven retired phrases leave KAF's locale files;** their deletion on CurseForge asks you (Needs you), since the standing permission covers the export only. Their translations live on in Krowi_Options' own project (moved there in 2.2) and in git.

## Rollout

1. This branch and worktree: the work folder; the before-run (`Deploy.ps1`, `Run-GameTests.ps1 options` on Retail, green before the change).
2. Scenarios first (`Recorded` today, `Target` the wanted behaviour), then the change: `Options/Profiles.lua`, `Options/Window/Map.lua`, `Options/Window/Source.lua`, `Options/Window/Model.lua`, `Options/Layout.lua`, the 11 locale files, `Tests/Options.lua` with its headless model, the changelog, the backlog and row 35.
3. The checks: `Check-Repo.ps1`, the headless `options` and `help` suites, `krowi:taint-reviewer`, `/code-review`.
4. The look: deploy to Retail, show a question, and ask you.
5. `Run-GameTests.ps1 options` on Retail and Mists; `Read-GameErrors.ps1`.
6. The pull request, merged by the session.
7. The CurseForge export of the new phrases (standing permission); the deletion of the seven retired ones on your OK.

No release: 107.2 ships through `krowi:release` on your go, as always.

## Undo

- Before the release: revert the merge. No saved variable changes shape (the profile data and the lists stay where they are), so nothing needs a migration.
- The CurseForge deletion: the phrases and their translations are in git; an export puts them back.

## Areas of concern

- **Data leaving the machine:** the pull request on the public repo, the CurseForge export, and the deletion of seven phrases there (asked). No secrets.
- **Money, live devices:** none.
- **Anything irreversible:** a Yes in the in-game run would wipe Krowi's own Watch List, exclusions or profile; the steps answer No only. The CurseForge deletion is undone by an export from git.
- **Taint and secret values:** the questions stay in the library's own bar above the settings (`AskConfirm`), no `StaticPopup`, no Blizzard frame touched; `krowi:taint-reviewer` on the diff.
- **Retail, Mists and Forever:** Retail and Mists in game; KAF does not load on Forever yet.
- **Plugins and skins on the frames involved:** none; the rows are the library's option rows, as today.
- **Saved variables and migrations:** none; the settings store's profile functions are called as now.
- **Every locale:** D1's phrases added and seven retired, in all 11 files.
- **The data snapshots and the headless pipeline:** none.
- **Background jobs that allocate:** none.
- **Embedded libraries:** none changed; KAF uses 2.2's public element kind and option interface.
- **Other sessions:** "Event reminder schedules" works in this repo on its own branch and may touch the locale files, `Map.lua` or the 107.2 changelog: conflicts are resolved at the merge, and only one session drives the client at a time.

### Rules nothing enforces

| Rule | Why nothing enforces it |
|---|---|
| The in-game steps never answer Yes | Nothing reads which button a step clicks. |
| The before-run is green before the change | Nothing reads the run before the change starts. |
| Run only the suites the change can affect | No tool knows which suites a change reaches. |
| Ask before a client start after input in the last 5 minutes | `Send-GameInput.ps1 -State` reports it; the asking is an instruction. |

## Needs you

1. D1 (answered).
2. Your signature (given 2026-12-05). It covers this worktree and branch, its commits and pushes, deploying to Retail and Mists, starting and quitting those clients through the kit (asking first when you used the PC in the last 5 minutes), the pull request and its merge, and the CurseForge export.
3. The look on Retail, before the Mists run (given 2026-12-05: "looks ok").
4. Your OK to delete the seven retired phrases on CurseForge (given 2026-12-05: "Yes, delete").

## Out of scope

- Ignore in the Data Manager (done in [docs/work/2026-12-05-data-manager](../2026-12-05-data-manager/)), and the Data Manager's Delete, which already asks.
- Copy Account Wide to Character (Watch List): it only adds the account's achievements to the character's list and wipes nothing (`Data/SavedData/AchievementData.lua:216`).
- Krowi_Options itself, Krowi_ExtendedVendorUI, and moving the settings store into the library.