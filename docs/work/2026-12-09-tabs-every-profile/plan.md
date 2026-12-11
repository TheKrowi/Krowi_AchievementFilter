# Plan: KAF's Achievements tab on every options profile
Brief: [brief.md](brief.md), signed 2026-12-11 (D1 B: existing profiles stay as they are). Status: accepted

## Files that change

- `Settings/Store.lua`: `settings.SetDefault(key, value)`, a value's default known only at run time (the micro button's tab is a position in the saved tab list, which differs per client and per file).
- `Api/TabDataApi.lua`: once Blizzard's and KAF's tabs are registered (`KrowiAF.InjectTabDataDynamicOptions`), the two Achievements tabs' order defaults swap and the micro button's default becomes KAF's Achievements tab, all found by name in the saved tab list.
- `Gui/Gui.lua`: `SwitchAchievementTabs` and `SafeSwitchAchievementTabs` go. `FirstTimeSetUp.AchievementTabsSwitched` stays as the first-run marker that sets `YBindingPending` (the Y move of #197 still needs it); the brief's "no longer written or read" is corrected here: it is still written once, its swap is gone.
- `Settings/Migrations.lua`: migration 5, "the tab defaults kept in existing profiles": for every options profile (each in `Options.Profiles`, each named in `Options.ProfileOf`, and `Default`), it writes today's defaults where the profile holds no value: `window.microButtonTab = 1`, and `tabs.order` of Blizzard's and KAF's Achievements tabs as their index in `KrowiAF_SavedData.Tabs`. No tab list (a first install) or no such tab: nothing to keep. Safe to run twice: it only fills what is empty.
- `Settings/Declarations.lua`: the micro button's comment says its default is set at run time.
- Tests:
  - headless `settings` suite (`.claude/tools/headless/run-tests.lua`): `tabs-new-profile` (a new profile, then Reset Profile: the micro button's tab and the first tab by name), `tabs-existing-profiles` (an old file with three profiles: swapped, untouched, set by hand; after the boot each keeps its tab), `first-install-boot` and `defaults-unchanged` re-recorded with their reviewed difference;
  - headless `store` suite: `set-default` (a value's default changed at run time: read, saved sparse, reset);
  - `options` suite (`Tests/Options.lua`, headless and in game): `tab-defaults`, read only: the micro button's default and the first tab by default are KAF's Achievements tab, by name, on this client. It does not switch profiles in game: the repo keeps profile switches headless (`ProfileCallsLine`, PopUps' `profile-switch`), so the brief's in-game step that makes a temporary profile becomes this read-only check, and the profile cases stay headless.
- Docs: `docs/rebuild-suggestions.md` (S-002 Done, S-001's note), `_Packaging/Changelog.md` (107.2 Fixed), `Tests/README.md` (the new scenarios).

## Order of work

1. In game, Retail: the before-run of `options` (deploy `main`'s build of this branch, `Run-GameTests.ps1 options`); green before any fix.
2. The scenarios with today's behaviour as `Recorded`: `tabs-new-profile` shows Blizzard's tab, `tabs-existing-profiles` shows the three profiles as they are, `tab-defaults` shows Blizzard's tab, `set-default` reports no such function.
3. The fix: `SetDefault`, the defaults in `TabDataApi.lua`, migration 5, the swap removed. Set `Recorded` to `Target`; re-record `first-install-boot` and `defaults-unchanged`, read their difference.
4. Headless: `settings`, `store`, `options`, the `conversion` suite (migrations run on its files); `Check-Repo.ps1 -ChangedOnly`.
5. In game: `options` on Retail and Mists; `Read-GameErrors.ps1`; my own saved file: the profile that got the swap still shows KAF's tab.
6. Review passes, docs, PR, merge.

## Risks

- A file whose migration 1 still waits (rebuild suggestion S-045) runs no later migration, so its profiles take the new defaults: KAF's tab. That is A's behaviour for those few, accepted: their settings are on stand-ins until migration 1 passes anyway.
- The micro button's default changes after the store loads, between `Migrations.Load` and `InjectTabDataDynamicOptions`: nothing may read `window.microButtonTab` in between. Checked by reading the boot order (`Krowi_AchievementFilter.lua:21-37`) and by `tab-defaults`.
- `AssignProperTabsOrder` renumbers the order every session and saves only what differs from the defaults: on the profile that got the swap, its saved entries now equal the defaults and drop out of the file; the result is the same order (the brief's *Undo* names the cost of a revert).

## Proof

## Follow-ups