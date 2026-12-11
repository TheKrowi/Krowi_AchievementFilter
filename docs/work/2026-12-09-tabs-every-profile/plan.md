# Plan: KAF's Achievements tab on every options profile
Brief: [brief.md](brief.md), signed 2026-12-11 (D1 B: existing profiles stay as they are). Status: done (2026-12-11)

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
- A file from before the first-run mark (`FirstTimeSetUp.AchievementTabsSwitched`, in the code since 2023-10-22, 90b218e8) got the swap once on its active profile at its next login; now migration 5 keeps that profile on Blizzard's tab. That is D1 B for one more case: a player returning after more than three years. Accepted (review finding, 2026-12-11).
- Migration 5 fills the profiles saved in the file and those a character is on; a Default the player deleted is not brought back (review finding, 2026-12-11), so a character that falls back to it starts a new profile with KAF's tab.
- `AssignProperTabsOrder` renumbers the order every session and saves only what differs from the defaults: on the profile that got the swap, its saved entries now equal the defaults and drop out of the file; the result is the same order (the brief's *Undo* names the cost of a revert).

## Proof

- **Test first** (cc6ca3f): `tabs-new-profile` recorded the bug on Retail and Classic headless (install: KAF's tab; a new and a reset profile: Blizzard's tab on the micro button and first), `tab-defaults` recorded Blizzard's tab, `store-set-default` recorded no such function; `tabs-existing-profiles` recorded the three profiles as they were.
- **The before-run in game** (Retail 12.1.7, 2026-12-11 19:14, Krowi: "Use the PC now"; the trial on the wowgate VM was blocked, VM 127 not starting since pve2's outage reboot): `options` 44 passed, 0 failed, 2 skipped (headless only), `tab-defaults` on Blizzard's tab; 0 KAF errors. A first start at 19:0x failed before any run: Battle.net started Mists instead of Retail and the kit closed it; Krowi saw a Retail update come in, and the retry started Retail.
- **The fix** (3df7528e): every scenario's `Recorded` equals its `Target`. Re-recorded with their reviewed difference: the migration count 4 to 5 (settings, conversion and owners suites: `migrate-*`, `first-install`, `drop-*`, `convert-*`, `owners-boot-same`), `migrate-added-step` 5 to 6, `first-install-boot` (a new install saves no tab entries, they equal the defaults), `defaults-unchanged` (3 more differences, exactly `MicroButtonTab` and the two Achievements tabs' order), `options-fingerprint` (it includes each option's default). Headless: settings 34, store 9, options 33, conversion 18, owners 7, all passed on Retail and Classic; `Check-Repo.ps1 -ChangedOnly` clean.
- **Retail after the fix** (19:19:58): `options` 44 passed, 0 failed; `tab-defaults` on KAF's tab, same as headless; 0 KAF errors. Krowi's own file: migration 5 ran (`Version` 5); the empty profile `Frostmane` now holds the old defaults (micro button 1, Blizzard's Achievements 1, KAF's 4), so it still shows Blizzard's tab; `Default` kept its own micro button (5) and order. Backup of the file before: session scratchpad `rebuild\retail-sv-before.lua`.
- **Review** (`/code-review` high, REVIEW.md at 1a262416): 4 findings, all fixed: migration 5 no longer brings back a deleted Default; `TabIndex` takes the last match as `GetIndexOrInsertTab` does; the changelog line shortened; the pre-mark files case added to Risks.
- **Taint review** (`krowi:taint-reviewer`): no taint or secret-value findings; no Blizzard frame, hook, CVar, global or protected API is reached, and the Y move keeps its guards (once, account binding set, out of combat). One edge case, accepted by the session as within #197's intent: an install whose Y move is still pending (every login so far on a character binding set or in combat) that logs in on a profile made or reset after this change now moves Y to KAF's tab once, where before that profile's default (Blizzard's tab) cleared the flag without a bind.

- **Mists, first run** (5.5.4, 19:23): `options` 43 passed, 1 failed: `options-fingerprint` hashed the micro button's default, now a place in each file's tab list (Krowi's Mists list has KAF's Achievements tab third, a new install fourth, since Blizzard's Guild tab was added at its end later). The fingerprint now counts a default that is a place in the saved tab list as "tab list" (`Options/Window/Model.lua`); `tab-defaults` checks what those defaults point at.
- **Both clients after that** (Krowi: "Yes, rerun both"): Mists 5.5.4 at 19:35:07 and Retail 12.1.7 at 19:37:20, `options` 44 passed, 0 failed, 2 skipped (headless only) each; `tab-defaults` and `options-fingerprint` the same in game as headless; 0 KAF errors on both. Krowi's Mists file: migration 5 ran (`Version` 5), its one profile `Default` kept the micro button it had saved.

## Follow-ups

None: every Done when is proven before the merge. Not run in game: a new profile and a reset one (the repo keeps profile switches headless); headless only, on both clients (`tabs-new-profile`).