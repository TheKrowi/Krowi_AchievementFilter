# Plan: The right-click menu's Transmog Sets entry stops tainting the game
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/RightClickMenu/TransmogSets.lua`: the section gets a name on the feature's table (`addon.Gui.RightClickMenu.TransmogSets`) and two fields the menu suite can swap: `OpenJournal(setId)` (today's code: BetterWardrobe's window through its plugin when that serves it, else `Blizzard_Collections` and `WardrobeCollectionFrame:OpenTransmogLink`) and `Print(text)` (`DEFAULT_CHAT_FRAME:AddMessage`). The click reads `rightClickMenu.transmogSets.openJournal`: on, `OpenJournal`; off, `Print` of `KAF_InjectAddonName` plus the set's link, `|cffff80ff` as Blizzard colours `transmogset` links (`Blizzard_UIPanels_Game/Mainline/ItemRef.lua:66`), built with `LinkUtil.FormatLink(LinkTypes.TransmogSet, "[" .. text .. "]", setId)` (`Blizzard_SharedXML/LinkUtil.lua:69`, both trees).
- `Features/RightClickMenu/Options.lua`: the default `["rightClickMenu.transmogSets.openJournal"] = true`, a `Transmog Sets` header (`L["Transmog Sets"]`) and the toggle row.
- `Plugins/BetterWardrobe.lua`: no assignment to `WardrobeCollectionFrame.OpenTransmogLink`, no `ADDON_LOADED` event; `bwr.OpenTransmogLink(link)` opens BetterWardrobe's window (twice, as the replacement always did) and returns true when BetterWardrobe is loaded and its frame exists. Its texts stay: "fixes the link to the wardrobe (sets) that BetterWardrobe breaks" is still what it does, now only for the entry.
- `Localization/*.lua` (11 files, the main file of each language): `L["Open Collections Journal"]`, `L["Open Collections Journal Desc"]`, above `AUTOGENTOKEN`'s export only as the repo's localization rule says.
- `Tests/Menu.lua` and `.claude/tools/headless/run-tests.lua`: three scenarios (below).
- `.claude/tools/Check-Repo.ps1`, `.claude/tools/Check-Repo.ignore`, `.claude/tools/README.md`: the `collections-journal` rule, the one call site's two names as exceptions.
- `_Packaging/Changelog.md`: a line under `### Added` in the unreleased entry.

## Order of work
1. Test first (one commit, before the fix):
   - `transmog-set-click-link`, setting off: `Recorded` "journal", `Target` "link".
   - `transmog-set-click-journal`, setting at its default: `Recorded` = `Target` = "journal".
   - `transmog-set-click-betterwardrobe`, BetterWardrobe loaded, setting at its default: `Recorded` "betterwardrobe blizzard-frame-written" (the plugin's replacement), `Target` "betterwardrobe".
   - Headless: the real `TransmogSets.lua` and `Plugins/BetterWardrobe.lua` against stubs of `WardrobeCollectionFrame`, `C_AddOns`, `C_TransmogSets`, `DEFAULT_CHAT_FRAME`, `BetterWardrobeCollectionFrame` and a settings model; the result reads what the stubs saw. In game: the click goes through the section's swappable `OpenJournal` and `Print`; before the fix they do not exist and both click scenarios SKIP ("the click would open Blizzard's journal from test code"); the BetterWardrobe scenario always SKIPs in game.
   - The `collections-journal` rule, failing on today's `TransmogSets.lua` and `Plugins/BetterWardrobe.lua`; the failure recorded below.
2. The fix in `TransmogSets.lua`, `Options.lua`, `Plugins/BetterWardrobe.lua`; `Recorded` set to `Target`; the two exceptions in `Check-Repo.ignore`.
3. The two texts in 11 languages, the changelog line.
4. `Check-Repo.ps1` (whole tree), suites `menu`, `options`, `plugins`, `features`, `help` headless.
5. `krowi:taint-reviewer` on the diff; `/code-review`.
6. When the PC is free (`Send-GameInput.ps1 -State`) or on Krowi's OK: the before-run on `main` (`Deploy.ps1` from the main checkout, `Run-GameTests.ps1 menu`), then this branch deployed and Krowi's look (brief, Done when 4), with the shift-click extra behind a debug switch.
7. `Run-GameTests.ps1 menu, options, plugins` on Retail and Mists, `Read-GameErrors.ps1`.
8. PR, merge, export, closing.

## Risks
- The before-run comes after the test-first commit, not before it, because Krowi is playing on Retail now. The code it runs is `main`'s, deployed from the main checkout, so it proves the same: the suite was green before the fix.
- BetterWardrobe may open Blizzard's journal itself from its `OpenTransmogLink` (it fixes the wardrobe inside the Collections journal). Then a BetterWardrobe user with the setting on taints as before, not less; the setting off avoids it for them too. The brief's line "taints nothing of Blizzard's" for 2A is corrected to say so.
- On Mists a BetterWardrobe user's chat links go to Blizzard's handler unpatched; if BetterWardrobe breaks Blizzard's wardrobe there, such a link does what it does without KAF. Accepted with 2A (brief, decision 2).
- Chat addons that own the chat frame: checked at the look with Krowi's addons only.

## Proof
- Done when 1, 2: `git diff main -- Features Plugins`; `Check-Repo.ps1` fails with `collections-journal` before the fix, 0 errors after.
- Done when 3: `lua.exe .claude\tools\headless\run-tests.lua "$PWD" menu`: before the fix `transmog-set-click-link` PASS with target open, after it PASS with target met.
- Done when 4, 5: `Run-GameTests.ps1 menu` on Retail and Mists, `Read-GameTests.ps1`, `Read-GameErrors.ps1`; Krowi's clicks at the look and the `issecurevariable` read.
- Done when 6: the `feature-texts` rule, the changelog diff.
- Done when 7: the reviewers' output, listed in the PR.

## Follow-ups
Check after: 2026-12-13 | Done when 5 | the `menu` and `options` suites green on Mists in the next release gate's run (Krowi, 2026-12-06: "mists run before release gate") | proven 2026-12-15 (108.0 gate: `menu` 11 passed and `options` 44 passed on Mists 5.5.4 on the 108.0 build, 0 failed, no Krowi_AchievementFilter error)
Check after: 2026-12-20 | Done when 8 | Krowi clicks a printed set link inside a dungeon or raid with the setting off; Read-GameErrors.ps1 shows no new row

## Log
- 2026-12-06, before the fix, headless `menu` on Retail and Classic: 11 passed, 0 failed; `transmog-set-click-link` got `journal` (target `link` open), `transmog-set-click-betterwardrobe` got `betterwardrobe blizzard-frame-written` (target `betterwardrobe` open), `transmog-set-click-journal` got `journal` (met).
- 2026-12-06, before the fix, `Check-Repo.ps1` (whole tree): `collections-journal` fails three times, `Features/RightClickMenu/TransmogSets.lua:20` (`LoadAddOn`), `:22` (`OpenTransmogLink`) and `Plugins/BetterWardrobe.lua:11` (`OpenTransmogLink`, the assignment); no other file.
- 2026-12-06, after the fix (f0bfe0e0, 4550f710): headless `menu` 11/11 on both clients, every target met; `options`, `plugins`, `features`, `help` green after the deliberate fingerprint updates (`options-fingerprint` 411/307, `settings/defaults-unchanged` new=1, `settings/rows-round-trip` 358/254); `Check-Repo.ps1` whole tree 0 errors, 0 warnings.
- 2026-12-06, `krowi:taint-reviewer` (read against live 12.1.7.71263, classic 5.5.4.70631): nothing on the setting-off path, the setting-on path adds nothing beyond `main`, the plugin writes no Blizzard field, the test touches nothing of Blizzard's. One older caveat: `Gui/Collections/Collections.lua:30-51` writes `CollectionsJournal`'s tabs while `advanced.experimental.collectionsAchievementWindow` is on, a setting with no row since the Experimental page went (docs/work/2026-11-13-dead-collections-binding); deferred to `docs/codebase-analysis.md` at closing.
- 2026-12-06, `/code-review`: BetterWardrobe was asked before `Blizzard_Collections` loaded (fixed, 4550f710: load first, as `main` did); the setting description and changelog joined clauses with a colon (fixed); the plugin's description now overstates for Mists chat links (left: decision 2 kept its texts); `Recorded` not yet seen in game (owed: step 7).
- 2026-12-06 10:46, before-run on `main` (fd012819, deployed from the main checkout), Retail 12.1.7, run by Krowi: `menu` 9 passed, 0 failed, 0 differences from headless. It ran after the test-first commit, not before it (Krowi was playing then); the code was `main`'s.
- 2026-12-06, the branch rebased on `main` fd012819 and pushed as `fix/2026-12-06-transmog-sets-taint-2` (the force-push over the old name was refused); PR [#485](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/485).
- 2026-12-06 10:48-10:51, the branch on Retail 12.1.7, run by Krowi: `menu` 11 passed, 0 failed, 1 skipped (`transmog-set-click-betterwardrobe`, headless only), `transmog-set-click-link` and `-journal` PASS with targets met on achievement 11628; `options` 43 passed, 0 failed, 2 skipped (both headless only). The look (Krowi's screenshots): the Transmog Sets header and Open Collections Journal row with its description; setting off, two clicks printed `[Entombed Seraph's Radiance (Raid Finder)]` and `(Mythic)` in chat, Krowi's click on the link opened Appearances, Sets, on Entombed Seraph's Radiance Mythic, and `issecurevariable(CollectionsJournal.TabContainer, "selectedTab")` printed `true nil` (Done when 4). `Read-GameErrors.ps1` after Krowi's `/reload` at 10:51: no row from this build. Shift-click extra: Krowi said no.
- Departure: the shift-click extra is offered at the look as a question instead of being built behind a debug switch first.