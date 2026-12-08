# Slice BULK

## Entries

### BULK-001 KrowiAF.AchievementData (achievement records)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua:4-1176`, `DataAddons/Shared/04_Cataclysm/AchievementData.lua`, `DataAddons/Shared/05_MistsOfPandaria/AchievementData.lua`, `DataAddons/Retail/<03..12>_*/AchievementData.lua`, `DataAddons/Classic/<03..05>_*/AchievementData.lua`; registry created at `Api/AchievementDataApi.lua:30`
- **Clients:** Shared files on Retail and Classic (`DataAddons/Shared/Files.xml`, ungated in `Krowi_AchievementFilter.toc`); Retail files Retail only (`Krowi_AchievementFilter.toc` `DataAddons\Retail\Files.xml [AllowLoadGameType mainline]`); Classic files Wrath, Cata and Mists (`[AllowLoadGameType wrath, cata, mists]`)
- **Shape:** one table per patch, keyed `EE_PP_SS` (Retail/Classic files) or `EE_PP_SS_S` (Shared files); each value is a list of `KrowiAF.Ach(id)` builder results. A builder result is the positional task `{KrowiAF.AddAchievementData, id, extras?}` (`Api/AchievementDataBuilder.lua:144-146`); the chained methods only fill `extras` (`Api/AchievementDataBuilder.lua:6-9`). `Data/Data.lua:32-49` sorts the keys, derives major/minor/patch from the key and prepends `{KrowiAF.SetAchievementPatch, major, minor, patch}`, so the patch is never written in the data. Each entry becomes an `addon.Objects.Achievement` (`Api/AchievementDataApi.lua:37-50`, `Objects/Achievement.lua:8-21`).
  ```
  KrowiAF.AchievementData["03_00_02_S"] = {        -- key: EE_PP_SS[_S]; example DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua:4
    { KrowiAF.AddAchievementData,                  -- [1] function, set by Ach()
      id: number,                                  -- [2] achievement id; example Ach(33) at :17
      extras: {                                    -- [3] nil when no method was chained (Ach(6) at :5)
        [1..n] = { word, ... },                    -- obtainable/season records, in call order (see below)
        Faction: number?,                          -- KrowiAF.Enum.Faction (Alliance=1, Horde=2; Api/AchievementDataApi.lua:4-7); :FactionSplit/:AutoFactionSplit
        AltId: number?,                            -- the other faction's achievement id
        AutoPair: true?,                           -- :AutoFactionSplit; registers AltId as a second achievement with the mirrored faction (Api/AchievementDataApi.lua:75-80)
        RewardType: { number, ... }?,              -- KrowiAF.Enum.RewardType values (Api/AchievementDataApi.lua:9-28), one per reward method, in call order
        IsPvP: true?,                              -- :IsPvP or :PvP(season)
        IsRealmFirst: true?,                       -- :IsRealmFirst, which also appends {"Once"}
        MountId: number | {number,...}?,           -- :Mount(id...) preview ids; handed to a feature slot (Api/AchievementDataApi.lua:53,70-74)
        PetSpeciesId: number | {number,...}?,      -- :Pet(id...)
        HousingDecorId: number | {number,...}?,    -- :HousingDecor(id...)
        CreatureDisplayId: { {Id: number, SpellId: number}, ... }?  -- :CreatureDisplay(displayId, spellId)
      }
    }, ...
  }
  ```
  Obtainable/season record words (`Objects/Achievement.lua:264-316`): `{"Never"}`, `{"Once"}`, `{"PvE Season", n}`, `{"PvP Season", n}`, `{"Event", calendarEventId, isObtainable?}`, `{"Version", {M,m,p}}` (During forms, case 2); `{"Before"|"Until", "Version"|"Date", value}` (cut-off from the achievement's own patch, case 3); `{"From"|"After", fn, value}` (open start, case 4); `{"From"|"After", fn, value, "Until"|"Before", fn, value}` (full window, case 5). A season record can carry `.Weeks = {first, last}` (`Api/AchievementDataBuilder.lua:26-36`). Dates are `{year, month, day}`; versions `{major, minor, patch}` naming the patch as Retail shipped it.
- **Default:** `{}` at `Api/AchievementDataApi.lua:30`
- **Lifetime:** static; turned into `addon.Data.Achievements` / `addon.Data.AchievementIds` at `PLAYER_LOGIN` by the task groups (`Data/Data.lua:188-214`)
- **Writers:** the data files (one assignment per key); `Data.RegisterAchievementDataTasks` prepends two tasks per key (`Data/Data.lua:44-45`)
- **Readers:** `Data.RegisterAchievementDataTasks` (`Data/Data.lua:35-48`); `KrowiAF.AddAchievementData` (`Api/AchievementDataApi.lua:55-81`)
- **Flags:** DUPLICATE (61 ids are registered twice, once in a Retail-only file and once in a Classic-only file of the same expansion, every pair with different extras; e.g. 158 `DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua` with HousingDecor 3894 vs `DataAddons/Classic/03_WrathOfTheLichKing/AchievementData.lua:5` with IsPvP only; by design, since each client loads only one of the two)
- **Notes:** counts by script (inv.lua, Lua 5.1 headless loader); "Classic" is the Mists run, and no data file branches between Wrath, Cata and Mists (only `IsMainline` occurs in `DataAddons`), so the Classic counts hold for all three.
  ```
  Ach() entries per file                                    entries   loaded on
  DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua 1153    Retail, Classic
  DataAddons/Shared/04_Cataclysm/AchievementData.lua           412    Retail, Classic
  DataAddons/Shared/05_MistsOfPandaria/AchievementData.lua     750    Retail, Classic
  DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua   38    Retail
  DataAddons/Retail/04_Cataclysm/AchievementData.lua            19    Retail
  DataAddons/Retail/05_MistsOfPandaria/AchievementData.lua       6    Retail
  DataAddons/Retail/06_WarlordsOfDaenor/AchievementData.lua    605    Retail
  DataAddons/Retail/07_Legion/AchievementData.lua              702    Retail
  DataAddons/Retail/08_BattleForAzeroth/AchievementData.lua    658    Retail
  DataAddons/Retail/09_Shadowlands/AchievementData.lua         588    Retail
  DataAddons/Retail/10_Dragonflight/AchievementData.lua       1208    Retail
  DataAddons/Retail/11_TheWarWithin/AchievementData.lua       1176    Retail
  DataAddons/Retail/12_Midnight/AchievementData.lua           1037    Retail
  DataAddons/Classic/03_WrathOfTheLichKing/AchievementData.lua 122    Classic
  DataAddons/Classic/04_Cataclysm/AchievementData.lua           37    Classic
  DataAddons/Classic/05_MistsOfPandaria/AchievementData.lua     69    Classic

  per client      patch keys  Ach() entries  AutoPair mirrors  achievement objects
  Retail              87          8352            437               8789
  Classic             45          2543            209               2752
  (Shared 2315 on both; Retail-only 6037; Classic-only 228; duplicate ids across entries: 0 on both)

  builder method calls (Retail run): AlliedRace 12, Anniv20 21, AutoFactionSplit 437, CreatureDisplay 1, FactionSplit 102,
    Garrison 28, HousingDecor 208, IsPvP 594, IsRealmFirst 103, KeystoneResilience 57, Mount 233, NotCategorized 15,
    Obtainable 1395 (includes the 21 calls made by Anniv20), Other 208, Pet 113, PvE 410, PvP 404, RemixBronze 296,
    RemixInfiniteKnowledge 50, Tabard 8, TaleboundSilver 71, Teleport 84, Title 611, Toy 81, TradersTender 4, Transmog 109,
    WarbandCampsite 4, Weeks 2
  builder method calls (Classic run): AutoFactionSplit 209, FactionSplit 20, IsPvP 296, IsRealmFirst 99, Mount 38,
    Obtainable 578, Other 9, Pet 32, PvP 124, Tabard 4, Teleport 9, Title 213, Toy 12, Transmog 1
  objects after the load: Retail faction 976, rewardType 2245, temporaryObtainable 2464, isPvP 1183, realmFirst 103;
    Classic faction 438, rewardType 355, temporaryObtainable 880, isPvP 501, realmFirst 99

  record forms (Retail / Classic)
  Never 43/66; Once 103/99; PvE Season n 411/0 (+Weeks 2/0); PvP Season n 407/124; Event id 730/143; Event id,false 4/0;
  Version {..} 1/4; Before Version 497/351; Before Date 5/2; Until Version 2/0; From Version 5/1; From Date 1/0;
  From Date..Until Date 64/2; From PvP Season..Until PvP Season 30/4; From PvE Season..Before Version 2/0;
  From Version..Before Version 5/5
  ```
  Examples: Mount with preview id and season `DataAddons/Retail/11_TheWarWithin/AchievementData.lua:27`; two mount ids `DataAddons/Retail/06_WarlordsOfDaenor/AchievementData.lua:482`; CreatureDisplay `DataAddons/Retail/11_TheWarWithin/AchievementData.lua:1102`; Weeks `DataAddons/Retail/12_Midnight/AchievementData.lua:803`; Event with `false` `DataAddons/Retail/10_Dragonflight/AchievementData.lua:881`; full window `DataAddons/Retail/07_Legion/AchievementData.lua:192`; Anniv20 shorthand `DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua:30` (expands to From Date 2024-11-04 Until Date 2025-01-07, `Api/AchievementDataBuilder.lua:149-151`). A duplicate id hits the assert at `Api/AchievementDataApi.lua:38`; the task runner catches it, hands it to the error handler, reports `TaskFailed` and skips only that entry (`Data/TaskRunner.lua:3-29`). No id is in both a Shared file and a client file, nor twice anywhere, on either client (inv.lua duplicate check over every entry the client loads: 0; load-data.lua: 0 problems). The twin pairs include faction splits written two ways: 4894 is `FactionSplit` with AltId 12455 on Retail but `AutoFactionSplit` with AltId 4903 on Classic (inv2.lua). Classic run: 331 Version anchors (323 ids) name a Retail patch Classic has not reached (`Objects/Achievement.lua:180-189`, LoadDiagnostics `UnscheduledVersion`); 322 achievements are then obtainable with no end scheduled (load-data.lua summary).
- **See also:** ROOT-111

### BULK-002 KrowiAF.BuildVersionData (patch registry)
- **Category:** STATIC
- **Location:** `DataAddons/Retail/03_WrathOfTheLichKing/BuildVersionData.lua:3-14` ... `DataAddons/Retail/12_Midnight/BuildVersionData.lua:3-12`; `DataAddons/Classic/03_WrathOfTheLichKing/BuildVersionData.lua:3-19`, `DataAddons/Classic/04_Cataclysm/BuildVersionData.lua:3-19`, `DataAddons/Classic/05_MistsOfPandaria/BuildVersionData.lua:3-20`; registry `Api/BuildVersionDataApi.lua:3`
- **Clients:** Retail files Retail only, Classic files Classic only (`Krowi_AchievementFilter.toc` gates); no Shared file registers patches (`DataAddons/Shared/BuildVersionData.lua:1-4` only creates a namespace)
- **Shape:** keyed by expansion name; built with `KrowiAF.NewBuildVersion(key, major)`, `:Minor(n)`, `:Patch(p, name)` (`Api/BuildVersionDataBuilder.lua:7-51`), which assert ascending minors and patches and a unique id.
  ```
  KrowiAF.BuildVersionData["Dragonflight"] = {      -- example DataAddons/Retail/10_Dragonflight/BuildVersionData.lua:3-17
    Major: number,                                   -- 10
    Minors: { { Minor: number,                       -- 0
                Patches: { { Patch: number,          -- 2
                             BuildVersionId: string, -- "100002" (KrowiAF.GetBuildVersionId, Api/BuildVersionDataApi.lua:5-7)
                             Name: string } } } }    -- addon.L["Dragonflight"], localized at file load
  }
  ```
- **Default:** `{}` at `Api/BuildVersionDataApi.lua:3`
- **Lifetime:** static; expanded into `addon.Data.BuildVersions` by `KrowiAF.CreateBuildVersions` at `PLAYER_LOGIN` (`Data/Data.lua:192`, `Api/BuildVersionDataApi.lua:60-79`)
- **Writers:** the BuildVersionData.lua files through the builder
- **Readers:** `KrowiAF.GroupBuildVersions` (`Api/BuildVersionDataApi.lua:16-21`, called `Filters.lua:85`), `KrowiAF.InjectDynamicBuildVersionFilters` (`Api/BuildVersionDataApi.lua:23-33`, called `Filters.lua:86`), `KrowiAF.CreateBuildVersions` (`Api/BuildVersionDataApi.lua:60-79`)
- **Flags:** DUPLICATE (the Retail and Classic files of WotLK, Cata and MoP repeat the same original patches with the same names, e.g. `DataAddons/Retail/03_WrathOfTheLichKing/BuildVersionData.lua:3-14` = `DataAddons/Classic/03_WrathOfTheLichKing/BuildVersionData.lua:3-14`; Classic adds its re-release minor 3.4 / 4.4 / 5.5)
- **Notes:**
  ```
  Retail (10 keys, 76 patches; 73 have an achievement, BuildVersion:SetInUse): WrathOfTheLichKing 7, Cataclysm 8,
    MistsOfPandaria 7, WarlordsOfDaenor 5, Legion 7, BattleForAzeroth 6, Shadowlands 8, Dragonflight 11, TheWarWithin 10, Midnight 7
  Classic (3 keys, 33 patches; 31 in use): WrathOfTheLichKing 11, Cataclysm 11, MistsOfPandaria 11
  ```
  `GroupBuildVersions` keys the groups by `Major - 2` (`Api/BuildVersionDataApi.lua:19`), so WotLK (3) is group 1. Several patches share a name (three "Siege of Orgrimmar", `DataAddons/Classic/05_MistsOfPandaria/BuildVersionData.lua:13-15`). The key `WarlordsOfDaenor` is misspelled (Draenor) in the key and folder names, `DataAddons/Retail/06_WarlordsOfDaenor/BuildVersionData.lua:3`.
- **See also:** ROOT-117

### BULK-003 KrowiAF.ContentTimeline
- **Category:** STATIC
- **Location:** `DataAddons/Classic/ContentTimeline.lua:8-36`
- **Clients:** Classic only (`DataAddons/Classic/Files.xml:7`); nil on Retail
- **Shape:** map from the Retail patch an Obtainable "Version" anchor names to the Classic patch where the re-release reached that content.
  ```
  {
    ["3.0.2"] = "3.4.0",   -- [retailVersion: "M.m.p"] = ownVersion: "M.m.p"; example :10
    ...                    -- 22 entries: 7 Wrath, 8 Cata, 7 Mists
  }
  ```
- **Default:** nil (no file on Retail); `addon.Data.ContentTimeline = nil` at `Data/Data.lua:14`
- **Lifetime:** static; turned into `addon.Data.ContentTimeline` (keyed by build version id, also mapping every right-hand patch to itself) by `CreateContentTimeline` at `PLAYER_LOGIN` (`Api/BuildVersionDataApi.lua:44-58`)
- **Writers:** `DataAddons/Classic/ContentTimeline.lua:8`
- **Readers:** `CreateContentTimeline` (`Api/BuildVersionDataApi.lua:46-56`); the resolved table by `KrowiAF.ResolveVersionAnchor` (`Api/BuildVersionDataApi.lua:84-90`)
- **Flags:** none
- **Notes:** a Retail patch missing here means "not reached": an end anchor on it leaves the achievement obtainable with no end, a start anchor reads as future (`DataAddons/Classic/ContentTimeline.lua:4-6`). 5.3.0 maps to 5.5.3 because 5.5.3a cannot be expressed (`:32`); 4.1.0 maps to 4.4.0 (`:22`). Every right-hand version must be registered or `CreateContentTimeline` asserts (`Api/BuildVersionDataApi.lua:53`).

### BULK-004 Season anchors (KrowiAF.AddSeasonData rows)
- **Category:** STATIC
- **Location:** `DataAddons/Retail/SeasonData.lua:10`; `DataAddons/Classic/SeasonData.lua:1-10` (comments only, no row)
- **Clients:** Retail file Retail only (`DataAddons/Retail/Files.xml:14`); Classic file Classic only (`DataAddons/Classic/Files.xml:9`)
- **Shape:** each row is a call made at file load, written straight into `addon.Data.Seasons` (`Api/SeasonDataApi.lua:20-31`), not a task.
  ```
  KrowiAF.AddSeasonData(seasonFunction: "PvE Season" | "PvP Season", seasonNumber: number, startAnchor: {y,m,d}?, endAnchor: {y,m,d}?)
  -- example DataAddons/Retail/SeasonData.lua:10: ("PvE Season", 18, {2026, 8, 18})  -- Midnight Season 2, no end yet
  addon.Data.Seasons = { ["PvE Season"] = { [18] = { Start = {2026,8,18}, End = nil } } }
  ```
- **Default:** none; `addon.Data.Seasons` is created lazily (`Api/SeasonDataApi.lua:25`)
- **Lifetime:** static (set at file load)
- **Writers:** `KrowiAF.AddSeasonData` (`Api/SeasonDataApi.lua:20-31`)
- **Readers:** `Data/TemporaryObtainable.lua:56`
- **Flags:** none
- **Notes:** Retail: 1 row; Classic: 0 rows. Anchors are NA announcement dates; each client snaps them to its own weekly reset (`DataAddons/Retail/SeasonData.lua:3-8`). Only the current and upcoming seasons need a row; older ones come from the game's season API.

### BULK-005 KrowiAF.CategoryData (category trees of the five tabs)
- **Category:** STATIC
- **Location:** tab roots `DataAddons/Shared/CategoryData_Achievements.lua:3`, `DataAddons/Shared/CategoryData.lua:113`, `DataAddons/Shared/CategoryData_Events.lua:5`, `DataAddons/Shared/CategoryData_PvP.lua:5`, `DataAddons/Shared/CategoryData_Specials.lua:5`; expansion subtrees `DataAddons/Shared/0{1..5}_*/CategoryData.lua`, `DataAddons/Retail/{06..12}_*/CategoryData.lua`; Classic injection `DataAddons/Classic/CategoryData_Specials.lua:7-29`; registry `Api/CategoryDataApi.lua:3`
- **Clients:** Shared trees on Retail and Classic; Retail expansion files Retail only; `DataAddons/Classic/CategoryData_Specials.lua` Classic only
- **Shape:** V2 builder nodes (`Api/CategoryDataBuilder.lua:16-18,276-312`). Tab roots are assigned to `KrowiAF.CategoryData.<TabName>`; expansions insert themselves under the Expansions root (`KrowiAF.NewExpansion`, `Api/CategoryDataBuilder.lua:305-307`); injections register as `KrowiAF.CategoryData["_injection_<n>"]` (`Api/CategoryDataBuilder.lua:271-274`).
  ```
  node = {
    _v2 = true,
    Name: string,                 -- resolved at file load: addon.L[...], shared.CT.*, addon.GetMapName(uiMapId) (:Zone, :ZoneNamed),
                                  --   addon.GetInstanceInfoName(journalId) (:Raid, :Dungeon, :InstanceNamed), addon.GetAreaPoiNameName(poiId) (:Delve),
                                  --   addon.GetAchievmentName(id), GetDifficultyInfo(), UnitName("player"), GetTitleName()
    Achievements: { achievementId, ... }?,   -- listed ids, in display order
    Children: { node, ... },
    CanMerge: boolean?,           -- :Merge(), or implicit for :Quests/:Exploration/:PvP/:Reputation under a zone and the 13 profession helpers
    Id: number?,                  -- :WithId(n) or a tab root's id; otherwise drawn from 9000 upward in parse order (Api/CategoryDataApi.lua:37,108-115)
    CategoryKey: string?,         -- :Key(); no first-party node uses it
    TabName: string?,             -- tab roots only: "Achievements" 1100, "Expansions" 883, "Events" 884, "PvP" 955, "Specials" 971
    IgnoreFactionFilter, IgnoreCollapsedChainFilter, Tooltip  -- parsed (Api/CategoryDataApi.lua:130-138); no first-party node sets them
  }
  injection = { _v2 = true, _injection = true, TargetId: number | string, Children = { node, ... } }
  -- example: DataAddons/Shared/01_Vanilla/CategoryData.lua:5-31 (expansion, Zones, Zone 13 > Zone 84 > Exploration, Reputation)
  ```
  Builder methods used by the data (regex count over every CategoryData*.lua): Named 533, Merge 179, Zone 148, Dungeon 139, Exploration 132, Quests 119, Reputation 113, Raid 61, WithId 53, PvP 37, Glory 33, Delve 33, Mythic 24, Cooking 12, Fishing 12, Professions 12, Dungeons 12, Raids 12, Zones 12, PetBattles 12, the other 11 profession helpers 3-6 each, MythicPlus 4, Insert 4, ZoneNamed 4, Character 3, Delves 2, Seasonal 1, Ids 1, Register 1.
- **Default:** `{}` at `Api/CategoryDataApi.lua:3`
- **Lifetime:** static; parsed into `addon.Data.Categories` at `PLAYER_LOGIN`, one task per tab tree in the order Achievements, Expansions, Events, PvP, Specials, then plugin trees (`Data/Data.lua:60-71`, `Api/CategoryDataApi.lua:206-252`)
- **Writers:** the category data files
- **Readers:** `KrowiAF.CreateCategoryTree`, `KrowiAF.CreatePluginCategoryTrees` (`Api/CategoryDataApi.lua:212-239`)
- **Flags:** DUPLICATE (864 achievements on Retail and 170 on Classic sit in more than one category, e.g. the Mythic+ seasons, see BULK-007); UNCLEAR (89 Retail and 31 Classic registered achievements are in no category of the four KAF-built tabs; Hypothesis: they show only through Blizzard's own categories on the Achievements tab, which `Data.LoadBlizzardTabAchievements` fills from the game, `Data/Data.lua:329-345`)
- **Notes:**
  ```
  V2 nodes created per file          nodes  id refs  canMerge  withId  (Retail and Classic alike for Shared files)
  Shared/CategoryData.lua               35     470        3        1
  Shared/CategoryData_Achievements.lua   1       0        0        1
  Shared/CategoryData_Events.lua       125    1070       27       48
  Shared/CategoryData_PvP.lua           62     994        0        1
  Shared/CategoryData_Specials.lua     108     840       74        2
  Shared/01_Vanilla/CategoryData.lua   207     413      122        0
  Shared/02_TheBurningCrusade/..        86     203       39        0
  Shared/03_WrathOfTheLichKing/..       91     707       28        0
  Shared/04_Cataclysm/..                63     295       22        0
  Shared/05_MistsOfPandaria/..          93     637       33        0
  Retail/06_WarlordsOfDaenor/..         68     496       35        0
  Retail/07_Legion/..                   83     452       37        0
  Retail/08_BattleForAzeroth/..        116     638       56        0
  Retail/09_Shadowlands/..              76     543       37        0
  Retail/10_Dragonflight/..            113     962       68        4
  Retail/11_TheWarWithin/..            110     709       45        0
  Retail/12_Midnight/..                114     722       39        1
  Classic/CategoryData_Specials.lua      5      13        0        0  (1 injection node into 971 + 4 categories)
  Retail: 1551 nodes = 1551 categories (58 declared ids, 1493 auto ids), 10151 id refs
  Classic: 876 nodes = 875 categories + 1 injection (53 declared, 822 auto), 5642 id refs

  after the load, per tab          Retail categories / achievement refs   Classic categories / refs
  Achievements (Blizzard's tab)        1 / 0 (filled later from the game)    1 / 0
  Expansions                        1255 / 7154                            575 / 2107
  Events                             125 / 1070                            125 / 205
  PvP                                 62 / 919                              62 / 434
  Specials                           108 / 837                             112 / 257
  ```
  An id a tree lists but the client does not register is dropped with a LoadDiagnostics `UnregisteredAchievement` report (`Api/CategoryDataApi.lua:11-21`): Retail 171 such reports from the Shared trees (Classic-only ids), Classic 2639 (Retail-only ids in the Shared trees, e.g. the Events tab keeps 205 of 1070 refs). No id is listed twice inside one node (0 on both clients). Names that depend on the client or the character are computed once at file load: "The Entitled" plus `UnitName("player")` (`DataAddons/Shared/CategoryData_Specials.lua:8`), `UnitName("player") .. GetTitleName(334)` (`:322`), Undercity's map 90 on Retail and 998 on Classic (`DataAddons/Shared/01_Vanilla/CategoryData.lua:37`), a " (Legacy)" suffix on Retail only (`DataAddons/Shared/CategoryData.lua:518-568`, `DataAddons/Shared/CategoryData_PvP.lua:317`, `DataAddons/Shared/01_Vanilla/CategoryData.lua:589`, `DataAddons/Shared/03_WrathOfTheLichKing/CategoryData.lua:494,566`). Classic attaches "Ta's Pet Collection" last in Specials through `KrowiAF.NewInjection(971)` because Retail registers most of its ids (`DataAddons/Classic/CategoryData_Specials.lua:5-29`). Declared ids that event rows bind to: e.g. 2571 Curse Surges (`DataAddons/Retail/12_Midnight/CategoryData.lua:897`), 885 Lunar Festival (`DataAddons/Shared/CategoryData_Events.lua:31`).
- **See also:** ROOT-121

### BULK-006 addon.Data.CategoryData.Shared.CT (category title table)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/CategoryData.lua:6-110`
- **Clients:** Retail, Classic
- **Shape:** flat map from a code name to a localized title, read at file load.
  ```
  { Character = addon.L["Characters"], PvP = addon.L["Player vs. Player"], ..., Legacy = " (" .. addon.L["Legacy"] .. ")",
    Midnight = addon.L["Midnight"] }   -- 92 keys: zone sub-containers, battlegrounds, professions, events, expansions
  ```
- **Default:** as written at `DataAddons/Shared/CategoryData.lua:6-110`
- **Lifetime:** static
- **Writers:** `DataAddons/Shared/CategoryData.lua:6`
- **Readers:** the category files through `local CT = shared.CT` (e.g. `DataAddons/Shared/01_Vanilla/CategoryData.lua:3`); `Api/CategoryDataBuilder.lua:4-8` (lazy proxy); `DataAddons/Shared/TabData.lua:5,37`
- **Flags:** none
- **Notes:** `CT.Legacy` is a suffix, not a title. Expansion titles come from Blizzard's `EXPANSION_NAMEn` through `Localization/Shared.lua:98-109`.

### BULK-007 shared.GetShadowlandsMythicPlus / GetDragonflightMythicPlus / GetTheWarWithinMythicPlus / GetMidnightMythicPlus
- **Category:** STATIC
- **Location:** `DataAddons/Shared/CategoryData.lua:652-705`, `:707-774`, `:776-862`, `:864-944`
- **Clients:** defined on Retail and Classic; called only from Retail expansion files and the Shared Specials tree
- **Shape:** each function returns a detached `KrowiAF.NewCategory(name)` node with one child per keystone season ("Season n", `:Merge()` on most), the War Within and Midnight seasons with a "KeystoneResilience" child (`:840-860`, `:884-904`).
- **Default:** none
- **Lifetime:** static (a new subtree per call)
- **Writers:** `DataAddons/Shared/CategoryData.lua:652,707,776,864`
- **Readers:** `DataAddons/Retail/09_Shadowlands/CategoryData.lua:240`, `DataAddons/Retail/10_Dragonflight/CategoryData.lua:584`, `DataAddons/Retail/11_TheWarWithin/CategoryData.lua:516`, `DataAddons/Retail/12_Midnight/CategoryData.lua:429` (each expansion's Dungeons > Mythic+), `DataAddons/Shared/CategoryData_Specials.lua:659-662`
- **Flags:** DUPLICATE (each season list exists as two category subtrees: under the expansion's Dungeons, `DataAddons/Retail/09_Shadowlands/CategoryData.lua:240`, and under Specials, `DataAddons/Shared/CategoryData_Specials.lua:659`)
- **Notes:** the Specials tree is Shared, so on Classic the four calls build subtrees whose Retail-only ids are all dropped as unregistered. The comments `-- 1567,` etc. (`:654,660,675,692`) are leftover old category ids.

### BULK-008 KrowiAF.ZoneData (achievements per map)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/ZoneData.lua:31-98`, `DataAddons/Shared/0{1..5}_*/ZoneData.lua`, `DataAddons/Retail/{06..12}_*/ZoneData.lua`, `DataAddons/Classic/01_Vanilla/ZoneData.lua:1-7`; registry `Api/ZoneDataApi.lua:3`
- **Clients:** Shared on both; Retail files Retail only; `VanillaClassic` Classic only
- **Shape:** one group per key from `KrowiAF.NewZoneData(key)`; each `:Zone(mapIds, ids, ids10?, ids25?)` appends a task (`Api/ZoneDataBuilder.lua:4-18`). Id lists may nest other lists (shared lists, BULK-009), flattened at load (`Api/ZoneDataApi.lua:5-22`).
  ```
  KrowiAF.ZoneData["CrossExpansion"] = {                 -- example DataAddons/Shared/ZoneData.lua:31-98
    { KrowiAF.AddZoneData,
      mapIds: number | {number,...},                     -- uiMapIds; {500, 503} at :33
      ids: {achievementId | {achievementId,...}, ...}?,  -- nil allowed (DataAddons/Shared/03_WrathOfTheLichKing/ZoneData.lua:36)
      ids10: {...}?, ids25: {...}? }                     -- 10/25-player raid lists, Wrath raids only
  }
  addon.Data.Maps[uiMapId] = { Achievements: {achievementObject...}?, Achievements10: {...}?, Achievements25: {...}? }
  ```
- **Default:** `{}` at `Api/ZoneDataApi.lua:3`
- **Lifetime:** static; becomes `addon.Data.Maps` at `PLAYER_LOGIN` (`Data/Data.lua:118-125`, `Api/ZoneDataApi.lua:24-49`)
- **Writers:** the ZoneData.lua files
- **Readers:** `Data.RegisterZoneDataTasks` (`Data/Data.lua:118-125`); `addon.Data.Maps` by `addon.GetAchievementsInZone` (`Globals.lua:29-41`), called from `Data/Data.lua:233`
- **Flags:** none
- **Notes:**
  ```
  group               file                                         rows  mapIds  ids  ids10 ids25 nested
  CrossExpansion      Shared/ZoneData.lua                             1      2     64     0     0     0
  Vanilla             Shared/01_Vanilla/ZoneData.lua                 69    146   1542     0     0    37
  TheBurningCrusade   Shared/02_TheBurningCrusade/ZoneData.lua       41     76    604     0     0    12
  WrathOfTheLichKing  Shared/03_WrathOfTheLichKing/ZoneData.lua      38     69    623   152   153    11
  Cataclysm           Shared/04_Cataclysm/ZoneData.lua               34     64    682     0     0    10
  MistsOfPandaria     Shared/05_MistsOfPandaria/ZoneData.lua         44    113   1394     0     0    10
  WarlordsOfDaenor    Retail/06_WarlordsOfDaenor/ZoneData.lua        21     72    500     0     0     2
  Legion              Retail/07_Legion/ZoneData.lua                  40    173   1074     0     0    13
  BattleForAzeroth    Retail/08_BattleForAzeroth/ZoneData.lua        30     99    995     0     0     0
  Shadowlands         Retail/09_Shadowlands/ZoneData.lua             28    204    906     0     0     0
  Dragonflight        Retail/10_Dragonflight/ZoneData.lua            22     82   1092     0     0     0
  TheWarWithin        Retail/11_TheWarWithin/ZoneData.lua            41     92   2384     0     0    45
  Midnight            Retail/12_Midnight/ZoneData.lua                44    108   1511     0     0    29
  VanillaClassic      Classic/01_Vanilla/ZoneData.lua                 1      6      2     0     0     0
  Retail: 13 groups, 453 rows, 1300 map ids, 13676 refs -> 1296 maps (27 with 10/25 lists)
  Classic: 7 groups, 228 rows, 476 map ids, 5216 refs -> 470 maps (27 with 10/25 lists)
  ```
  No map lists the same achievement twice after flattening (0 on both clients). Unregistered ids are dropped with a report: Retail 115 reports from the Shared groups, Classic 1886 (mostly Retail-only ids in Shared groups). `VanillaClassic` keeps Upper Blackrock Spire on the Blackrock Spire maps 250-255, where Retail moved it to 616-618 (`DataAddons/Classic/01_Vanilla/ZoneData.lua:3`).
- **See also:** ROOT-157

### BULK-009 addon.Data.ZoneData.Shared lists (OldWorldPetAchievements, CrossExpansionDelves, GenericBattleground)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/ZoneData.lua:6-12`, `:14-29`, `:100-104`
- **Clients:** Retail, Classic
- **Shape:** plain id lists embedded in zone rows.
  ```
  OldWorldPetAchievements = {6558, 6559, 6560, 6611, 6590}   -- 5 pet-battle achievements
  CrossExpansionDelves    = {40436, ..., 41105}               -- 14 delve achievements
  GenericBattleground     = {227, 229, 231}
  ```
- **Default:** as written
- **Lifetime:** static
- **Writers:** `DataAddons/Shared/ZoneData.lua:6,14,100`
- **Readers:** zone rows, e.g. `DataAddons/Shared/01_Vanilla/ZoneData.lua:17,152`, `DataAddons/Retail/11_TheWarWithin/ZoneData.lua:5`, `DataAddons/Retail/12_Midnight/ZoneData.lua:5,336` (OldWorldPetAchievements 54 uses, GenericBattleground 18, CrossExpansionDelves 2)
- **Flags:** none
- **Notes:** `GenericBattleground` is defined at `:100`, after the `CrossExpansion` group (`:31-98`) in the same file, but all users are later files.

### BULK-010 KrowiAF.EventData (event reminder rows)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/0{1..4}_*/EventData.lua`, `DataAddons/Retail/{06..12}_*/EventData.lua`; registry `Api/EventDataApi.lua:18`
- **Clients:** `_S` keys on both; the rest Retail only
- **Shape:** positional rows; `DataAddons/Loaders/EventData.lua:3-9` prepends `KrowiAF.AddEventData` at file load.
  ```
  KrowiAF.EventData["Vanilla_S"] = {                  -- example DataAddons/Shared/01_Vanilla/EventData.lua:6-13
    { eventIds: number | {number,...},                -- [1] calendar event / area POI / widget ids; 141
      eventType: KrowiAF.Enum.EventType,              -- [2] Calendar=1, Widget=2, World=3 (Api/EventDataApi.lua:4-8)
      categoryId: number,                             -- [3] declared category id the reminder opens; 917
      icon: number,                                   -- [4] file id; 236705
      eventName: string | {string, string},           -- [5] a pair is joined "a: b" by AddEventData, the second used by the options
      eventGroup: string,                             -- [6] addon.L["Holidays"]
      groupOrder: number,                             -- [7] 1
      expansionId: number?,                           -- [8] options grouping
      hideByDefault: boolean?,                        -- [9]
      mapId: number | false?,                         -- [10] false keeps the row hole-free (DataAddons/Retail/12_Midnight/EventData.lua:22)
      source: KrowiAF.Enum.EventSource?,              -- [11] Scheduler=1, FixedSchedule=2 (Api/EventDataApi.lua:13-16)
      place: { MapId, X, Y, BossVignettes: {vignetteId...}? }? }  -- [12] timeline map pin (DataAddons/Retail/12_Midnight/EventData.lua:24)
  }
  ```
  Positions 6-9 are consumed only by the options (`Features/EventReminders/EventOptions.lua:137-160`); `KrowiAF.AddEventData` ignores them (`Api/EventDataApi.lua:23-41`). `place.BossVignettes` is not in the API comment (`Api/EventDataApi.lua:21-22`); it is read by `Features/EventReminders/Timeline/Timeline.lua:314,554,565,859`.
- **Default:** `{}` at `Api/EventDataApi.lua:18`
- **Lifetime:** static; becomes `addon.Data.Events[eventType][eventId]` at `PLAYER_LOGIN` (`Data/Data.lua:73-80`, `Objects/Event.lua:16-28`)
- **Writers:** the EventData.lua files; `DataAddons/Loaders/EventData.lua:3-9`
- **Readers:** `Data.RegisterEventDataTasks` (`Data/Data.lua:73-80`); `KrowiAF.InjectEventDataDynamicOptions` (`Features/EventReminders/EventOptions.lua:121-127`)
- **Flags:** none
- **Notes:**
  ```
  key                    file                                     rows  event ids
  Vanilla_S              Shared/01_Vanilla/EventData.lua             7     7
  TheBurningCrusade_S    Shared/02_TheBurningCrusade/EventData.lua   2     2
  WrathOfTheLichKing_S   Shared/03_WrathOfTheLichKing/EventData.lua  2     2
  Cataclysm_S            Shared/04_Cataclysm/EventData.lua           1     2
  WarlordsOfDaenor       Retail/06_WarlordsOfDaenor/EventData.lua    1    26
  Legion                 Retail/07_Legion/EventData.lua              1     1
  BattleForAzeroth       Retail/08_BattleForAzeroth/EventData.lua   12    12
  Shadowlands            Retail/09_Shadowlands/EventData.lua         4     4
  Dragonflight           Retail/10_Dragonflight/EventData.lua       67    79
  TheWarWithin           Retail/11_TheWarWithin/EventData.lua        7    13
  Midnight               Retail/12_Midnight/EventData.lua            6    10
  Retail: 110 rows, 158 event ids -> Calendar 68, Widget 4, World 86 events; rows by type Calendar 24, Widget 4, World 82;
    positions filled 1-7: 110, 8: 86, 9: 85, 10: 85, 11: 20 (Scheduler 5, FixedSchedule 15), 12: 5
  Classic: 12 rows (Shared only), 13 Calendar events; positions 8-12 never filled
  ```
  No row has a nil hole (inv3.lua). Every id of a multi-id row becomes its own Event object sharing the same linked id list. Five Midnight rows are built by a local helper `CurseSurge` (`DataAddons/Retail/12_Midnight/EventData.lua:12-26,37-41`). A category id no category file declares is reported (`Api/EventDataApi.lua:31-34`); none was reported.
- **See also:** ROOT-135

### BULK-011 KrowiAF.EventSchedules (fixed event schedules)
- **Category:** STATIC
- **Location:** `DataAddons/Retail/07_Legion/EventSchedules.lua:8-17`, `DataAddons/Retail/08_BattleForAzeroth/EventSchedules.lua:7,19,26`, `DataAddons/Retail/09_Shadowlands/EventSchedules.lua:7-16`, `DataAddons/Retail/10_Dragonflight/EventSchedules.lua:9,21,31,41,50,57,64,71,79`, `DataAddons/Retail/11_TheWarWithin/EventSchedules.lua:8-16`; registry `Api/EventDataApi.lua:19`
- **Clients:** Retail only
- **Shape:** one table per event family, keyed by family name.
  ```
  KrowiAF.EventSchedules["LegionAssaults"] = {     -- example DataAddons/Retail/07_Legion/EventSchedules.lua:8-17
    Name: string,                                  -- debug output only
    Interval: number?,                             -- cycle length in seconds; or
    Reset: "Weekly" | "HalfWeekly"?,               -- cycle tied to the weekly reset
    Window: {from, to}?,                           -- seconds from the cycle start, for every Rotation id
    Windows: { [eventId] = {from, to} }?,
    Rotation: {eventId, ...}?,                     -- one step per cycle
    Variants: {poiId, ...}?,                       -- watched POIs
    Anchors: { [region] = unixTime }?,             -- GetCurrentRegion(): 1 US, 2 KR/TW, 3 EU, 5 CN
    Anchor: unixTime?,                             -- for regions Anchors does not name
    RotationAnchors: { [region] = unixTime }?,
    Requires: questId?,                            -- CovenantAssaults: 64556
    Fixed: true?,                                  -- run on this schedule (Features/EventReminders/Data/EventSchedules.lua:37); without it the family is only watched
    Observe: true?,                                -- the watcher reads the POIs of Rotation/Variants/Windows to learn starts (Features/EventReminders/Data/EventObserver.lua:63-69,276)
    MapId: number?,                                -- map of the watched POIs when no event row gives one (EventObserver.lua:59)
    ByInfo: true?                                  -- debug mode only: a POI without a timer counts as up when its POI info exists (EventObserver.lua:215-216)
  }
  ```
  Field use over the 15 families: Name 15, Observe 12, Window 11, Interval 10, Variants 9, Fixed 7, Reset 5, Windows 5, Anchor 4, Anchors 3, ByInfo 2, Rotation 2, MapId 1, Requires 1, RotationAnchors 1.
- **Default:** `{}` at `Api/EventDataApi.lua:19`
- **Lifetime:** static; the readers write `family.Key` and `family.Definition` onto these tables at runtime (`Features/EventReminders/Data/EventSchedules.lua:36,79`)
- **Writers:** the EventSchedules.lua files
- **Readers:** `Features/EventReminders/Data/EventSchedules.lua:30-47,84-86`, `Features/EventReminders/Data/EventObserver.lua:61,131-145,232,274,287`
- **Flags:** none
- **Notes:** families: LegionAssaults, FactionAssaults, NzothMajorAssaults, NzothMinorAssaults, CovenantAssaults, SiegeOnDragonbaneKeep, TimeRift, Superbloom, BigDig, GrandHunts, ResearchersUnderFire, Dreamsurges, FyrakkAssaults, PrimalStorms, TheaterTroupe. Families without `Fixed` are only watched. Not processed by the task groups; read directly.
- **See also:** ROOT-136

### BULK-012 KrowiAF.TooltipData (criteria on unit, item and spell tooltips)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/0{3..5}_*/TooltipData.lua`, `DataAddons/Retail/{06..11}_*/TooltipData.lua`; `DataAddons/Retail/12_Midnight/TooltipData.lua:5-6` (empty, not loaded); registry `Api/TooltipDataApi.lua:3`
- **Clients:** Shared on both; Retail files Retail only; the Midnight file is commented out of `DataAddons/Retail/12_Midnight/Files.xml:8`
- **Shape:** rows `{achievementIds, properties?, criteria}`; `DataAddons/Loaders/TooltipData.lua:3-9` prepends `KrowiAF.AddTooltipData`. When the second value is not a table it is the object type; when only two values are given they are the criteria (`Api/TooltipDataApi.lua:37-58`).
  ```
  { achievementIds: number | {number,...},                 -- 1206 (DataAddons/Shared/03_WrathOfTheLichKing/TooltipData.lua:7)
    properties: Enum.TooltipDataType | {ObjectType?, Faction?}?,   -- type.Unit at :7; {Faction = PLAYER_FACTION_GROUP.Alliance} (DataAddons/Retail/08_BattleForAzeroth/TooltipData.lua:70-72)
    criteria: { { criteriaIndex: number,                   -- [1]
                  objectIds: number | {number,...},        -- [2] npc / item / spell ids
                  objectType: Enum.TooltipDataType?,       -- [3] overrides properties (DataAddons/Shared/03_WrathOfTheLichKing/TooltipData.lua:43)
                  faction: number? }, ... } }              -- [4] overrides properties
  addon.Data.TooltipData[objectId] = { {ObjectType, AchievementId, CriteriaIndex, Faction}, ... }
  ```
- **Default:** `{}` at `Api/TooltipDataApi.lua:3`
- **Lifetime:** static; becomes `addon.Data.TooltipData` at `PLAYER_LOGIN` (`Data/Data.lua:91-98`, `Api/TooltipDataApi.lua:5-26`)
- **Writers:** the TooltipData.lua files; `DataAddons/Loaders/TooltipData.lua`
- **Readers:** `Data.RegisterTooltipDataTasks` (`Data/Data.lua:91-98`); `addon.Data.TooltipData` by `Data/TooltipData.lua:88,120,152`, whose hooks are installed only by `tooltipData.Load` (`Data/TooltipData.lua:221`), and that call is commented out (`Krowi_AchievementFilter.lua:48`)
- **Flags:** UNCLEAR (the table is built at every login, 1842 objects on Retail, but nothing reads it while `addon.TooltipData.Load()` is disabled, `Krowi_AchievementFilter.lua:48`; Hypothesis: kept for when the #300 taint investigation re-enables it)
- **Notes:**
  ```
  key                 file                                     rows  achIds  criteria  objectIds  rows without properties
  WrathOfTheLichKing  Shared/03_WrathOfTheLichKing/TooltipData     7      7       202       415      3
  Cataclysm           Shared/04_Cataclysm/TooltipData              4      5       165       231      3
  MistsOfPandaria     Shared/05_MistsOfPandaria/TooltipData       22     24       646       675      6
  WarlordsOfDaenor    Retail/06_WarlordsOfDaenor/TooltipData       4      4       133       171      3
  Legion              Retail/07_Legion/TooltipData                 3      3       109       214      2
  BattleForAzeroth    Retail/08_BattleForAzeroth/TooltipData       8      8       160       234      2
  Shadowlands         Retail/09_Shadowlands/TooltipData            5      5        77       117      0
  Dragonflight        Retail/10_Dragonflight/TooltipData          28    114       284       284      0
  TheWarWithin        Retail/11_TheWarWithin/TooltipData           9     50        99        99      0
  Retail: 1842 object ids, 3515 tooltip lines; Classic: 992 object ids, 1521 lines
  ```
  `addon.Data.TooltipData` holds the object ids and also the key `Shared` (the empty namespace table from `DataAddons/Shared/TooltipData.lua:2-3`), so a raw key count is one too high. Item, unit and spell ids share one table and are told apart by `ObjectType` at read time (`Data/TooltipData.lua:94,126,158`). The row-level `Faction` uses `PLAYER_FACTION_GROUP` (Alliance 1, Horde 0), not `KrowiAF.Enum.Faction` (Alliance 1, Horde 2), consistently with its reader (`Data/TooltipData.lua:12-14`). Ids of unregistered achievements are stored anyway (`Api/TooltipDataApi.lua:19-21`).
- **See also:** ROOT-153

### BULK-013 KrowiAF.PetBattleLinkData (Xu-Fu pet battle guide links)
- **Category:** STATIC
- **Location:** `DataAddons/Shared/05_MistsOfPandaria/PetBattleLinkData.lua:5-72`, `DataAddons/Retail/{06..11}_*/PetBattleLinkData.lua`; `DataAddons/Retail/12_Midnight/PetBattleLinkData.lua:5-6` (empty, not loaded); registry `Api/PetBattleLinkDataApi.lua:3`
- **Clients:** Shared on both; Retail files Retail only; Midnight commented out of `DataAddons/Retail/12_Midnight/Files.xml:7`
- **Shape:** rows; `DataAddons/Loaders/PetBattleLinkData.lua:3-9` prepends `KrowiAF.AddPetBattleLinkData`.
  ```
  { achievementIds: number | {number,...},        -- 6606 (DataAddons/Shared/05_MistsOfPandaria/PetBattleLinkData.lua:7)
    link: string,                                 -- sec .. "3" -> "https://www.wow-petguide.com/Section/3"
    criteria: { {criteriaIndex: number, link: string, children?: {{link, text}, ...}}   -- :10
              | {link: string, text: string} }? }  -- unnumbered entry with its own text, :27
  addon.Data.PetBattleLinkData[achievementId] = { Link, Criteria = { {CriteriaIndex, Link, Children?} | {Text, Link} } }
  ```
- **Default:** `{}` at `Api/PetBattleLinkDataApi.lua:3`
- **Lifetime:** static; becomes `addon.Data.PetBattleLinkData` at `PLAYER_LOGIN` (`Data/Data.lua:82-89`)
- **Writers:** the PetBattleLinkData.lua files
- **Readers:** `Data.RegisterPetBattleLinkDataTasks`; `addon.Data.PetBattleLinkData` by `Gui/PetBattleLinks/MenuEntry.lua:12,72,94`
- **Flags:** none
- **Notes:**
  ```
  key               file                                          rows  criteria  children
  MistsOfPandaria   Shared/05_MistsOfPandaria/PetBattleLinkData      6       34        0
  WarlordsOfDaenor  Retail/06_WarlordsOfDaenor/PetBattleLinkData     3       65        0
  Legion            Retail/07_Legion/PetBattleLinkData              24      403        2
  BattleForAzeroth  Retail/08_BattleForAzeroth/PetBattleLinkData     15      246        0
  Shadowlands       Retail/09_Shadowlands/PetBattleLinkData         13      146        0
  Dragonflight      Retail/10_Dragonflight/PetBattleLinkData        26      164        0
  TheWarWithin      Retail/11_TheWarWithin/PetBattleLinkData        23      108        0
  Retail: 7 keys, 110 rows (one achievement each), 1166 criteria; Classic: 1 key, 6 rows, 34 criteria
  ```
  `addon.Data.PetBattleLinkData` also holds the key `Shared` with the URL bases (BULK-014). `Gui/PetBattleLinks/MenuEntry.lua:94` reads `.Text` on the per-achievement record, a field `AddPetBattleLinkData` never sets (`Api/PetBattleLinkDataApi.lua:37-40`), so the menu always falls back to "Xu-Fu's Pet Guides" (`Gui/PetBattleLinks/MenuEntry.lua:81`). A link for an unregistered achievement is kept (`Api/PetBattleLinkDataApi.lua:34-36`).
- **See also:** ROOT-138

### BULK-014 addon.Data.PetBattleLinkData.Shared URL bases
- **Category:** STATIC
- **Location:** `DataAddons/Shared/PetBattleLinkData.lua:6-8`
- **Clients:** Retail, Classic
- **Shape:** `Link = "https://www.wow-petguide.com/"`, `Encounter = Link .. "Encounter/"`, `Section = Link .. "Section/"`
- **Default:** as written
- **Lifetime:** static
- **Writers:** `DataAddons/Shared/PetBattleLinkData.lua:6-8`
- **Readers:** every PetBattleLinkData file through `local sec, enc = shared.Section, shared.Encounter` (e.g. `DataAddons/Shared/05_MistsOfPandaria/PetBattleLinkData.lua:3`)
- **Flags:** none
- **Notes:** shares its parent table with the per-achievement records (BULK-013).

### BULK-015 KrowiAF.TransmogSetData
- **Category:** STATIC
- **Location:** `DataAddons/Retail/{07..11}_*/TransmogSetData.lua`; `DataAddons/Retail/12_Midnight/TransmogSetData.lua:4-5` (empty, not loaded); registry `Api/TransmogSetDataApi.lua:3`
- **Clients:** Retail only (`DataAddons/Shared/TransmogSetData.lua` holds no rows); the Midnight file is commented out of `DataAddons/Retail/12_Midnight/Files.xml:9`
- **Shape:**
  ```
  { achievementId: number,              -- 11628 (DataAddons/Retail/07_Legion/TransmogSetData.lua:6)
    transmogSetIds: {setId, ...} }      -- :8-19, grouped 4 per set in comments (LFR, Normal, Heroic, Mythic)
  achievement.TransmogSetIds = transmogSetIds   (Api/TransmogSetDataApi.lua:5-11)
  ```
- **Default:** `{}` at `Api/TransmogSetDataApi.lua:3`
- **Lifetime:** static; attached to the achievement objects at `PLAYER_LOGIN` (`Data/Data.lua:100-107`)
- **Writers:** the TransmogSetData.lua files
- **Readers:** `Data.RegisterTransmogSetDataTasks`; `achievement.TransmogSetIds` by `Gui/AchievementTooltip/Objectives.lua:7`, `Gui/AchievementTooltip/TransmogObjectives.lua:30,40`
- **Flags:** none
- **Notes:** Legion 45 rows / 1319 set ids, BattleForAzeroth 8 / 164, Shadowlands 6 / 132, Dragonflight 6 / 246, TheWarWithin 6 / 246; 71 achievements get sets.
- **See also:** ROOT-155

### BULK-016 KrowiAF.CustomCriteriaData
- **Category:** STATIC
- **Location:** `DataAddons/Retail/07_Legion/CustomCriteriaData.lua:4-36`, `DataAddons/Retail/09_Shadowlands/CustomCriteriaData.lua`, `DataAddons/Retail/10_Dragonflight/CustomCriteriaData.lua:4-15`, `DataAddons/Retail/11_TheWarWithin/CustomCriteriaData.lua`, `DataAddons/Retail/12_Midnight/CustomCriteriaData.lua:4-17`; registry `Api/CustomCriteriaApi.lua:3`
- **Clients:** Retail only
- **Shape:**
  ```
  { achievementId: number,                    -- 12076 (DataAddons/Retail/07_Legion/CustomCriteriaData.lua:17)
    { NumCriteria: number?,                   -- falls back to the game's count (Objects/Achievement.lua:327)
      QuantityFunc: function -> number?,      -- e.g. faction standing, currency quantity
      ReqQuantity: number?,                   -- 42000
      CompletedFunc: function -> boolean?,    -- supported (Objects/Achievement.lua:340), used by no row
      ReturnFunc: function(index) -> criteria info?  -- replaces the whole criteria tuple (:9-13) } }
  ```
- **Default:** `{}` at `Api/CustomCriteriaApi.lua:3`
- **Lifetime:** static; becomes `achievement.GetCustomCriteria` at `PLAYER_LOGIN` (`Data/Data.lua:51-58`, `Objects/Achievement.lua:325-352`)
- **Writers:** the CustomCriteriaData.lua files
- **Readers:** `Data.RegisterCustomCriteriaDataTasks`; `GetCustomCriteria` by the tooltip pre-call `Api/CustomCriteriaApi.lua:72-98` and other slices
- **Flags:** none
- **Notes:** 19 rows (Legion 3, Shadowlands 4, Dragonflight 1, TheWarWithin 10, Midnight 1); field use NumCriteria 19, QuantityFunc 17, ReqQuantity 17, ReturnFunc 2. The rows hold functions that call game APIs (`C_Reputation`, `C_CurrencyInfo`, `C_GossipInfo`) when a tooltip is drawn; ReqQuantity 8400 for Captain Tokka's Crew is hand-summed because no API exposes it (`DataAddons/Retail/12_Midnight/CustomCriteriaData.lua:14`).
- **See also:** ROOT-130

### BULK-017 KrowiAF.GuideData (achievement guides)
- **Category:** STATIC
- **Location:** `DataAddons/Retail/07_Legion/GuideData.lua:10-62`; registry `Api/GuideDataApi.lua:3`
- **Clients:** Retail only (`DataAddons/Retail/07_Legion/Files.xml:8`)
- **Shape:** `KrowiAF.Guide(id)` builder results `{KrowiAF.AddGuideData, id, steps}` (`Api/GuideDataBuilder.lua:59-61`); no loader, the function is set by the builder.
  ```
  steps = {
    {Type = "Travel", SpellId, AreaId?},
    {Type = "Npc", NpcId, Name (English), MapId?, X?, Y?},
    {Type = "Poi", PoiId, MapId, X, Y, Faction?},     -- :Faction() applies to the step before it
    {Type = "Area", AreaId, MapId, X, Y},
    {Type = "Criteria", Operator = "Any"?},
    {Type = "Tip", Text}                              -- builder supports it, no data uses it
  }  -- example DataAddons/Retail/07_Legion/GuideData.lua:11-14; coordinates in percent on the uiMap
  ```
- **Default:** `{}` at `Api/GuideDataApi.lua:3`
- **Lifetime:** static; becomes `achievement.Guide` at `PLAYER_LOGIN` (`Data/Data.lua:109-116`, `Api/GuideDataApi.lua:5-13`)
- **Writers:** `DataAddons/Retail/07_Legion/GuideData.lua`
- **Readers:** `Data.RegisterGuideDataTasks`; `achievement.Guide` by `Gui/Guide/Guide.lua:19,299`, `Gui/Guide/Content.lua:214`, `Gui/Guide/MenuEntry.lua:12`, `Gui/AchievementTooltip/Guide.lua:6`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:197`; NPC names requested at the end of the load (`Data/Data.lua:169-171`)
- **Flags:** none
- **Notes:** 12 guides (the Legendary Research achievements 60962-60973), 39 steps: Npc 12, Criteria 12, Poi 8 (4 with Faction), Travel 4, Area 3. A second guide for one achievement asserts (`Api/GuideDataApi.lua:11`).
- **See also:** ROOT-137

### BULK-018 KrowiAF.TabData.Base
- **Category:** STATIC
- **Location:** `DataAddons/Shared/TabData.lua:8-49`
- **Clients:** Retail, Classic
- **Shape:** five positional tab descriptors.
  ```
  { addonName,                         -- "Krowi_AchievementFilter"
    addonDisplayName,                  -- addon.Metadata.Title
    tabName: string,                   -- "Achievements" | "Expansions" | "Events" | "PvP" | "Specials"
    tabDisplayName: string,            -- addon.L[...] (PvP: CT.PvP)
    bindingName: string,               -- "KrowiAF_OPEN_TAB_<tabName>"
    showByDefault: boolean }           -- true for all five
  ```
- **Default:** as written
- **Lifetime:** static; `IsRegistered` and `IsLoaded` are added to each descriptor at runtime (`Api/TabDataApi.lua:179,208`)
- **Writers:** `DataAddons/Shared/TabData.lua:8`
- **Readers:** `KrowiAF.InjectTabDataDynamicOptions` (`Api/TabDataApi.lua:12-21`), `KrowiAF.LoadTabs` (`Api/TabDataApi.lua:184-196`); called at `Krowi_AchievementFilter.lua:27,32`
- **Flags:** none
- **Notes:** `Base` is itself a key of `KrowiAF.TabData`, so the plugin loop (`Api/TabDataApi.lua:17,191`) visits it a second time; the `IsRegistered`/`IsLoaded` guards make that a no-op. `DataAddons/Loaders/TabData.lua` is entirely commented out. The binding names and the Blizzard tabs (`Api/TabDataApi.lua:7-9`) are other slices' objects.
- **See also:** ROOT-143

### BULK-019 addon.Data.<Kind>Data.Shared namespace stubs
- **Category:** STATIC
- **Location:** `DataAddons/Shared/AchievementData.lua:2-3`, `DataAddons/Shared/BuildVersionData.lua:2-4`, `DataAddons/Shared/CustomCriteriaData.lua:2-4`, `DataAddons/Shared/EventData.lua:2-4`, `DataAddons/Shared/TabData.lua:2-4`, `DataAddons/Shared/TooltipData.lua:2-4`, `DataAddons/Shared/TransmogSetData.lua:2-4`
- **Clients:** Retail, Classic
- **Shape:** `addon.Data.<Kind> = { Shared = {} }`, the inner table empty
- **Default:** `{}`
- **Lifetime:** static
- **Writers:** the files listed
- **Readers:** bound to a `local shared` that is never indexed, in the stub files themselves and in 32 data files (e.g. `DataAddons/Retail/12_Midnight/CustomCriteriaData.lua:2`); no reader
- **Flags:** UNCLEAR (Hypothesis: placeholders for shared helpers, as `CategoryData.Shared.CT` and the `ZoneData.Shared` lists are; these seven hold nothing)
- **Notes:** `DataAddons/Shared/TooltipData.lua:2` replaces the `addon.Data.TooltipData` table that `Data/TooltipData.lua:4` created earlier in the load order, and the pipeline then stores object ids in it next to `Shared`; `addon.Data.PetBattleLinkData` mixes the same way (BULK-013).

### BULK-020 KAF locale table addon.L (Localization/<locale>.lua)
- **Category:** STATIC
- **Location:** `Localization/Files.xml:1-36`, `Localization/enUS.lua`, `Localization/{deDE,esES,esMX,frFR,itIT,koKR,ptBR,ruRU,zhCN,zhTW}.lua`, final table `Localization/Shared.lua:197`
- **Clients:** Retail, Classic
- **Shape:** AceLocale-3.0 table (`Libs/Krowi_Util/Libs/AceLocale-3.0.lua`) created by `addon.Localization` from `KROWI_LIBMAN:NewAddon(..., {InitLocalization = true, SilentLocalization = true})` (`Libs/Libs.lua:3-9`, `Libs/Krowi_Util/LocalizationHelper.lua:36-51`); the AceLocale application key is the addon table itself, since `addon.Name` is not set (`Libs/Krowi_Util/LocalizationHelper.lua:38`).
  ```
  addon.L = { [englishKey: string] = translated string }   -- `= true` in a file stores the key itself (AceLocale-3.0.lua:50,65)
  file layout: code (lines 1-5/6), the comment "...SOURCETOKEN - AUTOGENTOKEN" (Localization/enUS.lua:6, others :7),
               "-- [[ Exported at 2026-12-04 14-32-57 ]] --", then one L["key"] = value per line
  ```
  Locale choice: AceLocale reads `GetLocale()` once (enGB counts as enUS) or `GAME_LOCALE` (`AceLocale-3.0.lua:15-18,92`); enUS is the default and always registers; a file whose locale is not the client's returns at `if not L then return end` (`Localization/deDE.lua:3`). Missing keys fall back to the enUS value; a key in no file returns the key itself, silently (`AceLocale-3.0.lua:33-38`). `KrowiAF.PluginsApi:LoadPluginLocalization(L)` runs in each base file (`Localization/enUS.lua:4`, `Api/PluginsApi.lua:23-29`).
- **Default:** none
- **Lifetime:** static (built at addon load)
- **Writers:** the locale files; `Localization/Shared.lua` (BULK-023)
- **Readers:** the whole addon (1257 distinct literal keys read through `addon.L` or `local L = addon.L`)
- **Flags:** UNCLEAR (263 defined keys have no literal use; part is read dynamically, the rest looks dead; Hypothesis: leftovers of removed features such as the old Dragonflight event reminders and dragon-race lists); DUPLICATE (12 keys also in Krowi_Util's table, `Libs/Krowi_Util/Localization/enUS.lua`: Credits, Deselect All, Donations, Left click, Loaded, Loaded Desc, Localizations, Minimap, Plugins, Right click, Select All, Special thanks; 2 in Krowi_Options: None, Search; 1 in Krowi_PopupDialog: Close)
- **Notes:** counts by script (loc.lua executes each file against a recording table):
  ```
  locale  keys   missing vs enUS  `= true`  exported
  enUS    1305        -             831     2026-12-04 14-32-57
  deDE    1305        0              86     same
  frFR    1305        0              59
  ruRU    1305        0              35
  zhCN    1305        0              14
  zhTW    1300        5              13     missing: Collections Achievement Window, Collections Achievement Window Desc, Curse of Ula'tek, Export to CSV Desc, Vaults of Atal'Utek
  ptBR    1257       48              41     e.g. Bur's Mount Collection, Central Circuit, Collections Achievement Window, Curse of Ula'tek, Dragon Racing, Drops, Enable Desc, Error Tabs Order, Experimental, Export to CSV Desc, FixTabs, Gathering, Going away with, Grand Hunts: Ohn'ahran Plains, Grand Hunts: Thaldraszus, Grand Hunts: The Azure Span, Grand Hunts: The Waking Shore, Highmountain
  koKR    1203      102               8     e.g. Academy Ascent, Central Circuit, Collections Achievement Window Desc, Curse of Ula'tek, Emberflow Flight, Emerald Garden Ascent, Enable Desc, Error Tabs Order, Experimental, Export to CSV Desc, Fated Raids: Castle Nathria (and its CN/EU/US variants), Fated Raids: Sanctum of Domination (+3), Fated Raids: Sepulcher of the First Ones
  esES    1166      139               7     e.g. Academy Ascent, Aki the Chosen, Apex Canopy River Run, Archive Ambit, Assault on Azsuna, Assault on Highmountain, Assault on Stormheim, Assault on Val'sharah, Assault: Amathet, Assault: Aqir, Assault: Mantid, Assault: Mogu, Assault: N'Zoth (Uldum), Assault: N'Zoth (Vale of Eternal Blossoms), Awakening the Machine, Azsuna, Broken Isles Cup, Bur's Mount Collection, Cataclysm (pre-patch), Caverns Criss-Cross
  esMX    1166      139               7     same list as esES
  itIT    1166      139               8     same list as esES
  ```
  Since 19ea0037 every locale file also has `L["Saved Data Conversion Failed"]` (the chat line of a failed saved-data conversion, read at `Krowi_AchievementFilter.lua:89`), placed right under the export stamp (`Localization/enUS.lua:9`, others `:10`) rather than in sorted order; translated in all eleven, none `= true`.
  No locale has a key enUS lacks, no key is assigned twice in one file, no key sits above the marker, and the only non-string value is `true`. Code use (receiver-attributed scan of every shipped .lua outside the locale folders and `Api/ApiDocumentation.lua`, which `Api/Files.xml` does not load): one literal key used but defined nowhere, `"after the end of"` (`Data/TemporaryObtainable.lua:255`), which therefore shows in English in every language. The 263 keys with no literal use, per file: `Localization/enUS.lua` 160 (12 reached dynamically: 6 reward type names, 4 guide ternary keys, 2 question keys; 148 remain, e.g. Academy Ascent, Aki the Chosen, Apex Canopy River Run, Archive Ambit, Assault on Azsuna, Assault on Highmountain, Assault on Stormheim, Assault on Val'sharah, Assault: Amathet, Assault: Aqir, Assault: Mantid, Assault: Mogu, Assault: N'Zoth (Uldum), Assault: N'Zoth (Vale of Eternal Blossoms), Awakening the Machine, Azsuna, Bound Silver (read at `Localization/Shared.lua:64`, outside the scan), Broken Isles Cup, Bur's Mount Collection, Cataclysm (pre-patch)); `Localization/enUS.WrathClassic.lua` 62 (all `EJ_GetInstanceInfo<id>`, dynamic); `Localization/enUS.Plugins.lua` 31 (30 plugin skin keys, dynamic; 1 remains: Alert System Overwrite Desc); `Localization/Shared.lua` 10 (5 reward type names; 5 remain: Bindings, Cities, Close, Disabled, Enabled). Dynamic lookups: `L[rewardTypeName]` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:21`, the RewardType names AlliedRace ... WarbandCampsite), `"EJ_GetInstanceInfo" .. id` (`Localization/Shared.lua:20`), the plugin skin keys built as `"ElvUI " .. localizationName .. " Desc"` (`Plugins/ElvUI.lua:611`, `Plugins/EllesmereUI.lua:889`, `Plugins/GW2_UI/GW2_UI.lua:1008`), `L[question]` (`Options/Layout.lua:125`), `L[textKey]` (`Gui/Gui.lua:294`), `L[reason]` (`Gui/Guide/Waypoint.lua:74`), `L[entry.Modifier]` (`Icon.lua:9`), the ternaries at `Gui/Guide/Guide.lua:69,183`.

### BULK-021 KAF Classic-only locale subset (Localization/<locale>.WrathClassic.lua)
- **Category:** STATIC
- **Location:** `Localization/enUS.WrathClassic.lua:1-73` and its 10 siblings
- **Clients:** Classic only: each file returns unless `addon.Util.IsClassicWithAchievements` (`Localization/enUS.WrathClassic.lua:2-4`)
- **Shape:** same AceLocale table as BULK-020, added with `NewDefaultLocale(true)` / `NewLocale(loc, true)`; holds "Completed" and `EJ_GetInstanceInfo<journalId>` names that Classic's journal lacks (read by `addon.GetInstanceInfoName`, `Localization/Shared.lua:11-26`).
- **Default:** none
- **Lifetime:** static
- **Writers:** the 11 files
- **Readers:** `Localization/Shared.lua:20`; addon.L["Completed"] readers
- **Flags:** none
- **Notes:**
  ```
  enUS 64 keys (exported 2026-05-27); deDE, frFR, ruRU, zhCN, zhTW 64; koKR 47 (17 missing: EJ_GetInstanceInfo276-286, 311, 316, 63, 64, 76, 77);
  ptBR 29 (35 missing, EJ_GetInstanceInfo250 ...); esES, esMX, itIT 24 (40 missing, EJ_GetInstanceInfo230 ...); esES/esMX/itIT have no "Exported at" line
  ```
  No key overlaps the base or Plugins files.

### BULK-022 KAF plugin locale subset (Localization/<locale>.Plugins.lua)
- **Category:** STATIC
- **Location:** `Localization/enUS.Plugins.lua:1-90` and its 10 siblings
- **Clients:** Retail, Classic
- **Shape:** same AceLocale table as BULK-020; strings of the plugin pages (ElvUI, GW2_UI, EllesmereUI, Better Wardrobe, Instance Achievement Tracker ...)
- **Default:** none
- **Lifetime:** static
- **Writers:** the 11 files
- **Readers:** `Plugins/*.lua`
- **Flags:** none
- **Notes:** enUS 55 keys (exported 2026-10-24); deDE, frFR, koKR, ruRU, zhCN, zhTW 55; esES, esMX, itIT, ptBR 54, each missing "Alert System Overwrite Desc". Export dates differ per file (deDE 2026-05-26, ruRU/zhCN 2026-10-31; esES/esMX/itIT carry none).

### BULK-023 Localization/Shared.lua Blizzard-string aliases
- **Category:** STATIC
- **Location:** `Localization/Shared.lua:93-195`
- **Clients:** Retail, Classic (`L["Completed"]`/`L["Not Completed"]` on non-Classic only, `:93-96`)
- **Shape:** 98 keys assigned from Blizzard globals (`EXPANSION_NAME0`..`11`, `ACHIEVEMENTS`, `MONTH_*`, `WEEKDAY_*`, ...), covenant names from `C_Covenants` (`:119-122`), and `L["Not earned by:"] = <translation in red> .. " %s"` (`:194-195`).
- **Default:** as written
- **Lifetime:** static
- **Writers:** `Localization/Shared.lua`
- **Readers:** addon.L readers
- **Flags:** DUPLICATE (Achievements, Categories, Not earned by:, World Map are also in every base locale file, e.g. `Localization/enUS.lua:128,245,873,1407`)
- **Notes:** `L` here is the last write proxy any locale file got (`Localization/Shared.lua:4`, `Libs/Krowi_Util/LocalizationHelper.lua:19,28`). On a non-English client that is the client locale's proxy, which overwrites. On an enUS client it is AceLocale's default proxy, which refuses to overwrite a key already set (`Libs/Krowi_Util/Libs/AceLocale-3.0.lua:62-66`). So on enUS the four overlap keys keep enUS.lua's value, and `"Not earned by:"` stays plain "Not earned by:" without the red colour and without the `%s`; `format(addon.L["Not earned by:"], notEarnedBy)` (`Gui/AchievementTooltip/BlizzardDefault.lua:80`) then drops the character list on English clients only (inferred from the code; not verified in game). `Neutral` and `Keybindings` have fallbacks for clients without the newer global (`:116,140`); `L["Warband"]` falls back to "" (`:166`).

### BULK-024 instanceInfoNames (journal instance name cache)
- **Category:** RUNTIME
- **Location:** `Localization/Shared.lua:10-26`
- **Clients:** Retail, Classic
- **Shape:** `{ [journalInstanceId: number] = name: string }`
- **Default:** `{}` at `Localization/Shared.lua:10`
- **Lifetime:** session
- **Writers:** `addon.GetInstanceInfoName` (`Localization/Shared.lua:16-23`)
- **Readers:** `addon.GetInstanceInfoName` (`:12-14`), called by the category builder at file load (`Api/CategoryDataBuilder.lua:78,141,174`)
- **Flags:** none
- **Notes:** falls back to `addon.L["EJ_GetInstanceInfo" .. id]` (BULK-021) and then to the id as a string, which is not cached (`:25`).

### BULK-025 categoryInfoTitles (Blizzard category title cache) and KrowiAF_GetCategoryInfoTitle
- **Category:** RUNTIME
- **Location:** `Localization/Shared.lua:28-50`
- **Clients:** Retail, Classic
- **Shape:** `{ [categoryId: number] = title: string }`; the function is also exported as the global `KrowiAF_GetCategoryInfoTitle` (`:50`)
- **Default:** `{}` at `Localization/Shared.lua:28`
- **Lifetime:** session
- **Writers:** `addon.GetCategoryInfoTitle` (`:35-47`)
- **Readers:** `addon.GetCategoryInfoTitle` callers in other slices
- **Flags:** none
- **Notes:** a caller's fallback is returned but not cached, so Blizzard's own title wins once the client has the category (`:29-30,40-42`); `addon.L["GetCategoryInfo" .. id]` is the next fallback (`:43`), and no locale file defines such a key (loc.lua). The other helpers in this file (`GetCovenantName`, `GetCurrencyName`, `GetRewardTypeName`, `GetLFGDungeonInfo`, `GetMapName`, `GetAreaPoiNameName`, `GetLFGActivityFullName/ShortName`, `:6-91`) keep no state.

### BULK-026 Krowi_Util locale table (Krowi_Util_2.L)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Localization/Files.xml:6-14`, `Libs/Krowi_Util/Localization/enUS.lua:11-46`, `deDE.lua`, `frFR.lua`, `itIT.lua`, `ruRU.lua`, `zhCN.lua`, `Libs/Krowi_Util/Localization/Shared.lua:10-29`
- **Clients:** Retail, Classic
- **Shape:** AceLocale table of the library; file layout as BULK-020 with the AUTOGENTOKEN comment at line 14 of each locale file (not silent: a missing key raises a non-breaking "Missing entry" error and returns the key, `AceLocale-3.0.lua:24-30`); read by KAF as `addon.Util.L`.
- **Default:** none
- **Lifetime:** static
- **Writers:** the six locale files; `Libs/Krowi_Util/Localization/Shared.lua:15-27` (10 Blizzard aliases: General, Info, Version, Sources, Icon, Minimap, Game Menu, Interface, AddOns, Options; "Requires a reload" recoloured orange)
- **Readers:** `addon.Util.L` in KAF (e.g. `Options/General.lua:233-291`, `Options/Window/Source.lua:175`, `Data/TemporaryObtainable.lua:306`), `Libs/Krowi_Util/Strings.lua:35,44-46`, `Libs/Krowi_Util/Options/InjectOptions.lua:96-97`
- **Flags:** DUPLICATE (12 keys also in KAF's table, see BULK-020; "Requires a reload" also in Krowi_Options, `Libs/Krowi_Options/Localization/enUS.lua:39`); UNCLEAR (13 keys with no literal read: AddOns, Credits, Deselect All, Donations, Game Menu, Interface, Left click, Left-Click, Plugins, Right click, Right-Click, Select All, Special thanks; Hypothesis: KAF reads its own copies of these through addon.L)
- **Notes:** enUS 30 keys (24 `= true`, exported 2026-06-28); deDE 30, frFR 30, zhCN 30, ruRU 19 (11 missing: Credits, Donations, Left-Click, Loaded, Loaded Desc, Localizations, Profiles, Requires a reload, Right-Click, Special thanks, Wago Desc), itIT 15 (15 missing: Credits, Deselect All, Donations, Left click, Left-Click, Loaded, Loaded Desc, Localizations, Plugins, Profiles, Requires a reload, Right-Click, Select All, Special thanks, Wago Desc); no esES, esMX, koKR, ptBR or zhTW file, so those clients get English. `Libs/Krowi_Util/Localization/Shared.lua:11` reads `if not lib and not lib.L`, which errors instead of returning when there is no current library. Only the first-loaded embedded copy's strings register (`Libs/Krowi_Util/LocalizationHelper.lua:15,24,37`).

### BULK-027 Krowi_Options locale table (Krowi_Options_2.L)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Localization/Files.xml:6-19`, `Libs/Krowi_Options/Localization/enUS.lua:14-51` and 10 siblings, `Libs/Krowi_Options/Localization/Shared.lua:14`
- **Clients:** Retail, Classic
- **Shape:** AceLocale table of the library, AUTOGENTOKEN comment at line 17 of each locale file; registered with `addMore = true` so every embedded copy adds its phrases (`Libs/Krowi_Options/Localization/enUS.lua:12-14`); `lib.L` set at `Libs/Krowi_Options/Localization/Shared.lua:14`
- **Default:** none
- **Lifetime:** static
- **Writers:** the 11 locale files
- **Readers:** `Libs/Krowi_Options/*.lua` (25 distinct literal keys; dynamic `L[phrase]` at `Libs/Krowi_Options/Kinds.lua:226,245`)
- **Flags:** UNCLEAR (8 profile phrases with no literal read: Copy From, Current profile, Delete a Profile, Delete the {profile} profile?, New profile, Overwrite {current} with a copy of {profile}?, Reset Profile, Set every setting of {current} back to its default?; Hypothesis: reached through `L[phrase]`)
- **Notes:** enUS 33 keys (30 `= true`); deDE, frFR, zhCN 33; ptBR, ruRU, zhTW 32 (missing Requires a reload); koKR 31 (None, Requires a reload); esES, esMX, itIT 30 (None, Requires a reload, Search). No file carries an "Exported at" line. Where two copies have the same phrase, the first-loaded copy's English and the last-loaded copy's translation stay (`Libs/Krowi_Options/Localization/enUS.lua:12-13`, `Libs/Krowi_Options/Localization/esES.lua:12-13`).

### BULK-028 Krowi_PopupDialog locale table (Krowi_PopupDialog_2.L)
- **Category:** STATIC
- **Location:** `Libs/Krowi_PopupDialog/Localization/Files.xml:6-19`, `Libs/Krowi_PopupDialog/Localization/enUS.lua:11-21` and 10 siblings, `Libs/Krowi_PopupDialog/Localization/Shared.lua:10-13`
- **Clients:** Retail, Classic
- **Shape:** AceLocale table; AUTOGENTOKEN comment at line 14 of each locale file; keys Accept, Cancel, Close, Copy and close, Enter a number
- **Default:** none
- **Lifetime:** static
- **Writers:** the 11 locale files
- **Readers:** `Libs/Krowi_PopupDialog/*.lua` (all 5 keys)
- **Flags:** DUPLICATE ("Close" also in KAF's table, `Localization/Shared.lua:136`)
- **Notes:** all 11 locales complete (5 keys each, exported 2026-01-14). `Libs/Krowi_PopupDialog/Localization/Shared.lua:11` has the same `and` guard bug as Krowi_Util.

## Migrations

none (no file in this slice reads or writes a saved variable)

## Suggestion candidates

### BULK-C01 Show who has not earned an achievement on English clients too
- **Current behaviour:** on enUS clients `addon.L["Not earned by:"]` keeps the plain text, without the colour and the `%s` the alias adds on other clients (BULK-023, `Localization/Shared.lua:194-195`), so the tooltip line at `Gui/AchievementTooltip/BlizzardDefault.lua:80` likely shows "Not earned by:" with no character names.
- **Proposed behaviour:** one format string per language that always carries the placeholder, the same on every client.
- **Why more intuitive for the player:** English players see the same list other players see.
- **Impact on existing saved data:** none.
- **Risk:** none; verify in game first, the cause is inferred from AceLocale's default proxy.

### BULK-C02 Complete translations or say which parts are English
- **Current behaviour:** esES, esMX and itIT lack 139 KAF texts, koKR 102, ptBR 48, zhTW 5 (BULK-020); Krowi_Util ships no esES, esMX, koKR, ptBR or zhTW file (BULK-026); `"after the end of"` exists in no locale file and shows in English everywhere (`Data/TemporaryObtainable.lua:255`).
- **Proposed behaviour:** every text the rebuild shows has a line in all 11 languages, checked by a test.
- **Why more intuitive for the player:** no English words in the middle of a translated window.
- **Impact on existing saved data:** none.
- **Risk:** none.

### BULK-C03 Decide on the unit, item and spell tooltip criteria
- **Current behaviour:** about 1840 objects (Retail) of tooltip data are loaded at every login, but the tooltip hooks that would show "criterion of achievement X" on units, items and spells are disabled (BULK-012, `Krowi_AchievementFilter.lua:48`); the option `unitTooltips.criteria.show` still exists (`Data/TooltipData.lua:70`).
- **Proposed behaviour:** either ship the feature in a taint-safe way or drop the data and the option.
- **Why more intuitive for the player:** an option that does nothing is confusing.
- **Impact on existing saved data:** removing the option leaves its saved value unread.
- **Risk:** players who remember the feature may expect it back.

### BULK-C04 Every registered achievement reachable from a KAF tab
- **Current behaviour:** 89 Retail and 31 Classic achievements are registered but placed in no category of the Expansions, Events, PvP or Specials tabs (BULK-005), e.g. 879, 886-888, 1436, 2097.
- **Proposed behaviour:** place each in a category or list them in an "Uncategorized" category, so search and filters can lead to them.
- **Why more intuitive for the player:** an achievement found by search has a place to open.
- **Impact on existing saved data:** none.
- **Risk:** none.

## Files read
- `DataAddons/Classic/01_Vanilla/Files.xml` full
- `DataAddons/Classic/01_Vanilla/ZoneData.lua` full
- `DataAddons/Classic/02_TheBurningCrusade/Files.xml` full
- `DataAddons/Classic/03_WrathOfTheLichKing/AchievementData.lua` skimmed: by script (148 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Classic/03_WrathOfTheLichKing/BuildVersionData.lua` full
- `DataAddons/Classic/03_WrathOfTheLichKing/Files.xml` full
- `DataAddons/Classic/04_Cataclysm/AchievementData.lua` skimmed: by script (60 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Classic/04_Cataclysm/BuildVersionData.lua` full
- `DataAddons/Classic/04_Cataclysm/Files.xml` full
- `DataAddons/Classic/05_MistsOfPandaria/AchievementData.lua` skimmed: by script (100 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Classic/05_MistsOfPandaria/BuildVersionData.lua` full
- `DataAddons/Classic/05_MistsOfPandaria/Files.xml` full
- `DataAddons/Classic/CategoryData_Specials.lua` full
- `DataAddons/Classic/ContentTimeline.lua` full
- `DataAddons/Classic/Files.xml` full
- `DataAddons/Classic/SeasonData.lua` full
- `DataAddons/Retail/01_Vanilla/Files.xml` full
- `DataAddons/Retail/02_TheBurningCrusade/Files.xml` full
- `DataAddons/Retail/03_WrathOfTheLichKing/AchievementData.lua` skimmed: by script (52 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/03_WrathOfTheLichKing/BuildVersionData.lua` full
- `DataAddons/Retail/03_WrathOfTheLichKing/Files.xml` full
- `DataAddons/Retail/04_Cataclysm/AchievementData.lua` skimmed: by script (36 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/04_Cataclysm/BuildVersionData.lua` full
- `DataAddons/Retail/04_Cataclysm/Files.xml` full
- `DataAddons/Retail/05_MistsOfPandaria/AchievementData.lua` full
- `DataAddons/Retail/05_MistsOfPandaria/BuildVersionData.lua` full
- `DataAddons/Retail/05_MistsOfPandaria/Files.xml` full
- `DataAddons/Retail/06_WarlordsOfDaenor/AchievementData.lua` skimmed: by script (619 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/06_WarlordsOfDaenor/BuildVersionData.lua` full
- `DataAddons/Retail/06_WarlordsOfDaenor/CategoryData.lua` skimmed: by script (632 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/06_WarlordsOfDaenor/EventData.lua` skimmed: by script (43 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/06_WarlordsOfDaenor/Files.xml` full
- `DataAddons/Retail/06_WarlordsOfDaenor/PetBattleLinkData.lua` skimmed: by script (89 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/06_WarlordsOfDaenor/TooltipData.lua` skimmed: by script (159 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/06_WarlordsOfDaenor/ZoneData.lua` skimmed: by script (563 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/AchievementData.lua` skimmed: by script (727 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/BuildVersionData.lua` full
- `DataAddons/Retail/07_Legion/CategoryData.lua` skimmed: by script (617 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/CustomCriteriaData.lua` full
- `DataAddons/Retail/07_Legion/EventData.lua` full
- `DataAddons/Retail/07_Legion/EventSchedules.lua` full
- `DataAddons/Retail/07_Legion/Files.xml` full
- `DataAddons/Retail/07_Legion/GuideData.lua` full
- `DataAddons/Retail/07_Legion/PetBattleLinkData.lua` skimmed: by script (560 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/TooltipData.lua` skimmed: by script (134 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/TransmogSetData.lua` skimmed: by script (841 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/07_Legion/ZoneData.lua` skimmed: by script (732 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/AchievementData.lua` skimmed: by script (678 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/BuildVersionData.lua` full
- `DataAddons/Retail/08_BattleForAzeroth/CategoryData.lua` skimmed: by script (874 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/EventData.lua` skimmed: by script (145 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/EventSchedules.lua` skimmed: by script (32 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/Files.xml` full
- `DataAddons/Retail/08_BattleForAzeroth/PetBattleLinkData.lua` skimmed: by script (342 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/TooltipData.lua` skimmed: by script (189 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/TransmogSetData.lua` skimmed: by script (105 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/08_BattleForAzeroth/ZoneData.lua` skimmed: by script (1088 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/AchievementData.lua` skimmed: by script (614 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/BuildVersionData.lua` full
- `DataAddons/Retail/09_Shadowlands/CategoryData.lua` skimmed: by script (647 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/CustomCriteriaData.lua` skimmed: by script (45 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/EventData.lua` skimmed: by script (55 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/EventSchedules.lua` full
- `DataAddons/Retail/09_Shadowlands/Files.xml` full
- `DataAddons/Retail/09_Shadowlands/PetBattleLinkData.lua` skimmed: by script (230 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/TooltipData.lua` skimmed: by script (108 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/TransmogSetData.lua` skimmed: by script (83 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/09_Shadowlands/ZoneData.lua` skimmed: by script (993 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/AchievementData.lua` skimmed: by script (1257 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/BuildVersionData.lua` full
- `DataAddons/Retail/10_Dragonflight/CategoryData.lua` skimmed: by script (1121 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/CustomCriteriaData.lua` full
- `DataAddons/Retail/10_Dragonflight/EventData.lua` skimmed: by script (722 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/EventSchedules.lua` skimmed: by script (87 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/Files.xml` full
- `DataAddons/Retail/10_Dragonflight/PetBattleLinkData.lua` skimmed: by script (326 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/TooltipData.lua` skimmed: by script (430 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/TransmogSetData.lua` skimmed: by script (98 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/10_Dragonflight/ZoneData.lua` skimmed: by script (1162 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/AchievementData.lua` skimmed: by script (1218 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/BuildVersionData.lua` full
- `DataAddons/Retail/11_TheWarWithin/CategoryData.lua` skimmed: by script (850 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/CustomCriteriaData.lua` skimmed: by script (108 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/EventData.lua` skimmed: by script (77 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/EventSchedules.lua` full
- `DataAddons/Retail/11_TheWarWithin/Files.xml` full
- `DataAddons/Retail/11_TheWarWithin/PetBattleLinkData.lua` skimmed: by script (252 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/TooltipData.lua` skimmed: by script (150 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/TransmogSetData.lua` skimmed: by script (98 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/11_TheWarWithin/ZoneData.lua` skimmed: by script (1021 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/12_Midnight/AchievementData.lua` skimmed: by script (1059 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/12_Midnight/BuildVersionData.lua` full
- `DataAddons/Retail/12_Midnight/CategoryData.lua` skimmed: by script (904 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/12_Midnight/CustomCriteriaData.lua` full
- `DataAddons/Retail/12_Midnight/EventData.lua` full
- `DataAddons/Retail/12_Midnight/Files.xml` full
- `DataAddons/Retail/12_Midnight/PetBattleLinkData.lua` full
- `DataAddons/Retail/12_Midnight/TooltipData.lua` full
- `DataAddons/Retail/12_Midnight/TransmogSetData.lua` full
- `DataAddons/Retail/12_Midnight/ZoneData.lua` skimmed: by script (941 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Retail/Files.xml` full
- `DataAddons/Retail/SeasonData.lua` full
- `DataAddons/Shared/01_Vanilla/CategoryData.lua` skimmed: by script (806 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/01_Vanilla/EventData.lua` full
- `DataAddons/Shared/01_Vanilla/Files.xml` full
- `DataAddons/Shared/01_Vanilla/ZoneData.lua` skimmed: by script (1612 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/02_TheBurningCrusade/CategoryData.lua` skimmed: by script (367 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/02_TheBurningCrusade/EventData.lua` full
- `DataAddons/Shared/02_TheBurningCrusade/Files.xml` full
- `DataAddons/Shared/02_TheBurningCrusade/ZoneData.lua` skimmed: by script (686 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua` skimmed: by script (1176 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/03_WrathOfTheLichKing/CategoryData.lua` skimmed: by script (884 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/03_WrathOfTheLichKing/EventData.lua` full
- `DataAddons/Shared/03_WrathOfTheLichKing/Files.xml` full
- `DataAddons/Shared/03_WrathOfTheLichKing/TooltipData.lua` skimmed: by script (243 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/03_WrathOfTheLichKing/ZoneData.lua` skimmed: by script (1024 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/04_Cataclysm/AchievementData.lua` skimmed: by script (438 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/04_Cataclysm/CategoryData.lua` skimmed: by script (423 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/04_Cataclysm/EventData.lua` full
- `DataAddons/Shared/04_Cataclysm/Files.xml` full
- `DataAddons/Shared/04_Cataclysm/TooltipData.lua` skimmed: by script (191 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/04_Cataclysm/ZoneData.lua` skimmed: by script (755 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/05_MistsOfPandaria/AchievementData.lua` skimmed: by script (773 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/05_MistsOfPandaria/CategoryData.lua` skimmed: by script (821 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/05_MistsOfPandaria/Files.xml` full
- `DataAddons/Shared/05_MistsOfPandaria/PetBattleLinkData.lua` skimmed: by script (72 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/05_MistsOfPandaria/TooltipData.lua` skimmed: by script (762 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/05_MistsOfPandaria/ZoneData.lua` skimmed: by script (1497 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/AchievementData.lua` full
- `DataAddons/Shared/BuildVersionData.lua` full
- `DataAddons/Shared/CategoryData.lua` skimmed: by script (944 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/CategoryData_Achievements.lua` full
- `DataAddons/Shared/CategoryData_Events.lua` skimmed: by script (1315 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/CategoryData_PvP.lua` skimmed: by script (1119 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/CategoryData_Specials.lua` skimmed: by script (779 lines; every line executed by the headless loader in inv.lua/inv2.lua/inv3.lua for both clients, head and samples read)
- `DataAddons/Shared/CustomCriteriaData.lua` full
- `DataAddons/Shared/EventData.lua` full
- `DataAddons/Shared/Files.xml` full
- `DataAddons/Shared/PetBattleLinkData.lua` full
- `DataAddons/Shared/TabData.lua` full
- `DataAddons/Shared/TooltipData.lua` full
- `DataAddons/Shared/TransmogSetData.lua` full
- `DataAddons/Shared/ZoneData.lua` full
- `Libs/Krowi_Options/Localization/Files.xml` full
- `Libs/Krowi_Options/Localization/Shared.lua` full
- `Libs/Krowi_Options/Localization/deDE.lua` skimmed: by script (51 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/enUS.lua` full
- `Libs/Krowi_Options/Localization/esES.lua` skimmed: by script (48 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/esMX.lua` skimmed: by script (48 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/frFR.lua` skimmed: by script (51 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/itIT.lua` skimmed: by script (48 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/koKR.lua` skimmed: by script (49 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/ptBR.lua` skimmed: by script (50 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/ruRU.lua` skimmed: by script (50 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/zhCN.lua` skimmed: by script (51 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Options/Localization/zhTW.lua` skimmed: by script (50 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/Files.xml` full
- `Libs/Krowi_PopupDialog/Localization/Shared.lua` full
- `Libs/Krowi_PopupDialog/Localization/deDE.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/enUS.lua` full
- `Libs/Krowi_PopupDialog/Localization/esES.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/esMX.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/frFR.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/itIT.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/koKR.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/ptBR.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/ruRU.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/zhCN.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_PopupDialog/Localization/zhTW.lua` skimmed: by script (21 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Util/Localization/Files.xml` full
- `Libs/Krowi_Util/Localization/Shared.lua` full
- `Libs/Krowi_Util/Localization/deDE.lua` skimmed: by script (46 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Util/Localization/enUS.lua` full
- `Libs/Krowi_Util/Localization/frFR.lua` skimmed: by script (46 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Util/Localization/itIT.lua` skimmed: by script (31 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Util/Localization/ruRU.lua` skimmed: by script (35 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Libs/Krowi_Util/Localization/zhCN.lua` skimmed: by script (46 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/Files.xml` full
- `Localization/Shared.lua` full
- `Localization/deDE.Plugins.lua` skimmed: by script (68 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/deDE.WrathClassic.lua` skimmed: by script (74 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/deDE.lua` skimmed: by script (1398 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/enUS.Plugins.lua` skimmed: by script (90 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/enUS.WrathClassic.lua` skimmed: by script (73 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/enUS.lua` skimmed: by script (1426 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esES.Plugins.lua` skimmed: by script (91 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esES.WrathClassic.lua` skimmed: by script (33 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esES.lua` skimmed: by script (1282 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esMX.Plugins.lua` skimmed: by script (91 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esMX.WrathClassic.lua` skimmed: by script (33 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/esMX.lua` skimmed: by script (1281 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/frFR.Plugins.lua` skimmed: by script (81 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/frFR.WrathClassic.lua` skimmed: by script (74 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/frFR.lua` skimmed: by script (1414 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/itIT.Plugins.lua` skimmed: by script (91 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/itIT.WrathClassic.lua` skimmed: by script (33 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/itIT.lua` skimmed: by script (1281 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/koKR.Plugins.lua` skimmed: by script (90 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/koKR.WrathClassic.lua` skimmed: by script (57 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/koKR.lua` skimmed: by script (1314 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ptBR.Plugins.lua` skimmed: by script (90 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ptBR.WrathClassic.lua` skimmed: by script (39 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ptBR.lua` skimmed: by script (1364 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ruRU.Plugins.lua` skimmed: by script (64 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ruRU.WrathClassic.lua` skimmed: by script (74 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/ruRU.lua` skimmed: by script (1321 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhCN.Plugins.lua` skimmed: by script (91 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhCN.WrathClassic.lua` skimmed: by script (74 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhCN.lua` skimmed: by script (1427 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhTW.Plugins.lua` skimmed: by script (87 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhTW.WrathClassic.lua` skimmed: by script (74 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)
- `Localization/zhTW.lua` skimmed: by script (1422 lines; executed against a recording L by loc.lua for keys, values and the AUTOGENTOKEN line; head read for the code above the marker)

## Notes
- Method for the bulk data: the files were not read line by line. Every data file was executed for both clients through the repo's headless environment (`.claude/tools/headless/client-env.lua`, the same file list and `[AllowLoadGameType]` gates as the game, Classic = Mists) by scratch scripts that wrap the builders and `setmetatable` to attribute every record and category node to its file, then drive the real login pipeline (`Data/Data.lua:188-214`) and count the resulting objects (inv.lua, inv2.lua, inv3.lua). `load-data.lua <root> Both` reports 0 problems (Retail 143 files, 87 patch keys, 8789 achievements; Classic 83 files, 45 keys, 2752). Locale files were executed against a recording table (loc.lua); code references were matched by receiver (`addon.L`, `local L = addon.L`, `Util.L`, `lib.L`). Scripts are in the session scratchpad (`bulk\`), not in the repo.
- The data API's drop sites report to `addon.Data.LoadDiagnostics`: Retail 286 reports (171 distinct ids, all Classic-only ids named by Shared files, by design); Classic 4525 `UnregisteredAchievement` (2393 ids, Retail-only ids in Shared trees and zones) and 331 `UnscheduledVersion` (323 ids). For the LoadDiagnostics worker: `Data/LoadDiagnostics.lua`.
- `Api/ApiDocumentation.lua` defines a live-looking `KrowiAF.AchievementData["03_00_02_Example1"]` and `KrowiAF.CategoryData.Example1` (`Api/ApiDocumentation.lua:3,100`) but is not in `Api/Files.xml`, so it never loads.
- `Api/CustomCriteriaApi.lua:21,27,37` writes three globals (`KrowiAF_origGetAchievementCriteriaInfo`, `...ById`, `...NumCriteria`) that the custom criteria rows call (`DataAddons/Retail/07_Legion/CustomCriteriaData.lua:10-11`).
- `Gui/PetBattleLinks/MenuEntry.lua:94` reads `addon.Data.PetBattleLinkData[id].Text`, a field the API never sets (`Api/PetBattleLinkDataApi.lua:37-40`); the same file defines `AddData` as a global function (`Gui/PetBattleLinks/MenuEntry.lua:71`).
- `Libs/Krowi_PopupDialog/Localization/Shared.lua:11` and `Libs/Krowi_Util/Localization/Shared.lua:11` test `not lib and not lib.L` (errors when `lib` is nil).
- `Localization/Shared.lua:4` writes through whatever write proxy the last locale file left in `addon.L`; on enUS that proxy refuses overwrites (BULK-023).
- The `.toc` (`Krowi_AchievementFilter.toc`) loads `DataAddons\Loaders\Files.xml` after both client folders; the loaders mutate the registered rows in place at file load by inserting the processing function at index 1 (`DataAddons/Loaders/EventData.lua:3-9`).