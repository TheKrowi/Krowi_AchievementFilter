# Brief: The last special-category reads before the login load made them: the layout options and the Current Zone key
Asked by Krowi (maintainer), through the overnight backlog run of 2026-12-06. Source: [docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md), "From the reload-then-Y fix", the entry "Other special categories read before the data load made them" (scope B of [docs/work/2026-11-13-window-before-data](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-11-13-window-before-data)).
Status: signed (Krowi, 2026-12-06)

## What you want and why
**The backlog entry is out of date.** Its three actions (the world map button, the search's "Show all results", watch and exclude from the right-click menu) were fixed on 2026-12-04 by [docs/work/2026-12-04-early-login-reads](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-04-early-login-reads) (commit [3fda6215](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/3fda6215f3ca632d82697f587b5298888db721fe), merged with [#450](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/450), in 107.2's changelog, not released yet). Each one now prints a "still loading" line in the chat frame, and the scenarios `map-button-during-data-load`, `search-all-during-data-load` (the `loader` suite), `watch-during-data-load` and `exclude-during-data-load` (the `earned` suite) cover them. Its "Tracking" is the Tracking Achievements category, which no player action fills, so it had nothing to fix (only the option below rebuilds it).

A recheck of `main` (f35c4534) found what that work did not reach. It is the same gap: the first seconds after a login or `/reload`, before `addon.SpecialCategories:Load` has run.
- **Four layout options error in the gap** (Options > Categories): Watch List, Tracking Achievements and Excluded "Show Sub Categories", and Excluded "Show Excluded Category" turned off. The error is "attempt to get length of local 'categories' (a nil value)". A settings-profile switch (Copy From, Reset Profile, a profile change) runs the same rebuilds and errors in the gap too.
- **A fifth prints a line per achievement.** "Show Excluded Category" turned on does not error, because it goes through the 2026-12-04 exclude guard. It prints "still loading, your change shows in Excluded" once for every excluded achievement the player has saved (two lines for two in the probe).
- **How rare it is.** A player reaches these only by opening the achievement window and then the options within those seconds, so it is rare, and no log has it. The two buttons on the same pages, Clear all and Include all, have been guarded since 2026-12-04.
- **The Open Current Zone key** does nothing in the gap, with no word (since 107.0, by choice at the time). The four actions above now say "still loading", and Krowi's reason on 2026-12-04 was "user should be aware of their actions".
- **Current Zone still has a check of its own** ("is the list still nil?") in two places, where CLAUDE.md says that data readiness goes through `addon.LoadState`, never a flag of its own.

The outcome: the backlog says what is true, no player action errors in the gap, and every check of the login load goes through `addon.LoadState`.

## Done when
1. `docs/backlog.md`: the entry says its three actions were fixed by 3fda6215 (#450) and points to this folder for the rest. Evidence: the diff.
2. **Test first**, headless on Retail and Classic, `Recorded` set to today's behaviour and `Target` to the wanted one (`.claude/rules/tests.md`):
   - in the `special` suite (`Tests/SpecialCategories.lua`, model in `.claude/tools/headless/run-tests.lua`), one scenario per option rebuild in the gap (the three Show Sub Categories, Show Excluded Category on and off), plus a profile switch in the gap. `Recorded` = `error`, except Show Excluded Category on, where it is one line per excluded achievement. `Target` = the setting kept, no error, and decision 3's line once. The `special` model loads the real `Data/LoadState.lua` (`c.loadAddonFile`, as the `earned` and `loader` suites do), since without it the scenarios see a stub that reads as loaded;
   - in the `earned` suite, `current-zone-key-during-data-load`: `Target` changes to decision 2's answer.
   - After the fix, `Recorded` equals `Target`.
3. **Current Zone on the load state.** `KrowiAF_OpenCurrentZone` (`Api/API.lua:141`) and `data.GetCurrentZoneAchievements` (`Data/Data.lua:222`) ask `addon.LoadState.AreSpecialCategoriesLoaded()`. `git grep -n "SpecialCategories.CurrentZone then"` finds nothing. The `earned` suite's `DuringDataLoad` helper (`Tests/Earned.lua:353`), which today only clears `CurrentZone`, also runs its call through `loadState.WithSpecialCategoriesNotLoaded`. Otherwise `open-during-data-load`, `current-zone-key-during-data-load` and `counts-after-data-load` would stop testing the gap.
4. After the load, everything works as today:
   - every headless suite is green on both clients, with its other scenarios unchanged;
   - one more `special` scenario toggles Show Sub Categories after the special categories exist but before the cache is built (`Data/Data.lua:150-152` fills the lists then). It shows each achievement once in its tree, not twice.
5. `Check-Repo.ps1 -ChangedOnly` gives 0 errors. `krowi:taint-reviewer` and `/code-review` on the diff: findings fixed or listed in the PR.
6. In game, Retail and Mists: `Run-GameTests.ps1 special, earned, options` green, and no new `Read-GameErrors.ps1` row. **After the merge** if tonight's batch is full, with the next release gate at the latest. Nobody can hit the gap on purpose with the kit's input, as on 2026-11-13, so Done when 2 rests on the headless scenarios.

## Root cause
The special categories' lists are made by `addon.SpecialCategories:Load()` (`Data/SpecialCategories.lua:231` on), which runs only among the end-of-load tasks (`Data/Data.lua:173-187`, `LoadSpecialCategories` then `TriggerOnSpecialCategoriesLoaded`). The achievement window can be open before that (`docs/work/2026-11-13-window-before-data`), so `addon.Gui.SelectedTab` is set while the lists are still `nil`.

- **The option rebuilds.** `DrawSubCategories` (`Options/Layout.lua:32-45`) and `ShowExcludedCategory` (`:158-170`) check only `addon.Gui.SelectedTab == nil`, which reads as "the window is not loaded yet". Then they call the reset and the reload:
  - `addon.ResetWatchListCategories` and `addon.ResetExcludedCategories` reach `ResetCategories` (`Data/SpecialCategoryAchievements.lua:100-101`), and `addon.ResetTrackingAchievementsCategories` reaches line 141. Each takes `#categories` of a nil list.
  - `LoadExcludedAchievements` calls `addon.ExcludeAchievement` for each saved exclusion. Since 2026-12-04 that returns through `SavedForLater` (`Data/SpecialCategoryAchievements.lua:6-12`) with one chat line per call, before it reads the list.
  - The callers are the setters at `Options/Layout.lua:83`, `:107`, `:152`, `:203` and `:222`, and `RefreshOptions` at `:1535-1537` on a profile switch.
  - Each setter has saved the setting (`addon.Settings.Set`) before it rebuilds, and the end of the load builds the trees from the settings of that moment (the `LoadData` of Watch List, Tracking Achievements and Excluded, `Data/SpecialCategories.lua:100`, `:139`, `:151`, run by `FinishCacheBuild`, `Data/Data.lua:150-152`). So with a guard the setting is kept, and the trees show it once loaded.
- **Reproduced headlessly** on 2026-12-06, on Retail and Classic. The probe used the `special` suite's environment with the real `Data/LoadState.lua` not triggered, the window open and the lists not made. It ran the reset and reload calls the setters make, not the option setters themselves, which need the whole options load. The probe was throwaway and is not committed. Both clients gave the same results:
  - Show Sub Categories, Watch List and Excluded: `Data/SpecialCategoryAchievements.lua:101: attempt to get length of local 'categories' (a nil value)`;
  - Show Sub Categories, Tracking Achievements: the same at `:141`;
  - Show Excluded Category off: the same as Watch List, at `:101`;
  - Show Excluded Category on, with two exclusions saved: no error, two chat lines.
- **Current Zone.** `KrowiAF_OpenCurrentZone` (`Api/API.lua:141`), whose only caller is the key binding (`Bindings.xml:21`), returns at once when `addon.SpecialCategories.CurrentZone` is nil. `data.GetCurrentZoneAchievements` (`Data/Data.lua:222`) does the same; it is the window's zone update, not a player action. Neither errors. They are the last "is the list nil?" checks that 2026-12-04's Done when 2 did not list.

## Decisions
**1. Fix the rest, or only correct the backlog?**
- **A. (Recommended) Fix the rest in one small change.** The options keep the player's setting and stop erroring in the gap, the key says "still loading", and Current Zone asks the load state. You will notice: in the first seconds after a login, at most one chat line, instead of a Lua error (four options) or a line per excluded achievement (Show Excluded Category on). Cost: about 15 lines in `Options/Layout.lua`, `Api/API.lua` and `Data/Data.lua`, six scenarios, a changelog line. It builds only after [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) (profile switch) merges, which rewrites `Options/Layout.lua`.
- **B. Only correct the backlog entry.** It says the three actions are done, and the options and the key stay as they are, as a new backlog line. You will notice nothing. Cost: one docs commit.

Without a decision, the backlog keeps an entry that lists three open errors which are already fixed. Recommendation A: the errors are rare, but each one is a BugSack popup for a setting the player did change, and the guard is the same one-liner the Clear all and Include all buttons on those pages already have.

**Krowi, 2026-12-06: A.**

**2. The Open Current Zone key, pressed in the gap.**
- **A. (Recommended) The existing line, "{addonName} is still loading. Try again in a moment."** It is what the map button and "Show all results" print. You will notice: one chat line if the key is pressed in the first seconds. Cost: none (the text exists in all 11 languages).
- **B. Nothing, as since 107.0.** The press does nothing, and a second press after the load works.

Without a decision, B stays. Recommendation A: it applies your 2026-12-04 answer ("user should be aware of their actions") to the one key it missed.

**Krowi, 2026-12-06: A.**

**3. One of the five layout options changed in the gap.** The setting is saved before the rebuild, so a "try again" line would invite a second click that undoes the first (the same reasoning as your 2026-12-04 decision 3 for watch and exclude).
- **A. (Recommended) The setting kept, and the existing line "{addonName} is still loading. Your change shows in {list} once it has loaded."**, with `{list}` the existing "Watch List", "Tracking Achievements" or "Excluded" text. You will notice: one chat line, then the tree as chosen once loaded. Cost: none in texts.
- **B. The setting kept, no line.** The tree changes a second or two later without a word.

One wording catch with A: for Show Excluded Category turned **off**, "Your change shows in Excluded once it has loaded" reads oddly, since the category goes away. A sub-choice: that line anyway (recommended: the change does show, as a missing category, and it needs no new text), or no line for that one toggle.

Without a decision the error stays. Recommendation A: it is the line watch and exclude already print in the same situation.

**Krowi, 2026-12-06: "A, line for all five"** (Show Excluded Category turned off included).

Decided by the session:
- **The guard's moment** is `AreSpecialCategoriesLoaded`, the same one 2026-12-04's guards ask. The trees are filled later, at `IsCacheBuilt`, so Done when 4 checks that a rebuild in between shows nothing twice. If it does, the guard moves to `IsCacheBuilt` for the rebuilds, and the plan records why.
- **A profile switch in the gap prints nothing.** It would print three lines for one click, and the end of the load builds the new profile's trees anyway. Only a player's own toggle prints decision 3's line. The guards go in `DrawSubCategories` and `ShowExcludedCategory`, and the line comes from the setters.
- **The zone update stays silent.** `GetCurrentZoneAchievements` moves onto the load state with no line, since no player asked for it. Its "no tab shows Current Zone" check (`#currentZone == 0`) stays.
- **No new texts and no CurseForge export.** Both lines exist (`Still loading try again`, `Still loading change shows in {list}`).

## Rollout
1. This branch, `fix/2026-12-06-early-categories` (kit worktree `.claude\worktrees\fix-2026-12-06-early-categories`), and this folder. The brief signed.
2. Wait for [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) to merge, then merge `main` into this branch. Merge order, and the reason for each:
   - **#469** (profile switch) goes first. It rewrites `Options/Layout.lua`, and its `DrawSubCategories`, `ShowExcludedCategory` and `RefreshOptions` move but keep their shape (lines 45, 170, 1418-1420 there).
   - **[#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467)** (Required for) touches only `run-tests.lua` and the changelog here: no order is needed, at most a changelog line to merge by hand.
   - **[#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468)** (filters suite) changes `Data/Data.lua:132`, away from line 222: no order is needed.
   - The 2026-12-06 sessions' branches (error isolation, client fixes, transmog taint) touched none of these files at the time of writing.
3. Test first (Done when 2), committed before the fix.
4. The fix: the backlog entry (Done when 1), Current Zone onto the load state with its test helper (Done when 3), and the option guards.
5. Headless suites on both clients, `Check-Repo.ps1`, `krowi:taint-reviewer`, `/code-review`.
6. PR into `main`, merged by the session. A `### Fixed` line under 107.2: "Show Sub Categories and Show Excluded Category no longer give an error right after logging in, and the Open Current Zone key says the addon is still loading" (the key's half only with decision 2A).
7. In game on Retail and Mists (Done when 6): in the client batch if it has room, else after the merge with the next release gate. The release itself is gated: it needs Krowi's go.

## Undo
Revert the merge commit. Nothing is saved differently: no migration, no new saved variable, no text to remove from CurseForge. The backlog edit goes with the revert.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none expected. Addon code only, in option setters, an addon global and a data function; no hook, no Blizzard frame or global touched. The key binding's handler stays addon code. The taint reviewer checks the diff.
- Retail, Mists and Forever: the same files on Retail and Mists, and the headless scenarios run on both. Forever does not load KAF.
- Plugins and skins on the frames involved: none, since no frame changes. `KrowiAF_OpenCurrentZone` keeps its signature for any addon that calls it (none in the tree besides the binding).
- Saved variables and migrations: none. The settings save as today.
- Every locale: no new or changed text (both lines exist in all 11 languages).
- The data snapshots and the headless pipeline: the snapshots are unchanged. `run-tests.lua` gains the `special` models (a harness file inside an addon change, the same as the 2026-12-04 work, covered by the signature).
- Background jobs that allocate: none added. The zone update gains one boolean call, and `.claude/tools/Check-Repo.jobs` needs no change.

### Rules nothing enforces
- Nobody can hit the gap in game on purpose, so Done when 2 and 3 rest on the headless scenarios (the 2026-11-13 and 2026-12-04 method).
- New code that needs the login load asks `addon.LoadState`; nothing stops a new "is the list nil?" check. CLAUDE.md (Architecture) says so; a lint rule only if one comes back.
- Run only the suites the change can affect (`docs/sdlc-playbook.md`).

## Needs you
- The signature (decisions 1 to 3 answered).
- After that, only the release (107.2 or later), as always.

The signature covers:
- this branch and worktree;
- the edits in `Options/Layout.lua`, `Api/API.lua`, `Data/Data.lua`, `Tests/SpecialCategories.lua`, `Tests/Earned.lua`, `.claude/tools/headless/run-tests.lua`, `docs/backlog.md` and `_Packaging/Changelog.md`;
- merging `main` into this branch after #469;
- the headless runs, and the in-game runs in the batch;
- pushing this branch, the PR and its merge.

## Out of scope
- Making the special categories exist sooner (an earlier `Load`, or every list made empty at load; the backlog entry's note on `Options/Layout.lua` and `Data/SavedData/AchievementData.lua` still applies).
- `addon.LoadState` on `KrowiAF.*` for other addons.
- The other backlog items of 2026-11-13 and 2026-12-04.