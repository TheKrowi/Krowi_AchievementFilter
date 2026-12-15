# Plan: The last special-category reads before the login load made them: the layout options and the Current Zone key
Brief: [brief.md](brief.md). Status: accepted (merged through [#478](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/478); in game owed at the 107.2 release gate, Done when 6)

## Files that change
- `Tests/SpecialCategories.lua`: `special.LoadScenarios` and `special.RunLoadScenario`, thirteen scenarios on the real option setters.
  - Each line is "error: ..." when a setter raised. Otherwise it says whether the setting was kept, the still-loading lines (how many, and the first one's text), and the fake's place in the trees once the end of the load has run.
  - `gap-*`: before the special categories exist.
  - `before-cache-*`: after they exist and before the cache is built (Done when 4).
  - `gap-watch-sub-window-closed`: the options with the achievement window not opened since the login.
  - `gap-watch-ignore-filters`, `gap-profile-switch`, `before-cache-profile-switch`: Ignore Filters and a profile switch, added once #469 was merged.
  - SKIP in game, where the load is done and its moments cannot be undone.
  - Each kind's `Fill` (the kind's LoadData without a reset, as the end of the load runs it).
- `.claude/tools/headless/run-tests.lua`, `suites.special`: each load scenario gets a whole-addon boot of its own (`options-env.lua`'s `New`, about 0.25 s). That boot stops where the login load would start (verified: load state untriggered, the lists nil, the five option paths resolve), with this test file loaded into it. The frames the setters update are no-ops.
- `Tests/Earned.lua`: `DuringDataLoad` runs its call through `loadState.WithSpecialCategoriesNotLoaded`. `current-zone-key-during-data-load` records the line it says.
- `Options/Layout.lua`, #469's version once it is merged:
  - `DrawSubCategories` and `ShowExcludedCategory` return while `not addon.LoadState.IsCacheBuilt()` (Departures), after the `SelectedTab` check, which they keep;
  - the six setters (with Ignore Filters) print `L["Still loading change shows in {list}"]` once per click while the cache is not built, whether or not the window is open;
  - `RefreshOptions` (a profile switch) prints nothing: the guard alone.
- `Api/API.lua` `KrowiAF_OpenCurrentZone`: `if not addon.LoadState.AreSpecialCategoriesLoaded() then StillLoading(L["Still loading try again"]) return end`; the nil check stays after it, for a `SpecialCategories:Load` that raised before Current Zone (its own task; the moment is triggered anyway).
- `Data/Data.lua` `GetCurrentZoneAchievements`: `if not addon.LoadState.AreSpecialCategoriesLoaded() then return end`, then `not currentZone or #currentZone == 0` as today.
- `docs/backlog.md`: the entry says its three actions were done by 3fda6215 (#450), and the rest by this folder; plus the follow-up below.
- `_Packaging/Changelog.md`: the Fixed line under 107.2.

## Order of work
1. This plan, committed with the brief's signature. Done.
2. Test first on `main`'s `Layout.lua`: the load scenarios and the earned key scenario, `Recorded` as today, each target open. Done: `special` 40/40 and `earned` 12/12 on Retail and Classic.
3. Wait for #469, then merge `main` into this branch. Re-run `special`, `earned` and `settings`: `Recorded` must still hold on #469's `Layout.lua`. Then add the profile switch in the gap as a load scenario (`profile` step, `addon.Settings.SetProfile` with the real special-category functions, not #469's `WindowRig`, which makes them no-ops). Its `Recorded` comes from #469's `RefreshOptions`.
4. The fix: Current Zone onto the load state, the option guards and lines, the backlog entry, the changelog.
5. `Recorded` set to `Target`. Then every headless suite on both clients (Done when 4 says all, not a choice), and `Check-Repo.ps1`. Before that, grep which models reach `KrowiAF_OpenCurrentZone` or `GetCurrentZoneAchievements` with a stubbed `addon.LoadState` (run-tests.lua around 1630, 1735, 1800).
6. `krowi:taint-reviewer` and `/code-review` on the diff.
7. PR, merge, close-out. In game (Done when 6): `Run-GameTests.ps1 special, earned, options` on Retail and Mists, once the clients are free and after `Send-GameInput.ps1 -State` (ask Krowi on recent input).

## Risks
- **The rebuild before the cache.** Settled by `before-cache-*`: today it leaves the back references doubled (`links=2/1`, `refs=2/1`), so the rebuilds wait for `IsCacheBuilt`.
- **Whole-addon boots:** thirteen per client, about 0.25 s each.
- **#469 merge:** the guards go into its `DrawSubCategories`/`ShowExcludedCategory`, which keep their shape. The scenarios call the setters by option path, which #469 does not change.

## Proof
- `lua.exe .claude\tools\headless\run-tests.lua "$PWD" special` and `earned`, Retail and Classic. Before the fix:
  - four `gap-*` record "error: attempt to get length of local 'categories' (a nil value)";
  - `gap-excluded-shown` records two lines for two exclusions;
  - the window-closed case records no line;
  - `before-cache-*` record doubled links;
  - the key records "line none".

  After the fix: every target met.
- Every other headless suite unchanged, on both clients.
- `git grep -n "SpecialCategories.CurrentZone then"`: nothing.
- `Check-Repo.ps1 -ChangedOnly`: 0 errors.
- In game: `Read-GameTests.ps1` with no FAIL and no unexplained difference from headless; `Read-GameErrors.ps1` with no new row.

## Departures
- **Where the option scenarios run headless.** The brief put them in the `special` model with the real `Data/LoadState.lua`. That model has no option setters (`DrawSubCategories` is modelled as the reset-and-reload pair), so a guard in `Options/Layout.lua` would go untested there. They run instead on a whole-addon boot inside the `special` suite, through the real setters, as the in-game run calls them.
- **The rebuild guard asks `IsCacheBuilt`**, not `AreSpecialCategoriesLoaded`, as the brief's "Decided by the session" foresaw for this case. A rebuild before the cache leaves every back reference doubled, because the end of the load fills the trees again. `IsCacheBuilt` exists, so `Data/LoadState.lua` does not change. The player sees decision 3's line until the cache is built, a second or two longer than the special categories take.
- **Ignore Filters, a sixth option.** #469's `Layout.lua` showed that Watch List's Ignore Filters setter runs the same rebuild, so it errored in the gap too; the brief counted five. It gets the same guard and line, and the scenario `gap-watch-ignore-filters`. Character Specific was guarded on 2026-12-04 ("try again") and stays so (Follow-ups).
- **The line with the window closed.** Options changed in the gap with the achievement window never opened print the same line: the addon is still loading either way, and the line is still true. Before, that case was silent and did not error, which is why the brief missed it.

## Follow-ups
- Watch and exclude between the special categories and the cache (found by this work, outside its brief): the 2026-12-04 guards (`SavedForLater`, `Data/SpecialCategoryAchievements.lua`) ask `AreSpecialCategoriesLoaded`. So a watch or exclude in that window adds to the tree, and the end of the load adds it again: doubled back references (`links=4/2` in the `special` model, probed 2026-12-06). It goes into `docs/backlog.md` with the fix commit.

Check after: 2026-12-13 | Done when 6 | `Run-GameTests.ps1 special, earned, options` green on Retail and Mists with this merge in, and no new `Read-GameErrors.ps1` row; at the 107.2 release gate (Krowi, 2026-12-06: "postpone tests for the release gate"), whose required suites include all three | proven 2026-12-15 (the gate was 108.0's: `special`, `earned` and `options` green on Retail 12.1.7 and Mists 5.5.4 on the 108.0 build, 0 Krowi_AchievementFilter rows in `Read-GameErrors.ps1` on either client)

## Results
- Headless: every suite green on Retail and Classic; `special` 43/43 and `earned` 12/12 with every target met after the fix (13 load scenarios reproduced their bug before it, recorded in 666b681c and d30e9f97). `memory`'s two open targets on Retail are the event reminders', from before.
- `Check-Repo.ps1 -ChangedOnly`: 0 errors, 0 warnings.
- `krowi:taint-reviewer`: none found.
- `/code-review` (high): the Current Zone nil check kept after the load-state check; the changelog split, since a profile switch prints no line; the unused `fill` step removed; this Ignore Filters departure. A cache build that raises still triggers `IsCacheBuilt` (`ResumeCache` runs `FinishCache`), so no change there. The watch, exclude and Character Specific doubling is `docs/backlog.md`'s follow-up.
