# Slice DATA

## Entries

### DATA-001 trackingFlag
- **Category:** STATIC
- **Location:** `Data/AchievementCache.lua:5`
- **Clients:** Retail, Classic (Data/Files.xml:6 loads on every client)
- **Shape:** number constant `0x00100000`, the game's achievement flag bit of a "tracking" (hidden helper) achievement; Blizzard has no named constant for it.
- **Default:** `0x00100000` (`Data/AchievementCache.lua:5`)
- **Lifetime:** static
- **Writers:** not found (constant)
- **Readers:** `HandleAchievement` (`Data/AchievementCache.lua:71`)
- **Flags:** none
- **Notes:** ids 11558 and 11559 carry the flag but are deliberately treated as normal achievements (`Data/AchievementCache.lua:71`).

### DATA-002 addon.UncategorizedAchievements
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:23-27`
- **Clients:** Retail, Classic
- **Shape:** set of achievement ids that the game knows but no data file registered (the cache walk created their objects).
  ```
  {
    [achievementId: number] = true   -- example: [12345] = true
  }
  ```
- **Default:** `{}` (`Data/AchievementCache.lua:23`)
- **Lifetime:** session; filled during the cache walk (`addon.BuildCacheAsync`, `Data/AchievementCache.lua:221`); never cleared, a Data Manager rebuild only adds
- **Writers:** `AddToUncategorizedCategories` (`Data/AchievementCache.lua:24-27`), called from `HandleAchievement` when `AddAchievementIfNil` created the object (`Data/AchievementCache.lua:76-79`)
- **Readers:** Uncategorized special category `LoadData` (`Data/SpecialCategories.lua:238`)
- **Flags:** DUPLICATE (of the `Uncategorized = true` field on the achievement object, DATA-004, `Data/AchievementCache.lua:25`)
- **Notes:** none

### DATA-003 addon.TrackingAchievements
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:29-37`
- **Clients:** Retail, Classic
- **Shape:** set of achievement ids that carry the tracking flag, filled only when the setting `categories.trackingAchievements.doLoad` is on.
  ```
  {
    [achievementId: number] = true
  }
  ```
- **Default:** `{}` (`Data/AchievementCache.lua:29`)
- **Lifetime:** session; filled during the cache walk
- **Writers:** `HandleTrackingAchievement` (`Data/AchievementCache.lua:36`)
- **Readers:** `specialCategories.LoadTrackingAchievements` (`Data/SpecialCategories.lua:23-25`), called from the special categories' `LoadData` (`Data/SpecialCategories.lua:213-216`) and from the layout rebuild (`Options/Layout.lua:84`)
- **Flags:** DUPLICATE (of `IsTracking = true` on the achievement object, DATA-004, `Data/AchievementCache.lua:32`)
- **Notes:** with `doLoad` off the achievement object is still created and flagged `IsTracking` (`Data/AchievementCache.lua:31-32`), it is only kept out of this set. The setting is read at walk time, so switching it on needs a new walk (a reload).

### DATA-004 Achievement object flags written by the cache walk
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:25`, `:32`, `:113`, `:272`
- **Clients:** Retail, Classic
- **Shape:** fields set on `addon.Objects.Achievement` instances (the object type itself belongs to the Objects slice):
  ```
  achievement.Uncategorized = true   -- the game knows it, no data file registered it (:25)
  achievement.IsTracking   = true    -- tracking flag (:32)
  achievement.DoesNotExist = true    -- registered by a data file, GetAchievementInfo returns nil (:113)
  achievement.IsTracked    = nil     -- cleared on earn (:272)
  ```
- **Default:** nil (fields absent)
- **Lifetime:** session; set during the cache walk and on `ACHIEVEMENT_EARNED`
- **Writers:** `AddToUncategorizedCategories` (`Data/AchievementCache.lua:25`), `HandleTrackingAchievement` (`:32`), `ReadAndHandle` (`:113`), `addon.MarkEarnedInWindow` (`:272`)
- **Readers:** `Uncategorized`: `Options/General.lua:110`; `IsTracking`: `Data/Data.lua:295`, `Filters.lua:275`, `Filters.lua:277`, `Api/API.lua:50`, `Gui/AchievementTooltip/AddedInVersion.lua:6`, `Gui/AchievementTooltip/Rewards.lua:6`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:113`; `DoesNotExist`: `Filters.lua:267`, `Filters.lua:270`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:153`
- **Flags:** none
- **Notes:** `DoesNotExist` is not set for an id that `IgnoreAchievement` would skip (`Data/AchievementCache.lua:112`, called with points 0, not guild, not statistic, so only the hard-coded ignore list of DATA-041 skips it). `Data/Data.lua:295` reads `IsTracking` in `LoadBlizzardTabAchievements`, which runs at `Data/Data.lua:178`, before the cache build at `:181` sets it; at that point only data-registered achievements exist and none has `IsTracking` yet.

### DATA-005 criteriaCache / builtCriteriaCache
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:39-52`, `:122-129`, `:163`
- **Clients:** Retail, Classic
- **Shape:** list of "achievement X is a criterion of achievement Y" pairs, from criteria of type 8 (criterion is another achievement).
  ```
  {
    { AchievementId: number,   -- the criterion's asset id (the required achievement)
      RequiredForId: number }, -- the achievement that requires it
    ...
  }
  ```
  `criteriaCache` is the list being filled by the current walk; `builtCriteriaCache` is the list of the last finished walk (exposed by `addon.GetBuiltCriteriaCache`, nil until the first walk finished).
- **Default:** both nil; `criteriaCache = {}` at walk start (`Data/AchievementCache.lua:239`)
- **Lifetime:** session; rebuilt by each `addon.BuildCacheAsync` after `addon.ResetCache` (Data Manager rebuild, `Features/DataManager/Characters.lua:105-106`)
- **Writers:** `AddToCriteriaCache` (`Data/AchievementCache.lua:48`), `BuildCacheAsync` (`:239`), `FinishCache` (`:163`)
- **Readers:** `addon.GetBuiltCriteriaCache` (`Data/AchievementCache.lua:127-129`) read by `Objects/Achievement.lua:55`; the finish callbacks receive `criteriaCache` (`Data/AchievementCache.lua:173`, `:224`)
- **Flags:** none
- **Notes:** after a finished walk `builtCriteriaCache` and `criteriaCache` are the same table (`:163`). `addon.OnAchievementEarned` calls `ReadAndHandle` again for the earned id (`:292`), which appends that achievement's type-8 criteria to `criteriaCache` once more (`:48`), so pairs are duplicated in the built list after an earn. Ids that `IgnoreAchievement` skips (negative points, statistics, guild, the hard-coded list) return before the criteria read (`:67-69`, `:89`). `AddToCriteriaCache` returns the criteria count, which the walk now hands on to the progress write (`:89`, `:95`, `:57`).

### DATA-006 Cache walk coroutine state
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:118-119`, `:221-262`
- **Clients:** Retail, Classic
- **Shape:** file-level variables of the asynchronous walk over every achievement id:
  ```
  co: thread?              -- the coroutine running HandleAchievements
  coMaxDuration: number    -- ms budget per frame, 500 / (targetFPS CVar or GetFrameRate())
  coStart: number          -- debugprofilestop() at the start of this frame's slice
  coStarted: true?         -- a walk is running
  coFinished: true?        -- a walk finished (reset by addon.ResetCache)
  coOnFinish: {function}   -- finish callbacks of every caller that asked while running
  coOnDelay: {function}    -- progress callbacks, called with an estimate of ids left
  gapSize, i, highestId    -- walk position (locals passed into the coroutine)
  ```
- **Default:** all nil; `coOnFinish, coOnDelay = {}, {}` (`Data/AchievementCache.lua:119`)
- **Lifetime:** session; a walk starts at the end of the login load (`Data/Data.lua:162-166`, task at `:181`) and again after a Data Manager rebuild
- **Writers:** `addon.BuildCacheAsync` (`Data/AchievementCache.lua:221-258`), `FinishCache` (`:161-175`), `addon.ResetCache` (`:260-262`), `HandleAchievements` (`:194-219`)
- **Readers:** same functions; `ResumeCache` (`:180-191`)
- **Flags:** none
- **Notes:** the walk runs ids 1, 2, 3 ... while `gapSize < 20000 or i < highestId`, where `highestId` is the largest data-registered id after sorting (`:243-244`); a known id resets the gap (`:199-203`). A second call while running only queues its callbacks (`:229-233`); a call after the walk finished runs `onFinish` at once with no new walk (`:222-227`). With `targetFPS` read as `"0"`, `tonumber` gives 0 and the budget is `500/0` = infinity, so the walk would not yield (code-evident, not verified in game). At start the walk upserts the player's character record and resets its saved `Points` to 0 (`:241-242`, through `SavedVariables/SavedData.lua:91-107`, `:146-148`, SV slice; DATA-M02).

### DATA-007 maxGapSize
- **Category:** STATIC
- **Location:** `Data/AchievementCache.lua:120`
- **Clients:** Retail, Classic
- **Shape:** number; how many consecutive unknown ids past the highest registered id end the walk.
- **Default:** `20000` (`Data/AchievementCache.lua:120`; comment: biggest gap 19320 in 11.0.5)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `HandleAchievements` (`Data/AchievementCache.lua:196`, `:211`)
- **Flags:** none
- **Notes:** none

### DATA-008 Walk error bookkeeping
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:100`, `:136-159`
- **Clients:** Retail, Classic
- **Shape:** `readKnown: boolean` (last id was known to the game), `walkGuid: string`, `walkId: number`, `numFailedIds: number`, `firstFailedId: number?`, `currentCallback: function?`, `currentArg: any`.
- **Default:** `numFailedIds, firstFailedId = 0, nil` (`:137`); others nil
- **Lifetime:** session; `numFailedIds`/`firstFailedId` reset at each walk start (`:236`)
- **Writers:** `ReadAndHandle` (`:106`), `HandleAchievements` (`:195`, `:197`), `OnIdError` (`:142-148`), `RunCallback` (`:155-159`)
- **Readers:** `HandleAchievements` (`:199`), `FinishCache` (`:167-168`)
- **Flags:** none
- **Notes:** only the first failing id goes to the error handler; the count is printed in debug mode at the end (`:167-169`).

### DATA-009 buildCacheHelper
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:117`, `Data/AchievementCache.lua:250-255`, `Data/AchievementCache.lua:162`, `Data/AchievementCache.lua:187`
- **Clients:** Retail, Classic
- **Shape:** anonymous `Frame` whose `OnUpdate` script resumes the walk coroutine once per frame while a walk runs.
- **Default:** frame created at file load with no script (`:117`)
- **Lifetime:** session; `OnUpdate` set at walk start (`:250`), cleared at walk end (`:162`) or on a raised finish (`:187`)
- **Writers:** `addon.BuildCacheAsync` (`:250`), `FinishCache` (`:162`), `ResumeCache` (`:187`)
- **Readers:** the game (OnUpdate)
- **Flags:** none
- **Notes:** a background job while it runs; it stops itself when the walk ends.

### DATA-010 Game achievement data read by the walk
- **Category:** EXTERNAL
- **Location:** `Data/AchievementCache.lua:41-60`, `:105`, `:238`
- **Clients:** Retail, Classic
- **Shape:** API calls whose results are stored: `GetAchievementInfo(id)` (`:105`: id, points, completed, month, day, year, flags, isGuild, wasEarnedByMe, isStatistic), `GetAchievementNumCriteria(id)` (`:41`), `GetAchievementCriteriaInfo(id, i)` (`:46`: criteriaType, assetId; `:59`: completed, quantity, reqQuantity), `UnitGUID("player")` (`:238`, `:292`). `ACHIEVEMENT_FLAGS_ACCOUNT` global flag (`:81`).
- **Default:** none
- **Lifetime:** read on every walk and on every earn
- **Writers:** the game
- **Readers:** `HandleAchievement`, `AddToCriteriaCache`, `HandleNotCompletedAchievement`, `ReadAndHandle`
- **Flags:** none
- **Notes:** results go to `KrowiAF_Achievements` through its owner's `SetEarnedBy`, `SetNotEarnedBy` and `SetCriteriaProgress` (`Data/AchievementCache.lua:83`, `:57`, `:60`; the owner is `SavedVariables/Achievements.lua:56-128`, SV slice), the character's `Points` through `AddPoints` (`Data/AchievementCache.lua:85`; the owner is `SavedVariables/SavedData.lua:123-126`), the criteria list (DATA-005) and new achievement objects (DATA-018). The records are keyed by GUID at the call and by the registry's character id inside the owner. A criterion's progress value is the quantity when `reqQuantity > 1`, else the completed boolean (`Data/AchievementCache.lua:60`). `HandleAchievement` indexes `CharacterList[guid].Ignore` without a nil check (`Data/AchievementCache.lua:91`); the record exists because the walk upserts it first (`Data/AchievementCache.lua:241`), and since 19ea0037 also the login (`Krowi_AchievementFilter.lua:79`).

### DATA-011 addon.AchievementEarnedUpdateSummaryFrameOnNextShow / addon.AchievementEarnedUpdateAchievementsFrameOnNextShow
- **Category:** RUNTIME
- **Location:** `Data/AchievementCache.lua:268-269`
- **Clients:** Retail, Classic
- **Shape:** two booleans: the summary and the achievement list must redraw at their next show because an achievement was earned.
- **Default:** nil
- **Lifetime:** session; set on earn, cleared by the frame that consumes it
- **Writers:** `addon.MarkEarnedInWindow` (`Data/AchievementCache.lua:268-269`); cleared at `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:103`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:126`
- **Readers:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:102`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:124`
- **Flags:** none
- **Notes:** `MarkEarnedInWindow` also marks the earned achievement's categories dirty and every flexible special category of every tab (`Data/AchievementCache.lua:270-283`).
- **See also:** WIN-034, WIN-098

### DATA-012 ACHIEVEMENT_EARNED handling (addon.OnAchievementEarned)
- **Category:** EXTERNAL
- **Location:** `Data/AchievementCache.lua:286-294`
- **Clients:** Retail, Classic
- **Shape:** handler of the game event `ACHIEVEMENT_EARNED` (registered on `KrowiAF_SpecialFrame` at `Krowi_AchievementFilter.lua:19`, dispatched at `Krowi_AchievementFilter.lua:130-131`). Marks the window (DATA-011), and when a walk has started (`criteriaCache ~= nil`) re-reads the earned id into saved data and pushes the id onto the session's earned list (`addon.SavedVariables.Achievements.RegisterNewAchievementEarned`, `Data/AchievementCache.lua:293`; the list is `SavedVariables/Achievements.lua:235`, `:275-277`, SV slice).
- **Default:** none
- **Lifetime:** every earn
- **Writers:** the game
- **Readers:** `Krowi_AchievementFilter.lua:131`
- **Flags:** none
- **Notes:** before the walk started (the first seconds after login) the earn is not re-read and not pushed onto the session's earned list; the walk that starts later in the same login load (`Data/Data.lua:181`) reads it from the game, so only the session's earned list misses it.

### DATA-013 data.Tabs / data.TabsOrder
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:7-8`
- **Clients:** Retail, Classic
- **Shape:** two empty tables.
- **Default:** `{}`, `{}` (`Data/Data.lua:7-8`)
- **Lifetime:** session
- **Writers:** not found
- **Readers:** not found (the live tab lists are `addon.Tabs` / `addon.TabsOrder`, defined in the Api slice)
- **Flags:** UNCLEAR (Hypothesis: leftovers from before tabs moved to `addon.Tabs`; dead)
- **Notes:** none

### DATA-014 data.TasksGroups
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:10`, `:32-186`, `:188-214`
- **Clients:** Retail, Classic
- **Shape:** stack of task groups the login load runs; each group is a data table from `KrowiAF.*Data` with tasks prepended/appended. A task is a function or `{func, arg1, ...}`.
  ```
  {
    [n] = {                                   -- one group, e.g. KrowiAF.AchievementData["11_00_05"]
      [1] = {LoadDiagnostics.SetSource, "AchievementData", "11_00_05"},
      [2] = {KrowiAF.SetAchievementPatch, 11, 0, 5},   -- AchievementData groups only, from the key
      [3] = function() Trace("<name>: Start loading data") end,  -- only when trace is on
      [...] = data tasks,
      [last] = function() Trace("<name>: Finished loading data") end -- only when trace is on
    }
  }
  ```
- **Default:** `{}` (`Data/Data.lua:10`)
- **Lifetime:** session; filled at `PLAYER_LOGIN` (`Data/Data.lua:188-206`), consumed (popped with `tremove`) by the task runner
- **Writers:** `data:Register*Tasks` (`Data/Data.lua:32-186`), `data.InjectLoadingDebug` (`:347-354`)
- **Readers:** `addon.StartTasksGroups` (`Data/TaskRunner.lua:65-84`)
- **Flags:** none
- **Notes:** groups are inserted at position 1 and popped from the end, so they run in registration order: achievement data (keys sorted ascending, `:34-38`), custom criteria, categories (one task per tab tree from `KrowiAF.CategoryTreeOrder`, then plugin trees, finish, `TriggerOnCategoriesLoaded`, `:60-71`), event data, tooltip data, pet battle links, transmog sets, guide data, zone data, then the end-of-load group (`:173-186`: diagnostics source, `LoadDiagnostics:Print`, summary slider max, `LoadBlizzardTabAchievements`, `SpecialCategories:Load`, `TriggerOnSpecialCategoriesLoaded`, cache build, guide NPC name requests). The patch key `EE_PP_SS` is parsed by fixed character positions (`:41-43`). Registration mutates the shared `KrowiAF.*Data` tables in place (the prefix rows stay in them).

### DATA-015 data.BuildVersions
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:12`
- **Clients:** Retail, Classic
- **Shape:** build version objects by 6-digit id string.
  ```
  {
    ["110005"] = BuildVersion { Id = "110005", Major, Minor, Patch, Name = "11.0.5", Description = <patch name> }
  }
  ```
- **Default:** `{}` (`Data/Data.lua:12`)
- **Lifetime:** session; built at `PLAYER_LOGIN` by `KrowiAF.CreateBuildVersions` (`Data/Data.lua:192`, `Api/BuildVersionDataApi.lua:60-79`)
- **Writers:** `Api/BuildVersionDataApi.lua:74`
- **Readers:** `Api/BuildVersionDataApi.lua:11`, `:52`, `:87`; `Data/TemporaryObtainable.lua:298`; `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:14`
- **Flags:** none
- **Notes:** object fields belong to the Objects/Api slices; listed here as the runtime table this file owns.

### DATA-016 data.BuildVersionsGrouped
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:13`
- **Clients:** Retail, Classic
- **Shape:** `{ [major - 2: number] = <KrowiAF.BuildVersionData major record> }`
- **Default:** `{}` (`Data/Data.lua:13`); replaced by `KrowiAF.GroupBuildVersions` (`Api/BuildVersionDataApi.lua:17-20`, called from `Filters.lua:85`)
- **Lifetime:** session
- **Writers:** `Api/BuildVersionDataApi.lua:17-19`
- **Readers:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:24`, `:28`
- **Flags:** DUPLICATE (re-keyed view of `KrowiAF.BuildVersionData`, `Api/BuildVersionDataApi.lua:18`)
- **Notes:** none
- **See also:** ROOT-119

### DATA-017 data.ContentTimeline
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:14`
- **Clients:** Retail (stays nil), Classic (built when `KrowiAF.ContentTimeline` exists, `DataAddons/Classic/ContentTimeline.lua:8`)
- **Shape:** `{ [retailBuildVersionId or ownBuildVersionId: string] = BuildVersion }`: maps a Retail patch id to the patch where this client reached that content; each own patch also maps to itself.
- **Default:** nil (`Data/Data.lua:14`)
- **Lifetime:** session; built by `CreateContentTimeline` (`Api/BuildVersionDataApi.lua:44-58`)
- **Writers:** `Api/BuildVersionDataApi.lua:45`, `:57`
- **Readers:** `KrowiAF.ResolveVersionAnchor` (`Api/BuildVersionDataApi.lua:85`), used by `Data/TemporaryObtainable.lua:302`, `:529`, `:610`
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-120

### DATA-018 data.Achievements
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:16`
- **Clients:** Retail, Classic
- **Shape:** every achievement object of the session, by id.
  ```
  {
    [achievementId: number] = addon.Objects.Achievement   -- fields: Objects slice
  }
  ```
- **Default:** `{}` (`Data/Data.lua:16`)
- **Lifetime:** session; empty until the achievement data tasks run after `PLAYER_LOGIN`; the cache walk adds objects for every id the game knows that no data file registered (`Data/AchievementCache.lua:31`, `:76`)
- **Writers:** `data.AddAchievementIfNil` (`Data/Data.lua:242-249`); the achievement data API (Api slice)
- **Readers:** throughout; in this slice `Data/Data.lua:286-296`, `Data/AchievementCache.lua:111`, `:270`, `Data/SpecialCategories.lua:14-15`, `:34`, `:53`, `:89`, `:106`, `:252`, `Gui/BlizzardOverrides.lua:91`, `Gui/BrowsingHistory/BrowsingHistory.lua:24`, `Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua:46`, `Gui/PetBattleLinks/MenuEntry.lua:58`
- **Flags:** none
- **Notes:** none

### DATA-019 data.AchievementIds
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:17`
- **Clients:** Retail, Classic
- **Shape:** list of the ids in DATA-018, sorted ascending at walk start (`Data/AchievementCache.lua:243`) and again right after the walk's first frame slice (`:257`, after the first `ResumeCache` returns, not when the walk ends); ids the walk adds in later slices are appended unsorted (`Data/Data.lua:245`).
- **Default:** `{}` (`Data/Data.lua:17`)
- **Lifetime:** session
- **Writers:** `data.AddAchievementIfNil` (`Data/Data.lua:245`), `data.SortAchievementIds` (`:251-253`)
- **Readers:** `Data/Data.lua:143`, `:284-318`; `Data/AchievementCache.lua:244`; `Data/SpecialCategories.lua:105-106`, `:251-252`
- **Flags:** DUPLICATE (of the keys of `data.Achievements`, DATA-018)
- **Notes:** `#data.AchievementIds` sets the summary slider maximum (DATA-025).

### DATA-020 data.Categories
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:19`
- **Clients:** Retail, Classic
- **Shape:** every category object of the session by numeric id (data categories, Blizzard-tab mirrors, special categories and their mirrored sub-trees).
  ```
  {
    [categoryId: number] = addon.Objects.Category   -- fields: Objects slice
  }
  ```
- **Default:** `{}` (`Data/Data.lua:19`)
- **Lifetime:** session; built during the category task group and the end of the load
- **Writers:** category data API (Api slice); `AddCategoriesToList` (`Data/Data.lua:321-327`); `AddCategory` (`Data/SpecialCategories.lua:282`); `AddCategoriesTree` (`Data/SpecialCategoryAchievements.lua:33`)
- **Readers:** throughout; in this slice `Data/Data.lua:359`, `Data/SpecialCategories.lua:294-299`, `Gui/BrowsingHistory/BrowsingHistory.lua:23`, `:37`; `Api/EventDataApi.lua:31`
- **Flags:** none
- **Notes:** ids of the Blizzard-tab mirrors, special categories and mirrors come from `GetNextFreeCategoryId` (DATA-028) and depend on load order; they are not stable across sessions. The browsing history (root `BrowsingHistory.lua`, another slice) stores category ids and looks them up here (`Gui/BrowsingHistory/BrowsingHistory.lua:23`).

### DATA-021 data.SummaryCategories
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:19`
- **Clients:** Retail, Classic
- **Shape:** empty table.
- **Default:** `{}` (`Data/Data.lua:19`)
- **Lifetime:** session
- **Writers:** not found
- **Readers:** not found
- **Flags:** UNCLEAR (Hypothesis: dead leftover)
- **Notes:** none

### DATA-022 KrowiAF_Categories
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:20`
- **Clients:** Retail, Classic
- **Shape:** global alias of `data.Categories` (same table).
- **Default:** `data.Categories` (`Data/Data.lua:20`)
- **Lifetime:** session
- **Writers:** `Data/Data.lua:20`
- **Readers:** not found in the shipped tree
- **Flags:** UNCLEAR (Hypothesis: a debug handle for `/dump` or for third-party addons; no reader in the addon) ; DUPLICATE (of `addon.Data.Categories`, DATA-020)
- **Notes:** not in the `## SavedVariables` list, so not saved.

### DATA-023 data.Maps
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:25`
- **Clients:** Retail, Classic
- **Shape:** zone (uiMapId) to achievement objects, built from zone data.
  ```
  {
    [uiMapId: number] = {
      Achievements: {Achievement}?,     -- nil when the zone data gave none
      Achievements10: {Achievement}?,   -- 10-player raid achievements
      Achievements25: {Achievement}?    -- 25-player raid achievements
    }
  }
  ```
- **Default:** `{}` (`Data/Data.lua:25`)
- **Lifetime:** session; filled by the zone data tasks
- **Writers:** `KrowiAF.AddZoneData` (`Api/ZoneDataApi.lua:39-47`)
- **Readers:** `addon.GetAchievementsInZone` (`Globals.lua:40-54`), used by `Data/Data.lua:233` and `Gui/WorldMapButton/WorldMapButtonMixin.lua:79`, `:92`, `:95`
- **Flags:** none
- **Notes:** linked map ids share entries per the zone data; ids not registered on this client are dropped and reported (`Api/ZoneDataApi.lua:18`).
- **See also:** ROOT-158

### DATA-024 data.Events
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:27-30`
- **Clients:** Retail, Classic
- **Shape:** event objects by type and event id.
  ```
  {
    [KrowiAF.Enum.EventType.Calendar] = { [eventId: number] = addon.Objects.Event },
    [KrowiAF.Enum.EventType.Widget]   = { [eventId: number] = addon.Objects.Event },
    [KrowiAF.Enum.EventType.World]    = { [eventId: number] = addon.Objects.Event }
  }
  ```
- **Default:** three empty sub-tables (`Data/Data.lua:27-30`)
- **Lifetime:** session; filled by the event data tasks
- **Writers:** `KrowiAF.AddEventData` (`Api/EventDataApi.lua:38`)
- **Readers:** `Data/TemporaryObtainable.lua:173`; `Features/EventReminders/Data/EventData.lua:34`, `:57`, `:118`, `:205`; `Features/EventReminders/AlertSystem.lua:333`; `Features/EventReminders/Data/EventObserver.lua:51`, `:101`, `:178`; `Features/EventReminders/Data/EventScheduler.lua:65`; `Features/EventReminders/Timeline/Timeline.lua:124`, `:262`, `:300`, `:1460`
- **Flags:** none
- **Notes:** an event with several ids is stored once per id, each with the full id list (`Api/EventDataApi.lua:37-38`).

### DATA-025 Summary slider maximum
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:141-144`
- **Clients:** Retail, Classic
- **Shape:** writes `max = #data.AchievementIds` on the options row table `<Prefix>_Layout.args.Summary.args.Summary.args.NumAchievements`.
- **Default:** whatever the options declaration had before the end of the load
- **Lifetime:** set once per login, end-of-load task (`Data/Data.lua:177`)
- **Writers:** `SetSummaryMaximum` (`Data/Data.lua:141-144`)
- **Readers:** the options window (Options slice)
- **Flags:** UNCLEAR (Hypothesis: the row's max is the achievement count, while the setting `summary.numAchievements` is declared with `Max = 25`, `Settings/Declarations.lua:68`; which limit the player actually meets depends on the options library)
- **Notes:** none

### DATA-026 cachedZone (Current Zone fill)
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:216-240`
- **Clients:** Retail, Classic
- **Shape:** `cachedZone: number?`, the uiMapId of the last Current Zone fill. The fill writes on each Current Zone special category (one per tab): `Achievements = <list from GetAchievementsInZone>` when shown on that tab, else nil; `CountsDirty = true`.
- **Default:** nil
- **Lifetime:** session; refilled whenever `C_Map.GetBestMapForUnit("player")` differs from the cached value at a window update
- **Writers:** `data.GetCurrentZoneAchievements` (`Data/Data.lua:232-238`)
- **Readers:** same (`:229`); callers `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:131`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:280`
- **Flags:** none
- **Notes:** all tabs' Current Zone categories share the same list table (`:233-236`). The zone is only re-read when a window frame updates, not on a zone-change event. Returns true when the zone changed.

### DATA-027 tmpC / addedOutOfOrder (Blizzard tab mirror build)
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:263-345`
- **Clients:** Retail, Classic
- **Shape:** `tmpC: { [blizzardCategoryId] = Category }` (the mirror of Blizzard's category tree for the addon's "Achievements" tab); `addedOutOfOrder: { [achievementId] = true }` (achievements already placed through a series).
- **Default:** `{}`, `{}` (`Data/Data.lua:263`, `:292`)
- **Lifetime:** built and discarded once per session in `data.LoadBlizzardTabAchievements`; both set to nil after (`:343-344`)
- **Writers:** `LoadAllCategories`, `LinkParentAndChildren`, `AddAchievementToCategory`, `AddCategoriesToList` (`Data/Data.lua:264-327`)
- **Readers:** same
- **Flags:** none
- **Notes:** runs only if `addon.Tabs["Achievements"]` exists (`:330`). Each Blizzard category becomes a new `Category` with Blizzard's name, then gets a fresh id from `GetNextFreeCategoryId` (`:323-325`), so Blizzard's own ids are not kept. Achievements go to `GetAchievementCategory(id)`, series added from their first member downward (`:311-316`, `:299-302`); tracking ones are skipped when `categories.trackingAchievements.doLoad` is off (`:308`). Chain links: `GetPreviousAchievement` → `AddNext` (`:283-290`). A second call in the same session would error on `tmpC == nil`. Retail wraps this function to rename a category afterwards (`Plugins/AchievementsTabFixes.lua:56-60`).

### DATA-028 freeCategoryId
- **Category:** RUNTIME
- **Location:** `Data/Data.lua:356-366`
- **Clients:** Retail, Classic
- **Shape:** number; the last id handed out by `data.GetNextFreeCategoryId`. On first use it is set to the highest key of `data.Categories`, then incremented per call.
- **Default:** 0 (`Data/Data.lua:356`)
- **Lifetime:** session
- **Writers:** `data.GetNextFreeCategoryId` (`Data/Data.lua:357-366`)
- **Readers:** callers `Data/Data.lua:323`, `Data/SpecialCategories.lua:314`, `Data/SpecialCategoryAchievements.lua:31`
- **Flags:** none
- **Notes:** the maximum is scanned only once; ids written into `data.Categories` later by other code are not seen (`Api/CategoryDataBuilder.lua:55` comment says the id space is shared).

### DATA-029 Blizzard category and series reads
- **Category:** EXTERNAL
- **Location:** `Data/Data.lua:266`, `:276`, `:285`, `:312`, `:314`, `:334`
- **Clients:** Retail, Classic
- **Shape:** API calls whose results are stored in category objects: `GetCategoryList()`, `GetCategoryInfo(id)` (name, parentID), `GetAchievementCategory(achId)`; and through addon helpers `addon.GetPreviousAchievement`, `addon.GetFirstAchievementId` (Globals slice).
- **Default:** none
- **Lifetime:** once per login (end-of-load task)
- **Writers:** the game
- **Readers:** `data.LoadBlizzardTabAchievements` and its helpers
- **Flags:** none
- **Notes:** none

### DATA-030 utcOffsetSeconds / KrowiAF_GetUtcOffsetSeconds
- **Category:** RUNTIME
- **Location:** `Data/EventData.lua:9-27`
- **Clients:** Retail, Classic
- **Shape:** `utcOffsetSeconds: number` (the realm's UTC offset minus the PC's, in seconds, whole hours only); the global function `KrowiAF_GetUtcOffsetSeconds` computes it on first call from `GetServerTime()`, `date()` and `C_DateAndTime.GetServerTimeLocal()`, then replaces itself with a function returning the cached value.
- **Default:** nil until the first call
- **Lifetime:** session; computed once, never refreshed (a DST change during a session is not picked up)
- **Writers:** `KrowiAF_GetUtcOffsetSeconds` (`Data/EventData.lua:22-25`)
- **Readers:** `Data/EventData.lua:52-53`; `Data/TemporaryObtainable.lua:40`, `:398`, `:454`, `:557`, `:561`, `:637`, `:641`
- **Flags:** none
- **Notes:** a global function written on purpose (allowlist per `.claude/rules/taint.md`, not verified here). The offset is computed from day-of-year and hour differences only.

### DATA-031 calendarEventsCache
- **Category:** RUNTIME
- **Location:** `Data/EventData.lua:29-59`, `:81-123`
- **Clients:** Retail, Classic
- **Shape:** the next occurrence of each calendar holiday in the next 13 months.
  ```
  {
    [eventId: number] = {
      StartTime: number,   -- true UTC seconds (GetSecondsSince(event.startTime) - utc offset)
      EndTime: number,
      Name: string         -- event.title
    }
  }
  ```
- **Default:** nil (`Data/EventData.lua:29`)
- **Lifetime:** session; built on the first `GetNextEventOccurance` call after login (lazy), kept for the session; set back to nil when a read hit secret values
- **Writers:** `CacheDayEvent` (`Data/EventData.lua:54-58`), `eventData.BuildCalendarEventsCache` (`:93`, `:111`)
- **Readers:** `eventData.GetNextEventOccurance` (`:144-151`), `eventData.IsCalendarEventsCacheBuilt` (`:129-131`), `ContinueOnCalendarEventsCacheBuilt` (`:137`)
- **Flags:** none
- **Notes:** only `calendarType == "HOLIDAY"` events, first occurrence per id from today's day onward (`:44-50`). The walk is skipped while Blizzard's calendar frame is shown (`:89-91`). Callers: `Data/TemporaryObtainable.lua:174`, `:181`; `Features/EventReminders/...` (DATA-024 readers). An occurrence that ends during the session stays cached (end check happens in the caller).

### DATA-032 calendarEventsCacheDeferred
- **Category:** RUNTIME
- **Location:** `Data/EventData.lua:29`, `:39-42`, `:82-84`, `:125-127`
- **Clients:** Retail, Classic
- **Shape:** `true?`: a build met secret values (`canaccessvalue` false), and no rebuild is tried until cleared.
- **Default:** nil
- **Lifetime:** session; cleared on every `PLAYER_ENTERING_WORLD` (`Krowi_AchievementFilter.lua:126-129`)
- **Writers:** `CacheDayEvent` (`:40`), `eventData.ClearCalendarEventsCacheDeferral` (`:126`)
- **Readers:** `CacheDayEvents` (`:65`), `CacheMonthEvents` (`:75`), `BuildCalendarEventsCache` (`:82`, `:101`, `:110`)
- **Flags:** none
- **Notes:** none

### DATA-033 waitingForCalendarEventsCache
- **Category:** RUNTIME
- **Location:** `Data/EventData.lua:30`, `:116-122`, `:136-142`
- **Clients:** Retail, Classic
- **Shape:** list of functions to run once a cache build succeeds.
- **Default:** `{}` (`Data/EventData.lua:30`)
- **Lifetime:** session; emptied at each successful build
- **Writers:** `eventData.ContinueOnCalendarEventsCacheBuilt` (`:141`), `BuildCalendarEventsCache` (`:118`)
- **Readers:** `BuildCalendarEventsCache` (`:116-121`)
- **Flags:** none
- **Notes:** used by the Time Limited late fill (`Data/SpecialCategories.lua:149-151`).

### DATA-034 Calendar reads and month moves
- **Category:** EXTERNAL
- **Location:** `Data/EventData.lua:32`, `:62`, `:95-108`
- **Clients:** Retail, Classic
- **Shape:** `C_Calendar.GetDayEvent(0, day, i)`, `C_Calendar.GetNumDayEvents(0, day)`, `C_DateAndTime.GetCurrentCalendarTime()`; the walk moves the game's selected calendar month with `C_Calendar.SetAbsMonth(month, year)` and `C_Calendar.SetMonth(1)` up to 13 times, then sets it back to the current month (`:96`, `:104`, `:108`).
- **Default:** none
- **Lifetime:** at each cache build
- **Writers:** the game
- **Readers:** DATA-031
- **Flags:** none
- **Notes:** the walk ends on the current month, so a player whose calendar showed another month finds it on the current one; that is why it waits while `CalendarFrame` is shown (`:86-91`).

### DATA-035 loadDiagnostics.Kind
- **Category:** STATIC
- **Location:** `Data/LoadDiagnostics.lua:12-35`
- **Clients:** Retail, Classic
- **Shape:** string enum: `UnregisteredAchievement`, `UnscheduledVersion`, `UnknownAnchorFunction`, `MalformedObtainable`, `UnparsedCategoryNode`, `UnregisteredCategory`, `TaskFailed`, `SavedDataEntrySkipped` (each value equals its key).
- **Default:** as listed (`Data/LoadDiagnostics.lua:12-35`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** report sites `Api/CategoryDataApi.lua:18`, `:86`, `:228`; `Api/CustomCriteriaApi.lua:7`; `Api/EventDataApi.lua:33`; `Api/GuideDataApi.lua:8`; `Api/PetBattleLinkDataApi.lua:35`; `Api/TooltipDataApi.lua:20`; `Api/TransmogSetDataApi.lua:7`; `Api/ZoneDataApi.lua:18`; `Objects/Achievement.lua:177`; `Data/TaskRunner.lua:26`; `Krowi_AchievementFilter.lua:94`; `loadDiagnostics:Print` (`Data/LoadDiagnostics.lua:74`, `:93`, `:96-99`, `:58`)
- **Flags:** none
- **Notes:** `SavedDataEntrySkipped` (`:32-34`, new at 19ea0037) is not a data defect: it is one entry of an old saved file that the saved-data conversion (migration 4, `Settings/Migrations.lua:364`, `Settings/Conversion.lua`) left out because no code writes that shape; its `Detail` is the entry's path. It is not in `defectKinds` (DATA-039) and has its own block in the debug print (`Data/LoadDiagnostics.lua:96-103`).

### DATA-036 loadDiagnostics.Entries
- **Category:** RUNTIME
- **Location:** `Data/LoadDiagnostics.lua:38`, `:46-49`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    { Kind: string,            -- a Kind value
      Id: any,                 -- usually an achievement or category id; "task" for TaskFailed; nil for SavedDataEntrySkipped
      Detail: string,          -- for SavedDataEntrySkipped: the skipped saved entry's path
      Source: { Registry: string, Key: any }? }  -- the data group loading at the time
  }
  ```
- **Default:** `{}` (`Data/LoadDiagnostics.lua:38`)
- **Lifetime:** session; never cleared. Reports come from the data API and `Objects/Achievement.lua:177` (obtainability setup) while the login data tasks run, from a failing task (`Data/TaskRunner.lua:26`, `Api/CategoryDataApi.lua:228`), and, at `PLAYER_LOGIN` before the data load starts, one `SavedDataEntrySkipped` per entry the saved-data conversion left out (`Krowi_AchievementFilter.lua:93-95`, before `addon.Data:LoadOnPlayerLogin` at `:97`)
- **Writers:** `loadDiagnostics:Report` (`:47`)
- **Readers:** `loadDiagnostics:Print` (`:61-114`, debug mode only); `Tests/Obtainable.lua:140`
- **Flags:** none
- **Notes:** in game the only output is the debug print at the end of the load; `Print` calls `GetAchievementInfo` to tell a Shared reference from a typo (`:75`) and lists each skipped saved entry's path (`:96-103`). The `SavedDataEntrySkipped` reports carry `Source = nil`, as no data group has set one yet (DATA-038). They count towards the "entries skipped or dropped" total (`:86`).

### DATA-037 loadDiagnostics.Counts
- **Category:** RUNTIME
- **Location:** `Data/LoadDiagnostics.lua:39`, `:48`
- **Clients:** Retail, Classic
- **Shape:** `{ [kind: string] = number }`
- **Default:** `{}` (`Data/LoadDiagnostics.lua:39`)
- **Lifetime:** session
- **Writers:** `loadDiagnostics:Report` (`:48`)
- **Readers:** `loadDiagnostics:Print` (`:93-94`, `:96-97`, `:105-106`)
- **Flags:** DUPLICATE (derivable from `Entries`, DATA-036)
- **Notes:** none

### DATA-038 source (current diagnostics source)
- **Category:** RUNTIME
- **Location:** `Data/LoadDiagnostics.lua:41-44`
- **Clients:** Retail, Classic
- **Shape:** `{ Registry: string, Key: any }`, the data group the load is in.
- **Default:** nil
- **Lifetime:** session; replaced by the first task of each group (DATA-014)
- **Writers:** `loadDiagnostics.SetSource` (`:42-44`)
- **Readers:** `loadDiagnostics:Report` (`:47`)
- **Flags:** none
- **Notes:** a report made after the load would carry the last group's source, `EndOfLoad` (`Data/Data.lua:175`); one made before the first group, such as the conversion's `SavedDataEntrySkipped` reports (`Krowi_AchievementFilter.lua:94`), carries nil.

### DATA-039 defectKinds
- **Category:** STATIC
- **Location:** `Data/LoadDiagnostics.lua:58`
- **Clients:** Retail, Classic
- **Shape:** list `{ TaskFailed, UnknownAnchorFunction, MalformedObtainable, UnparsedCategoryNode, UnregisteredCategory }`, the kinds `Print` lists one by one.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `loadDiagnostics:Print` (`:104`)
- **Flags:** none
- **Notes:** `SavedDataEntrySkipped` is deliberately left out; `Print` lists it in its own block (`:96-103`).

### DATA-040 Load moments (categories, special categories, cache built)
- **Category:** RUNTIME
- **Location:** `Data/LoadState.lua:17-77`, `:90-96`
- **Clients:** Retail, Classic
- **Shape:** three file-local moments, each:
  ```
  { Done: boolean,             -- the moment has passed
    Waiting: {function}? }     -- nil once triggered
  ```
  `categories` (the category task group ran, `Data/Data.lua:68`), `specialCategories` (`Data/Data.lua:180`), `cacheBuilt` (`Data/Data.lua:152`). Public questions `AreCategoriesLoaded`, `AreSpecialCategoriesLoaded`, `IsCacheBuilt`; `ContinueOn*` runs a function now or at the trigger; `Trigger*` only works once.
- **Default:** `{ Done = false, Waiting = {} }` each (`Data/LoadState.lua:17-21`)
- **Lifetime:** session; each triggered once per login
- **Writers:** `Trigger` (`:31-41`), `ContinueOn` (`:23-29`), `loadState.WithSpecialCategoriesNotLoaded` (test hook, `:90-96`)
- **Readers:** see the many callers (`Api/API.lua:141`, `Features.lua:358`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:23`, `Objects/Achievement.lua:55`, `Options/Layout.lua:50`, `:88`, `:200`, `Data/SpecialCategories.lua:69`, `Data/SpecialCategoryAchievements.lua:7`, `Data/Data.lua:222`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:34`, `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:66`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:110`, `Features/EventReminders/Data/EventObserver.lua:47`, `Features/EventReminders/Data/EventScheduler.lua:61`, `Options/Window/Help/ShowMe.lua:21`)
- **Flags:** none
- **Notes:** `loadState.StillLoading` (`:81-86`) prints a chat line when a player action is refused or deferred during the load. A Data Manager rebuild does not reset `cacheBuilt`.

### DATA-041 ignoreAchievementIds
- **Category:** STATIC
- **Location:** `Data/AchievementCache.lua:9-21`
- **Clients:** Retail, Classic (one id differs per client, `Data/AchievementCache.lua:13-17`)
- **Shape:** `{ [achievementId: number] = true }`: ids the game database carries but that were never obtainable.
  ```
  { [7268] = true, [7269] = true, [7270] = true,   -- Mists beta scenario "Temple of Kotmogu" (all clients)
    [40910] = true }                                -- Retail only (IsMainline); Classic gets [40821] instead ("Successfully Stress Test CN Realms")
  ```
- **Default:** as above (`Data/AchievementCache.lua:9-17`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the file-local `IgnoreAchievement` (`Data/AchievementCache.lua:19-21`), called by `HandleAchievement` (`:67`) and `ReadAndHandle` (`:112`)
- **Flags:** none
- **Notes:** at 19ea0037 the list and `IgnoreAchievement` are file-local to the cache walk; no other file reads them. `IgnoreAchievement` also skips any id with negative points, statistics and guild achievements (`:20`); those never get an object from the walk, a saved record or points.

### DATA-042 KrowiAF_Achievements
- **Removed:** at 19ea0037; `KrowiAF_Achievements` now has one owner, `SavedVariables/Achievements.lua:15-36` (format 2, defaults for `Completed`, `NotCompleted`, `Watched` at `:24-28`, `LastCompleted` retired at `:34`), inventoried by the SV slice

### DATA-043 KrowiAF_Achievements.Completed
- **Removed:** at 19ea0037; `KrowiAF_Achievements.Completed` is owned by `SavedVariables/Achievements.lua` (format at `:7`, `SetEarnedBy` `:56-82`, readers `:131-175`, per-character clears `:177-221`), keyed by the registry's character id, inventoried by the SV slice

### DATA-044 KrowiAF_Achievements.NotCompleted
- **Removed:** at 19ea0037; `KrowiAF_Achievements.NotCompleted` is owned by `SavedVariables/Achievements.lua` (format at `:8-11`, one row per achievement with a slot per character id; `SetNotEarnedBy` `:87-112`, `SetCriteriaProgress` `:114-128`), written by the walk at `Data/AchievementCache.lua:55-62`, inventoried by the SV slice

### DATA-045 KrowiAF_Achievements.LastCompleted
- **Removed:** at 19ea0037; the list is no longer saved: the saved key is retired (`SavedVariables/Achievements.lua:34`) and the Summary's list lives in memory per GUID (`SavedVariables/Achievements.lua:223-272`), inventoried by the SV slice

### DATA-046 KrowiAF_Achievements.Watched
- **Removed:** at 19ea0037; `KrowiAF_Achievements.Watched` is owned by `SavedVariables/Achievements.lua` (format at `:12`, keyed by character id; writes `:279-345`), inventoried by the SV slice; its loading moved into this slice's `Data/SpecialCategories.lua:43-101` (DATA-052, DATA-M08, DATA-M10, DATA-M11)

### DATA-047 newAchievementsEarned
- **Removed:** at 19ea0037; the session's earned list is `newAchievementsEarned` in `SavedVariables/Achievements.lua:235` (written by `RegisterNewAchievementEarned`, `:275-277`, from `Data/AchievementCache.lua:293`), inventoried by the SV slice

### DATA-048 KrowiAF_SavedData.CharacterList
- **Removed:** at 19ea0037; `KrowiAF_SavedData.CharacterList` is the character registry owned by `SavedVariables/SavedData.lua` (key `:25`, default `:21`, ids `:53-87`, `Upsert` `:91-107`, `AddPoints` `:123-126`, `Delete` `:130-143`, `ResetPoints` `:146-148`), inventoried by the SV slice; this slice's walk calls `Upsert`, `ResetPoints` and `AddPoints` (`Data/AchievementCache.lua:241-242`, `:85`) and reads `Ignore` (`:91`)

### DATA-049 KrowiAF_SavedData.ExcludedAchievements
- **Category:** PERSISTED
- **Location:** `Data/SpecialCategories.lua:27-41`, `Data/SpecialCategoryAchievements.lua:244` (this slice's loading and emptying); the key's owner is `SavedVariables/SavedData.lua:28`, `:177-208` (SV slice)
- **Clients:** Retail, Classic
- **Shape:** `{ [achievementId: number] = true }`, account-wide; the table itself is nil while empty.
- **Default:** nil; made by the first `Exclude` (`SavedVariables/SavedData.lua:180-187`)
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** only through the owner's write functions: `Exclude` / `Include` from `achievement:Exclude` / `achievement:Include` (`Objects/Achievement.lua:137-145`, Objects slice); `ClearExcluded(true)` from `addon.IncludeAchievement` sets the table to nil when it holds no key (`Data/SpecialCategoryAchievements.lua:244`); `DropUnknownExcluded` from `specialCategories.LoadExcludedAchievements` deletes ids with no achievement object (`Data/SpecialCategories.lua:37-38`); `ClearExcluded()` from the options' include-all (`Options/Layout.lua:207`, `:218`)
- **Readers:** `specialCategories.LoadExcludedAchievements` (`Data/SpecialCategories.lua:28-41`, through `SavedData.Get`); `Options/Layout.lua:210-215`
- **Flags:** none
- **Notes:** the same key is inventoried by its owner in the SV slice (`SavedVariables/SavedData.lua:28`); merge the two, this entry is the loader's view. The load re-excludes each known id through `addon.ExcludeAchievement(achievement, false)` (`Data/SpecialCategories.lua:36`), whose `achievement:Exclude` writes the same id into the table again while the load walks it (`Data/SpecialCategoryAchievements.lua:248`, `Objects/Achievement.lua:144`). Since 19ea0037 the load no longer goes through the shared `LoadAchievements` helper (`Data/SpecialCategories.lua:8-20`, still used by Tracking and Uncategorized) and returns at once when the key is not a table (`:30-32`). There is no per-character variant, unlike the Watch List. A list the player builds by acting on achievements is PERSISTED user data, not a SETTING.
- **See also:** ROOT-061

### DATA-050 specialCategoriesMatrix
- **Category:** STATIC
- **Location:** `Data/SpecialCategories.lua:154-275`
- **Clients:** Retail, Classic
- **Shape:** ordered list of the special categories made on every tab.
  ```
  {
    { CategoryType: string,        -- key in addon.SpecialCategories
      Text: string,                -- localized name
      Side: "TOP" | "BOTTOM" | nil,-- TOP: inserted at the matrix position; BOTTOM: appended
      ParentCategoryType: string?, -- hang under that special category of the same tab
      ShowByDefault: true?,        -- default of categories.shownOnTab on every tab
      PostLoad: function(category, index)?,
      LoadData: function()? }      -- run once the cache walk finished
  }
  ```
  Rows in order: Summary (TOP, `ShowByDefault`, `IsSummary`, always visible per `shownOnTab`), WatchList (TOP, flexible, `IsWatchList`, loads the saved `KrowiAF_Achievements.Watched` through `specialCategories.LoadWatchedAchievements`, `Data/SpecialCategories.lua:45-66`, `:174-177`), CurrentZone (TOP, flexible, `IsCurrentZone`), SelectedZone (TOP, flexible, `IsSelectedZone`), SearchResults (TOP, flexible), TrackingAchievements (BOTTOM, flexible, `IsTracking`, loads DATA-003), Excluded (BOTTOM, flexible, loads DATA-049), Uncategorized (BOTTOM, flexible, loads DATA-002), RecentlyAdded (under Summary; achievements whose `BuildVersion.Id` equals the running client's `GetBuildInfo()` x.y.z), TimeLimited (under Summary; achievements whose obtainable state is "Current").
- **Default:** as listed; the `categories.shownOnTab` default injected per category and tab is `ShowByDefault or tabName == "Specials"` (`Data/SpecialCategories.lua:329`, registered at `Options/Layout.lua:269`): Summary on every tab, every other top-level special category only on the Specials tab
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `specialCategories:Load` (`Data/SpecialCategories.lua:305-317`), `InjectDynamicOptions` (`Data/SpecialCategories.lua:319-334`, at `ADDON_LOADED`, `Krowi_AchievementFilter.lua:29`), `specialCategories.LoadData` (`Data/SpecialCategories.lua:336-342`)
- **Flags:** none
- **Notes:** RecentlyAdded and TimeLimited have a parent and get no `shownOnTab` option (`:321`); they exist on every tab under that tab's Summary. `shownOnTab` is keyed by the tab's position in `addon.TabsOrder` (`:322`, `Options/Layout.lua:269`), not by tab name. Its option text says it needs a reload (`Options/Layout.lua:291`).

### DATA-051 specialCategoryIds
- **Category:** RUNTIME
- **Location:** `Data/SpecialCategories.lua:277-303`
- **Clients:** Retail, Classic
- **Shape:** `{ [CategoryType: string] = { [i] = categoryId, [tabName: string] = categoryId } }` (list part in tab order plus name keys).
- **Default:** `{}` (`Data/SpecialCategories.lua:277`)
- **Lifetime:** session; wiped and refilled by `specialCategories:Load`
- **Writers:** `AddCategory` (`:280-281`), `specialCategories:Load` (`:310-311`)
- **Readers:** `AddCategory` (`:288-290`, finds the parent special category of the same tab)
- **Flags:** DUPLICATE (ids of the categories also held in `addon.SpecialCategories.<Type>`, DATA-052)
- **Notes:** none

### DATA-052 addon.SpecialCategories.<CategoryType>
- **Category:** RUNTIME
- **Location:** `Data/SpecialCategories.lua:3`, `:279-317`
- **Clients:** Retail, Classic
- **Shape:** one list per special category type, one category per tab, in `addon.TabsOrder` order.
  ```
  addon.SpecialCategories = {
    Summary = {Category, ...}, WatchList = {...}, CurrentZone = {...}, SelectedZone = {...},
    SearchResults = {...}, TrackingAchievements = {...}, Excluded = {...}, Uncategorized = {...},
    RecentlyAdded = {...}, TimeLimited = {...},
    -- plus the module functions Load, LoadData, InjectDynamicOptions, LoadTrackingAchievements,
    -- LoadExcludedAchievements, LoadWatchedAchievements, ReloadWatchedAchievements, ClearWatchedAchievements,
    -- CopyAccountWideToCharacter, LoadTimeLimitedAchievements on the same table
  }
  ```
  Each category is a new `addon.Objects.Category` with an id from DATA-028, stored in `data.Categories`, inserted into its tab's root (TOP at the matrix position, BOTTOM appended, child of the tab's Summary for RecentlyAdded/TimeLimited).
- **Default:** lists absent until the end of the login load (`Data/Data.lua:179`)
- **Lifetime:** session; created once per login by `specialCategories:Load`; contents changed by watch/exclude/zone/search actions
- **Writers:** `specialCategories:Load` (`Data/SpecialCategories.lua:305-317`); the fills: Current Zone `Data/Data.lua:234-238`; Selected Zone `Gui/WorldMapButton/WorldMapButtonMixin.lua:30-35`; Search Results `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:6-8`; Watch List, Tracking, Excluded, Uncategorized `Data/SpecialCategoryAchievements.lua:100-265`; Watch List from saved data `Data/SpecialCategories.lua:45-101`; Excluded from saved data `:27-41`; Recently Added `:251-262`; Time Limited `:104-152`
- **Readers:** `Api/API.lua:145-150`; `Data/Data.lua:225`; `Data/SpecialCategoryAchievements.lua`; `Gui/WorldMapButton/WorldMapButtonMixin.lua:30-38`; `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:6-14`; the module functions: `Options/Layout.lua:76`, `:80`, `:84`, `:97`, `:147`, `:157`, `:191`; `Data/SpecialCategoryAchievements.lua:168`
- **Flags:** none
- **Notes:** a tab whose tree failed to load still gets a category per type, hung nowhere (`Data/SpecialCategories.lua:283-298`). Watch List load (`:45-66`, moved into this file at 19ea0037): with `categories.watchList.characterSpecific` on it lists the ids whose saved entry holds the player's registry id (`addon.SavedVariables.SavedData.IdOf(UnitGUID("player"))`, `:51`, `:55-58`; a player with no id yet loads nothing), else the ids with `AccountWide` (`:59-60`); an id with no achievement object is dropped from the file (DATA-M08). `ReloadWatchedAchievements` (`:68-84`) refuses with a chat line before the special categories exist, empties the Watch List categories, reloads, and refreshes an open window. Time Limited is filled once at the end of the load and is not refreshed later in the session; when the holiday cache was not built yet, holidays going on are added once it builds (`AddLateTimeLimitedAchievements`, `:126-141`, via DATA-033, scheduled with `C_Timer.After(0)`); nothing is ever removed. Recently Added compares against the exact running patch x.y.z (`:246-249`). The Selected Zone category's `Name` is overwritten with "Selected Zone (<map name>)" on each map button click (`Gui/WorldMapButton/WorldMapButtonMixin.lua:33`). Category flags set here (`IsSummary`, `IsWatchList`, `IsCurrentZone`, `IsSelectedZone`, `IsTracking`) are read by `Filters.lua:344-353`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:230`, `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:45`, `:58`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:142`, `:279`, `Features/RightClickMenu/FirstCategory.lua:7`.

### DATA-053 Mirrored sub-category nodes (Watch List, Tracking, Excluded)
- **Category:** RUNTIME
- **Location:** `Data/SpecialCategoryAchievements.lua:16-70`
- **Clients:** Retail, Classic
- **Shape:** with the matching `showSubCategories` setting on, each watched/excluded/tracking achievement is placed under a copy of its category chain (tab root name down to its own category) below the special category; nodes with the same name are reused. New nodes are `Category` objects with fresh ids in `data.Categories`, flagged `IsWatchList = true`, `IsTracking = true` or `Excluded = true`.
- **Default:** none until an achievement is added
- **Lifetime:** session; dropped by `ClearTree` when empty (`:72-82`) and by the reset functions on a layout rebuild (`:100-146`)
- **Writers:** `AddCategoriesTree` (`:16-40`), `ClearTree`, `ResetCategories`, `addon.ResetTrackingAchievementsCategories`
- **Readers:** the category frame (Gui slice) through `data.Categories` and the tree
- **Flags:** none
- **Notes:** emptied mirror nodes stay in `data.Categories` after removal from the tree (no removal from `data.Categories` found). Sub-category settings: `categories.watchList.showSubCategories`, `categories.trackingAchievements.showSubCategories`, `categories.excluded.showSubCategories` (`Settings/Declarations.lua:36`, `:42`, `:45`).

### DATA-054 achievement.WatchListCategories / achievement.ExcludedCategories
- **Category:** RUNTIME
- **Location:** `Data/SpecialCategoryAchievements.lua:87-106`, `:153-162`, `:226-235`
- **Clients:** Retail, Classic
- **Shape:** list of category nodes (roots or mirror leaves) the achievement was added to as watched or excluded.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Objects/Achievement.lua:108-116` (add); this slice clears them on unwatch/include and rebuild (`Data/SpecialCategoryAchievements.lua:90`, `:162`, `:235`)
- **Readers:** `addon.ClearWatchAchievement` (`:153-160`), `addon.IncludeAchievement` (`:226-233`), `Objects/Achievement.lua:133-134`
- **Flags:** none
- **Notes:** tracking achievements are added with plain `AddAchievement`, which links them through `Category`/`MoreCategories` instead; `UnlinkTrackingCategories` undoes that on rebuild (`:118-137`).

### DATA-055 Watch / exclude actions during the load (SavedForLater)
- **Category:** RUNTIME
- **Location:** `Data/SpecialCategoryAchievements.lua:6-12`, `:148-265`
- **Clients:** Retail, Classic
- **Shape:** no stored state of its own: before the special categories exist, watch/unwatch/exclude/include save the choice (`KrowiAF_Achievements.Watched` through `SavedVariables/Achievements.lua:290-321`, SV slice; DATA-049), print "Still loading..." in chat and stop; the end of the load builds the lists from saved data.
- **Default:** none
- **Lifetime:** the first seconds after login
- **Writers:** `SavedForLater` (`:6-12`)
- **Readers:** `addon.ClearWatchAchievement`, `addon.WatchAchievement`, `addon.IncludeAchievement`, `addon.ExcludeAchievement`
- **Flags:** none
- **Notes:** `addon.ClearWatchAchievement` (`Data/SpecialCategoryAchievements.lua:166-171`) calls `addon.SpecialCategories.ClearWatchedAchievements()` (`Data/SpecialCategories.lua:87-91`: unwatch every saved id in the current scope, DATA-M11) whenever a Watch List root has an empty `Achievements` list or an empty `Children` list after a removal; `addon.IncludeAchievement` has the matching check for Excluded but only sets `Achievements = nil` (`Data/SpecialCategoryAchievements.lua:239-243`), then drops the saved table when it holds no key (`Data/SpecialCategoryAchievements.lua:244`, DATA-M13). `addon.ExcludeAchievement` with `categories.excluded.show` off saves the exclusion but adds nothing to Excluded, and refreshes the view even when called with `update == false` (`Data/SpecialCategoryAchievements.lua:252-264`). `addon.WatchAchievement` keeps the achievement list's scroll position across the refresh (`Data/SpecialCategoryAchievements.lua:185-189`).

### DATA-056 currentTask / currentError
- **Category:** RUNTIME
- **Location:** `Data/TaskRunner.lua:6-29`
- **Clients:** Retail, Classic
- **Shape:** the task being run (function or `{func, args...}`) and the error it raised, kept in file-level variables so the protected call allocates nothing.
- **Default:** nil
- **Lifetime:** per task
- **Writers:** `RunTask` (`:21`, `:23`, `:27`), `OnTaskError` (`:16`)
- **Readers:** `RunCurrentTask` (`:7-13`), `RunTask` (`:26`)
- **Flags:** none
- **Notes:** a failing task is reported as `TaskFailed` (DATA-036) and skipped.

### DATA-057 taskIndex
- **Category:** RUNTIME
- **Location:** `Data/TaskRunner.lua:31-63`
- **Clients:** Retail, Classic
- **Shape:** number, index of the next task in the current group.
- **Default:** 1 (`:31`)
- **Lifetime:** session; file-level, shared by every `addon.StartTasksGroups` call
- **Writers:** `GetNextTask` (`:52`, `:59`)
- **Readers:** `GetNumOfTasksLeft` (`:37`), `GetNextTask` (`:53`, `:60`), `continue` (`:70`)
- **Flags:** none
- **Notes:** not reset on entry to `StartTasksGroups`; after a run it is left past the end of the last group, so a second run in the same session would start its first group at that stale index. The game calls `StartTasksGroups` once per session (`Data/Data.lua:207`).

### DATA-058 Task runner frame budget (maxDuration)
- **Category:** RUNTIME
- **Location:** `Data/TaskRunner.lua:40-49`, `:66`
- **Clients:** Retail, Classic
- **Shape:** number of ms the runner may use per frame: `500 / (tonumber(C_CVar.GetCVar("targetFPS")) or GetFrameRate())`, half a frame at the target rate; when exceeded the runner continues next frame with `C_Timer.After(0, continue)` and calls `onDelay(tasksLeft)`.
- **Default:** computed at the start of the run
- **Lifetime:** per run
- **Writers:** `addon.StartTasksGroups` (`:66`)
- **Readers:** `Delay` (`:41`)
- **Flags:** DUPLICATE (same formula in the cache walk, `Data/AchievementCache.lua:246`)
- **Notes:** the check runs after each task, so one long task is never split. With `targetFPS` read as `"0"` the budget is infinite (code-evident, not verified in game). Groups run in the order described in DATA-014.

### DATA-059 secondsPerWeek
- **Category:** STATIC
- **Location:** `Data/TemporaryObtainable.lua:6`
- **Clients:** Retail, Classic
- **Shape:** number 604800.
- **Default:** 604800
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetResetTime` (`:52`), `GetSeasonStartTime` (`:75`), `GetSeasonEndTime` (`:86`)
- **Flags:** none
- **Notes:** none

### DATA-060 Season function overrides without C_MythicPlus
- **Category:** RUNTIME
- **Location:** `Data/TemporaryObtainable.lua:8-17`
- **Clients:** any client without `C_MythicPlus` (the branch comment says Classic); Retail keeps the API versions
- **Shape:** `GetPreviousMplusSeason` and `GetCurrentMplusSeason` are replaced on the module with functions returning 99.
- **Default:** the API-backed functions (`:20-26`)
- **Lifetime:** session; set by `temporaryObtainable:Load` at `PLAYER_LOGIN` (`Data/Data.lua:191`)
- **Writers:** `temporaryObtainable:Load` (`:13-14`)
- **Readers:** the PvE Season state functions (`:496-504`, `:579-587`)
- **Flags:** none
- **Notes:** with 99, a "PvE Season N" start reads as Past and an end as Past unless season dates are registered, so Mythic+ season achievements read as no longer obtainable there. With `C_MythicPlus`, `Load` requests map info (`C_MythicPlus.RequestMapInfo`, `:10`) and prints a debug line when no season data is registered for the current season (`:11`, `:16`, `:60-65`).

### DATA-061 Obtainable state vocabulary
- **Category:** STATIC
- **Location:** `Data/TemporaryObtainable.lua:102-168`, `:489-648`
- **Clients:** Retail, Classic
- **Shape:** the answer of `GetObtainableState(achievement)` for the last record of `achievement.TemporaryObtainable` (record schema: Objects/data slices):
  ```
  nil            -- no TemporaryObtainable, or the end is "Unscheduled" (Version anchor this client has not reached)
  "Past"         -- no start and no end, IsNotObtainable, start function Never or Once, or the end has passed
  "Future"       -- the start has not come yet
  "Current"      -- started and not ended
  ```
  Start/end functions: "PvE Season", "PvP Season", "Version", "Event", "Date", "Reset" (plus "Never"/"Once" for start). Inclusion words: start "From"/"After", end "Until"/"Before". Rules per function: seasons use registered season dates snapped to the weekly reset when present (`:68-89`), else the season API with "current season 0 means use previous" (`:490-524`, `:573-607`); Version compares the 6-digit build string of `GetBuildInfo()` (`:91-99`, `:528-539`, `:609-619`); Event uses the holiday cache, "no cached occurrence" counts as Past for both start and end (`:541-552`, `:621-632`); Date uses 00:00 or 23:59:59 of the day on the realm clock (`:554-564`, `:634-644`); Reset snaps a date to the region's weekly reset (`:45-53`, `:567-569`, `:646-648`).
- **Default:** none
- **Lifetime:** static rules, evaluated on each call (nothing cached)
- **Writers:** not found
- **Readers:** `Objects/Achievement.lua:173`; `Data/SpecialCategories.lua:108`; `Gui/AchievementTooltip/NotObtainable.lua:13` (texts)
- **Flags:** none
- **Notes:** only the last record decides the state (`:107`); the tooltip text lists every record (`:469-486`). An "After" Event start or a "Before" Event end always returns Past (`:549-550`, `:629-630`). The tooltip's "is / will be / was" choice treats `Unscheduled` like Future (`:231`).

### DATA-062 Not-obtainable text scratch variables
- **Category:** RUNTIME
- **Location:** `Data/TemporaryObtainable.lua:267-288`, `:351-467`
- **Clients:** Retail, Classic
- **Shape:** file-level `isWillBeWas, neverOnceTempObt, startText, startDetail, endText, endDetail` (strings), filled per record and joined by `FillText` in the order given by the localized template `L["Temporarily Obtainable Text"]` (a string of `{field}` placeholders).
- **Default:** nil; reset per record (`:356`)
- **Lifetime:** per tooltip line
- **Writers:** `GetNotObtainableText` (`:356-466`)
- **Readers:** `FillText` (`:268-288`)
- **Flags:** none
- **Notes:** dates are formatted with the setting `tooltips.temporarilyObtainable.dateTimeFormat.startTimeAndEndTime` (`:291`, `:416-417`); season details add dates only with `tooltips.temporarilyObtainable.showDateTime` (`:325`). An Event record returns three values (detail, color, occurrence text) instead of a sentence (`:402-424`).

### DATA-063 Season, reset and build reads
- **Category:** EXTERNAL
- **Location:** `Data/TemporaryObtainable.lua:10`, `:20-34`, `:47`, `:51`, `:97`
- **Clients:** Retail (all); clients without `C_MythicPlus` skip those calls
- **Shape:** `C_MythicPlus.RequestMapInfo()`, `C_MythicPlus.GetCurrentSeason()`, `GetCVar("newMythicPlusSeason")` (previous M+ season), `GetPreviousArenaSeason()`, `GetCurrentArenaSeason()`, `C_DateAndTime.GetSecondsUntilWeeklyReset()`, `GetServerTime()`, `GetBuildInfo()`. Nothing is stored; read on every state question.
- **Default:** none
- **Lifetime:** per call
- **Writers:** the game
- **Readers:** DATA-061 functions
- **Flags:** none
- **Notes:** `Data.Seasons` (season anchors) is defined in `Api/SeasonDataApi.lua:25-28` (Api slice) and read here (`:56`).

### DATA-064 addon.Data.TooltipData
- **Category:** RUNTIME
- **Location:** `Data/TooltipData.lua:4`
- **Clients:** Retail, Classic
- **Shape:** criteria lines to add to unit, item and spell tooltips, keyed by object id (one id space for NPCs, items and spells).
  ```
  {
    [objectId: number] = {         -- NPC id, item id or spell id
      { ObjectType: Enum.TooltipDataType,   -- Unit, Item or Spell
        AchievementId: number,
        CriteriaIndex: number,     -- 0 = the achievement itself
        Faction: number? }         -- PLAYER_FACTION_GROUP value; line hidden for the other faction
    }
  }
  ```
- **Default:** `{}` (`Data/TooltipData.lua:4`)
- **Lifetime:** session; filled by the tooltip data tasks at login (`Data/Data.lua:91-98`)
- **Writers:** `AddTooltipDatum` (`Api/TooltipDataApi.lua:6-12`)
- **Readers:** `ProcessUnit` (`Data/TooltipData.lua:88`), `ProcessItem` (`:120`), `ProcessSpell` (`:152`), all reachable only through the hooks of DATA-065, which are never installed
- **Flags:** UNCLEAR (Hypothesis: built every login and never read, because `addon.TooltipData.Load` is commented out, `Krowi_AchievementFilter.lua:50`)
- **Notes:** an NPC, an item and a spell with the same numeric id share one list; the `ObjectType` check per line keeps them apart (`:94`, `:126`, `:158`). Lines: green check icon `136814` when the criterion is done, red cross `136813` when not (`:52-58`); shown per the four `unitTooltips.criteria.*` settings (`:25-49`, `:70`).
- **See also:** ROOT-154

### DATA-065 Unit/item/spell tooltip hooks (addon.TooltipData.Load)
- **Category:** EXTERNAL
- **Location:** `Data/TooltipData.lua:221-259`
- **Clients:** Retail, Classic (path chosen by interface version, `:222-223`)
- **Shape:** hook registrations. Interface below 100002: `HookScript` on `GameTooltip` `OnTooltipSetUnit`/`OnTooltipSetItem`/`OnTooltipSetSpell` and `ItemRefTooltip` `OnTooltipSetItem` (`:224-237`); 100002 and later: `TooltipDataProcessor.AddTooltipPostCall` for Unit, Item, Spell (`:239-241`).
- **Default:** not installed: the only call is commented out (`Krowi_AchievementFilter.lua:50`, issue #300 taint diagnostic)
- **Lifetime:** never installed in the shipped build
- **Writers:** not found (no live caller)
- **Readers:** not found
- **Flags:** UNCLEAR (Hypothesis: disabled on purpose while issue #300 is open; the feature and its four options are dead in game)
- **Notes:** in the pre-10.0.2 path `DoProcessItem` writes `tooltip.isFirstTime` on Blizzard's tooltip to skip the embedded item of a recipe (`:178-180`). Debug mode would add the GUID and ids as lines (`:62-64`, `:78-80`).

### DATA-066 Loader task-prefix injection (DataAddons/Loaders)
- **Category:** STATIC
- **Location:** `DataAddons/Loaders/CustomCriteriaData.lua:3-9`, `DataAddons/Loaders/EventData.lua:3-9`, `DataAddons/Loaders/PetBattleLinkData.lua:3-9`, `DataAddons/Loaders/TooltipData.lua:3-9`, `DataAddons/Loaders/TransmogSetData.lua:3-9`, `DataAddons/Loaders/TabData.lua:3-9` (TabData's loop is commented out entirely)
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:67`, after every data file)
- **Shape:** at file load, for every group `k1` and row `k2` of `KrowiAF.CustomCriteriaData`, `KrowiAF.EventData`, `KrowiAF.PetBattleLinkData`, `KrowiAF.TooltipData`, `KrowiAF.TransmogSetData`: when the row is a table whose first element is not a function, the matching API function is inserted at position 1, turning the bare data row into a task `{KrowiAF.AddXData, args...}` for DATA-014.
  ```
  KrowiAF.EventData[group][row] = { <args> }  -->  { KrowiAF.AddEventData, <args> }
  ```
- **Default:** none
- **Lifetime:** once, at load of the addon's files
- **Writers:** the loader files (mutate the `KrowiAF.*Data` tables, which are defined in the Api slice)
- **Readers:** `Data/Data.lua:51-125` (register the groups as tasks)
- **Flags:** none
- **Notes:** a row that is not a table stays as is; at run time the runner runs only functions and tables (`Data/TaskRunner.lua:8-12`) and silently passes anything else. Achievement, category, guide and zone data have no loader in this folder.

### DATA-067 hookedButtons (Blizzard category button tooltip)
- **Category:** RUNTIME
- **Location:** `Gui/BlizzardOverrides.lua:15-30`
- **Clients:** Retail only in effect (used through `AchievementFrameCategory_StatusBarTooltip`, replaced only when `IsModern`, `Gui/BlizzardOverrides.lua:141-143`); the file loads on every client (`Gui/FilesModern.xml:5`, `Gui/FilesClassic.xml:5`)
- **Shape:** `{ [blizzardCategoryButton: Frame] = true }`, the pooled Blizzard category buttons already hooked.
- **Default:** `{}` (`:15`)
- **Lifetime:** session
- **Writers:** `blizzardCategoryTooltip.Show` (`:26-29`)
- **Readers:** same
- **Flags:** none
- **Notes:** see DATA-071 for the hook it guards.

### DATA-068 Replaced Blizzard achievement UI functions (addon.OverwriteFunctions)
- **Category:** EXTERNAL
- **Location:** `Gui/BlizzardOverrides.lua:32-144`
- **Clients:** Retail, Classic; parts Retail-interface only (`IsModern`)
- **Shape:** global functions of `Blizzard_AchievementUI` replaced by addon functions, at the window addon's load (`Krowi_AchievementFilter.lua:67`):
  - `AchievementFrame_ToggleAchievementFrame` (`:33-58`): Blizzard tab 1 or 2 (guild) or statistics tab (2 on Wrath, 3 elsewhere), toggles closed when that tab is already shown; resets `AchievementFrameTab_OnClick` to `AchievementFrameBaseTab_OnClick` and hides the comparison.
  - `AchievementFrame_DisplayComparison` (`:60-83`): comparison view; on modern clears points of `AchievementFrameTab1..3` first; on Classic sets `AchievementFrame.wasShown = nil`.
  - `AchievementFrame_SetTabs` (`:85-87`): replaced by the addon's tab layout (`ShowHideTabs`, DATA-089).
  - `AchievementFrame_SelectAchievement` (`:89-96`): ids with a data category open in the addon's window (`KrowiAF_SelectAchievementFromID`), others fall through to Blizzard's.
  - Retail-interface only, when `C_AchievementTelemetry`, `ChatFrameUtil.InsertLink` exist: `AchievementFrameSummaryAchievement_OnClick` and `AchievementTemplateMixin.ProcessClick` (`:108-138`) insert the chat link themselves on a modified click and skip Blizzard's protected telemetry.
  - Retail-interface only: `AchievementFrameCategory_StatusBarTooltip = blizzardCategoryTooltip.Show` (`:141-143`).
- **Default:** none
- **Lifetime:** session, from `Blizzard_AchievementUI` load
- **Writers:** `addon.OverwriteFunctions`
- **Readers:** Blizzard's achievement UI, the micro button, key bindings
- **Flags:** none
- **Notes:** these globals are the allowlisted writes named in `.claude/rules/taint.md`; known taint is tracked there (issue #300). `AchievementFrameTab_OnClick` is also reassigned at `Gui/Gui.lua:198`.

### DATA-069 API polyfills (addon.LoadBlizzardApiChanges)
- **Category:** EXTERNAL
- **Location:** `Gui/BlizzardOverrides.lua:146-187`
- **Clients:** Retail, Classic; each global only when missing on that client
- **Shape:** globals defined when absent: `IsTrackedAchievement(id)` → `C_ContentTracking.IsTracking`; `RemoveTrackedAchievement(id)` → `securecall(C_ContentTracking.StopTracking, ..., Manual)`; `GetNumTrackedAchievements()` → `#C_ContentTracking.GetTrackedIDs`; `MAX_TRACKED_ACHIEVEMENTS` = `Constants.ContentTrackingConsts.MaxTrackedAchievements`; `AddTrackedAchievement(id)` → `securecall(C_ContentTracking.StartTracking, ...)`; `WatchFrame_Update` and `SetFocusedAchievement` as empty functions.
- **Default:** none
- **Lifetime:** session, from `Blizzard_AchievementUI` load (`Krowi_AchievementFilter.lua:68`)
- **Writers:** `addon.LoadBlizzardApiChanges`
- **Readers:** addon code and any other addon reading those globals
- **Flags:** none
- **Notes:** global writes visible to every addon.

### DATA-070 Blizzard hooks (addon.HookFunctions)
- **Category:** EXTERNAL
- **Location:** `Gui/BlizzardOverrides.lua:189-234`
- **Clients:** Retail, Classic (some hooks per client, see Shape)
- **Shape:** hook registrations. Classic: `hooksecurefunc("PanelTemplates_SetTab")` re-lays the tabs when the frame is `AchievementFrame` (`:190-198`). Retail interface: `hooksecurefunc("AchievementFrame_SetComparisonTabs")` and `hooksecurefunc("AchievementFrame_SetRestrictedMode")` re-lay the tabs, the second also re-hides `AchievementFrame.SearchBox` while the addon's search box shows (`:200-211`). Both: `AchievementFrameFilterDropdown:HookScript("OnShow"/"OnHide")` shows/hides the header inset `RightDDLInset` (Classic) or `LeftDDLInset` (modern) (`:213-234`).
- **Default:** none
- **Lifetime:** session, from `Blizzard_AchievementUI` load (`Krowi_AchievementFilter.lua:69`)
- **Writers:** `addon.HookFunctions`
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### DATA-071 Blizzard category button OnLeave hook
- **Category:** EXTERNAL
- **Location:** `Gui/BlizzardOverrides.lua:17-30`
- **Clients:** Retail interface (see DATA-067)
- **Shape:** `button:HookScript("OnLeave", HideOnLeave)` on each Blizzard category button that showed the addon's progress tooltip; the tooltip is the addon's `ProgressBarLib.GameTooltipWithProgressBar` with Blizzard's button fields `name`, `numAchievements`, `numCompleted`, `numCompletedText`.
- **Default:** none
- **Lifetime:** session, once per pooled button
- **Writers:** `blizzardCategoryTooltip.Show` (`:27`)
- **Readers:** the game
- **Flags:** none
- **Notes:** replaces GameTooltip for these buttons to avoid issue #300 taint (`:3-9`).

### DATA-072 addon.Gui.BrowsingHistory.Frame
- **Category:** UI
- **Location:** `Gui/BrowsingHistory/BrowsingHistory.lua:94-103`
- **Clients:** where `AchievementFrame.HeaderDetails` exists (the code comment at `Gui/Gui.lua:47` ties it to the 12.1.0 PTR layout); nil elsewhere
- **Shape:** anonymous `Frame`, child of `AchievementFrame.HeaderDetails`, from the top right of `KrowiAF_CategoriesFrame` to the bottom right of the header strip; holds the two history buttons; registered in `addon.Gui.SubFrames` (DATA-079) so it shows only with the addon's tabs.
- **Default:** hidden (`:102`)
- **Lifetime:** session; created at the window addon's load if `window.trackBrowsingHistory` is on (`:91-93`); not saved
- **Writers:** `browsingHistory:Load` (`:97-103`)
- **Readers:** `Gui/Gui.lua:125-126` (shown with each addon tab)
- **Flags:** none
- **Notes:** turning `window.trackBrowsingHistory` on after the window loaded creates nothing until a reload (`:91-93`).

### DATA-073 Browsing history buttons
- **Category:** UI
- **Location:** `Gui/BrowsingHistory/BrowsingHistory.lua:5-88`, `Gui/BrowsingHistory/BrowsingHistory.lua:104-140` (created at `Gui/BrowsingHistory/BrowsingHistory.lua:107`, `Gui/BrowsingHistory/BrowsingHistory.lua:111`, `Gui/BrowsingHistory/BrowsingHistory.lua:114`), `Gui/BrowsingHistory/BrowsingHistory.xml:4-34`
- **Clients:** Retail, Classic
- **Shape:** two named buttons `KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton` / `...NextAchievementButton`, 32x32, spellbook page-arrow textures, key value `HistoryOffset` -1 / +1. On the 12.1 layout they sit in DATA-072 (prev at left +3, next right of prev); otherwise on `AchievementFrame.Header`, next button left of `Header.PointBorder`, prev left of next. Click: move the history index by the offset, select that record's achievement in its category; a missing record unlocks the history. Hover: `Krowi_Tooltip` with "Go back/forward one achievement" and up to 10 records either side of the current one as "category path > achievement name", the current one light green. Enabled state follows the history bounds (`:122-140`).
- **Default:** created enabled, then `Update` (`:119`)
- **Lifetime:** session; not saved
- **Writers:** `browsingHistory:Load`, `browsingHistory:Update`
- **Readers:** the player; the browsing history model is `addon.BrowsingHistory` (root `BrowsingHistory.lua`, another slice)
- **Flags:** none
- **Notes:** the record stores category and achievement ids looked up in DATA-020/DATA-018 (`:23-24`); `GetCategoryPath` would error on a category id that no longer exists (`:37-39`). The empty-history tooltip line reads "Select achievements to see your browsing history" (`:49-53`).

### DATA-074 KrowiAF_FloatingAchievementTooltip
- **Category:** UI
- **Location:** `Gui/FloatingAchievementTooltip/FloatingAchievementTooltip.xml:5-48`, `Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua:1-93`, `Gui/FloatingAchievementTooltip/FloatingAchievementTooltip.lua:5-29`
- **Clients:** Retail, Classic
- **Shape:** a `GameTooltip` (inherits `GameTooltipTemplate`) parented to `UIParent`, strata TOOLTIP, 128x64 start size, anchored BOTTOM y=80, movable by left-drag (`ValidateFramePosition` on stop), with a close button (top right) and a link button "[Click here to view in achievement window]" (shortened to "...in achievements" when too wide) under a grey delimiter line. Right-click opens the achievement's right-click menu (`addon.Slots.AchievementMenu.Open`, `:46`). Opening the same link again closes it (modern `SetHyperlink` override, `:77-89`). Registered for Escape (`:29`). On Classic the mixin keeps `self.info = { tooltipData = { id } }` itself (`:61-68`, `:91-93`).
- **Default:** hidden (`.xml:5`)
- **Lifetime:** session; position not saved (drag moves it for the session only)
- **Writers:** `ShowFloatingAchievementTooltip` (`FloatingAchievementTooltip.lua:5-29`), mixin methods
- **Readers:** the player; skins `Plugins/ElvUI.lua:592-594`, `Plugins/EllesmereUI.lua:794-799`, `Plugins/GW2_UI/GW2_UI.lua:975-976`
- **Flags:** none
- **Notes:** shown instead of Blizzard's `ItemRefTooltip` for achievement links (DATA-075). The height is grown by 29 px for the link button on each show (`FloatingAchievementTooltip.lua:28`).

### DATA-075 SetItemRef hook (floating achievement tooltip)
- **Category:** EXTERNAL
- **Location:** `Gui/FloatingAchievementTooltip/FloatingAchievementTooltip.lua:31-34`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc("SetItemRef", ShowFloatingAchievementTooltip)`: on an unmodified click of an `achievement:` link, hides `ItemRefTooltip` (in `securecall`) and shows DATA-074; any other link type hides DATA-074.
- **Default:** none
- **Lifetime:** session, from `ADDON_LOADED` (`Gui/Gui.lua:9-12`, `Krowi_AchievementFilter.lua:41`)
- **Writers:** `floatingAchievementTooltip:Load`
- **Readers:** the game
- **Flags:** none
- **Notes:** after `Load` the module table `addon.Gui.FloatingAchievementTooltip` is set to nil (`:33`).

### DATA-076 framesForClosing
- **Category:** RUNTIME
- **Location:** `Gui/FramesForClosing.lua:21-43`
- **Clients:** Retail, Classic
- **Shape:** ordered list of the registered frames now shown; the last is the most recently shown.
- **Default:** `{}` (`:21`)
- **Lifetime:** session
- **Writers:** `RegisterFrameForClosing` hooks (`:32-42`), `Remove` (`:23-29`)
- **Readers:** `addon.OnEscapePressed` (`:52-66`), the special frame's OnHide (`:69-74`)
- **Flags:** none
- **Notes:** registered frames: `AchievementFrame` (`Gui/Gui.lua:135`), the floating tooltip, the text frame, side panels, the achievement calendar and its side frame (`Gui/AchievementCalendar/Frame/FrameMixin.lua:218`, `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:27`), the Map Verifier (`Gui/MapVerifier/MapVerifierMixin.lua:652`), the options window and its lightbox (`Options/Window/Window.lua:133-134`), the event timeline (`Features/EventReminders/Timeline/Timeline.lua:1854`). Escape closes one per press, newest first; a frame shown through `ShowUIPanel` is closed with `HideUIPanel`, refused in combat (`Gui/FramesForClosing.lua:57-61`).

### DATA-077 Escape proxy (UISpecialFrames and KrowiAF_SpecialFrame hooks)
- **Category:** EXTERNAL
- **Location:** `Gui/FramesForClosing.lua:31-43`, `:68-74`
- **Clients:** Retail, Classic
- **Shape:** `tinsert(UISpecialFrames, "KrowiAF_SpecialFrame")` (`Gui/FramesForClosing.lua:68`), the frame created at `Krowi_AchievementFilter.lua:15`; `KrowiAF_SpecialFrame:HookScript("OnHide")` closes the topmost registered frame and re-shows itself while frames remain (`Gui/FramesForClosing.lua:69-74`); every registered frame gets `HookScript("OnShow")` / `HookScript("OnHide")` (`Gui/FramesForClosing.lua:32-42`).
- **Default:** none
- **Lifetime:** session, from file load
- **Writers:** `Gui/FramesForClosing.lua`
- **Readers:** Blizzard's `CloseSpecialWindows`
- **Flags:** none
- **Notes:** deliberately not `RegisterGameMenuEscHandler` (`:16-19`).

### DATA-078 addon.Gui.Tabs
- **Category:** UI
- **Location:** `Gui/Gui.lua:2-5`
- **Clients:** Retail, Classic
- **Shape:** `{ [addonName: string] = { [tabName: string] = tabButton } }`: every tab button of the achievement window, Blizzard's and addons'.
- **Default:** `{}` (`:3`)
- **Lifetime:** session
- **Writers:** `KrowiAF_RegisterTabButton` (`Api/API.lua:156-158`), called from `Gui/Gui.lua:23-33`, `:129`
- **Readers:** `SelectTab` (`Gui/Gui.lua:162`), `ToggleAchievementFrame` (`:202`), `ShowHideTabs` (`:247`, `:258-259`)
- **Flags:** DUPLICATE (the addon's own buttons are also in `addon.Tabs[t].Button`, `Gui/Gui.lua:128`)
- **Notes:** none

### DATA-079 addon.Gui.SubFrames
- **Category:** UI
- **Location:** `Gui/Gui.lua:4`, `:58-70`
- **Clients:** Retail, Classic
- **Shape:** list of the addon's frames inside the achievement window that Blizzard's `AchievementFrame_ShowSubFrame` must show or hide (categories, achievements, summary, filter button, search, history strip).
- **Default:** `{}` (`:4`)
- **Lifetime:** session
- **Writers:** `Gui/BrowsingHistory/BrowsingHistory.lua:103`; `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:12`; `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua:10`; `Gui/WindowFrames/FilterButton/FilterButton.lua:23`; `Gui/WindowFrames/Search/Search.lua:21`; `Gui/WindowFrames/SummaryFrame/SummaryFrame.lua:12`
- **Readers:** `ShowSubFrame` (`Gui/Gui.lua:58-70`)
- **Flags:** none
- **Notes:** a sub frame is shown only when named in the `AchievementFrame_ShowSubFrame` call (`:62-68`).

### DATA-080 Default achievement window size snapshot
- **Category:** RUNTIME
- **Location:** `Gui/Gui.lua:88-96`
- **Clients:** Retail, Classic
- **Shape:** `defaultAchievementFrameWidth`, `defaultAchievementFrameHeight`, `defaultAchievementFrameMetalBorderHeight` (numbers): Blizzard's window and border sizes before the addon changes them.
- **Default:** read at the window addon's load (`:94-96`)
- **Lifetime:** session
- **Writers:** `gui:LoadWithBlizzard_AchievementUI` (`:94-96`)
- **Readers:** `SetAchievementFrameWidth/Height`, `ResetAchievementFrameWidth/Height` (`:139-159`)
- **Flags:** none
- **Notes:** none

### DATA-081 Achievement window size (addon tabs vs Blizzard tabs)
- **Category:** UI
- **Location:** `Gui/Gui.lua:139-159`, `:77-85`, `:97`, `:133`
- **Clients:** Retail, Classic
- **Shape:** on the addon's tabs `AchievementFrame` width = default + `window.categoriesFrameWidthOffset` + `window.achievementsFrameWidthOffset`, height = default + `window.achievementFrameHeightOffset`, the left and right metal borders grown by the height offset; on Blizzard's tabs both reset to Blizzard's size. Leaving the comparison view re-applies one or the other (`:77-85`).
- **Default:** settings defaults 50, 0 and 250 px (`Settings/Declarations.lua:102`, `:99`, `:98`)
- **Lifetime:** session; the offsets are settings (Settings slice), the applied size is not saved
- **Writers:** `gui:SetAchievementFrameWidth/Height`, `gui:ResetAchievementFrameWidth/Height`; callers `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:101-105`, `Options/Layout.lua:371`, `:380`, `:396`, `Plugins/GW2_UI/GW2_UI.lua:937-938`
- **Readers:** the game
- **Flags:** none
- **Notes:** the height is set once at load so the list makes the right number of buttons, then reset (`:97`, `:133`).

### DATA-082 KrowiAF_SavedData.RememberLastPosition
- **Category:** UI
- **Location:** `Gui/Gui.lua:14-20`, `:439-452`; `Gui/MovableFrames.lua:45-57`; `Gui/TextFrame/TextFrameMixin.lua:53-60`; the key is declared to `Gui/Gui.lua` by its owner (`SavedVariables/SavedData.lua:33`), whose `SetPosition` does every write (`:224-232`)
- **Clients:** Retail, Classic
- **Shape:** saved window positions, account-wide (shared by every character and settings profile).
  ```
  {
    AchievementWindow = { X: number, Y: number, Point: nil },        -- TOPLEFT offset from UIParent's top-left
    Calendar = { X: number, Y: number, Point: string? },
    TextFrame = { X = 0, Y = 0, Point = "CENTER" },
    MapVerifier = nil                                                  -- read (Gui/MapVerifier/MapVerifierMixin.lua:1256), never written: no writer found
  }
  ```
  `X` is the frame's left edge, `Y` its top minus UIParent's top (`Gui/MovableFrames.lua:52-53`); applied with `SetPoint(Point or "TOPLEFT", X, Y)` (`Gui/Gui.lua:451`).
- **Default:** nil table; made `{}` by the first `SetFrameToLastPosition` read (`savedData.Table`, `Gui/Gui.lua:444`) or by the first `SetPosition` (`SavedVariables/SavedData.lua:226-230`); `AchievementWindow` reset value `{X = 96, Y = -116}` (`Gui/Gui.lua:15-18`); `TextFrame` `{0, 0, "CENTER"}` (`Gui/TextFrame/TextFrameMixin.lua:54-58`); `Calendar` reset in `Gui/AchievementCalendar/Frame/FrameMixin.lua:275-279`
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** all through `addon.SavedVariables.SavedData.SetPosition(key, position)`, which replaces the whole entry (`SavedVariables/SavedData.lua:224-232`): `ResetAchievementWindowPosition` (`Gui/Gui.lua:15-18`, exposed as `AchievementFrame.ResetPosition`, `:110`); the `OnMouseUp` drag script of `addon.MakeMovable` (`Gui/MovableFrames.lua:51-55`) only when the setting `window.rememberPosition.<key>` exists and is on (`achievementWindow`, `calendar`; `Settings/Declarations.lua:107-108`); `KrowiAF_TextFrameMixin:ResetPosition` (`Gui/TextFrame/TextFrameMixin.lua:54-58`); `Gui/AchievementCalendar/Frame/FrameMixin.lua:275-278`; `Settings/Migrations.lua:286-289` (drops `DataManager`)
- **Readers:** `gui:SetFrameToLastPosition` (`Gui/Gui.lua:439-452`), called from `Gui/Gui.lua:19`, `:111`, `Gui/MovableFrames.lua:9`, `:33`, `Gui/AchievementCalendar/Calendar.lua:45`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:279`, `Gui/MapVerifier/MapVerifierMixin.lua:1256`, `Gui/TextFrame/TextFrameMixin.lua:59`
- **Flags:** LEAK (the `TextFrame` key is saved but is a constant: it is overwritten with the centre on every show, `Gui/TextFrame/TextFrameMixin.lua:33-35`, and a drag never saves it because no `window.rememberPosition.textFrame` setting exists, `Gui/MovableFrames.lua:49-50`)
- **Notes:** with no saved entry, `SetFrameToLastPosition` calls the frame's own `ResetPosition` (`Gui/Gui.lua:445-447`), which writes the default entry. The owner declares the key to `Gui/Gui.lua` (`SavedVariables/SavedData.lua:33`), yet `Gui/MovableFrames.lua`, `Gui/TextFrame/TextFrameMixin.lua` and the calendar call `SetPosition` too. Turning a remember setting off resets the place (`Options/Layout.lua:343-360`). `MakeWindowStatic` also re-applies the saved place (`Gui/MovableFrames.lua:8-10`).

### DATA-083 Blizzard frame fields and globals written by the window load
- **Category:** EXTERNAL
- **Location:** `Gui/Gui.lua:46-56`, `:110`, `:197-198`
- **Clients:** Retail, Classic
- **Shape:** `AchievementFrameFilterDropdown` global set to `AchievementFrameFilterDropDown` or `AchievementFrame.HeaderDetails.Filters.FilterDropdown` when missing (`:50-52`); `AchievementFrame.SearchBox` set to `HeaderDetails.Filters.SearchBox` when missing (`:53-55`); `AchievementFrame.ResetPosition = ResetAchievementWindowPosition` (`:110`); `AchievementFrameTab_OnClick = AchievementFrameBaseTab_OnClick` at each toggle (`:198`).
- **Default:** none
- **Lifetime:** session
- **Writers:** `LoadOldGuiCompatibility`, `gui:LoadWithBlizzard_AchievementUI`, `gui:ToggleAchievementFrame`
- **Readers:** `Gui/BlizzardOverrides.lua:208`, `:213-234`; `Options/Layout.lua:359`; `Gui/Gui.lua:446`
- **Flags:** none
- **Notes:** fields added on a Blizzard frame (the workspace's taint rules forbid new ones; these predate them).

### DATA-084 Blizzard tab registration
- **Category:** EXTERNAL
- **Location:** `Gui/Gui.lua:22-34`
- **Clients:** Retail, Classic (no Guild tab on Wrath, `:26-30`; Statistics is tab 2 on Wrath, 3 elsewhere, `:31-33`)
- **Shape:** Blizzard's `AchievementFrameTab1..3` registered as tabs `Blizzard_AchievementUI` / `Achievements`, `Guild`, `Statistics` in DATA-078, each selecting through `AchievementFrameTab_OnClick(n)`.
- **Default:** none
- **Lifetime:** session
- **Writers:** `AddDataToBlizzardTabs`
- **Readers:** DATA-078 readers
- **Flags:** none
- **Notes:** none

### DATA-085 waterMarks
- **Category:** STATIC
- **Location:** `Gui/Gui.lua:115-122`
- **Clients:** Retail, Classic
- **Shape:** list of 5 texture paths under `Interface/AddOns/Krowi_AchievementFilter/Media/`: `kaf_achievements`, `kaf_expansions`, `kaf_events`, `kaf_pvp`, `kaf_special`, matched to `addon.TabsOrder` by position.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `gui:LoadWithBlizzard_AchievementUI` (`:128`)
- **Flags:** none
- **Notes:** matched by position: a sixth tab in `addon.TabsOrder` would get nil.

### DATA-086 Addon tab buttons (addon.Tabs[t].Button)
- **Category:** UI
- **Location:** `Gui/Gui.lua:123-131`, `:36-44`
- **Clients:** Retail, Classic
- **Shape:** one tab button per addon tab from `AchievementFrameTabButtonFactory:GetNew(name, text, framesToShow, categories, filters, watermark)`; `framesToShow` = filter button, search box, categories frame and (12.1 layout) the history strip. On Classic `Button.Text` is aliased to `Button.text` (`:36-44`).
- **Default:** created at the window addon's load
- **Lifetime:** session
- **Writers:** `gui:LoadWithBlizzard_AchievementUI` (`:128`)
- **Readers:** DATA-078; `addon.Tabs` consumers (Gui slice)
- **Flags:** none
- **Notes:** none

### DATA-087 Sub frame hooks (AchievementFrame_ShowSubFrame, comparison OnHide)
- **Category:** EXTERNAL
- **Location:** `Gui/Gui.lua:72-86`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc("AchievementFrame_ShowSubFrame")` shows only the named addon sub frames (DATA-079); `AchievementFrameComparison:HookScript("OnHide")` re-applies the addon or Blizzard size (DATA-081).
- **Default:** none
- **Lifetime:** session, from the window addon's load
- **Writers:** `LoadHooks`
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### DATA-088 resetViewLock / firstTimeLatch
- **Category:** RUNTIME
- **Location:** `Gui/Gui.lua:172-224`
- **Clients:** Retail, Classic
- **Shape:** `resetViewLock: true?` guards `ResetView` against re-entry; `firstTimeLatch: true?` is true until the first toggle of the session.
- **Default:** `resetViewLock` nil; `firstTimeLatch = true` (`:191`)
- **Lifetime:** session
- **Writers:** `ResetView` (`:177`, `:188`), `gui:ToggleAchievementFrame` (`:223`)
- **Readers:** same
- **Flags:** none
- **Notes:** toggle behaviour: a shown window closes when (`window.toggleWindow` is on and `window.resetViewOnOpen` is off) or the asked tab is already selected, unless `resetView`/`forceOpen` (`:207-210`); the asked tab is selected on the first toggle, when toggle mode does not apply, or when forced (`:217-219`); `ResetView` selects the tab's first category and clears the search box (`:173-189`).

### DATA-089 Tab strip layout
- **Category:** UI
- **Location:** `Gui/Gui.lua:226-273`
- **Clients:** Retail, Classic
- **Shape:** the shown tab buttons laid left to right in `tabs.order` order: the first at `BOTTOMLEFT` of `AchievementFrame` (11, -30), each next one right of the previous with spacing `-5 + tabs.spacing`; hidden per `tabs.show`.
- **Default:** `tabs.spacing` 0 (`Settings/Declarations.lua:69`)
- **Lifetime:** session; recomputed at every `ShowHideTabs`
- **Writers:** `gui:UpdateTabsLayout`, `gui:ShowHideTabs`; replaced by skins `Plugins/EllesmereUI.lua:851`, `Plugins/GW2_UI/GW2_UI.lua:123`
- **Readers:** the game
- **Flags:** none
- **Notes:** `ShowHideTabs(addon, tab)` flips the `tabs.show` entry (a setting, Settings slice) and only re-lays when that addon's tab button exists (`:242-250`). Two tabs with the same order number overwrite each other in the layout list (`:261`).

### DATA-090 needsCleanup
- **Category:** RUNTIME
- **Location:** `Gui/Gui.lua:380-398`
- **Clients:** Retail, Classic
- **Shape:** `true?`: the tab order clean-up (M-entries) has not run yet this session.
- **Default:** true (`Gui/Gui.lua:380`)
- **Lifetime:** session; cleared at the first `TabsOrderGetActiveKeys`
- **Writers:** `gui:TabsOrderGetActiveKeys` (`:396`)
- **Readers:** same (`:382`)
- **Flags:** none
- **Notes:** returns `KrowiAF_SavedData.TabKeys` read through `savedData.Get` (`:383`, `:397`); the key is made by `savedData.Table` in `Api/TabDataApi.lua:26` (Api slice) and declared at `SavedVariables/SavedData.lua:32`.

### DATA-091 KrowiAF_SavedData.FirstTimeSetUp
- **Category:** PERSISTED
- **Location:** `Gui/Gui.lua:388-394`, `:403`, `:419-432`; the key is declared to `Gui/Gui.lua` by its owner (`SavedVariables/SavedData.lua:34`)
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    AchievementTabsSwitched: true?,   -- the one-time swap of the two "Achievements" tabs ran
    YBindingPending: true?            -- the Y key still has to move to the micro button's tab
  }
  ```
- **Default:** nil; `{}` made by `savedData.Table("FirstTimeSetUp")` at the first `TabsOrderGetActiveKeys` of a session (`Gui/Gui.lua:388`)
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** `gui:TabsOrderGetActiveKeys` (`:388-394`), `gui:MoveYToMicroButtonTab` (`:431`); both set fields on the live table directly, not through an owner write function
- **Readers:** same (`:390`; `:403`, `:420-421` through `savedData.Get`, which makes nothing, and the `setUp and` check handles a missing table)
- **Flags:** none
- **Notes:** account-wide, so it runs once per account, not per character.

### DATA-092 Y key binding move (bindings / game model)
- **Category:** EXTERNAL
- **Location:** `Gui/Gui.lua:400-437`
- **Clients:** Retail, Classic
- **Shape:** `game` is a table of functions wrapping `KrowiAF_SavedData.FirstTimeSetUp` (`savedData.Get`, `Gui/Gui.lua:403`), the micro button tab's `BindingName` (`savedData.Get("Tabs")[window.microButtonTab]`, `:404-407`), `GetCurrentBindingSet()`, `InCombatLockdown()`, `C_KeyBindings.GetBindingByKey(key)`, `SetBinding(key, command)`, `SaveBindings(set)`; `bindings` points at it or at a test model (`gui:UseBindingsForTest`, `:435-437`). At `PLAYER_LOGIN` (`Krowi_AchievementFilter.lua:125`), when `YBindingPending`, the account binding set is active and not in combat: if Y is bound to `TOGGLEACHIEVEMENT` and the micro button's tab has another command, Y is rebound to it and the account bindings saved.
- **Default:** `bindings = game` (`:414`)
- **Lifetime:** once per account; retried at each login while pending
- **Writers:** `gui:MoveYToMicroButtonTab`
- **Readers:** the game's key bindings
- **Flags:** none
- **Notes:** a Y bound to anything else is left alone and the pending flag cleared (`:425-431`); a refused `SetBinding` keeps it pending (`:426-428`). `SetBinding`/`SaveBindings` taint Blizzard's binding displays for the session (accepted, `.claude/rules/taint.md`).

### DATA-093 KrowiAF_CheckButton_Template
- **Category:** UI
- **Location:** `Gui/Gui.xml:2-8`
- **Clients:** Retail, Classic
- **Shape:** virtual `CheckButton` with Blizzard's standard check box textures (up, down, highlight, check, disabled check).
- **Default:** none
- **Lifetime:** static template
- **Writers:** not found
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButton.xml:281` (the row's Tracked check box)
- **Flags:** none
- **Notes:** none

### DATA-094 Movable / static window scripts (addon.MakeMovable, MakeWindowStatic)
- **Category:** EXTERNAL
- **Location:** `Gui/MovableFrames.lua:3-67`
- **Clients:** Retail, Classic
- **Shape:** `SetMovable`, `EnableMouse` and `SetScript("OnMouseDown"/"OnMouseUp")` on `AchievementFrame`, `AchievementFrame.Header` (moves `AchievementFrame`), `KrowiAF_AchievementCalendarFrame`, `KrowiAF_TextFrame` (`Gui/TextFrame/TextFrameMixin.lua:16`) and the Map Verifier (`Gui/MapVerifier/MapVerifierMixin.lua:653`). Movable: left-button drag, position saved on mouse up per DATA-082. Static: not movable, mouse off, both scripts replaced by empty functions.
- **Default:** movable when `window.movable` is on (default true, `Settings/Declarations.lua:105`)
- **Lifetime:** session; applied at the window addon's load (`Krowi_AchievementFilter.lua:61-65`) and on change of `window.movable` (`Options/Layout.lua:335-341`)
- **Writers:** `addon.MakeMovable`, `addon.MakeWindowMovable`, `addon.MakeWindowStatic`
- **Readers:** the game
- **Flags:** none
- **Notes:** `MakeMovable` does nothing to a frame that is already movable ("if another addon already did it", `:28`), and `MakeStatic` does nothing to one that is not (`:4`). `SetScript` on Blizzard's frames replaces their own mouse scripts. The calendar and text frame keys end up as `window.rememberPosition.calendar` / `.textFrame` (`:49`).

### DATA-095 Pet battle link menu section
- **Category:** STATIC
- **Location:** `Gui/PetBattleLinks/MenuEntry.lua:6-7`, `:11-13`, `:92-95`
- **Clients:** Retail, Classic (only achievements with pet battle link data show it)
- **Shape:** `section = { Order = 70 }` added to the achievement right-click menu slot (`addon.Slots.AchievementMenu.Add`, `:7`): after Transmog Sets, before More. Shown when `addon.Data.PetBattleLinkData[achievement.Id]` exists. Builds "Xu-Fu's Pet Guides" (or the entry's `Text`) with a submenu per criterion (`Text` or the game's criterion name, else "* Placeholder for <id> and <index> * "), each opening its URL through `Krowi_PopupDialog.ShowExternalLink`; a criterion whose `Link` is a number nests that achievement's own links (`:56-59`).
- **Default:** Order 70 (`:6`)
- **Lifetime:** static; registered at file load
- **Writers:** not found
- **Readers:** the right-click menu (Slots.lua / Features)
- **Flags:** none
- **Notes:** the top-level `Text` read at `:94` is never written by `Api/PetBattleLinkDataApi.lua:37-40` (only `Criteria`, `Link`) nor in `DataAddons/Shared/PetBattleLinkData.lua`, so the label is always "Xu-Fu's Pet Guides". A nested link to an achievement with no link data, or with no object, would error at `:72-74` (not verified against the data). `addon.Data.PetBattleLinkData` is defined in `DataAddons/Shared/PetBattleLinkData.lua:2` (data slice).

### DATA-096 menuBuilder (pet battle links)
- **Category:** RUNTIME
- **Location:** `Gui/PetBattleLinks/MenuEntry.lua:23`, `:92-93`
- **Clients:** Retail, Classic
- **Shape:** the menu builder of the menu being built, kept in a file-level variable for the helper functions.
- **Default:** nil
- **Lifetime:** per menu build; keeps the last builder afterwards
- **Writers:** `section:Add` (`:93`)
- **Readers:** `AddCriteriumChildren`, `AddCriterium`, `AddData` (`:27`, `:45`, `:53`, `:79`, `:88`)
- **Flags:** none
- **Notes:** none

### DATA-097 sidePanels
- **Category:** RUNTIME
- **Location:** `Gui/SidePanels.lua:9`, `:42-73`
- **Clients:** Retail, Classic
- **Shape:** list of registered side panel frames (reward preview, guide panel).
- **Default:** `{}` (`:9`)
- **Lifetime:** session
- **Writers:** `gui.RegisterSidePanel` (`:63`); callers `Features/RewardPreview/Window.lua:40`, `Gui/Guide/Panel.lua:89`
- **Readers:** `gui.AnchorSidePanel` (`:44`), the panels' OnHide hook (`:67`)
- **Flags:** none
- **Notes:** none

### DATA-098 hookedOwners
- **Category:** RUNTIME
- **Location:** `Gui/SidePanels.lua:27-38`
- **Clients:** Retail, Classic
- **Shape:** `{ [onHide: function] = { [ownerWindow: Frame] = true } }`, so each owner window is hooked once per panel callback.
- **Default:** `{}` (`:27`)
- **Lifetime:** session
- **Writers:** `gui.HookOwnerWindowHide` (`:32-36`)
- **Readers:** same
- **Flags:** none
- **Notes:** `ownerWindow:HookScript("OnHide", onHide)` (`:37`) on `KrowiAF_AchievementsFrame` or a popout.

### DATA-099 Side panel placement fields
- **Category:** UI
- **Location:** `Gui/SidePanels.lua:12-73`
- **Clients:** Retail, Classic
- **Shape:** fields on each side panel frame: `IsSidePanel: true` (`:62`), `SidePanelAnchor: Frame?` (the other panel it sits next to, `:50`, `:66`), `OwnerButton` (its achievement row, set by the panel code). Placement: `TOPLEFT` of the panel to `TOPRIGHT` of the row, or of another open panel of the same row; when the middle panel hides, the outer one moves back to the row (`:65-72`). The owner window of a row is `KrowiAF_AchievementsFrame` or a popout (a frame with `AchievementId` and `Button`, `:12-23`).
- **Default:** none
- **Lifetime:** session; not saved
- **Writers:** `gui.AnchorSidePanel`, `gui.RegisterSidePanel`; `Features/RewardPreview/Window.lua:34-41`, `Gui/Guide/Panel.lua:107-109`
- **Readers:** same
- **Flags:** none
- **Notes:** side panels are registered for Escape and close before their window (`:58-64`).

### DATA-100 KrowiAF_TextFrame
- **Category:** UI
- **Location:** `Gui/TextFrame/TextFrame.lua:11-25`, `Gui/TextFrame/TextFrame.lua:33-77` (the box frame, edit box and scroll bar made at `Gui/TextFrame/TextFrame.lua:56`, `Gui/TextFrame/TextFrame.lua:63`, `Gui/TextFrame/TextFrame.lua:66`), `Gui/TextFrame/TextFrame.xml:5-25`, `Gui/TextFrame/TextFrameMixin.lua:11-60`
- **Clients:** Retail, Classic
- **Shape:** one shared window, created on first use from `KrowiAF_TextFrame_Template` (`ButtonFrameTemplate`, 1024x512, centred, strata DIALOG, toplevel), with a title, a scrolling multi-line edit box (`ScrollingEditBoxTemplate` + `MinimalScrollBar` in a black backdrop with grey border, `Input`) and an optional bottom-right button (`Button1`, 100x22). Movable; registered for Escape; recentred on every show. Read-only mode: while `ReadOnlyText` is set any edit is reverted.
- **Default:** hidden (`.xml:5`)
- **Lifetime:** session; position not kept (DATA-082)
- **Writers:** `textFrame:Get` (`TextFrame.lua:11-15`), `textFrame:ShowReadOnly` (`:19-25`), `KrowiAF_TextFrameMixin:Init` (`TextFrameMixin.lua:37-51`)
- **Readers:** callers `Options/General.lua:106`, `:176`, `:208`, `:216`; `Features/DataManager/Options.lua:185`; `Features/DataManager/Transfer.lua:207`, `:216`; `Gui/MapVerifier/MapVerifierMixin.lua:1238`, `:1248`; skins `Plugins/ElvUI.lua:456-460`, `Plugins/EllesmereUI.lua:676-681`
- **Flags:** none
- **Notes:** on Classic the title is set through `TitleText:SetText`, elsewhere `SetTitle` (`TextFrameMixin.lua:39-43`).

### DATA-101 button1OnClickFunc
- **Category:** RUNTIME
- **Location:** `Gui/TextFrame/TextFrameMixin.lua:6-9`, `:44-50`
- **Clients:** Retail, Classic
- **Shape:** function receiving the box's text when `Button1` is clicked.
- **Default:** nil
- **Lifetime:** session; replaced by each `Init` with a button; not cleared by an `Init` without one (the button is hidden then)
- **Writers:** `KrowiAF_TextFrameMixin:Init` (`:50`)
- **Readers:** `KrowiAF_TextFrameButton1Mixin:OnClick` (`:8`)
- **Flags:** none
- **Notes:** none

### DATA-102 ReadOnlyText
- **Category:** RUNTIME
- **Location:** `Gui/TextFrame/TextFrame.lua:21`, `Gui/TextFrame/TextFrameMixin.lua:26-30`, `:38`
- **Clients:** Retail, Classic
- **Shape:** string field on `KrowiAF_TextFrame`; the text the box is locked to.
- **Default:** nil (`TextFrameMixin.lua:38`)
- **Lifetime:** session; cleared by every `Init`
- **Writers:** `textFrame:ShowReadOnly` (`TextFrame.lua:21`), `Init` (`TextFrameMixin.lua:38`)
- **Readers:** the box's `OnTextChanged` callback (`TextFrameMixin.lua:26-30`)
- **Flags:** none
- **Notes:** none

### DATA-103 backdrop (text box)
- **Category:** STATIC
- **Location:** `Gui/TextFrame/TextFrame.lua:33-37`
- **Clients:** Retail, Classic
- **Shape:** `{ bgFile = Interface\Tooltips\UI-Tooltip-Background, edgeFile = Interface\Tooltips\UI-Tooltip-Border, edgeSize = 16, insets = {left 4, right 3, top 4, bottom 3} }`; colours black background, border 0.4 grey (`:58-59`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `textFrame.NewTextBox` (`:57`)
- **Flags:** none
- **Notes:** none

### DATA-104 addon.WorldMapButtons
- **Category:** RUNTIME
- **Location:** `Gui/WorldMapButton/WorldMapButton.lua:5`
- **Clients:** Retail, Classic
- **Shape:** reference to the library `Krowi_WorldMapButtons-1.4`.
- **Default:** `LibStub("Krowi_WorldMapButtons-1.4")` (`:5`)
- **Lifetime:** session
- **Writers:** `Gui/WorldMapButton/WorldMapButton.lua:5`
- **Readers:** not found under that name (`Gui/WorldMapButton/WorldMapButton.lua:22` and `Options/General.lua:46` call `LibStub` again)
- **Flags:** UNCLEAR (Hypothesis: unused handle) ; DUPLICATE (of `LibStub("Krowi_WorldMapButtons-1.4")`, `Gui/WorldMapButton/WorldMapButton.lua:22`)
- **Notes:** none

### DATA-105 strataAbove
- **Category:** STATIC
- **Location:** `Gui/WorldMapButton/WorldMapButton.lua:11-12`
- **Clients:** Classic in effect (`:24-26`)
- **Shape:** `{ BACKGROUND = "LOW", LOW = "MEDIUM", MEDIUM = "HIGH", HIGH = "DIALOG", DIALOG = "FULLSCREEN", FULLSCREEN = "FULLSCREEN_DIALOG", FULLSCREEN_DIALOG = "TOOLTIP", TOOLTIP = "TOOLTIP" }`: the strata one above the map's.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `KeepAboveMap` (`:14-19`)
- **Flags:** none
- **Notes:** none

### DATA-106 World map button (addon.Gui.WorldMapButton)
- **Category:** UI
- **Location:** `Gui/WorldMapButton/WorldMapButton.lua:21-30`, `Gui/WorldMapButton/WorldMapButton.xml:5-67`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:1-123`
- **Clients:** Retail, Classic
- **Shape:** a 32x32 button from `KrowiAF_WorldMapButton_Template` (minimap-style round border, achievement shield icon, strata HIGH, unused `DropDown` child and hidden corner shadow), placed on the world map by the library. Fields written on it by `Refresh` (`:100-123`):
  ```
  Achievements: {Achievement},   -- the map's achievements; continent/world maps: union of their zones, de-duplicated
  Text: string,                  -- map name or ""
  NumOfAch, NumOfCompAch, NumOfNotObtAch, NumOfFutureAch: number   -- counted with the SelectedZone filters
  ```
  Enabled and in colour when it has achievements, disabled and desaturated otherwise; hidden when `worldMap.showIcon` is off. Hover: progress bar tooltip (`addon.Gui.ShowStatusBarTooltip`), or the map name and "No achievements are available with the current set of filters"; adds the addon title with `worldMap.addAddonName`. Click: refused with a chat line during the load; with achievements, closes the world map (`HideUIPanel(WorldMapFrame)`), fills every tab's Selected Zone category (where shown) with the list, renames it "Selected Zone (<map>)" and selects the first shown one (`:21-43`). Mouse down nudges the icon 2 px and darkens it (`:9-19`).
- **Default:** shown (`worldMap.showIcon` default true, `Settings/Declarations.lua:115`)
- **Lifetime:** session; `addon.Gui.WorldMapButton` is the module table until `Load`, then the button frame (`WorldMapButton.lua:23`)
- **Writers:** `worldMapButton:Load` (`Gui/Gui.lua:10`, at `ADDON_LOADED`), `KrowiAF_WorldMapButtonMixin:Refresh` (called by the library, `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:86`, and on `worldMap.showIcon` change, `Options/General.lua:40-46`)
- **Readers:** the player; `Plugins/ElvUI.lua:682`; `Options/General.lua:41-42`
- **Flags:** none
- **Notes:** the counts use `addon.Settings.GetObject("filters").SelectedZone` (`:112`). The list shares tables with `data.Maps` for non-continent maps (`:79`, `Globals.lua:40-54`).

### DATA-107 WorldMapFrame strata hook
- **Category:** EXTERNAL
- **Location:** `Gui/WorldMapButton/WorldMapButton.lua:14-30`
- **Clients:** non-modern clients where the library parents the button to `WorldMapFrame` (Classic)
- **Shape:** `hooksecurefunc(WorldMapFrame, "SetFrameStrata", ...)` sets the button one strata above the map's (DATA-105) after every map strata change; set once at load too.
- **Default:** none
- **Lifetime:** session
- **Writers:** `worldMapButton:Load` (`:27-30`)
- **Readers:** the game
- **Flags:** none
- **Notes:** ElvUI's fix sets the button to TOOLTIP (`Plugins/ElvUI.lua:682`).

## Migrations

### DATA-M01 CharacterList created when missing
- **Removed:** at 19ea0037; the owner's defaults make `CharacterList` at each load, `SavedVariables/SavedData.lua:21` (SV slice)

### DATA-M02 Character record upsert and points reset
- **Location:** `Data/AchievementCache.lua:241-242`, `Krowi_AchievementFilter.lua:79`; the writes are the owner's `Upsert` and `ResetPoints` (`SavedVariables/SavedData.lua:91-107`, `:146-148`, SV slice)
- **Trigger:** if-nil-then-set plus overwrite
- **What it does:** creates `CharacterList[guid] = {}` when missing and gives a record without one the next registry `Id` (`SavedVariables/SavedData.lua:77-87`); overwrites `Name`, `Realm`, `Class`, `Faction` with the current values (keyed by GUID, so a rename or faction change under the same GUID updates the record); `Points = Points or -1`; at walk start `ResetPoints` then sets `Points = 0` before the walk adds this character's earned points again (`Data/AchievementCache.lua:85`)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** the upsert at every `PLAYER_LOGIN` before the data load (`Krowi_AchievementFilter.lua:79`) and again at every cache walk; the points reset at every cache walk (each login, and each Data Manager rebuild, `Features/DataManager/Characters.lua:105-106`)

### DATA-M03 KrowiAF_Achievements and its four sub-tables created when missing
- **Removed:** at 19ea0037; the owner's defaults make `Completed`, `NotCompleted` and `Watched` (`SavedVariables/Achievements.lua:24-28`); `LastCompleted` is no longer made and is retired (`:34`) (SV slice)

### DATA-M04 FirstCompletedOn keeps the earliest date
- **Removed:** at 19ea0037; now in the owner's `SetEarnedBy`, `SavedVariables/Achievements.lua:66`, `:75` (SV slice)

### DATA-M05 Earned achievement removes the character's progress record
- **Removed:** at 19ea0037; now in the owner's `SetEarnedBy`, which sets the character's slot to `false` instead of deleting it, `SavedVariables/Achievements.lua:77-81` (SV slice)

### DATA-M06 Progress record reset per walk
- **Removed:** at 19ea0037; the owner's `SetNotEarnedBy` keeps the slot's table and trims indices above the criteria count the walk passes (`SavedVariables/Achievements.lua:84-112`, called from `Data/AchievementCache.lua:57`) (SV slice)

### DATA-M07 LastCompleted rebuilt
- **Removed:** at 19ea0037; the list is in memory only, rebuilt by `SavedVariables/Achievements.lua:262-267`; the saved key is retired (`:34`) (SV slice)

### DATA-M08 Watched ids no longer in the data set are deleted
- **Location:** `Data/SpecialCategories.lua:52-64`; the write is the owner's `DropWatched` (`SavedVariables/Achievements.lua:330-332`, SV slice)
- **Trigger:** cleanup
- **What it does:** a `Watched[id]` whose id has no achievement object this session is set to nil, with every character's and the account-wide mark, whichever scope the Watch List shows
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** every login after the cache walk (Watch List `LoadData`, `Data/SpecialCategories.lua:174-177`), on each Watch List sub-category redraw (`Options/Layout.lua:76`, which waits for the cache walk, `Options/Layout.lua:49-63`) and on each Watch List reload (`ReloadWatchedAchievements`, from `Options/Layout.lua:147` and `CopyAccountWideToCharacter`, `Data/SpecialCategories.lua:100`). The reload is gated only on the special categories (`Data/SpecialCategories.lua:69`), not on the walk, so a reload between `TriggerOnSpecialCategoriesLoaded` and the end of the walk would delete the marks of watched ids the walk has not created yet (game-known ids without data); code-evident, not verified in game

### DATA-M09 Empty Watched entry removed
- **Removed:** at 19ea0037; now in the owner's `SetWatched`, `SavedVariables/Achievements.lua:317-320` (SV slice)

### DATA-M10 Copy watched achievements to the current character
- **Location:** `Data/SpecialCategories.lua:94-101`; the write is the owner's `CopyWatchedToCharacter` (`SavedVariables/Achievements.lua:282-288`, SV slice)
- **Trigger:** player action (options button `Options/Layout.lua:153-159`, disabled while `categories.watchList.characterSpecific` is off)
- **What it does:** sets `Watched[id][characterId] = true` (the player's registry id) for every key of `Watched` (account-wide and other characters' entries alike, though the code comments say account-wide only), then reloads the Watch List, which runs DATA-M08; does nothing without a player GUID (`Data/SpecialCategories.lua:96-98`); deletes nothing itself
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on click

### DATA-M11 Clear watched achievements
- **Location:** `Data/SpecialCategories.lua:87-91`, `Data/SpecialCategoryAchievements.lua:166-171`; the write is the owner's `SetWatched` (`SavedVariables/Achievements.lua:290-321`, SV slice)
- **Trigger:** cleanup when a Watch List root empties; player action (`Options/Layout.lua:97`, the Watch List's clear-all, refused with a chat line before the special categories exist, `:88-91`)
- **What it does:** calls `SetWatched(achievement, false)` for every id in `Watched`: removes the current scope's mark (character id or `AccountWide`) and the entry when it becomes empty; for an id without an achievement object `SetWatched` returns at once, so those entries stay (`SavedVariables/Achievements.lua:293-295`)
- **Saved variable(s):** `KrowiAF_Achievements`
- **Runs:** on unwatch when a Watch List root's `Achievements` or `Children` list is empty; on the options action

### DATA-M12 Excluded ids no longer in the data set are deleted
- **Location:** `Data/SpecialCategories.lua:33-39`; the write is the owner's `DropUnknownExcluded` (`SavedVariables/SavedData.lua:197-199`, SV slice)
- **Trigger:** cleanup
- **What it does:** `ExcludedAchievements[id] = nil` for an id with no achievement object this session
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every login after the cache walk (Excluded `LoadData`, `Data/SpecialCategories.lua:225-228`), and on each Excluded rebuild from the options (`Options/Layout.lua:80`, `:191`)

### DATA-M13 Empty ExcludedAchievements table removed
- **Location:** `Data/SpecialCategoryAchievements.lua:244`; the write is the owner's `ClearExcluded(true)` (`SavedVariables/SavedData.lua:202-208`, SV slice)
- **Trigger:** cleanup
- **What it does:** `KrowiAF_SavedData.ExcludedAchievements = nil` when the table holds no key after an include (also when it was already nil)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each include once the special categories exist; an include in the load's first seconds returns before it (`Data/SpecialCategoryAchievements.lua:223-225`), leaving an empty table until the next include

### DATA-M14 Tab order clean-up
- **Location:** `Gui/Gui.lua:326-355`; the `Tabs`/`TabKeys` rows go through the owner's `RemoveAddonTabs` (`Gui/Gui.lua:340`, `SavedVariables/SavedData.lua:212-222`)
- **Trigger:** cleanup and renumbering
- **What it does:** for every addon in `tabs.order` that is neither `Blizzard_AchievementUI` nor loaded: removes its `tabs.order` and `tabs.show` entries and its rows in `KrowiAF_SavedData.Tabs` and `KrowiAF_SavedData.TabKeys`; then renumbers the remaining `tabs.order` entries 1..n in their old order
- **Saved variable(s):** the settings store (`tabs.order`, `tabs.show`; Settings slice) and `KrowiAF_SavedData` (`Tabs`, `TabKeys`)
- **Runs:** once per session, at the first `TabsOrderGetActiveKeys` (`Gui/Gui.lua:381-398`); a plugin addon disabled for one login loses its tab's order, visibility and binding row for good, and the indices of the other tabs shift

### DATA-M15 First-time swap of the two Achievements tabs
- **Location:** `Gui/Gui.lua:357-378`, `:388-394`
- **Trigger:** version-like flag (`FirstTimeSetUp.AchievementTabsSwitched` nil)
- **What it does:** finds the row indices of Blizzard's "Achievements" tab and the addon's "Achievements" tab in `KrowiAF_SavedData.Tabs` (read with `savedData.Get`, `Gui/Gui.lua:359`; both default 1 when not found) and writes each index as the other tab's `tabs.order` value (`Gui/Gui.lua:368-369`), sets `window.microButtonTab` to the addon's tab index (`:370`), sets `AchievementTabsSwitched = true` and `YBindingPending = true` (`:392-393`); errors are printed, not raised (`:373-378`), and the flags are set even after an error
- **Saved variable(s):** settings store (`tabs.order`, `window.microButtonTab`), `KrowiAF_SavedData.FirstTimeSetUp`
- **Runs:** once per account

### DATA-M16 Y key moved to the micro button's tab
- **Location:** `Gui/Gui.lua:419-432`
- **Trigger:** flag `FirstTimeSetUp.YBindingPending`
- **What it does:** rebinds Y from `TOGGLEACHIEVEMENT` to the micro button tab's binding in the account binding set and saves it; clears `YBindingPending` (also when Y was bound to something else)
- **Saved variable(s):** `KrowiAF_SavedData.FirstTimeSetUp`; the game's account key bindings
- **Runs:** at `PLAYER_LOGIN` until it succeeds or finds nothing to move

### DATA-M17 RememberLastPosition created when missing
- **Location:** `Gui/Gui.lua:444` (`savedData.Table("RememberLastPosition")`, `SavedVariables/Owner.lua:107-122`); on write, the owner's `SetPosition` (`SavedVariables/SavedData.lua:226-230`) called from `Gui/Gui.lua:15`, `Gui/MovableFrames.lua:51`, `Gui/TextFrame/TextFrameMixin.lua:54`
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_SavedData.RememberLastPosition = {}` when missing (and `KrowiAF_SavedData` itself when the read makes it, `SavedVariables/Owner.lua:112-115`); deletes nothing
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each position read or write

### DATA-M18 Default window positions written
- **Location:** `Gui/Gui.lua:14-20`, `:445-447`; `Gui/TextFrame/TextFrameMixin.lua:53-60`
- **Trigger:** if-nil-then-set (no saved entry) and reset
- **What it does:** a missing `AchievementWindow` entry becomes `{X = 96, Y = -116}`; `TextFrame` is overwritten with `{X = 0, Y = 0, Point = "CENTER"}` on every show of the text window
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at each positioning without a saved entry; text window: every show

### DATA-M19 Per-character achievement data deleted
- **Removed:** at 19ea0037; now the owner's `ClearCompletedForCharacter`, `ClearNotCompletedForCharacter` and `DeleteCharacter`, `SavedVariables/Achievements.lua:177-221` (SV slice)

### DATA-M20 Character record deleted
- **Removed:** at 19ea0037; now the owner's `Delete`, which also deletes the character's achievement records and watches, `SavedVariables/SavedData.lua:128-143` (SV slice)

### DATA-M21 FirstTimeSetUp created when missing
- **Location:** `Gui/Gui.lua:388` (`savedData.Table("FirstTimeSetUp")`, `SavedVariables/Owner.lua:107-122`)
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_SavedData.FirstTimeSetUp = {}` when missing; deletes nothing
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** once per session (first `TabsOrderGetActiveKeys`)

## Suggestion candidates

### DATA-C01 Special category visibility keyed by tab name
- **Current behaviour:** `categories.shownOnTab` stores each special category's visibility per tab position in `addon.TabsOrder` (DATA-050, `Data/SpecialCategories.lua:322-329`, `Options/Layout.lua:269`); the tab clean-up renumbers tabs (DATA-M14).
- **Proposed behaviour:** key the choice by tab name (addon + tab), so it stays with its tab.
- **Why more intuitive for the player:** adding, removing or reordering a plugin tab can move a "show Watch List on this tab" choice to another tab.
- **Impact on existing saved data:** yes: convert index keys to tab names once, using the tab list of that time.
- **Risk:** a player whose indices already drifted would see the drifted choice preserved, not the one they meant.

### DATA-C02 Last-completed list and calendar show only this character's earns
- **Current behaviour:** for an achievement another character earned (not account-wide), `GetEarnedByCharacter` and `GetEarnedByCharacterWithinDateRange` return it for this character dated at its first earn (`SavedVariables/Achievements.lua:155`, `:166`, SV slice), so it appears in this character's summary list and achievement calendar; the summary list can grow to twice `summary.numAchievements` (`SavedVariables/Achievements.lua:249-260`). Since 19ea0037 the summary list is kept in memory only, so nothing saved changes with it.
- **Proposed behaviour:** this character's list and calendar hold what this character (or the account, for account-wide ones) earned, capped at the chosen number.
- **Why more intuitive for the player:** "recently earned" on an alt shows the main's achievements, and the list ignores the chosen length.
- **Impact on existing saved data:** none; it is computed from `Completed`.
- **Risk:** a player who used the calendar as an account-wide earn history would lose the other characters' days.

### DATA-C03 Time Limited and Recently Added kept current during a session
- **Current behaviour:** Time Limited is filled once at the end of the login load; later only holidays found late are added, nothing is removed (DATA-052, `Data/SpecialCategories.lua:104-152`). Recently Added holds only achievements of the exact running patch x.y.z (`:245-259`).
- **Proposed behaviour:** recompute Time Limited when an obtainable window starts or ends (or at each window open); let Recently Added cover the current major.minor patch line, or the newest patch with data.
- **Why more intuitive for the player:** an event that ended mid-session stays listed as time limited until a reload; on a client hotfix (x.y.z+1) with no new achievements Recently Added is empty.
- **Impact on existing saved data:** none.
- **Risk:** minor; a longer Recently Added list.

### DATA-C04 Unit, item and spell tooltip criteria
- **Current behaviour:** the four `unitTooltips.criteria.*` options exist (`Options/Layout.lua:1370-1396`) and the data is built every login (DATA-064), but the tooltip hooks are never installed (DATA-065, `Krowi_AchievementFilter.lua:50`).
- **Proposed behaviour:** either ship the feature (with a taint-safe hook) or remove the options until it works.
- **Why more intuitive for the player:** options that change nothing.
- **Impact on existing saved data:** none, or drop the four settings.
- **Risk:** none for removal; a restored feature brings back the taint risk the disable was for.

### DATA-C05 Text window and floating tooltip positions
- **Current behaviour:** the text window recentres on every show and its drag is never saved (DATA-082, DATA-100); the floating achievement tooltip's drag is kept for the session only (DATA-074).
- **Proposed behaviour:** keep both where the player last moved them, like the achievement window and calendar, behind the same "remember position" choice.
- **Why more intuitive for the player:** a moved window jumps back.
- **Impact on existing saved data:** the constant `TextFrame` entry can be replaced or dropped.
- **Risk:** a window remembered off-screen after a resolution change needs a reset.

### DATA-C06 Watched and excluded achievements survive a data gap
- **Current behaviour:** at each login a watched or excluded id with no achievement object is deleted from saved data (DATA-M08, DATA-M12).
- **Proposed behaviour:** keep unknown ids (or keep them for a while) and only hide them.
- **Why more intuitive for the player:** an achievement missing for one session (a data error, or a reload of the Watch List during the login walk, DATA-M08) loses the player's watch or exclusion for good.
- **Impact on existing saved data:** none.
- **Risk:** saved lists can hold ids that never come back.

### DATA-C07 Tab settings of a temporarily disabled plugin
- **Current behaviour:** the first tab list read of a session deletes the order, visibility and key binding row of every tab whose addon is not loaded (DATA-M14).
- **Proposed behaviour:** keep a missing addon's tab settings and skip them while it is absent.
- **Why more intuitive for the player:** disabling a plugin for one login resets its tab's place and visibility, and moves the other tabs' indices.
- **Impact on existing saved data:** none.
- **Risk:** a removed plugin's rows stay in saved data.

### DATA-C08 Watch List per character and per account at once
- **Current behaviour:** the Watch List shows either the account-wide marks or this character's marks, switched by `categories.watchList.characterSpecific` (`Data/SpecialCategories.lua:50-61`); the copy action marks every watched id for this character, other characters' marks included (`SavedVariables/Achievements.lua:282-288`, DATA-M10).
- **Proposed behaviour:** show account-wide marks plus this character's own, or make the copy take only the account-wide marks.
- **Why more intuitive for the player:** switching the option makes the list look emptied, and the copy pulls in other characters' choices.
- **Impact on existing saved data:** none; the shape already holds both.
- **Risk:** a player who relied on the strict separation sees more achievements.

## Files read
- `Data/AchievementCache.lua` full
- `Data/Data.lua` full
- `Data/EventData.lua` full
- `Data/Files.xml` full
- `Data/LoadDiagnostics.lua` full
- `Data/LoadState.lua` full
- `Data/SpecialCategories.lua` full
- `Data/SpecialCategoryAchievements.lua` full
- `Data/TaskRunner.lua` full
- `Data/TemporaryObtainable.lua` full
- `Data/TooltipData.lua` full
- `DataAddons/Loaders/CustomCriteriaData.lua` full
- `DataAddons/Loaders/EventData.lua` full
- `DataAddons/Loaders/Files.xml` full
- `DataAddons/Loaders/PetBattleLinkData.lua` full
- `DataAddons/Loaders/TabData.lua` full
- `DataAddons/Loaders/TooltipData.lua` full
- `DataAddons/Loaders/TransmogSetData.lua` full
- `Gui/BlizzardOverrides.lua` full
- `Gui/BrowsingHistory/BrowsingHistory.lua` full
- `Gui/BrowsingHistory/BrowsingHistory.xml` full
- `Gui/FilesClassic.xml` full
- `Gui/FilesModern.xml` full
- `Gui/FloatingAchievementTooltip/FloatingAchievementTooltip.lua` full
- `Gui/FloatingAchievementTooltip/FloatingAchievementTooltip.xml` full
- `Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua` full
- `Gui/FramesForClosing.lua` full
- `Gui/Gui.lua` full
- `Gui/Gui.xml` full
- `Gui/MovableFrames.lua` full
- `Gui/PetBattleLinks/MenuEntry.lua` full
- `Gui/SidePanels.lua` full
- `Gui/TextFrame/Files.xml` full
- `Gui/TextFrame/TextFrame.lua` full
- `Gui/TextFrame/TextFrame.xml` full
- `Gui/TextFrame/TextFrameMixin.lua` full
- `Gui/WorldMapButton/WorldMapButton.lua` full
- `Gui/WorldMapButton/WorldMapButton.xml` full
- `Gui/WorldMapButton/WorldMapButtonMixin.lua` full

## Notes
- Read outside the slice for writers/readers (not inventoried): `Krowi_AchievementFilter.lua` (full), `Api/BuildVersionDataApi.lua`, `Api/SeasonDataApi.lua`, `Api/ZoneDataApi.lua`, `Api/EventDataApi.lua`, `Api/TooltipDataApi.lua`, `Api/PetBattleLinkDataApi.lua` (full), `Api/TabDataApi.lua:20-39`, `Objects/Achievement.lua:100-180`, `Options/Layout.lua:74-220`, `:257-296`, `:330-362`, `Settings/Migrations.lua:60-115`, `:270-310`, `:350-372`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:330-359`, `Features/DataManager/Transfer.lua:116-153`, `Plugins/AchievementsTabFixes.lua:45-61`, `DataAddons/Shared/PetBattleLinkData.lua:1-8`; for the update to 19ea0037 also `SavedVariables/Achievements.lua` (full), `SavedVariables/SavedData.lua` (full), `SavedVariables/Owner.lua:84-138`, `SavedVariables/Files.xml`.
- At 19ea0037 the former saved-data folder under `Data/` is gone (`Data/Files.xml` no longer includes it); entries DATA-042 to DATA-048 and migrations DATA-M01, M03 to M07, M09, M19, M20 are marked Removed and point at `SavedVariables/`. The kept migrations M02, M08, M10 to M14 are triggered from this slice's code but write through an owner function in `SavedVariables/`; the SV slice may list the same writes from the owner's side.
- Category rule used here: player-built achievement lists (Watch List `KrowiAF_Achievements.Watched`, `KrowiAF_SavedData.ExcludedAchievements`) are PERSISTED, not SETTING; only options-panel values are SETTING. Other slices should use the same rule.
- `KrowiAF_SavedData.ExcludedAchievements` is written only through its owner (`SavedVariables/SavedData.lua:177-208`), called from `Objects/Achievement.lua:137-145`, `Data/SpecialCategories.lua:38`, `Data/SpecialCategoryAchievements.lua:244`, `Options/Layout.lua:207`, `:218`; DATA-049 is the loader's view, so merge it with the SV slice's entry rather than double count.
- `KrowiAF_SavedData.Tabs` / `TabKeys` are made in `Api/TabDataApi.lua:26-35` (Api slice), declared at `SavedVariables/SavedData.lua:29-32`, and pruned here through `RemoveAddonTabs` (`Gui/Gui.lua:340`, DATA-M14).
- The Watch List's loading moved from the deleted saved-data file into `Data/SpecialCategories.lua:43-101` (DATA-052); `KrowiAF_Achievements.Watched` itself is the SV slice's.
- `addon.Data.PetBattleLinkData`, `TransmogSetData`, `CustomCriteriaData` are created by data files (`DataAddons/Shared/PetBattleLinkData.lua:2`, `DataAddons/Shared/TransmogSetData.lua:2`, `DataAddons/Shared/CustomCriteriaData.lua:2`); `addon.Data.Seasons` by `Api/SeasonDataApi.lua:25-28`.
- Settings read by this slice but declared in `Settings/Declarations.lua` (Settings slice): `categories.trackingAchievements.doLoad`/`.showSubCategories` (`:41-42`), `categories.watchList.characterSpecific`/`.showSubCategories` (`:43`, `:45`), `categories.excluded.show`/`.showSubCategories` (`:35-36`), `categories.tooltip.showNotObtainable` (`:40`), `categories.shownOnTab` (`Settings/Declarations.lua:120`, defaults injected by `Data/SpecialCategories.lua:329`), `summary.numAchievements` (`Settings/Declarations.lua:68`), `tabs.spacing`/`tabs.show`/`tabs.order` (`Settings/Declarations.lua:69`, `:118-119`), `tooltips.temporarilyObtainable.*` (`Settings/Declarations.lua:90-93`), `unitTooltips.criteria.*` (`Settings/Declarations.lua:94-97`), `window.*` (`Settings/Declarations.lua:98-113`), `worldMap.addAddonName`/`.showIcon` (`Settings/Declarations.lua:114-115`).
- `Settings/Migrations.lua:72-107` (Settings slice) deletes dead `KrowiAF_SavedData` keys and drops account-wide records from `KrowiAF_Achievements` on Retail; `:286-289` drops `RememberLastPosition.DataManager`; migration 4 (`:364`, `Settings/Conversion.lua`) converts the saved data to character ids, and the entries it leaves out are reported as `SavedDataEntrySkipped` (`Krowi_AchievementFilter.lua:93-95`, DATA-035).
- `Plugins/AchievementsTabFixes.lua:56-60` wraps `addon.Data.LoadBlizzardTabAchievements` on Retail; it works because `Data/Data.lua:178` reads the function at `PLAYER_LOGIN`, after plugins load.
- The calendar walk (`Data/EventData.lua:96-108`) changes the game's selected calendar month as a side effect; the Event reminders feature reads the same cache (`Features/EventReminders/...`).
- `KrowiAF_SpecialFrame` (the Escape proxy and the event frame) is created in `Krowi_AchievementFilter.lua:15`, root slice.
- `Gui/Collections/` is commented out of `Gui/FilesModern.xml:12`; its reads of `CharacterList` (`Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:167`) never run.