# Multi-client data review: shared and client-specific data, every kind

Reviewed 2026-12-06 against `main` at [b810c8e2](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/b810c8e2), read-only. It extends [data-design-review.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/data-design-review.md), whose summary measured duplication in achievement entries only and called it "largely solved". This review looks at every data kind in `DataAddons/`, at Mists Classic today and at WoW Forever as the third client. Every number was measured on this commit; the method is in the appendix. Both snapshot checks report 0 mismatches on it, so numbers read from the snapshots hold for the tree.

Work item [2026-12-06-classic-data-shared](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/feature/2026-12-06-classic-data-shared/docs/work/2026-12-06-classic-data-shared/brief.md) (row 18, decision B) is moving four copied files and the Events, PvP and Specials tab trees into Shared now. Numbers it will change are marked **(row 18)**.

## Summary

- **Achievement entries are fine; whole files and tab trees were not.** Of 2,581 ids registered on both clients, 2,516 come from one Shared entry. The other 65 are registered once per client; 61 of those differ, most likely on purpose, though nobody has reviewed them (§3.5). Duplication sits elsewhere: 4 files are byte-identical copies, 3 `BuildVersionData.lua` files are Retail's copy with Classic's patches added, and the three tab trees are Retail's tree with lines removed (the Events tree loses 929 lines, PvP 675, Specials 471). One tab-tree difference reached players: 62 Mists achievements are in none of the addon's own tabs on Mists Classic, where Retail puts them in PvP and Specials. They most likely still show in the Achievements tab, which mirrors Blizzard's tree, so the harm is a missing place, not a missing achievement (§3.3).
- **No check compares the two clients.** The headless load checks each client alone, plus one cross-reference (an id no client registers). Snapshots catch a *change* in a client's output, never a gap that was there when the baseline was written. The 62 have sat in the Classic snapshot's `== Orphans ==` section, whose header calls a non-zero count "normal".
- **One blind spot in `load-data.lua`:** category references are never traced to their file, so a client's own tab file that lists an id this client does not register passes. Today Classic's tab files list 214 such ids and Retail's 1 **(row 18 moves most of them to Shared, where they are by design)**.
- **Every "client-specific inside Shared" mechanism assumes two clients.** The 8 `addon.Util.IsMainline` branches in Shared category files, `load-data.lua`'s "the other client registers it, so by design", `client-env.lua`'s Retail-or-Classic assert, and `Data/LoadDiagnostics.lua`'s wording all read "not Retail" as "Classic". On Forever each would quietly take the Classic branch.
- **Forever grew.** The live build has 493 achievement rows, not the beta's 233. 40 are Shared ids, the same 3 with another meaning, and 215 are Forever-only achievements outside Statistics, in a category tree of Forever's own. The open Forever question is whether it loads Shared at all (§5).
- **Stage 4 should start with checks, not with the client enum.** Four checks would have caught the 62 and the copies on the day they started (§7). The client family value belongs with Stage 5. Per-entry field scoping (§5.4 of the old review) waits on a review of the 61 dual pairs; no measured defect needs it yet.

## 1. How "shared" and "client-specific" are expressed

| Mechanism | Where | Used | Holds with a third client? | What catches a slip |
|---|---|---|---|---|
| Folder placement: `Shared/`, `Retail/`, `Classic/` | `DataAddons/`, chosen by the `.toc`: `Retail\Files.xml [AllowLoadGameType mainline]`, `Classic\Files.xml [AllowLoadGameType wrath, cata, mists]`; `Shared` loads everywhere | every kind | Partly. Forever needs its own folder and `.toc` line. "Shared" means "Retail and Classic" today; Forever loading it would register 2,476 ids its build lacks (§5) | `dup-id` (an id once per client); the load asserts on a second registration |
| `_S` suffix on a Shared achievement patch key | `Shared/*/AchievementData.lua` | 2,516 ids | Yes | `load-data.lua` (key in the wrong folder) |
| `addon.Util.IsMainline` inside a Shared file | `Shared/CategoryData.lua` (4, Brawler's Guild "Legacy" names), `Shared/01_Vanilla/CategoryData.lua` (2: map 90 or 998, UBRS name), `Shared/03_WrathOfTheLichKing/CategoryData.lua` (2, Ulduar names) | 8 (row 18 may add more) | No: a two-way branch, so Forever gets Classic's answer | nothing; both branches load fine |
| A Shared reference to an id this client does not register, dropped as `UnregisteredAchievement` | category and zone data | Classic drops 832 category and 1,886 zone references (962 ids, all Retail's); Retail drops 94 and 115 (94 ids, all Classic's) | Needs "registered on any client" instead of "on the other client" | `load-data.lua`: an id no client registers. Not: a typo that hits the other client's id |
| Same file path in both client trees | `Retail/` and `Classic/` | 15 files (§3.1) | No: one more copy per client | nothing compares them |
| An id registered once per client, in each client's file | `Retail/` and `Classic/` `AchievementData.lua` of Wrath, Cata, Mists | 65 ids | No: one more entry per client | nothing compares them |
| `:Key("Name")` and `KrowiAF.NewInjection` to attach a client's nodes to a shared tree | `Api/CategoryDataBuilder.lua` | **0 first-party uses** (plugins only); row 18 is the first | Yes | `load-data.lua` (injection target missing) |
| A per-client table read by shared code | `Classic/ContentTimeline.lua`, `Retail/SeasonData.lua`, `Classic/SeasonData.lua` | 1 timeline, 2 season tables | Yes: Forever adds its own | `load-data.lua` (every anchor resolves on Retail); the `Registries` snapshot |

## 2. Every data kind

Lines per tree (Retail / Classic / Shared). "Ids on both" counts achievements registered on both clients that carry this kind of data on either.

| Kind | Retail / Classic / Shared | How it is split | Drift measured | Caught by |
|---|---|---|---|---|
| Achievement (`AchievementData`) | 6,042 ids / 232 ids / 2,516 ids | Shared with `_S` for expansions 03-05; client files for the rest | 65 dual ids, 61 differ (not reviewed), 4 identical (§3.5) | `dup-id`, `load-data`, `Achievements` snapshot (per client) |
| Expansion categories (`CategoryData`) | 06-12 / none / 01-05 plus cross-expansion | Shared tree, 8 `IsMainline` branches | 1 placement differs (46 Universal Explorer, Retail only, deliberate) | `category-snapshot`, `category-node-shape` |
| Tab trees (`CategoryData_Events/PvP/Specials`) | 1,315 + 1,044 + 777 lines / 395 + 466 + 328 / none | one copy per client | Classic lacks 31 PvP and 50 Specials placements (62 ids in no tab); Classic's tab files list 214 ids Classic lacks (§3.2, §3.4) **(row 18)** | `category-snapshot` on change only |
| `CategoryData_Achievements` (Blizzard's tree) | 3 / 3 / none | identical copy | byte-identical, 1 line of data | nothing |
| Zone (`ZoneData`) | 06-12 / one file (UBRS, decision D15) / 01-05 plus root | Shared, plus a client file keyed `VanillaClassic` | 1,777 ids on both; 10 differ, all deliberate: Retail adds later maps to old achievements, and 2188 sits in Retail's UBRS maps and Classic's Blackrock Spire | `Zones` snapshot, `zone-decisions` |
| Tooltip (`TooltipData`) | 03-12 / 03-05 / none | one copy per client | Wrath, Cata, Mists files byte-identical (1,196 lines); 36 ids on both, all same **(row 18)** | `Achievements` snapshot `== Tooltips ==`, per client |
| Pet battle link (`PetBattleLinkData`) | 05-12 / 05 / none | one copy per client | Mists file byte-identical (72 lines); 6 ids on both, all same **(row 18)** | same, `== Pet battle links ==` |
| Transmog set, custom criteria, guide, event schedules | Retail 07-12 only | Retail only | none on both clients | `Achievements` snapshot (Retail) |
| Event (`EventData`) | 06-12 / none / 01-04 | Shared | Classic's 13 events identical to Retail's, category ids included | `Registries` snapshot |
| Build version (`BuildVersionData`) | 03-12 / 03-05 / none | one file per client and expansion | Classic's 03-05 files are Retail's plus Classic's re-release patches (Retail-only lines: 0) | `Registries` snapshot, the load's version asserts |
| Season (`SeasonData`) | 1 row / 0 rows / none | per client by design: Classic reuses season numbers for other dates | none (by design) | `Registries` snapshot |
| Content timeline (`ContentTimeline`) | none / 22 entries / none | Classic only: Retail is the reference timeline | none | `load-data` (anchors resolve on Retail), `Registries` snapshot |
| Tabs (`TabData`) | none / none / 1 file | Shared | none | none needed |

## 3. Drift, measured

### 3.1 Files with the same path in both client trees

| File | Retail | Classic | State |
|---|---|---|---|
| `03_WrathOfTheLichKing/TooltipData.lua` | 243 | 243 | identical **(row 18)** |
| `04_Cataclysm/TooltipData.lua` | 191 | 191 | identical **(row 18)** |
| `05_MistsOfPandaria/TooltipData.lua` | 762 | 762 | identical **(row 18)** |
| `05_MistsOfPandaria/PetBattleLinkData.lua` | 72 | 72 | identical **(row 18)** |
| `CategoryData_Achievements.lua` | 3 | 3 | identical; one call, `NewTabCategory("Achievements", ..., 1100)` |
| `03`, `04`, `05` `BuildVersionData.lua` | 14, 15, 15 | 19, 19, 20 | Classic = Retail's lines + its 3.4.x, 4.4.x, 5.5.x patches; nothing only in Retail's |
| `CategoryData_Events.lua` | 1,315 | 395 | 929 lines only in Retail's, 9 only in Classic's **(row 18)** |
| `CategoryData_PvP.lua` | 1,044 | 466 | 675 / 97 **(row 18)** |
| `CategoryData_Specials.lua` | 777 | 328 | 471 / 22 **(row 18)** |
| `SeasonData.lua` | 10 | 10 | different by design |
| `03`, `04`, `05` `AchievementData.lua` | 54, 41, 22 | 150, 65, 100 | different entries; the 65 dual ids are §3.5 |

The brief for row 18 found the tooltip, pet battle link and tab-tree copies. It does not cover the `BuildVersionData.lua` copies or `CategoryData_Achievements.lua`. Neither has drifted yet. If Retail registers one more historical Wrath to Mists patch and Classic's copy does not, a Shared entry keyed on that patch hits the assert in [Api/BuildVersionDataApi.lua:12](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Api/BuildVersionDataApi.lua#L12) on Classic. The headless load reports that, so this copy is caught; it just has to be kept by hand.

### 3.2 Tab trees: where an id is placed on one client and not the other

Ids registered on both clients, compared by tab in the category snapshots:

| Tab | Placed only on Retail | Placed only on Classic |
|---|---|---|
| Expansions | 1 (46, deliberate) | 0 |
| Events | 0 | 0 |
| PvP | 31 | 0 |
| Specials | 50 | 12 (Classic's own Ta's Pet Collection node, which lists Pet Battle achievements a second time) |

The 31 + 50 are the brief's 81 lines: 62 ids in none of the addon's tabs on Classic, plus 19 Classic places elsewhere. The other direction is 0: no id sits in a Retail orphan while Classic places it.

### 3.3 Orphans, and what "hidden" means

The category snapshot's `== Orphans ==` lists ids registered by a data file but held by no category of the addon's own tree: **89 on Retail, 93 on Classic**.

- **31 are orphans on both clients:** 15 arena season achievements, 3 faction mount pairs (6 ids), mount 2143, 5 with a `Never` or dated end (879, 1436, 4832, 8213, 8794), and 2097, 2141, 2142, 5749.
- **58 more on Retail**, which Classic does not register: 40 arena season achievements (Gladiator mounts and titles from Warlords to The War Within), 5 faction mount pairs (10 ids), 9496, 9713, 9909, 9925, 17426, 61188, 61450, 63830.
- **62 more on Classic**, all placed on Retail: the row 18 finding.

Nothing written says whether the 89 Retail orphans are deliberate. The snapshot's header calls a non-zero count "normal, not a defect list", which is also how the 62 went unnoticed. They are listed here as not reviewed.

**An orphan is not invisible in game.** `addon.Data.LoadBlizzardTabAchievements` ([Data/Data.lua:306-346](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/Data/Data.lua#L306-L346)) puts every registered id into the Achievements tab under the category `GetAchievementCategory` gives it. That tab mirrors Blizzard's tree and does not run headlessly. So the 62 most likely show in the Achievements tab on Mists. What they miss is the place Retail gives them in the PvP and Specials tabs. The row 18 brief says they show "only through search, the Watch List or tracking"; that was not checked in game, and this reading of the code was not either.

### 3.4 References dropped, and the ones nothing checks

Dropped by design (a Shared file naming the other client's id):

| Client | Category references | Zone references | Distinct ids | Ids no client registers |
|---|---|---|---|---|
| Classic | 832 | 1,886 | 962 | 0 |
| Retail | 94 | 115 | 94 | 0 |

`load-data.lua` reports a dropped reference when no client registers the id, or when a client's *own* file names an id that client lacks. Data with a group source file (zone, tooltip, transmog, pet battle link, custom criteria) is traced to that file. Category data is not: its groups have no source file, so the second check never fires for it. Ids a client's own tab file lists that the client does not register, all passing unseen today:

| File | Ids |
|---|---|
| `Classic/CategoryData_Events.lua` | 147 (holiday achievements of later expansions, kept from Retail's tree) |
| `Classic/CategoryData_Specials.lua` | 45 |
| `Classic/CategoryData_PvP.lua` | 22 |
| `Retail/CategoryData_Specials.lua` | 1 (16332 The Perfect Pebble, Classic's Collector's Edition) |

They do no harm today: each is the other client's id. A mistyped id in a tab file that happens to be the other client's id would pass in the same way.

### 3.5 Ids registered once per client

65 ids are registered in both clients' own `AchievementData.lua` (the old review counted 63). Their records, compared field by field in the `Achievements` snapshots (Version anchors compared as written, not as resolved):

| Differing fields | Ids |
|---|---|
| obtainability only | 25 |
| reward and preview (Retail's `HousingDecor` rewards) | 20 |
| reward only (titles) | 7 |
| events and obtainability | 7 |
| faction partner | 2 |
| **none: identical records** | **4: 714, 762, 5533, 5788** |

**The 61 that differ were not reviewed here.** Most differences look like facts about one client: Retail's housing decor rewards, and `Never` on Classic for achievements Retail still awards. Some could be drift, and nothing compares the pairs, so "no drift reported" proves nothing:
- 418, 419, 420: a title reward on Classic only.
- 546: an end before 11.2.0 on Classic only.
- 611: Retail's obtainability records, none on Classic.

`data-verifier` should judge the 61 against both builds before any of them is called deliberate. Four are now plain copies (the old review counted 2), which `migrate-to-shared` should move after `data-verifier` checks them in both builds. Nothing flags a dual pair that has become identical.

### 3.6 Zones, events, tooltips, pet battle links

- Zones: of 1,777 ids with zone data on both clients, 1,767 have the same maps on both. The 10 that differ are Retail's later zone files adding maps to old achievements (2556, 227, 229, 231, 275, 5548, 7520 and three more), and 2188 (decision D15).
- Events: Classic's 13 calendar events are identical to Retail's, fixed category ids included, because both load Shared `EventData`.
- Tooltips and pet battle links: for the 36 and 6 ids both clients carry, the output is identical, because the files are identical (§3.1).

## 4. Which checks catch drift

| Check | Catches | Misses |
|---|---|---|
| `dup-id` | an id registered twice on one client | the same id in both clients' files (allowed) |
| `data-load` (`load-data.lua Both`) | unknown builder methods, wrong keys, a Retail anchor that does not resolve, an id no client registers, a client file's zone/tooltip/transmog/pet/criteria reference to an id that client lacks, a silent drop | the same for category data (§3.4); anything that compares the clients |
| `category-snapshot` | a change in either client's tree, including a subtree that stops loading | a gap present when the baseline was written: the 62 |
| `data-snapshot` | a change in records, zones, registries per client | copies between clients, identical dual pairs |
| `category-node-shape` | the boolean-first V1 node (the 19 of 2026-09) | |
| `util-flags` | a client flag Krowi_Util does not define | a two-way branch on a third client |

## 5. A third client: WoW Forever

What the code assumes today, and what Forever needs from it:

- **Load selection.** The `.toc` gates `Retail\Files.xml` on `mainline` and `Classic\Files.xml` on `wrath, cata, mists`. KAF does not load on Forever (no 16001 on its `## Interface` line). Forever needs a `Forever\Files.xml` and its game type on that line. Forever runs Retail's interface, so `Gui\FilesModern.xml [AllowLoadGameType mainline]` needs it too. Which `AllowLoadGameType` token Forever answers to is not known here.
- **What "Shared" means.** Shared holds 2,516 ids that Retail and Classic both have; 40 of them exist on Forever. Loading Shared there as it stands registers the other 2,476 as ids the build lacks. Each becomes a `DoesNotExist` placeholder: hidden by default, but shown with the text "until it's available next patch" once the player turns placeholders on. The login walk visits every one. Two ways out, for Stage 5 to decide:
  - Forever loads Shared and drops, at registration, an id its build does not have. That is one declared diagnostic kind, with the game's own answer as the existence test. Expansion categories left without achievements are not shown already. This keeps one entry per id and holds for a fourth client without revisiting any entry.
  - Forever does not load Shared and registers its 40 ids in its own files. That makes 40 copies, which `client-copy` (§7) would watch. File placement stays the only existence rule.

  Either way the 3 divergent ids need one per-entry mechanism: Forever's entry wins over the Shared one there. That is the part of the old §5.4 that survives, about existence, not fields.
- **Two-way branches.** The 8 `IsMainline` branches in Shared category files give Forever Classic's answer: no "(Legacy)" on the Brawler's Guild seasons, Ulduar and UBRS names, and map 998 for the Eastern Kingdoms node. Whether 90 or 998, or neither, is right for Forever's pre-Cataclysm world was not checked. `Krowi_Util` 2.8 already defines `IsForever` and `IsModern`, so a client value can be built from existing flags.
- **Divergent ids.** An id that exists on Forever with another meaning (the old review's 684, 750, 781) renders wrong without any placeholder, because `addon.GetAchievementInfo` only marks an id the client lacks.
- **Timeline and seasons.** A Forever `ContentTimeline.lua` maps Retail patches to 1.60.x, as Classic's does. This part needs no new mechanism.
- **Tooling.** `client-env.lua` asserts Retail or Classic and stubs `GetBuildInfo`, `WOW_PROJECT_ID` and the flags per client; `load-data.lua`, both snapshot tools, `show-achievement.lua`, `run-tests.lua` and `Show-Achievement.ps1` take only those two names. `Data/LoadDiagnostics.lua`'s `UnregisteredAchievement` comment and `load-data.lua`'s cross-reference say "the other client". Every one becomes "any other client".

The old §4 measured the beta. `data-verifier` re-measured the live build on 2026-12-06 (`wowf` 1.60.1.71309, against Retail 12.1.7.71319, every id from 1 to 66000):

| | Beta 1.60.1.69913 (old §4) | Live 1.60.1.71309 |
|---|---|---|
| Achievement rows | 233 | **493** (261 new, 1 gone) |
| Of the 2,516 Shared ids, present | 40 | 40 |
| …of those, with another meaning | 3: 684, 750, 781 | the same 3 |
| With a Legacy Point reward (`Reward_lang` "Earn 1 Legacy Point.") | 130 | 130 |
| In none of the 2,516 | 192 (192 + 40 is not 233; not reproduced) | 453: 136 Statistics rows that Retail has too, and **317 Forever-only** |
| Forever-only, by top-level category | | Adventure 75, Classes 54, Player vs. Player 38, Tradeskills 36, Dungeons 6, Raids 6 (**215**); Statistics 78; Do Not Display 24 |

Forever has its own category tree: Adventure (15596), Classes (15568), Player vs. Player (15595: Ranks, Reputations, Season Journey), Tradeskills (15586), Raids (15594), Dungeons (15593), Statistics and Do Not Display. None of its 15xxx categories exist on Retail, and 14777, 14778 and 14821 sit elsewhere or under another name. The Achievements tab mirrors whatever tree the client has, so it needs nothing. A Forever data tree holds 215 achievements of its own, 129 of them with a Legacy Point (684 is the 130th), in a shape that matches no Expansions node. It is a new tree, not an extension of Shared's `01_Vanilla`.

## 6. The next Classic re-release

Shared stops at expansion 05 because that is where Classic is. A Warlords Classic would make Classic load what `Retail/06_WarlordsOfDaenor/` holds today: `AchievementData` (619 lines), `CategoryData` (632), `ZoneData` (563), `TooltipData` (159), `PetBattleLinkData` (89), `EventData` (43), `BuildVersionData` (11). Legion adds `TransmogSetData`, `CustomCriteriaData`, `GuideData` and `EventSchedules`. `migrate-to-shared` covers only `AchievementData`; row 18 adds a section for whole files and tab trees (its Done when 6). Without that, each re-release starts with a set of copies like the one row 18 is removing.

## 7. Recommendation: what Stage 4 should become

**Status (2026-12-06):** step 1 is in place without the declared orphan list. The rules are `client-placement` and `client-own-category` in `load-data.lua`, and `client-copy` in `Check-Repo.ps1`. The orphan list waits for a review of the 89 Retail and 93 Classic orphans. Step 2 is done except for the three `BuildVersionData.lua` copies: `CategoryData_Achievements.lua` and the 4 identical dual ids (714, 762, 5533, 5788) are in Shared. The `BuildVersionData.lua` copies stay copied (Krowi, 2026-12-06: "Leave them copied"), because splitting them would need `KrowiAF.NewBuildVersion` to reopen an expansion, a data API change. They are listed in `Check-Repo.clientcopies`, and the headless load fails if a Shared entry names a patch that Classic's copy lacks.

Stage 4 as written (client family enum, per-entry field scoping) answers a third client. What hurt players was a second client nobody compared with the first. In order:

1. **Checks first (one small item, no data change).** Each would have flagged the drift on the day it started:
   - **`client-placement`**, the rule that would have caught the 62: *an id registered on two clients, which one client's own tree places and the other's places nowhere, fails.* Today 62 on Classic, 0 on Retail; 0 after row 18. It compares clients, so it cannot see an id only one client has, which is every Forever-only id.
   - **A declared orphan list**, the rule that scales: *an id registered on a client and in none of the addon's own tabs fails unless a list names it with a reason.* Today 89 on Retail and 93 on Classic, so the first run means reviewing those (mostly arena seasons and faction mount pairs, §3.3). It is what would cover Forever's own achievements.
   - **Category references traced to their file** in `load-data.lua`, so a client's own tab file listing an id that client lacks is reported as for zones (§3.4). 215 ids today, most gone with row 18.
   - **`client-copy`:** a file path present under more than one client tree must be listed with a reason (season tables, timeline, achievement files with dual ids); a byte-identical pair is never allowed. A dual achievement pair whose records match (4 today) is reported too.
2. **Finish sharing by kind.** After row 18: the historical patches of the three `BuildVersionData.lua` copies to Shared (Classic keeps only its re-release patches), `CategoryData_Achievements.lua` to Shared, and the 4 identical dual ids through `migrate-to-shared`.
3. **Client family with Stage 5, not before.** It only matters once a third client loads Shared data. Build it from `Krowi_Util`'s flags (`IsMainline`, `IsForever`, `IsClassicWithAchievements`) and replace the 8 `IsMainline` branches in Shared files with a lookup by family. The major-version test behind `IsClassicWithAchievements` (old review §3) is still Krowi_Util's to fix.
4. **Per-entry field scoping (§5.4) is not justified yet.** No defect in the measurements needs it. The harm came from whole files and trees. Krowi's constraint that obtainability is per achievement and client is already met: 32 of the 61 dual pairs differ in obtainability, each pair holding one record per client, and `ContentTimeline` resolves Shared anchors per client. Per-entry scoping would write the same facts in one entry instead of two. First have `data-verifier` review the 61 (§3.5); keep the dual entries meanwhile, and let `client-copy` report the ones that become identical. If the review finds drift between pairs, that is the case for §5.4. For Forever the open question is existence, not fields (§5).

The overlap with the code-layers deep dive ([KAF deep dive: layers between the code and the game](https://claude.ai/artifact/PH1yFz95ATDY86TY7nJiYy), 2026-12-06): its item B rewrites the login walk (`Data/AchievementCache.lua`), the code that marks an id the client lacks as `DoesNotExist`. If Forever loads Shared data, that walk is where the 2,476 absent ids would be dropped or kept, so the two should not be designed apart.

## Appendix: method

| Number | How |
|---|---|
| 8,789 Retail / 2,752 Classic achievements, 0 problems | `lua.exe .claude\tools\headless\load-data.lua <repo> Both` |
| 0 mismatches | `snapshot-categories.lua <repo> Both -check`, `snapshot-data.lua <repo> Both -check` |
| File copies (§3.1) | every `.lua` under `DataAddons\{Retail,Classic,Shared}` by relative path; byte compare, else `Compare-Object` of the lines |
| 65 dual ids, 2,516 Shared ids, fields that differ | `Ach(<id>)` in each client's `AchievementData.lua` (it does not see `AutoFactionSplit` partners, so "2,516" counts ids registered on both minus the 65), records compared in `snapshots/Achievements.<client>.txt` with `=>` resolutions removed |
| Tab placement, orphans (§3.2, §3.3) | `ACH <tab> ... # <id>` and `ORPHAN <id>` lines of `snapshots/CategoryTree.<client>.txt` |
| Dropped references (§3.4) | `client-env.lua` driven as `load-data.lua` does, counting `addon.Data.LoadDiagnostics.Entries` by kind and registry; lines matched as `^\s*<id>\s*,\s*--` in each client's non-achievement files |
| Zones, tooltips, pet battle links (§3.6) | `ZONE`, `TIP`, `PETBATTLE` lines of the snapshots, per id on both clients |
| Forever (§5) | `data-verifier`, 2026-12-06: `Get-WowBuilds.ps1`, `Find-NewAchievements.ps1` (Forever against Retail and against 69913), `add-category-data\_lookup_ids.ps1` and `_lookup_category_names.ps1`; the Forever-only split by top-level category recounted from its row dump, walking each row's category to its root |
| Mechanisms (§1) | `grep` for `addon.Util.Is`, `:Key(`, `NewInjection` under `DataAddons/` |

The scripts are kept with the session notes (`matrix.ps1`, `measure.ps1`, `drops.lua`), outside the repo; each runs on any checkout with `Libs/`.