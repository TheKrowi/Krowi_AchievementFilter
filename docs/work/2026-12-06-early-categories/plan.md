# Plan: The last special-category reads before the login load made them: the layout options and the Current Zone key
Brief: [brief.md](brief.md). Status: draft

## Files that change
- `Tests/SpecialCategories.lua`: a second scenario table, `GapScenarios`, for the five option setters in the gap and a profile switch in the gap. Each one records "error" or what is left: the setting kept or not, and how many still-loading lines were printed of which text. The scenario that rebuilds between the special categories and the cache (Done when 4) goes in the same table. The env gets `Gap` (nil, or a table with `Setup`, `SetOption(key, value)`, `SwitchProfile()`, `Teardown`, `Lines()`).
  - In game, `Gap` runs the real setter (`Option(key).set`) under `addon.LoadState.WithSpecialCategoriesNotLoaded` with the three lists set to nil, then puts the lists and the setting back with the setter outside the gap. The profile switch is SKIP in game: test code does not switch the player's profile.
- `.claude/tools/headless/run-tests.lua`: `suites.special` gets `headless.Gap`, which is a whole-addon boot (`options-env.lua`'s `New`). That boot stops before the end of the load: the load state is not triggered and the special lists are nil, which is exactly the gap. On top of it:
  - `addon.Gui.SelectedTab` is set (the window is open);
  - the frames the setters update are no-ops;
  - `addon.LoadState.StillLoading` is a recorder.
  - The real setters run through `addon.InjectOptions:GetTable` with the in-game paths. The profile switch is `addon.Settings.SetProfile`.
- `Tests/Earned.lua`: `DuringDataLoad` runs its call through `loadState.WithSpecialCategoriesNotLoaded`, as `ChoiceDuringDataLoad` does. `current-zone-key-during-data-load` records which line was said: `Target` "nothing selected, line try again", `Recorded` "nothing selected, line none".
- `Options/Layout.lua`, which is #469's version once it is merged:
  - `DrawSubCategories` and `ShowExcludedCategory` return while `not addon.LoadState.AreSpecialCategoriesLoaded()`, after the `SelectedTab` check;
  - the five setters print `L["Still loading change shows in {list}"]` with their list's text in that case, once per click;
  - `RefreshOptions` prints nothing (the guard alone).
- `Api/API.lua` `KrowiAF_OpenCurrentZone`: `if not addon.LoadState.AreSpecialCategoriesLoaded() then StillLoading(L["Still loading try again"]) return end`, in place of the nil check.
- `Data/Data.lua` `GetCurrentZoneAchievements`: `if not addon.LoadState.AreSpecialCategoriesLoaded() then return end`, then `#currentZone == 0` as today.
- `docs/backlog.md`: the entry says its three actions were done by 3fda6215 (#450), and the rest by this folder.
- `_Packaging/Changelog.md`: the Fixed line under 107.2.

## Order of work
1. This plan, committed with the brief's signature.
2. Test first, on the current `main` (Layout.lua unchanged), so `Recorded` is today's behaviour: the gap scenarios, the earned helper and the key's scenario. Headless `special` and `earned` on Retail and Classic, committed.
3. Wait for #469, then merge `main` into this branch. Re-run `special`, `earned` and `settings`: `Recorded` must still hold on #469's `Layout.lua`.
4. The fix: Current Zone onto the load state, the option guards and lines, the backlog entry, the changelog.
5. `Recorded` set to `Target`. Then every suite the change can reach (`special`, `earned`, `loader`, `options`, `settings`, `memory`) on both clients, and `Check-Repo.ps1`.
6. `krowi:taint-reviewer` and `/code-review` on the diff.
7. PR, merge, close-out. In game (Done when 6): `Run-GameTests.ps1 special, earned, options` on Retail and Mists, once the clients are free and after `Send-GameInput.ps1 -State` (ask Krowi on recent input).

## Risks
- **The rebuild between the special categories and the cache** (Done when 4). The guard lets a rebuild run once the lists exist. A rebuild then fills the trees from the saved data, and `FinishCacheBuild`'s `LoadData` fills them again. The scenario shows whether that gives an achievement twice. If it does, the rebuild guards ask `IsCacheBuilt` instead, and Departures says why.
- **Whole-addon boot cost:** one `options-env` boot per client added to `special`, a few seconds. The boot is shared by the gap scenarios and reset between them.
- **In-game gap scenarios** set the player's real lists to nil for one call. A failure inside still puts them back, because `WithSpecialCategoriesNotLoaded` uses pcall and the lists are restored after it. The setting is put back by the setter outside the gap, which rebuilds the trees as before.
- **#469 merge:** the guards go into its `DrawSubCategories`/`ShowExcludedCategory`, which keep their shape. The scenarios call the setters by option path, which #469 does not change.

## Proof
- `lua.exe .claude\tools\headless\run-tests.lua "$PWD" special` and `earned`, Retail and Classic. Before the fix: the gap scenarios PASS with `Recorded` = "error: ... attempt to get length of local 'categories' (a nil value)" (Show Excluded Category on: "kept, 2 lines shows once loaded"), with each target open. After: all target met.
- The same for `loader`, `options`, `settings`, `memory`: unchanged.
- `git grep -n "SpecialCategories.CurrentZone then"`: nothing.
- `Check-Repo.ps1 -ChangedOnly`: 0 errors.
- In game: `Read-GameTests.ps1` with no FAIL and no unexplained difference from headless; `Read-GameErrors.ps1` with no new row.

## Departures
- **Where the option scenarios run headless.** The brief put them in the `special` model with the real `Data/LoadState.lua`. That model has no option setters (`DrawSubCategories` is modelled as the reset-and-reload pair), so a guard in `Options/Layout.lua` would go untested there. They run instead on the whole-addon boot inside the `special` suite, through the real setters, as the in-game run does.

## Follow-ups
None yet.