# Slice ROOT

## Entries

### ROOT-001 Krowi_AchievementFilter.toc metadata
- **Category:** STATIC
- **Location:** `Krowi_AchievementFilter.toc:1-27`
- **Clients:** Retail, Classic (the `.toc` is read by every client; Interface list `Krowi_AchievementFilter.toc:1`)
- **Shape:** TOC header fields:
  ```
  Interface: 120107, 50504, 38002        -- Retail 12.1.7, Mists Classic 5.5.4, Titan Reforged 3.80.2; no 16001 (WoW Forever), no Era/Anniversary
  Title: "Krowi's |cFF1D92C2Achievement Filter|r"
  X-Prefix: KrowiAF                      -- builds the global names KrowiAF_OnAddonCompartment* (Libs/Krowi_Util/Icon.lua:71,77,82)
  X-Acronym: KAF
  Version: 107.1
  Author: Krowi-Frostmane EU
  Notes: "Filters your achievements."
  IconTexture: interface/icons/achievement_dungeon_heroic_gloryoftheraider
  Category-<locale>: 11 localized "Collections"/"Warband Collections" names (enUS, deDE, esES, esMX, frFR, itIT, koKR, ptBR, ruRU, zhCN, zhTW)
  X-Slug: krowi-achievement-filter ; X-CurseForge-ID: 413582 ; X-Wago-ID: XrNkx46a
  ```
  File load order (`Krowi_AchievementFilter.toc:29-68`): Libs, Settings, Api, Plugins, Localization, `Krowi_AchievementFilter.lua`, `Globals.lua`, `Slots.lua`, `Diagnostics.lua`, `TaintDiagnostics.lua`, Options, `Features.lua`, `Libs/Krowi_Util/Icon.lua`, `Icon.lua`, `BrowsingHistory.lua`, Objects, `Filters.lua`, `SearchOptions.lua`, `Gui/FilesModern.xml [mainline]`, `Gui/FilesClassic.xml [wrath, cata, mists]`, Features, Data, DataAddons Shared, Retail [mainline], Classic [wrath, cata, mists], Loaders, Tests.
- **Default:** as written, `Krowi_AchievementFilter.toc:1-27`
- **Lifetime:** static
- **Writers:** not found (hand-edited; the release tooling outside the shipped tree)
- **Readers:** the game client; `addon.Metadata` (Krowi_Util `NewAddon` with `SetMetaData`) reads Title, Prefix, Acronym, Version, IconTexture (used e.g. `Krowi_AchievementFilter.lua:4`, `Libs/Krowi_Util/Icon.lua:26,42-43,71`)
- **Flags:** none
- **Notes:** `Benchmark.lua` is not listed and never loads (ROOT-159). The `.toc` opens with `## Interface` as the workspace rule requires. WoW Forever (16001) is not listed, so KAF does not load there.

### ROOT-002 ## SavedVariables declaration
- **Category:** EXTERNAL
- **Location:** `Krowi_AchievementFilter.toc:7`
- **Clients:** Retail, Classic
- **Shape:** eight account-wide saved variables (no `SavedVariablesPerCharacter`):
  ```
  KrowiAF_DebugTable    -- debug/diagnostic records: .Where (ROOT-019), .TaintDiagnostics (ROOT-036); Tests/ also writes .Tests, .Pictures, .PicturesRestore, .PicturesRestoreProfile, .TestRequest
  KrowiAF_Settings      -- the settings store (Settings/Store.lua:540-553): Account, Options{Profiles,ProfileOf}, Filters{Profiles,ProfileOf}, Version, MigrationFailed
  KrowiAF_Options       -- legacy AceDB options; read by migration 1, then set to nil (Settings/Migrations.lua:131,384-397)
  KrowiAF_SavedData     -- misc persisted data; this slice writes .Tabs (ROOT-144), .TabKeys (ROOT-145), .ExcludedAchievements (ROOT-061), deletes .BrowsingHistory (ROOT-M01)
  KrowiAF_Filters       -- legacy filter profiles; read by migration 1, then nil (Settings/Migrations.lua:131,397)
  KrowiAF_SearchOptions -- legacy search toggles; read by migration 1, then nil (Settings/Migrations.lua:131,397)
  KrowiAF_Achievements  -- per-character achievement records (other slices; Settings/Migrations.lua:385)
  KrowiAF_MapVerifier   -- Map Verifier state (Gui/MapVerifier/MapVerifierMixin.lua:78)
  ```
- **Default:** nil for every variable until first written
- **Lifetime:** saved (all eight, account)
- **Writers:** see each variable's entry; `Settings/Migrations.lua:396-397` reassigns five of them at ADDON_LOADED
- **Readers:** the game (writes on `/reload` or logout)
- **Flags:** none
- **Notes:** `KrowiAF_Options`, `KrowiAF_Filters` and `KrowiAF_SearchOptions` stay declared only as inputs for players coming from versions before the settings store; once migration 1 has run they are nil. The filter and search toggles this slice owns (ROOT-068, ROOT-099) live in `KrowiAF_Settings.Filters.Profiles[<profile>].filters` and `.search`, not in `KrowiAF_Filters`/`KrowiAF_SearchOptions`.

### ROOT-003 ## OptionalDeps
- **Category:** STATIC
- **Location:** `Krowi_AchievementFilter.toc:8`
- **Clients:** Retail, Classic
- **Shape:** `BetterWardrobe, EllesmereUI, ElvUI, GW2_UI, InstanceAchievementTracker` (load-before hints for those addons)
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the game client's load order
- **Flags:** none
- **Notes:** `Plugins/ZygorGuidesViewer.lua:3-4` registers a plugin for an addon not listed here and listens for `ADDON_LOADED` instead.

### ROOT-004 Addon compartment functions
- **Category:** EXTERNAL
- **Location:** `Krowi_AchievementFilter.toc:10-12`; functions defined in `Libs/Krowi_Util/Icon.lua:65-82`; click behaviour in `Icon.lua:14-26`
- **Clients:** Retail, Classic (the TOC fields and globals exist on every client; whether a client draws the compartment is the game's)
- **Shape:** three globals named by the TOC: `KrowiAF_OnAddonCompartmentEnter` (shows the addon's own `Krowi_Tooltip` anchored TOPRIGHT to the compartment button, `Libs/Krowi_Util/Icon.lua:65-71`), `KrowiAF_OnAddonCompartmentLeave` (hides it, `:73-77`), `KrowiAF_OnAddonCompartmentClick` (routes to `icon:OnClick(button)`, `:79-82`). Left click: a modifier entry from `addon.Slots.IconClicks` if one is held (ROOT-031), otherwise toggles the tab chosen by `window.microButtonTab` (`Icon.lua:14-22`). Right click: opens the options (`Icon.lua:24-26`).
- **Default:** none
- **Lifetime:** static (globals set at file load, `Libs/Krowi_Util/Icon.lua:71,77,82`)
- **Writers:** `Libs/Krowi_Util/Icon.lua:71,77,82`
- **Readers:** the game's addon compartment
- **Flags:** UNCLEAR (Hypothesis: the compartment shows only on Retail; not verified for Mists Classic)
- **Notes:** The tooltip is the same content as the minimap icon's (ROOT-052).
- **See also:** LIBS-019

### ROOT-005 Key bindings (Bindings.xml)
- **Category:** EXTERNAL
- **Location:** `Bindings.xml:1-32`
- **Clients:** Retail, Classic
- **Shape:** ten bindings, all under header `BINDING_HEADER_KrowiAF`:
  ```
  KrowiAF_OPEN_TAB_Guild         -> KrowiAF_ToggleAchievementFrame("Blizzard_AchievementUI", "Guild")      (Bindings.xml:2-4)
  KrowiAF_OPEN_TAB_Achievements  -> KrowiAF_ToggleAchievementFrame("Krowi_AchievementFilter", "Achievements") (:5-7)
  KrowiAF_OPEN_TAB_Expansions    -> ... "Expansions"  (:8-10)
  KrowiAF_OPEN_TAB_Events        -> ... "Events"      (:11-13)
  KrowiAF_OPEN_TAB_PvP           -> ... "PvP"         (:14-16)
  KrowiAF_OPEN_TAB_Specials      -> ... "Specials"    (:17-19)
  KrowiAF_OPEN_CAT_Current_Zone  -> KrowiAF_OpenCurrentZone(true)  (:20-22)
  KrowiAF_TOGGLE_EVENT_TIMELINE  -> KrowiAF_RunBinding("KrowiAF_TOGGLE_EVENT_TIMELINE")  (:23-25; runs only while Event reminders started, ROOT-045)
  KrowiAF_BROWSER_HISTORY_PREV   -> KrowiAF_AchievementFrameBrowsingHistoryPrevAchievementButton:Click()  (:26-28)
  KrowiAF_BROWSER_HISTORY_NEXT   -> KrowiAF_AchievementFrameBrowsingHistoryNextAchievementButton:Click()  (:29-31)
  ```
  Display names: history ones `Krowi_AchievementFilter.lua:5-6`; tab ones `Api/TabDataApi.lua:179` (ROOT-149); Current Zone `Options/General.lua:21`; timeline `Features.lua:258` from `Features/EventReminders/Options.lua:900-904`.
- **Default:** no keys bound by the addon file; the player's keys are saved by the game. The Y key is moved to the micro button's tab once (`Gui/Gui.lua:397`, other slice).
- **Lifetime:** saved by the game (binding set), not by the addon
- **Writers:** the player in Blizzard's Key Bindings or the KAF options rows (ROOT-148 calls `addon.Options.SetKeyBinding`, `Api/TabDataApi.lua:72,80`)
- **Readers:** the game
- **Flags:** none
- **Notes:** The history buttons are created only when Blizzard's achievement window has loaded (`Gui/BrowsingHistory/BrowsingHistory.lua:104,114`); before that a press of either history binding calls `:Click()` on a nil global and errors. The Guild binding targets a Blizzard tab, also listed on Wrath where the Guild tab is not registered (`Gui/Gui.lua:26-30`).

### ROOT-006 BINDING_HEADER_KrowiAF and history binding names
- **Category:** STATIC
- **Location:** `Krowi_AchievementFilter.lua:4-6`
- **Clients:** Retail, Classic
- **Shape:** three globals: `BINDING_HEADER_KrowiAF = addon.Metadata.Title`, `BINDING_NAME_KrowiAF_BROWSER_HISTORY_PREV = L["Go back one achievement"]`, `BINDING_NAME_KrowiAF_BROWSER_HISTORY_NEXT = L["Go forward one achievement"]`
- **Default:** as above
- **Lifetime:** static (set at file load)
- **Writers:** `Krowi_AchievementFilter.lua:4-6`
- **Readers:** Blizzard's Key Bindings window
- **Flags:** none
- **Notes:** none

### ROOT-007 addon.Faction
- **Category:** RUNTIME
- **Location:** `Krowi_AchievementFilter.lua:9-12`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { IsAlliance: boolean, IsHorde: boolean, IsNeutral: boolean }   -- from UnitFactionGroup("player") at file load
  ```
- **Default:** computed once at file load, `Krowi_AchievementFilter.lua:10-12`
- **Lifetime:** session (never recomputed)
- **Writers:** `Krowi_AchievementFilter.lua:10-12`
- **Readers:** `ResetFactionFilters` (`Filters.lua:95-96`), `Data/TooltipData.lua:13-14`, `Features/RightClickMenu/OtherFaction.lua:11,13`, `Gui/AchievementTooltip/OtherFaction.lua:23,25`
- **Flags:** UNCLEAR (`IsNeutral` is never read; Hypothesis: kept for symmetry)
- **Notes:** Read once and never refreshed. Hypothesis: a neutral Pandaren who picks a faction without a reload keeps IsAlliance/IsHorde false, so the faction filter reset (ROOT-M08) turns both faction filters off for that session.

### ROOT-008 KrowiAF_SpecialFrame (loadHelper)
- **Category:** UI
- **Location:** `Krowi_AchievementFilter.lua:15`
- **Clients:** Retail, Classic
- **Shape:** a hidden, unparented `Frame` named `KrowiAF_SpecialFrame`, also used as the Escape proxy (`Gui/FramesForClosing.lua:35,40,68-72`: inserted into `UISpecialFrames`, shown while a registered frame shows)
- **Default:** created at file load, not shown
- **Lifetime:** session
- **Writers:** `Krowi_AchievementFilter.lua:15`; show/hide `Gui/FramesForClosing.lua:35,40,72`
- **Readers:** `Gui/FramesForClosing.lua:68-72`
- **Flags:** none
- **Notes:** One frame serves both the boot event handler (ROOT-009) and the Escape proxy.

### ROOT-009 Boot event registrations (loadHelper:OnEvent)
- **Category:** EXTERNAL
- **Location:** `Krowi_AchievementFilter.lua:16-19`, `Krowi_AchievementFilter.lua:96-121` (handler set as the frame's `OnEvent` at `Krowi_AchievementFilter.lua:121`)
- **Clients:** Retail, Classic
- **Shape:** four events on `KrowiAF_SpecialFrame`:
  ```
  ADDON_LOADED (:16)          arg1 "Krowi_AchievementFilter" -> LoadKrowi_AchievementFilter (:21-55, :98-99)
                              arg1 "Blizzard_AchievementUI"  -> LoadBlizzard_AchievementUI (:57-76, :100-101)
  PLAYER_LOGIN (:17)          -> LoadPlayerLogin (:78-94); then LoadBlizzard_AchievementUI if Blizzard_AchievementUI already loaded (:106-108); then addon.Gui:MoveYToMicroButtonTab (:112)
  PLAYER_ENTERING_WORLD (:18) -> addon.EventData.ClearCalendarEventsCacheDeferral() (:113-116)
  ACHIEVEMENT_EARNED (:19)    -> addon.OnAchievementEarned(achievementId) (:117-118; Data/AchievementCache.lua:267)
  ```
  ADDON_LOADED order (`:24-54`): settings migrations and store load, diagnostics load (replays the migration log), `KrowiAF.LoadTabs`, special categories' dynamic options, `Features.BuildOptions`, tab options, header options, `Filters:InjectDefaults`, plugin options, `Options:Load(true)`, `Features.StartAll`, plugins' `Load`, `Data.SavedData.Load`, `Gui:LoadWithAddon`, the minimap icon (ROOT-012), `BrowsingHistory:Load`, `TaintProbe.Load`. `addon.TooltipData.Load()` is commented out (`:52`).
  PLAYER_LOGIN (`:78-94`): prints `L["Settings Move Failed"]` when `addon.Settings.Migrations.Failed` (`:80-82`), `Data:LoadOnPlayerLogin`, the debug map hook (ROOT-011), `ChangeAchievementMicroButtonOnClick` (ROOT-020).
- **Default:** registered at file load
- **Lifetime:** session (never unregistered)
- **Writers:** `Krowi_AchievementFilter.lua:16-19,121`
- **Readers:** the game
- **Flags:** none
- **Notes:** `ADDON_LOADED` stays registered all session and fires for every addon; only the two names above act.

### ROOT-010 LoadBlizzard_AchievementUI run-once latch
- **Category:** RUNTIME
- **Location:** `Krowi_AchievementFilter.lua:57-76`
- **Clients:** Retail, Classic
- **Shape:** the local function replaces itself with an empty function after its first run (`:73`), before the plugins' step (`:75`).
- **Default:** the real function
- **Lifetime:** session
- **Writers:** `Krowi_AchievementFilter.lua:73`
- **Readers:** `Krowi_AchievementFilter.lua:101,107`
- **Flags:** none
- **Notes:** Runs whichever comes first: `ADDON_LOADED` of Blizzard_AchievementUI or `PLAYER_LOGIN` when it is already loaded. It reads `window.movable` once (`:63-67`); changing that setting later does not re-run this. An error before `:73` leaves the latch open, so a second trigger reruns the whole step.

### ROOT-011 WorldMapFrame OnMapChanged debug hook
- **Category:** EXTERNAL
- **Location:** `Krowi_AchievementFilter.lua:86-91`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc(WorldMapFrame, "OnMapChanged", ...)` that prints `mapID` and `addon.GetMapName(mapID)` to chat
- **Default:** installed only when `advanced.debugInfo` or `advanced.printMapInfo` is on at PLAYER_LOGIN (`:86`)
- **Lifetime:** session (cannot be undone)
- **Writers:** `Krowi_AchievementFilter.lua:87`
- **Readers:** the game
- **Flags:** none
- **Notes:** Turning the setting off later does not remove the hook. `PrintMapInfoWithoutReload` (`Options/General.lua:194-205`) installs another identical hook from the options when debug mode is off and sets `advanced.printMapInfo`; each use adds one more hook, and the next login adds this one too.

### ROOT-012 addon.Options.db temporary shim for the minimap icon
- **Category:** RUNTIME
- **Location:** `Krowi_AchievementFilter.lua:47-49`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  addon.Options.db = { profile = { Minimap = <live minimap.icon object>, ShowMinimapIcon = <minimap.showIcon boolean> } }
  ```
- **Default:** built just before `addon.Icon:Load()` and set back to nil right after (`:49`)
- **Lifetime:** session (exists only for a few lines at ADDON_LOADED)
- **Writers:** `Krowi_AchievementFilter.lua:47,49`
- **Readers:** `Libs/Krowi_Util/Icon.lua:52-54`
- **Flags:** DUPLICATE (`minimap.icon.hide` is rewritten from `minimap.showIcon` on every load, `Libs/Krowi_Util/Icon.lua:53`; both are saved: `Settings/Declarations.lua:58,126`)
- **Notes:** LibDBIcon keeps and writes the live `minimap.icon` table (position, hide), which the settings store saves (`Settings/Declarations.lua:126`).

### ROOT-013 customPreviousAchievements
- **Category:** STATIC
- **Location:** `Globals.lua:3-14`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [15664] = 15663, [15665] = 15664, [15668] = 15667, [15669] = 15668 }   -- achievementId -> previous in chain, overriding GetPreviousAchievement
  ```
- **Default:** `Globals.lua:4-7`
- **Lifetime:** static
- **Writers:** `Globals.lua:4-7`
- **Readers:** `addon.GetPreviousAchievement` (`Globals.lua:9-14`), used by `GetFirstAchievementId` (`Globals.lua:16-23`), the Collapse Chain rule (`Filters.lua:253`), `ComparePoints` (`Filters.lua:449,455`), chain linking (`Data/Data.lua:285`)
- **Flags:** none
- **Notes:** Chains the game does not link itself.

### ROOT-014 Raid difficulty ids in GetAchievementsInZone
- **Category:** STATIC
- **Location:** `Globals.lua:29-58`
- **Clients:** Retail, Classic
- **Shape:** difficulty ids `3` (10 player), `5` (10 player heroic), `4` (25 player), `6` (25 player heroic); their names from `GetDifficultyInfo` are compared to the 4th value of `GetInstanceInfo()`. Inside an instance of 10-player difficulty the zone's `Achievements10` are added, 25-player `Achievements25`; outside an instance with `getAll` both.
- **Default:** `Globals.lua:33-36`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `addon.GetAchievementsInZone` callers: `Data/Data.lua:233` (Current Zone), `Gui/WorldMapButton/WorldMapButtonMixin.lua:79,92,95`
- **Flags:** none
- **Notes:** The comparison is by localized difficulty name, not id. The comment at `Globals.lua:34,36` says "10 player"/"25 player" for the heroic ids too.

### ROOT-015 Placeholder achievement info
- **Category:** STATIC
- **Location:** `Globals.lua:109-116`
- **Clients:** Retail, Classic
- **Shape:** for an id the game does not know, `addon.GetAchievementInfo` returns: name `" * Placeholder for <id> * "`, points 0, completed false, description `" * This is the placeholder for <id> until it's available next patch."`, flags 0, icon `134400`, rewardText `""`, isGuild false, wasEarnedByMe false, earnedBy `""`, isStatistic false, exists false (16th value). Known ids get the game's 15 values plus `true`.
- **Default:** `Globals.lua:112-113`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** every `addon.GetAchievementInfo` caller (e.g. `Filters.lua:299`, `Globals.lua:73,148,251`, `Settings/Migrations.lua:391`, `Options/General.lua:220`)
- **Flags:** none
- **Notes:** The text is English only (not localized). Placeholder achievements are hidden by filter rule 13 unless both `advanced.placeholdersFilter` and `ShowPlaceholders` are on (ROOT-092).

### ROOT-016 Slash command /kafmapverify
- **Category:** EXTERNAL
- **Location:** `Globals.lua:136-139`
- **Clients:** Retail, Classic (Map Verifier is in both GUI file lists: `Gui/FilesModern.xml:17`, `Gui/FilesClassic.xml:16`)
- **Shape:** `SLASH_KAFMV1 = "/kafmapverify"`; handler opens `addon.Gui.MapVerifier.Open()`
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `Globals.lua:136-137`
- **Readers:** the game's chat parser
- **Flags:** none
- **Notes:** Not gated by debug mode (unlike `/kafwhere`).

### ROOT-017 Slash command /kafait
- **Category:** EXTERNAL
- **Location:** `Globals.lua:141-153`
- **Clients:** Retail, Classic
- **Shape:** `SLASH_KAFAIT1 = "/kafait"`; `/kafait <id>` prints the 16 values of `addon.GetAchievementInfo(id)` with their names; a non-number argument prints `"Usage: /kafait <achievementId>"` (English only)
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `Globals.lua:141-142`
- **Readers:** the game's chat parser
- **Flags:** none
- **Notes:** Not gated by debug mode.

### ROOT-018 Slash command /kafwhere
- **Category:** EXTERNAL
- **Location:** `Globals.lua:155-246`
- **Clients:** Retail, Classic
- **Shape:** `SLASH_KAFWHERE1 = "/kafwhere"`; `/kafwhere [label]`. Refuses with `"/kafwhere needs debug mode (Options > General > Debug)"` unless `advanced.debugInfo` (`:193-196`). Builds a record (ROOT-019), appends it to `KrowiAF_DebugTable.Where`, prints a guide-step line (`:Npc(id, "name", map, x, y)` when a target with a non-secret GUID exists, else `map, x, y`) and whether a map pin is allowed.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `Globals.lua:191-192`
- **Readers:** the game's chat parser
- **Flags:** none
- **Notes:** Secret values (12.x) print as `"<secret>"` (`Globals.lua:159-164`). Coordinates are percent rounded to one decimal (`Globals.lua:166-168`).

### ROOT-019 KrowiAF_DebugTable.Where
- **Category:** PERSISTED
- **Location:** `Globals.lua:199-238`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF_DebugTable.Where = {          -- array, appended per /kafwhere, never trimmed
    [n] = {
      Note: string?,                    -- the label after /kafwhere; nil when empty
      Time: string,                     -- "%Y-%m-%d %H:%M:%S"
      Build: string,                    -- GetBuildInfo() 2nd value
      Name: string, Realm: string,      -- the player's; "<secret>" when secret
      Class: string, ClassId: number,
      Faction: string,                  -- UnitFactionGroup("player")
      MapId: number?, MapName: string?, ParentMapId: number?,
      CanSetUserWaypoint: boolean?,
      MapWidthYards: number?, MapHeightYards: number?,
      X: number?, Y: number?,           -- percent, 1 decimal
      Target: { Name: string, NpcId: number? }?,
      AreaPois: { {Id, Name, Description, X, Y, Atlas, LinkedMapId} } | "error: <msg>"   -- (Globals.lua:172-189)
    }
  }
  ```
- **Default:** nil until the first `/kafwhere`; created at `Globals.lua:236-237`
- **Lifetime:** saved (`KrowiAF_DebugTable`, account)
- **Writers:** `/kafwhere` (`Globals.lua:236-238`)
- **Readers:** `Globals.lua:245` (only the count, for the printed message); no other reader in the shipped tree
- **Flags:** LEAK (saved and never read back by the addon; meant for the maintainer's offline tooling) ; UNCLEAR (Hypothesis: read by a `.claude/` guide-data tool, outside the shipped tree)
- **Notes:** Unbounded: every call adds an entry forever. Stores the character name and realm.

### ROOT-020 AchievementMicroButton OnClick replacement
- **Category:** EXTERNAL
- **Location:** `Globals.lua:289-302`
- **Clients:** Retail, Classic
- **Shape:** `AchievementMicroButton:SetScript("OnClick", function() KrowiAF_ToggleAchievementFrame(tab.AddonName, tab.Name) end)` where `tab = KrowiAF_SavedData.Tabs[window.microButtonTab]`, captured when the function runs
- **Default:** installed at PLAYER_LOGIN (`Krowi_AchievementFilter.lua:93`)
- **Lifetime:** session; re-installed when the micro-button tab option changes (`Options/General.lua:348-351`) and after an options-profile switch, copy or reset (`Options/General.lua:564-567`)
- **Writers:** `Globals.lua:299-301`
- **Readers:** the game (micro button click)
- **Flags:** none
- **Notes:** Replaces a Blizzard frame's own script (not a hook). Also first runs `addon.Gui:TabsOrderGetActiveKeys()` (tab cleanup, `Gui/Gui.lua:385-402`) and the out-of-range repair ROOT-M04.

### ROOT-021 addon.Modifiers
- **Category:** STATIC
- **Location:** `Globals.lua:304-317`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [addon.Enum.Modifier.None] = L["None"], [.Alt] = L["Alt"], [.Ctrl] = L["Ctrl"], [.Shift] = L["Shift"],
    [.RightAlt] = L["Right Alt"], [.RightCtrl] = L["Right Ctrl"], [.RightShift] = L["Right Shift"],
    [.LeftAlt] = L["Left Alt"], [.LeftCtrl] = L["Left Ctrl"], [.LeftShift] = L["Left Shift"] }   -- number -> label
  ```
  `addon.IsCustomModifierKeyDown(chosen)` maps each number to the game's key test (`Globals.lua:319-341`); `None` returns nil.
- **Default:** `Globals.lua:306-317` (numbers from `Settings/Enum.lua`, other slice)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** dropdown values `Options/General.lua:368-387`, `Features/PopOut/Options.lua:63-64`, `Features/PopOut/Help.lua:33`; key tests `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:117,129,133,141`, `Features/PopOut/Modifier.lua:8`
- **Flags:** none
- **Notes:** none

### ROOT-022 addon.MonthNames
- **Category:** STATIC
- **Location:** `Globals.lua:343-356`
- **Clients:** Retail, Classic
- **Shape:** array of 12 localized month names, index 1 = January
- **Default:** `Globals.lua:343-356`
- **Lifetime:** static
- **Writers:** not found (Tests swap it, `Tests/Events.lua:492,509`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:360,363`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:289`
- **Flags:** none
- **Notes:** none

### ROOT-023 addon.WeekdayNames
- **Category:** STATIC
- **Location:** `Globals.lua:358-366`
- **Clients:** Retail, Classic
- **Shape:** array of 7 localized weekday names, index 1 = Sunday (matching `date("*t").wday`)
- **Default:** `Globals.lua:358-366`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Features/EventReminders/AlertSystem.lua:366,369`
- **Flags:** none
- **Notes:** none

### ROOT-024 Slots owned / listOf
- **Category:** RUNTIME
- **Location:** `Slots.lua:12-30`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  owned  = { [featureName: string] = { entry, ... } }   -- entries a feature added while it was Starting
  listOf = { [entry] = list }                         -- the slot list an owned entry went into, for Drop
  ```
  Every entry gets `entry.Owner = addon.Features.Starting` (nil for core entries added at file load, `Slots.lua:16`).
- **Default:** empty
- **Lifetime:** session
- **Writers:** `Add` (`Slots.lua:15-25`), `slots.Drop` (`Slots.lua:36-53`, called from `Features.lua:375`)
- **Readers:** `slots.Owned` (`Slots.lua:28-30`, used by the features suite)
- **Flags:** none
- **Notes:** Every `Add` re-sorts the whole list by `Order` (missing Order = 0) with `table.sort`, which is not stable (`Slots.lua:23`).

### ROOT-025 Slots protected-call scratch variables
- **Category:** RUNTIME
- **Location:** `Slots.lua:59-70`
- **Clients:** Retail, Classic
- **Shape:** file-level `callFn, callA, callB, callC, callResult`, set before an `xpcall` and cleared after, so a call allocates nothing
- **Default:** nil
- **Lifetime:** session (nil between calls)
- **Writers:** `ProtectedCall` (`Slots.lua:64-70`)
- **Readers:** `RunCall` (`Slots.lua:60-62`)
- **Flags:** none
- **Notes:** An entry that raises is reported through `CallErrorHandler` every time and stays in its slot.

### ROOT-026 Slots.AchievementData (dataFields)
- **Category:** RUNTIME
- **Location:** `Slots.lua:72-88`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  dataFields = { [field: string] = { Field = field, Handler = function(achievementId, value), Owner = featureName } }
  ```
- **Default:** empty
- **Lifetime:** session; filled at ADDON_LOADED by `Features.StartAll` (`Features.lua:338-340`)
- **Writers:** `slots.AchievementData.AddField` (`Slots.lua:78-81`), `slots.Drop` (`Slots.lua:45-47`)
- **Readers:** `slots.AchievementData.Handle` (`Slots.lua:83-88`) from `KrowiAF.AddAchievementData` (`Api/AchievementDataApi.lua:70-74`)
- **Flags:** none
- **Notes:** Only RewardPreview adds fields (`Features/RewardPreview/Api.lua:73`). With the feature off the builder's `HousingDecorId`, `MountId`, `PetSpeciesId`, `CreatureDisplayId` values are dropped silently. Handler errors are not protected here.

### ROOT-027 Slots.RowIcons
- **Category:** RUNTIME
- **Location:** `Slots.lua:90-104`
- **Clients:** Retail, Classic
- **Shape:** `{ Entries = { {Order, Set = function(row, achievement, getIcon), Owner} } }`
- **Default:** `{Entries = {}}`
- **Lifetime:** session
- **Writers:** `slots.RowIcons.Add` from `Features/RewardPreview/RewardPreview.lua:14` (Order 1000)
- **Readers:** `slots.RowIcons.Set` from `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:231`
- **Flags:** none
- **Notes:** none

### ROOT-028 Slots.RowParts
- **Category:** RUNTIME
- **Location:** `Slots.lua:106-118`
- **Clients:** Retail, Classic
- **Shape:** `{ Entries = { {Order, OnLoad = function(row), Owner} } }`
- **Default:** `{Entries = {}}`
- **Lifetime:** session
- **Writers:** `Features/RightClickMenu/RightClickMenu.lua:20` (Order 10)
- **Readers:** `slots.RowParts.Load` from `Gui/WindowFrames/AchievementButton/AchievementButton.lua:54,64`
- **Flags:** none
- **Notes:** none

### ROOT-029 Slots.RowModifiers
- **Category:** RUNTIME
- **Location:** `Slots.lua:120-136`
- **Clients:** Retail, Classic
- **Shape:** `{ Entries = { {Order, Handle = function(row) -> boolean, Owner} } }`; the first entry that returns true ends the walk
- **Default:** `{Entries = {}}`
- **Lifetime:** session
- **Writers:** `Features/PopOut/PopOut.lua:14`
- **Readers:** `slots.RowModifiers.Handle` from `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:150`
- **Flags:** none
- **Notes:** none

### ROOT-030 Slots.DataManagerTabs
- **Category:** RUNTIME
- **Location:** `Slots.lua:138-146`
- **Clients:** Retail, Classic
- **Shape:** `{ Entries = { {Order, Name, GetText = function() -> string, Owner} } }`
- **Default:** `{Entries = {}}`
- **Lifetime:** session
- **Writers:** `Features/EventReminders/EventReminders.lua:64`
- **Readers:** `Features/DataManager/Options.lua:183`
- **Flags:** none
- **Notes:** none

### ROOT-031 Slots.IconClicks
- **Category:** RUNTIME
- **Location:** `Slots.lua:148-171`
- **Clients:** Retail, Classic
- **Shape:** `{ Entries = { {Order, Modifier = "Shift"|"Ctrl"|"Alt", Label: string, Run = function(), Owner} } }`
- **Default:** `{Entries = {}}`
- **Lifetime:** session
- **Writers:** `Features/EventReminders/EventReminders.lua:68` (Shift + left click opens the event timeline)
- **Readers:** `slots.IconClicks.Find` (`Slots.lua:164-171`) from `Icon.lua:15`; the tooltip lines `Icon.lua:8-10`
- **Flags:** none
- **Notes:** The modifier names are fixed strings, not the `addon.Enum.Modifier` numbers the other modifier settings use.

### ROOT-032 modifierHeld
- **Category:** STATIC
- **Location:** `Slots.lua:157-161`
- **Clients:** Retail, Classic
- **Shape:** `{ Shift = IsShiftKeyDown, Ctrl = IsControlKeyDown, Alt = IsAltKeyDown }` (wrapped in closures)
- **Default:** `Slots.lua:157-161`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `slots.IconClicks.Find` (`Slots.lua:166`)
- **Flags:** none
- **Notes:** none

### ROOT-033 Slots.AchievementMenu
- **Category:** RUNTIME
- **Location:** `Slots.lua:173-195`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    Entries = { {Order, CheckAdd = function(achievement), Add = function(menu, achievement, menuBuilder, caller), Owner, ...} },
    Opener  = function(caller, achievement)?     -- set by the host feature (right-click menu)
  }
  ```
- **Default:** `{Entries = {}}`, Opener nil
- **Lifetime:** session
- **Writers:** `Add` from `Gui/Guide/MenuEntry.lua:7`, `Gui/PetBattleLinks/MenuEntry.lua:7` (core, at file load, no owner), `Features/PopOut/PopOut.lua:13`, `Features/RewardPreview/RewardPreview.lua:15`; `SetOpener` from `Features/RightClickMenu/RightClickMenu.lua:21`; cleared by `slots.Drop` (`Slots.lua:48-50`)
- **Readers:** `Features/RightClickMenu/AchievementMenu.lua:49`; `Open` from `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:167`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:21`, `Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua:46`, `Features/PopOut/AchievementPopoutMixin.lua:89`, `Features/RightClickMenu/RowButton.lua:41`
- **Flags:** none
- **Notes:** `SetOpener` also adds a dummy owned entry `{Opener = open}` to a throwaway list (`Slots.lua:186`) only so Drop can clear the opener. `Open` does nothing for a nil achievement (guild achievements, statistics) or when no host started.

### ROOT-034 addon.Diagnostics.DebugEnabled / TraceEnabled
- **Category:** RUNTIME
- **Location:** `Diagnostics.lua:6-7,32-44`
- **Clients:** Retail, Classic
- **Shape:** two fields, nil at file load, set at ADDON_LOADED to functions returning `advanced.debugInfo` / `advanced.traceInfo` (read live on every call)
- **Default:** nil (`Diagnostics.lua:6-7`) until `diagnostics.Load` (`Krowi_AchievementFilter.lua:25`)
- **Lifetime:** session
- **Writers:** `Diagnostics.lua:33-38`
- **Readers:** `Debug`, `DebugTable`, `Trace`, `Print` (`Diagnostics.lua:9-30,46-50`); `Krowi_AchievementFilter.lua:86`; `Globals.lua:193`; many others
- **Flags:** none
- **Notes:** Any `Debug`/`Trace` call before `diagnostics.Load` errors (calling nil). `diagnostics.Load` also prints, in debug mode, every line of `addon.Settings.Migrations.Log` (`Diagnostics.lua:41-43`).

### ROOT-035 Taint probe limits
- **Category:** STATIC
- **Location:** `TaintDiagnostics.lua:16-19,27`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  SWEEP_INTERVAL = 0.5     -- seconds between sweeps
  MAX_DETECTIONS = 30      -- per session
  MAX_ERRORS     = 15      -- distinct error messages per session
  MAX_SESSIONS   = 5       -- sessions kept in KrowiAF_DebugTable.TaintDiagnostics.Sessions
  globalWatch    = {"GameTooltip", "UIWidgetManager"}   -- globals checked with issecurevariable
  ```
  `taintProbe.SweepsPerMinute = 60 / SWEEP_INTERVAL` (`TaintDiagnostics.lua:199`).
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `TaintDiagnostics.lua:50,84,118,171,178`; `Tests/Memory.lua:282,412` (SweepsPerMinute)
- **Flags:** none
- **Notes:** Built for issue #300 (GameTooltip widget-container secret-number taint).

### ROOT-036 KrowiAF_DebugTable.TaintDiagnostics.Sessions
- **Category:** PERSISTED
- **Location:** `TaintDiagnostics.lua:153-174`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF_DebugTable.TaintDiagnostics = {
    Sessions = {                         -- oldest first, at most 5
      [n] = {
        StartedAt: string,               -- "%Y-%m-%d %H:%M:%S"
        Client: string,                  -- "<version>.<build>"
        Character: string,               -- "<name>-<realm>"
        Addons: { "<name> (<version>)" },  -- every loaded addon
        Baseline:   { {Target, Key, TaintedBy} },            -- already insecure at the first sweep
        Detections: { {WallClock, Zone, WorldMapShown, AchievementFrameShown, TooltipOwner, Target, Key, TaintedBy} },  -- max 30
        Errors:     { {WallClock, Zone, WorldMapShown, AchievementFrameShown, TooltipOwner, Message, Stack, Count} }       -- max 15, messages containing "secret" or "tainted"
      }
    }
  }
  ```
- **Default:** nil; created on the first session with the probe on (`TaintDiagnostics.lua:154-157`)
- **Lifetime:** saved (`KrowiAF_DebugTable`, account)
- **Writers:** `StartSession` (`TaintDiagnostics.lua:153-174`), `Report` (`:38-59`), `RecordError` (`:102-128`), all appending into the live session table
- **Readers:** `taintProbe.HasData` (`TaintDiagnostics.lua:204-207`), the export window `Options/General.lua:207-212`
- **Flags:** none
- **Notes:** On by default (`advanced.taintDiagnostics` default true, `Settings/Declarations.lua:29`), so every player saves the character name, realm and full loaded-addon list of their last 5 sessions. `Count` of a repeated error keeps rising after the cap is reached only for errors already recorded.

### ROOT-037 Taint probe session state
- **Category:** RUNTIME
- **Location:** `TaintDiagnostics.lua:21-25`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  session        = the current Sessions[n] record (ROOT-036); before StartSession a throwaway {Baseline, Detections, Errors}
  sweepElapsed   = number, seconds since the last sweep
  knownInsecure  = { _G = {}, GameTooltip = {}, ["GameTooltip.widgetContainer"] = {} }  -- [label][key] = true once reported
  pendingKeys, pendingSources = {}, {}   -- reused buffers of one sweep's finds
  seenErrors     = { [first line of message] = error entry }
  baselineDone   = boolean               -- false until the first sweep at load finished
  ```
- **Default:** `TaintDiagnostics.lua:21-25`
- **Lifetime:** session
- **Writers:** `Report`, `SweepTable`, `RecordError`, `StartSession`, `OnUpdate`, `taintProbe.Load` (`TaintDiagnostics.lua:38-196`)
- **Readers:** same functions
- **Flags:** none
- **Notes:** A key reported once is never reported again in the session.

### ROOT-038 Taint probe error handler chain
- **Category:** EXTERNAL
- **Location:** `TaintDiagnostics.lua:130-138`
- **Clients:** Retail, Classic
- **Shape:** `seterrorhandler` wraps the previous handler: every error of every addon passes `RecordError` (under `pcall`) first, then the previous handler
- **Default:** installed at ADDON_LOADED when `advanced.taintDiagnostics` is on (`TaintDiagnostics.lua:184-192`)
- **Lifetime:** session (never removed)
- **Writers:** `InstallErrorHandler` (`TaintDiagnostics.lua:130-138`)
- **Readers:** the game's error path
- **Flags:** none
- **Notes:** Whatever handler was set before ADDON_LOADED is kept and called after `RecordError`.

### ROOT-039 Taint probe OnUpdate frame
- **Category:** RUNTIME
- **Location:** `TaintDiagnostics.lua:176-196`
- **Clients:** Retail, Classic
- **Shape:** an anonymous `Frame` with an `OnUpdate` script that runs `Sweep` (`TaintDiagnostics.lua:83-100`) every 0.5 s for the whole session: `issecurevariable` on the two watched globals, then a walk of `GameTooltip` and `GameTooltip.widgetContainer` keys
- **Default:** created only when `advanced.taintDiagnostics` is on at ADDON_LOADED
- **Lifetime:** session (turning the setting off later does not stop it)
- **Writers:** `taintProbe.Load` (`TaintDiagnostics.lua:194-195`)
- **Readers:** the game
- **Flags:** none
- **Notes:** Allocates nothing on a sweep that finds nothing new (`TaintDiagnostics.lua:61-64`).

### ROOT-040 Feature registry records and order
- **Category:** RUNTIME
- **Location:** `Features.lua:41,46-53,78-92`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  records = { [name] = record }   -- also made by AddOptions/AddHelp/AddDataFields/AddBinding before Register
  order   = { record, ... }       -- registration order
  optionsOrder = { record, ... }  -- the records that called AddOptions, in call order (Features.lua:130,139), built by BuildOptions
  record  = {
    Name: string, Title: string, Switch: string?,     -- Switch = settings key of the on/off toggle; nil = always on
    Start: function?, OnNotStarted: function?, AfterDataLoad: function?, AfterAchievementUI: function?,
    Registered: true,
    Options: {Rows, Defaults, Section, Sections, Beside, Into, Late}?,   -- AddOptions (Features.lua:133-140)
    Help: { {Id, Title, Blocks, Scene} }?,                                -- AddHelp (Features.lua:278-286)
    DataFields: { [field] = handler }?                                    -- AddDataFields (Features.lua:288-290)
  }
  ```
  Registered features: DataManager (no switch, `Features/DataManager/DataManager.lua:23-27`), EventReminders (`Features/EventReminders/EventReminders.lua:90-96`), PopOut (`Features/PopOut/PopOut.lua:23-29`), RewardPreview (`Features/RewardPreview/RewardPreview.lua:18-24`), RightClickMenu (`Features/RightClickMenu/RightClickMenu.lua:26-31`). Load order of `Features/Files.xml` decides registration order.
- **Default:** empty
- **Lifetime:** session (built while the feature files load)
- **Writers:** `features.Register`, `AddOptions`, `AddHelp`, `AddDataFields` (`Features.lua:78-92,133-140,278-290`)
- **Readers:** `StartAll`, `BuildOptions`, `DataLoaded`, `AchievementUILoaded`, `List`, `GetSwitch`, `SetSwitch` (`Features.lua:248-467`)
- **Flags:** none
- **Notes:** A record made by a part but never registered is reported at StartAll (`Features.lua:359-363`).

### ROOT-041 Feature started / failed
- **Category:** RUNTIME
- **Location:** `Features.lua:42-43,352-384`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  started = { [name] = true | false }   -- true: started; false: its switch read or Start raised
  failed  = { [name] = true }           -- switch on and the start raised
  ```
- **Default:** empty
- **Lifetime:** session; set once at ADDON_LOADED (`Krowi_AchievementFilter.lua:37`)
- **Writers:** `features.StartAll` (`Features.lua:364-379`)
- **Readers:** `features.IsStarted` (`Features.lua:382-384`), `KrowiAF_RunBinding` (`:273`), `WireHelp` (`:298-300`), `DataLoaded` (`:397`), `AchievementUILoaded` (`:423`)
- **Flags:** none
- **Notes:** A failed feature loses its slot entries (`Slots.Drop`), but frames and hooks it made before the error stay. The switch's value is read once; changing it takes effect after a reload.

### ROOT-042 Feature registry run-once latches
- **Category:** RUNTIME
- **Location:** `Features.lua:44,130,389,415`
- **Clients:** Retail, Classic
- **Shape:** four booleans: `hasStarted` (StartAll ran, `:353-356`), `optionsBuilt` (BuildOptions ran, `:249-252`), `dataLoaded` (DataLoaded ran, `:392-395`), `achievementUILoaded` (AchievementUILoaded ran, `:418-421`)
- **Default:** false
- **Lifetime:** session
- **Writers:** the four functions named above
- **Readers:** the same functions; `features.HasStarted` (`:439-441`), `DataHasLoaded` (`:403-405`), `AchievementUIHasLoaded` (`:429-431`); `AddOptions` asserts not built (`:137`)
- **Flags:** none
- **Notes:** `DataLoaded` runs from `addon.LoadState.ContinueOnSpecialCategoriesLoaded` (`Features.lua:358`).

### ROOT-043 ranAfterDataLoad / ranAfterAchievementUI
- **Category:** RUNTIME
- **Location:** `Features.lua:389,398,415,424`
- **Clients:** Retail, Classic
- **Shape:** `{ [featureName] = boolean }`, the `xpcall` result of each started feature's hook
- **Default:** empty
- **Lifetime:** session
- **Writers:** `Features.lua:398,424`
- **Readers:** `features.RanAfterDataLoad` (`:408-410`), `features.RanAfterAchievementUI` (`:434-436`), for the features suite only
- **Flags:** none
- **Notes:** none

### ROOT-044 features.Starting and the start scratch
- **Category:** RUNTIME
- **Location:** `Features.lua:323-342,365-378`
- **Clients:** Retail, Classic
- **Shape:** `features.Starting` = the name of the feature whose Start runs now (read by `Slots.lua:16` to set `Owner`); file-level `startRecord`, `startOn` hold the record and its switch value for the `xpcall`
- **Default:** nil
- **Lifetime:** session (non-nil only during StartAll)
- **Writers:** `Features.lua:334,365,367,378`
- **Readers:** `Slots.lua:16`, `StartCurrent` (`Features.lua:325-342`), `WireCurrentHelp` (`:345-347`), `StartAll` (`:372`)
- **Flags:** none
- **Notes:** none

### ROOT-045 Feature key bindings and KrowiAF_RunBinding
- **Category:** EXTERNAL
- **Location:** `Features.lua:131,256-276`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  bindings = { [command: string] = { Feature = name, Name = string, Run = function() } }
  ```
  `BuildOptions` writes `_G["BINDING_NAME_" .. command] = Name` for each (`Features.lua:257-259`), on or off. Global `KrowiAF_RunBinding(command)` runs `Run` only while the feature is started (`:271-276`).
- **Default:** empty; one entry: `KrowiAF_TOGGLE_EVENT_TIMELINE` from `Features/EventReminders/Options.lua:900-904`
- **Lifetime:** session
- **Writers:** `features.AddBinding` (`Features.lua:262-268`)
- **Readers:** `Bindings.xml:24`, `BuildOptions` (`Features.lua:257`)
- **Flags:** none
- **Notes:** With the feature off the key does nothing, silently.

### ROOT-046 Features options page
- **Category:** UI
- **Location:** `Features.lua:94-101,153-260`
- **Clients:** Retail, Classic
- **Shape:** `addon.Options.OptionsTable.args.Features = {type = "group", name = "Features", args = {}}`, registered as `KrowiAF_Features` (`:96-101`). Per feature `args[name] = {type = "group", name = Title, args = {Enabled = toggle (order 1, only with a Switch), Settings = inline group (order 2, greyed while off), <Beside rows>}}` (`:159-179`). `Into` rows go into core groups at an order after the group's last row (`:184-221`), a paired `With` button at `Order + 0.5` (`:204-220`). Sections are inserted into `addon.Options.Window.Map` navigation groups by Order (`:105-123,222-243`).
- **Default:** built once at ADDON_LOADED (`Krowi_AchievementFilter.lua:30`)
- **Lifetime:** session
- **Writers:** `BuildFeatureOptions` (`Features.lua:153-244`), `AddSection` (`:105-123`)
- **Readers:** the options window (`Options/Window/Map.lua`, other slice)
- **Flags:** none
- **Notes:** The group name "Features" is not localized (`Features.lua:96`). The switch row's description says a reload is required (`:170`).

### ROOT-047 Feature help pages wiring
- **Category:** UI
- **Location:** `Features.lua:278-318`
- **Clients:** Retail, Classic
- **Shape:** `addon.Options.Window.Help[Id] = {Title, Blocks, CanShowMe?, ShowMe?}`; `addon.Options.Window.HelpScenes[Id] = Scene` for started features. A feature that is off gets a text block on top ("Feature Off Help" on its first page, "Feature Off Help Other Section" on later ones); a failed one "Feature Failed Help".
- **Default:** built at AddHelp (file load) and wired at StartAll
- **Lifetime:** session
- **Writers:** `features.AddHelp` (`Features.lua:285`), `WireHelp` (`:294-318`)
- **Readers:** the options window's help (other slice)
- **Flags:** none
- **Notes:** none

### ROOT-048 eventReminders.enabled
- **Category:** SETTING
- **Location:** declared by `features.Register` at `Features.lua:88-90`; key from `Features/EventReminders/EventReminders.lua:93`
- **Clients:** Retail, Classic (registration has no client gate in this slice; the feature's own files decide what runs)
- **Shape:** boolean; `{Type = "boolean", Default = true}`, Scope profile, System options
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** the Enable row `Features.lua:167-173`; `features.SetSwitch` (`:462-467`, test matrix)
- **Readers:** `IsOn` (`Features.lua:74-76`) at StartAll and in the greyed-out rows
- **Flags:** none
- **Notes:** Takes effect after a reload. The Features slice may list this switch too.
- **See also:** ER-069

### ROOT-049 popOut.enabled
- **Category:** SETTING
- **Location:** `Features.lua:88-90`; key from `Features/PopOut/PopOut.lua:26`
- **Clients:** Retail, Classic
- **Shape:** boolean, as ROOT-048
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** `Features.lua:172`; `features.SetSwitch` (`:465`)
- **Readers:** `IsOn` (`Features.lua:74-76`)
- **Flags:** none
- **Notes:** Takes effect after a reload. The Features slice may list it too.
- **See also:** FEAT-054

### ROOT-050 rewardPreview.enabled
- **Category:** SETTING
- **Location:** `Features.lua:88-90`; key from `Features/RewardPreview/RewardPreview.lua:21`
- **Clients:** Retail, Classic
- **Shape:** boolean, as ROOT-048
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** `Features.lua:172`; `features.SetSwitch` (`:465`)
- **Readers:** `IsOn` (`Features.lua:74-76`)
- **Flags:** none
- **Notes:** While off, the builder's reward preview ids are dropped (ROOT-026). Takes effect after a reload. The Features slice may list it too.
- **See also:** FEAT-073

### ROOT-051 rightClickMenu.enabled
- **Category:** SETTING
- **Location:** `Features.lua:88-90`; key from `Features/RightClickMenu/RightClickMenu.lua:29`
- **Clients:** Retail, Classic
- **Shape:** boolean, as ROOT-048
- **Default:** true (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** `Features.lua:172`; `features.SetSwitch` (`:465`)
- **Readers:** `IsOn` (`Features.lua:74-76`)
- **Flags:** none
- **Notes:** While off, `Slots.AchievementMenu.Open` does nothing (no opener). Takes effect after a reload. The Features slice may list it too.
- **See also:** FEAT-098

### ROOT-052 Minimap icon / LibDataBroker launcher
- **Category:** EXTERNAL
- **Location:** `Icon.lua:1-26` (click and tooltip content); object built in `Libs/Krowi_Util/Icon.lua:39-55`
- **Clients:** Retail, Classic
- **Shape:** LDB data object `"Krowi_AchievementFilterLDB"` (`Libs/Krowi_Util/Icon.lua:22,40-46`): `type = "launcher"`, `label = Title`, `icon = IconTexture`, `OnClick`, `OnTooltipShow`. Registered with LibDBIcon on the live `minimap.icon` table (`:54`). Tooltip: Title and build version, a blank line, then `Left click <Icon Left click>`, one line per IconClicks entry (`<modifier> + Left click <label>`), `Right click <Icon Right click>` (`Icon.lua:6-12`). Left click: held modifier entry's `Run`, else toggle the micro-button tab (`Icon.lua:14-22`); right click: `addon.Options:Open()` (`Icon.lua:24-26`).
- **Default:** icon hidden (`minimap.showIcon` default false, `Settings/Declarations.lua:58`)
- **Lifetime:** session object; position and hide saved in `minimap.icon` (`Settings/Declarations.lua:126`)
- **Writers:** `addon.Icon:Load` at ADDON_LOADED (`Krowi_AchievementFilter.lua:48`)
- **Readers:** LibDBIcon, any LDB display addon
- **Flags:** none
- **Notes:** The modifier label uses `addon.L[entry.Modifier]` (`Icon.lua:9`), the raw strings "Shift"/"Ctrl"/"Alt" as locale keys. `OnLeftClick` errors when `window.microButtonTab` indexes a missing tab (`Icon.lua:20-21`).

### ROOT-053 Browsing history records
- **Category:** RUNTIME
- **Location:** `BrowsingHistory.lua:5-7,16-48`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  records = { [n] = { CategoryId: number, AchievementId: number } }   -- in visit order
  ```
- **Default:** empty at file load
- **Lifetime:** session only (deliberately not saved: category ids shift between releases, `BrowsingHistory.lua:5-6`)
- **Writers:** `browsingHistory:Add` (`BrowsingHistory.lua:16-48`), called when an achievement is selected (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:71`)
- **Readers:** `GetCurrentRecord`, `GetAllRecords`, `GetMaxIndex`, `GetMinIndex` (`BrowsingHistory.lua:50-77`), used by `Gui/BrowsingHistory/BrowsingHistory.lua:16-58,123-131`
- **Flags:** none
- **Notes:** Unbounded within a session. Adding while back in history drops the forward records (`BrowsingHistory.lua:39-43`). A category with flexible data (special categories) is replaced by the achievement's own category (`:30-32`). Consecutive duplicates are skipped by comparing the incoming category id with the last record's (`:26`), but the record stores the replaced id (`:30-35`), so selecting the same achievement twice in a special category adds it twice.

### ROOT-054 Browsing history cursor and lock
- **Category:** RUNTIME
- **Location:** `BrowsingHistory.lua:12,15-24,58-73`
- **Clients:** Retail, Classic
- **Shape:** `browsingHistory.Index` (number, current position; `#records` after Load), `lastAddedRecord` (the last record table), `lock` (boolean: the next `Add` is skipped once, set by `GetCurrentRecord`, cleared by `Add` or `Unlock`)
- **Default:** Index = `#records` = 0 at `browsingHistory:Load` (`BrowsingHistory.lua:12`); others nil
- **Lifetime:** session
- **Writers:** `Load`, `Add`, `SetIndexOffset`, `GetCurrentRecord`, `Unlock` (`BrowsingHistory.lua:9-73`)
- **Readers:** `GetCurrentIndex` (`:58-60`), `Add` (`:17,26,39`)
- **Flags:** none
- **Notes:** `SetIndexOffset` does not clamp (`BrowsingHistory.lua:62-64`); the buttons are disabled at the ends instead (`Gui/BrowsingHistory/BrowsingHistory.lua:123-131`). Pressing the history key binding is a button `:Click()`, which on a disabled button does nothing.

### ROOT-055 Achievement object
- **Category:** RUNTIME
- **Location:** `Objects/Achievement.lua:1-357`
- **Clients:** Retail, Classic
- **Shape:** one instance per registered achievement, in `addon.Data.Achievements[id]` (created at `Api/AchievementDataApi.lua:39`):
  ```
  {
    Id: number,                          -- 0 when nil passed
    BuildVersion: BuildVersion?,         -- the patch it was added in (ROOT-060); SetInUse() called on it
    Faction: KrowiAF.Enum.Faction?,      -- nil = both factions
    OtherFactionAchievementId: number?,
    RewardType: { KrowiAF.Enum.RewardType }?,   -- list, from the builder
    IsPvP: boolean?, IsRealmFirst: boolean?,
    TemporaryObtainable: { record }?,    -- ROOT-056
    Category: Category?,                 -- first category added (AddCategory, :94-101)
    MoreCategories: { Category }?,       -- further categories
    WatchListCategories: { Category }?, ExcludedCategories: { Category }?,
    NextAchievements: { [id] = Achievement }?, NumNextAchievements: number?,   -- AddNext (:167-174), from Data/Data.lua:287
    PreviousAchievements: { [id] = Achievement }?,   -- AddPrevious (:159-165); never filled, see Flags
    RequiredForIds: { number }?,         -- lazy cache, GetRequiredForIds (:51-66)
    PartOfAChainIDs: { number }?,        -- lazy cache, GetPartOfAChainIDs (:68-92); never called, see Flags
    IsExcluded: true?,                   -- Exclude/Include (:137-149)
    GetCustomCriteria: function(index?)?, -- SetCustomCriteria (:329-357)
    Guide: { step }?,                    -- KrowiAF.AddGuideData (Api/GuideDataApi.lua:12)
    TransmogSetIds: { number }?,         -- Api/TransmogSetDataApi.lua:10
    -- written by other slices: IsTracking (Data/AchievementCache.lua:14), DoesNotExist (:94), IsTracked (:253),
    -- IsWatched (Data/SavedData/AchievementData.lua:231,241), AlwaysVisible (Api/API.lua:23,57),
    -- IsCompleted, IsAccountWide (Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:463,475,484,539),
    -- Name (Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:129)
  }
  ```
- **Default:** `Objects/Achievement.lua:8-21`
- **Lifetime:** rebuilt at PLAYER_LOGIN data load (`addon.Data:LoadOnPlayerLogin`, other slice)
- **Writers:** `achievement:New` (`Objects/Achievement.lua:8-21`) via `Api/AchievementDataApi.lua:39`; the methods listed above; `Api/GuideDataApi.lua:12`; `Api/TransmogSetDataApi.lua:10`; `Api/CustomCriteriaApi.lua:11`
- **Readers:** filters (`Filters.lua:172-313`), the GUI, tooltips, features (e.g. `Features/RightClickMenu/OtherFaction.lua:6`, `Gui/AchievementTooltip/PartOfAChain.lua:27`, `Features/RightClickMenu/RequiredFor.lua:7`)
- **Flags:** UNCLEAR (`GetPartOfAChainIDs` has no caller in the shipped tree, and `AddPrevious` is reached only through `AddNext(ach, true)` which nothing calls with `addBack`, so `PartOfAChainIDs` and `PreviousAchievements` are never filled; Hypothesis: leftovers of an older right-click menu) ; DUPLICATE (`IsExcluded` mirrors `KrowiAF_SavedData.ExcludedAchievements[id]`, ROOT-061)
- **Notes:** `RequiredForIds` is cached only after the first finished cache walk; before that a shared empty table is returned (ROOT-059). `GetPartOfAChainIDs` hard-codes ids 15077 and 15078 to return an empty chain (issue #49, `Objects/Achievement.lua:73-75`). `GetObtainableState` defers to `addon.Data.TemporaryObtainable` (`:176-178`). `GetCustomCriteria` calls `KrowiAF_origGetAchievementNumCriteria` when the data gives no `NumCriteria` (`:331`), and fakes a criterion line with flags `0x00000001`, assetId 0, criteriaId 0, eligible true and quantityString `"<q> / <req>"` (`:341-354`).

### ROOT-056 Achievement TemporaryObtainable records
- **Category:** RUNTIME
- **Location:** `Objects/Achievement.lua:214-327`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  achievement.TemporaryObtainable = {
    [n] = {
      Start = { Inclusion: "From"|"After"|"Never"|"Once"|nil, Function: string, Value: any, Implicit: true? }?,
      End   = { Inclusion: "Until"|"Before", Function: string, Value: any }?,
      IsNotObtainable: true?,        -- the During form with isObtainable == false
      Weeks: { firstWeek, lastWeek }?   -- from :Weeks() (Api/AchievementDataBuilder.lua:26-36)
    } | {}                           -- an empty record when Obtainable() had no arguments (:271-274)
  }
  ```
  Forms (`Objects/Achievement.lua:268-320`): `Never`/`Once` (start only); During `[function, value]` (Start From and End Until with the same anchor); `[Before|Until, function, value]` from the achievement's own patch (Start `From Version <own id>`, `Implicit = true`); `[inclusion, function, value]` open-ended (End `Until Date {2100,1,1}`); the full six-word form. `Version` values `{major, minor, patch}` become a build version id string (`GetStartValue`, `:184-193`).
- **Default:** nil until data sets it
- **Lifetime:** rebuilt at PLAYER_LOGIN data load
- **Writers:** `SetTemporaryObtainable*` (`Objects/Achievement.lua:214-327`) from `Api/AchievementDataApi.lua:44-49`
- **Readers:** `addon.Data.TemporaryObtainable` (`Data/TemporaryObtainable.lua`, other slice)
- **Flags:** none
- **Notes:** A form that matches nothing records nothing and reports `MalformedObtainable` to `addon.Data.LoadDiagnostics` (`:314-319`). An unknown anchor word is stored anyway and reported (`:197-201`). A Version anchor this client has not reached is reported as `UnscheduledVersion` but still stored (`:185-190`). `SetTemporaryObtainableWeeks` applies to the last record, whichever form made it (`:322-327`).

### ROOT-057 anchorFunctions
- **Category:** STATIC
- **Location:** `Objects/Achievement.lua:195-201`
- **Clients:** Retail, Classic
- **Shape:** `{ ["PvE Season"] = true, ["PvP Season"] = true, Version = true, Event = true, Date = true, Reset = true }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `CheckAnchorFunction` (`Objects/Achievement.lua:197-201`)
- **Flags:** none
- **Notes:** Validation only; the resolution lives in `Data/TemporaryObtainable.lua`.

### ROOT-058 inclusions
- **Category:** STATIC
- **Location:** `Objects/Achievement.lua:203-212`
- **Clients:** Retail, Classic
- **Shape:** `{ Start = { Words = {From, After}, Text = ... }, End = { Words = {Until, Before}, Text = ... } }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `CheckInclusion` (`Objects/Achievement.lua:208-212`)
- **Flags:** none
- **Notes:** none

### ROOT-059 noRequiredForIds
- **Category:** STATIC
- **Location:** `Objects/Achievement.lua:46-47`
- **Clients:** Retail, Classic
- **Shape:** one shared empty table, returned by `GetRequiredForIds` before the first cache walk has finished
- **Default:** `{}`
- **Lifetime:** static
- **Writers:** not found (never written to, by design)
- **Readers:** `Objects/Achievement.lua:57`
- **Flags:** none
- **Notes:** none

### ROOT-060 BuildVersion object
- **Category:** RUNTIME
- **Location:** `Objects/BuildVersion.lua:1-21`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { Id: string ("EEMMPP", e.g. "120107"), Major: number, Minor: number, Patch: number,
    Name: string ("12.1.7"), Description: string? (the patch's localized name), InUse: true? }
  ```
  Stored in `addon.Data.BuildVersions[id]` (`Api/BuildVersionDataApi.lua:74`).
- **Default:** `Objects/BuildVersion.lua:8-17`
- **Lifetime:** rebuilt at load by `KrowiAF.CreateBuildVersions` (`Api/BuildVersionDataApi.lua:60-79`)
- **Writers:** `buildVersion:New`; `SetInUse` from `Objects/Achievement.lua:13`
- **Readers:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:14-15`, `Gui/AchievementTooltip/AddedInVersion.lua:19`, `Data/TemporaryObtainable.lua:300,306`, `Data/SpecialCategories.lua:179`, `Filters.lua:285`
- **Flags:** none
- **Notes:** `InUse` limits the build-version filter menu to patches some achievement was added in.

### ROOT-061 KrowiAF_SavedData.ExcludedAchievements
- **Category:** PERSISTED
- **Location:** `Objects/Achievement.lua:137-149`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF_SavedData.ExcludedAchievements = { [achievementId: number] = true }
  ```
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** `achievement:Exclude` (`Objects/Achievement.lua:145-149`), `achievement:Include` (`:137-143`); cleared to nil `Options/Layout.lua:207,217`, `Data/SpecialCategoryAchievements.lua:248`
- **Readers:** `Data/SpecialCategories.lua:26`, `Data/SpecialCategoryAchievements.lua:244-245`, `Options/Layout.lua:210-211`
- **Flags:** DUPLICATE (of `achievement.IsExcluded`, `Objects/Achievement.lua:138,146`)
- **Notes:** Account-wide: excluding on one character excludes everywhere. The Special-categories slice may also list this variable.
- **See also:** DATA-049

### ROOT-062 Category object
- **Category:** RUNTIME
- **Location:** `Objects/Category.lua:1-251`
- **Clients:** Retail, Classic
- **Shape:** one instance per category, in `addon.Data.Categories[id]` (`Api/CategoryDataApi.lua:27`) and the special categories:
  ```
  {
    Id: number (-1 when nil), Name: string (L["Unknown"] when nil), CanMerge: boolean?,
    Level: number (0 root), NotHidden: boolean|string|nil,   -- a child gets the parent's TabName (:37,46,240)
    Parent: Category?, Children: { Category }?, TabName: string?,
    Achievements: { Achievement }?, MergedAchievements: { Achievement }?, Merged: true?,
    IgnoreFilters: { FactionFilter: true?, CollapsedChainFilter: true? }?,
    Tooltip: string?, AlwaysVisible: boolean?, HasFlexibleData: boolean?,
    CountsDirty: boolean?,                  -- recount at next draw (set on the top-level category)
    NumOfAch, NumOfCompAch, NumOfNotObtAch, NumOfFutureAch: number?, ShowCollapseIcon: boolean?,   -- cached counts (:203-208)
    -- written by other slices: IsSummary, IsWatchList, IsCurrentZone, IsSelectedZone, IsTracking, Excluded
    -- (Data/SpecialCategories.lua:88-137, Data/SpecialCategoryAchievements.lua:47-68), NotCollapsed
    -- (Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:145-187)
  }
  ```
- **Default:** `Objects/Category.lua:8-16`
- **Lifetime:** rebuilt at PLAYER_LOGIN data load; counts rebuilt on draw
- **Writers:** the methods in `Objects/Category.lua`; `Api/CategoryDataApi.lua:5-9,23-35`
- **Readers:** the GUI (categories frame, summary), `Filters:GetFilters` (`Filters.lua:321-360`), `Api/API.lua:72-130`
- **Flags:** none
- **Notes:** `GetAchievementNumbers` (`Objects/Category.lua:147-211`) undoes and redoes merges on every count: a category with CanMerge, a parent and fewer than `categories.mergeSmallThreshold` (default 10) shown achievements moves its achievements into the parent's `MergedAchievements` and counts 0 itself, while `MergeSmallCategories` is on. `GetMergedCategory` (`:226-234`) walks up merged categories.

### ROOT-063 CompareFunc object
- **Category:** RUNTIME
- **Location:** `Objects/CompareFunc.lua:1-74`
- **Clients:** Retail, Classic
- **Shape:** `{ ToLower, NilTo, DoCompare, Property: string, Fallback: {Compare}, Reverse: boolean? }`; type "string" compares lower-cased, "bool" treats nil as false and orders true after false (or reversed), anything else compares with `<`/`>`. Equal values go to `Fallback`, which by default returns false.
- **Default:** `Objects/CompareFunc.lua:41-49,68-74`
- **Lifetime:** session (instances made at file load by consumers)
- **Writers:** `compareFunc:New`; consumers set `Reverse` and chain `Fallback`
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:27-31`, `Gui/AchievementTooltip/MostProgress.lua:67-71`, `Features/DataManager/Characters.lua:26-28`
- **Flags:** none
- **Notes:** Generic sorter for the character lists, not for achievements.

### ROOT-064 Event object
- **Category:** RUNTIME
- **Location:** `Objects/Event.lua:1-28`
- **Clients:** Retail, Classic
- **Shape:** in `addon.Data.Events[eventType][eventId]` (`Api/EventDataApi.lua:38`):
  ```
  { Id: number, LinkedEventIds: { number }?,   -- the other ids of the same row; nil when none
    Category: Category?, Type: KrowiAF.Enum.EventType, Icon: number (0 when nil), Name: string,
    MapId: number?,                              -- false from data becomes nil
    Source: KrowiAF.Enum.EventSource?, Place: { MapId, X, Y }? }
  ```
- **Default:** `Objects/Event.lua:16-28`
- **Lifetime:** rebuilt at data load
- **Writers:** `event:New` via `KrowiAF.AddEventData` (`Api/EventDataApi.lua:23-41`)
- **Readers:** `Data/TemporaryObtainable.lua:179-180`, `Features/EventReminders/Data/EventData.lua:34,57,97,118,158-160,205`, `Features/EventReminders/Data/EventObserver.lua:50,100,177`, `Features/EventReminders/AlertSystem.lua:318`
- **Flags:** none
- **Notes:** Each id of a multi-id row gets its own object but the same Category.

### ROOT-065 SaturationStyle defaults
- **Category:** STATIC
- **Location:** `Objects/SaturationStyle.lua:1-20`
- **Clients:** Retail, Classic
- **Shape:** `{ UseThis = function() -> true, Style = "normal", BordersTexture = "Interface/AchievementFrame/UI-Achievement-Borders", HeaderBackgroundTexture = BordersTexture, HeaderBackgroundCoords = { Saturated = {0, 1, 0.66015625, 0.73828125}, Desaturated = {0, 1, 0.91796875, 0.99609375} }, GetBackdropBorderColor = function() -> ACHIEVEMENT_GOLD_BORDER_COLOR }`
- **Default:** `Objects/SaturationStyle.lua:6-19`
- **Lifetime:** static (instances made at file load)
- **Writers:** `saturationStyle:New`
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:4-57,333,380,394,417`
- **Flags:** none
- **Notes:** Row look per obtainability state and account-wide earn.

### ROOT-066 defaultAchievements
- **Category:** STATIC
- **Location:** `Filters.lua:6-40`
- **Clients:** Retail, Classic
- **Shape:** the default of one achievement-filter set, copied into every scope of ROOT-068:
  ```
  {
    Completion    = { Completed = true, NotCompleted = true, AlwaysShowCompleted = false },
    Obtainability = { PastObtainable = true, CurrentObtainable = true, FutureObtainable = true },
    Faction       = { Neutral = true, Alliance = false, Horde = false },
    HasReward     = { Yes = true, No = true },
    RewardType    = { [KrowiAF.Enum.RewardType.<each>: number] = true },   -- filled at ADDON_LOADED (Filters.lua:54-58)
    Special       = { RealmFirst = false, FeatsOfStrength = true, PvP = true },
    CollapseSeries = true,
    Excluded       = false,
    Tracking       = false,
    SortBy         = { Criteria = L["Default"], ReverseSort = false },     -- localized string, see ROOT-087
    BuildVersion   = { ["EEMMPP": string] = true }                          -- every registered patch, filled at ADDON_LOADED (Api/BuildVersionDataApi.lua:23-33)
  }
  ```
- **Default:** `Filters.lua:6-40`, completed by `filters:InjectDefaults` (`Filters.lua:84-91`)
- **Lifetime:** static after ADDON_LOADED
- **Writers:** `InjectDynamicRewardTypeFilters` (`Filters.lua:54-58`), `KrowiAF.InjectDynamicBuildVersionFilters` (`Api/BuildVersionDataApi.lua:23-33`)
- **Readers:** `InjectAchievementDefaults`, `InjectCategoryDefaults`, `InjectTabDefaults` (`Filters.lua:60-82`)
- **Flags:** none
- **Notes:** Faction defaults hide both factions' own achievements until the faction reset (ROOT-M08) sets the player's faction on.

### ROOT-067 Filter profile-level defaults
- **Category:** STATIC
- **Location:** `Filters.lua:42-51,60-91`
- **Clients:** Retail, Classic
- **Shape:** `defaults.profile`, the declared default of the `filters` object (ROOT-068):
  ```
  {
    MergeSmallCategories = true, EarnedBy = "Account", ShowPlaceholders = false,
    <every key of defaultAchievements>,                  -- the all-tabs set (InjectAchievementDefaults, :60-62)
    CurrentZone = <set>, SelectedZone = <set>, TrackingAchievements = <set>,   -- ONE shared table (:64-73)
    Tabs = { [tabName] = <own copy of the set> }         -- every tab in addon.Tabs at ADDON_LOADED, plugin tabs included (:75-82)
  }
  ```
- **Default:** `Filters.lua:42-48`; filled by `InjectDefaults` (`Krowi_AchievementFilter.lua:34`)
- **Lifetime:** static after ADDON_LOADED
- **Writers:** `Filters.lua:60-91`
- **Readers:** the settings store (`Settings/Store.lua:345,366`: copied into the live object, diffed at save)
- **Flags:** none
- **Notes:** `InjectCategoryDefaults` reuses one `dflts` table: `CurrentZone`, `SelectedZone` and `TrackingAchievements` all point at it, so `TrackingAchievements.Tracking = true` (`Filters.lua:72`) also makes `Tracking` true in the Current Zone and Selected Zone defaults. The live object gets independent copies (`Settings/Store.lua:345`), so only the defaults share.

### ROOT-068 filters (the filter profile object)
- **Category:** SETTING
- **Location:** declared `Filters.lua:49-51`; storage `Settings/Store.lua:11,333-373,540-553`
- **Clients:** Retail, Classic
- **Shape:** one live table per filter profile, holding ROOT-067's schema; the per-option entries ROOT-069 to ROOT-092 describe each key once. Every achievement-filter key (ROOT-069 to ROOT-089) exists in five kinds of scope:
  ```
  <root>                     -- the "all tabs" set: the Watch List while it does not ignore filters, search fallback, and the master that writes through to every tab
  .CurrentZone               -- the Current Zone special category
  .SelectedZone              -- the Selected Zone (world map button) special category
  .TrackingAchievements      -- the Tracking Achievements special category
  .Tabs[tabName]             -- one per tab: Achievements, Expansions, Events, PvP, Specials, plus plugin tabs
  ```
  A change in the root set through the filter menu also writes the same key into every `Tabs[t]` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:77-85`), but not into the three special-category sets. Which set applies: `Filters:GetFilters` (`Filters.lua:321-360`).
- **Default:** ROOT-067
- **Lifetime:** saved (`KrowiAF_Settings.Filters.Profiles[<filter profile>].filters`, filter profile chosen per character in `KrowiAF_Settings.Filters.ProfileOf["<name> - <realm>"]`, default profile "Default"); only values differing from the default are written, at logout (`Settings/Store.lua:361-373,533-536`)
- **Writers:** the filter menu (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:69-86`, writing in place into the live table), `filters:ResetFilters` (`Filters.lua:99-110`), profile copy/reset/delete (`Settings/Store.lua:456-495`)
- **Readers:** `addon.Settings.GetObject("filters")` (`Filters.lua:101,135,147,162,270,318,322`, `Api/API.lua:36`, `Objects/Category.lua:183,228`, and the GUI); per-tab sets are aliased as `addon.Tabs[t].Filters` (`Filters.lua:137,149`)
- **Flags:** LEAK (dead saved data: `Tabs[t]` of a tab no longer registered, and `BuildVersion`/`RewardType` keys no longer registered, are kept and rewritten at every logout but never read; ROOT-M11)
- **Notes:** Older versions kept these in `KrowiAF_Filters` (AceDB); migration 1 moved them (`Settings/Migrations.lua:109-135`). A tab whose addon is uninstalled keeps its saved filter set (no cleanup found).

### ROOT-069 Filter: Completed
- **Category:** SETTING
- **Location:** `Filters.lua:8,174`
- **Clients:** Retail, Classic
- **Shape:** `Completion.Completed: boolean`, in every scope of ROOT-068. Off hides achievements that count as earned under Earned By (rule 1).
- **Default:** true (`Filters.lua:8`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:159`
- **Readers:** `Filters.lua:174`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-052

### ROOT-070 Filter: Not Completed
- **Category:** SETTING
- **Location:** `Filters.lua:9,176`
- **Clients:** Retail, Classic
- **Shape:** `Completion.NotCompleted: boolean`, every scope. Off hides achievements not earned under Earned By (rule 2).
- **Default:** true (`Filters.lua:9`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:160`
- **Readers:** `Filters.lua:176`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-053

### ROOT-071 Filter: Always Show Completed
- **Category:** SETTING
- **Location:** `Filters.lua:10,304-306`
- **Clients:** Retail, Classic
- **Shape:** `Completion.AlwaysShowCompleted: boolean`, every scope. On: an earned achievement is shown whatever the other rules say (verdict 4).
- **Default:** false (`Filters.lua:10`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:185`
- **Readers:** `Filters.lua:304`
- **Flags:** none
- **Notes:** Checked after `Ignore` and `AlwaysVisible`, before the 18 rules.
- **See also:** WIN-067

### ROOT-072 Filter: Past Obtainable
- **Category:** SETTING
- **Location:** `Filters.lua:13,186-192`
- **Clients:** Retail, Classic
- **Shape:** `Obtainability.PastObtainable: boolean`, every scope. Off hides achievements whose obtainable state is "Past" (rule 4).
- **Default:** true (`Filters.lua:13`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:161`
- **Readers:** `Filters.lua:187`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-054

### ROOT-073 Filter: Current Obtainable
- **Category:** SETTING
- **Location:** `Filters.lua:14,178-184`
- **Clients:** Retail, Classic
- **Shape:** `Obtainability.CurrentObtainable: boolean`, every scope. Off hides state "Current" (rule 3).
- **Default:** true (`Filters.lua:14`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:162`
- **Readers:** `Filters.lua:179`
- **Flags:** none
- **Notes:** An achievement with no obtainability data (state nil) is never hidden by rules 3-5.
- **See also:** WIN-055

### ROOT-074 Filter: Future Obtainable
- **Category:** SETTING
- **Location:** `Filters.lua:15,194-200`
- **Clients:** Retail, Classic
- **Shape:** `Obtainability.FutureObtainable: boolean`, every scope. Off hides state "Future" (rule 5).
- **Default:** true (`Filters.lua:15`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:163`
- **Readers:** `Filters.lua:195`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-056

### ROOT-075 Filter: Faction Neutral
- **Category:** SETTING
- **Location:** `Filters.lua:18,226-231`
- **Clients:** Retail, Classic
- **Shape:** `Faction.Neutral: boolean`, every scope. Off hides achievements with no faction (rule 8); skipped in a category with `IgnoreFilters.FactionFilter`.
- **Default:** true (`Filters.lua:18`); reset to true every session when `filtering.resetFactionFilters` (ROOT-M08)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:137-142,170,174`; `Filters.lua:94`
- **Readers:** `Filters.lua:230`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-060

### ROOT-076 Filter: Faction Alliance
- **Category:** SETTING
- **Location:** `Filters.lua:19,232-238`
- **Clients:** Retail, Classic
- **Shape:** `Faction.Alliance: boolean`, every scope. Off hides Alliance-only achievements (rule 9).
- **Default:** false (`Filters.lua:19`); reset to "is the character Alliance" every session when `filtering.resetFactionFilters` (default true)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:137-142,171,174`; `Filters.lua:95`
- **Readers:** `Filters.lua:237`
- **Flags:** none
- **Notes:** With the reset on, a player's own choice here lasts only until the next session's first window load.
- **See also:** WIN-060

### ROOT-077 Filter: Faction Horde
- **Category:** SETTING
- **Location:** `Filters.lua:20,239-245`
- **Clients:** Retail, Classic
- **Shape:** `Faction.Horde: boolean`, every scope. Off hides Horde-only achievements (rule 10).
- **Default:** false (`Filters.lua:20`); reset to "is the character Horde" every session when `filtering.resetFactionFilters`
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:137-142,172,174`; `Filters.lua:96`
- **Readers:** `Filters.lua:244`
- **Flags:** none
- **Notes:** as ROOT-076
- **See also:** WIN-060

### ROOT-078 Filter: Has Reward Yes
- **Category:** SETTING
- **Location:** `Filters.lua:23,201-222`
- **Clients:** Retail, Classic
- **Shape:** `HasReward.Yes: boolean`, every scope. Off hides every achievement whose reward text is not empty (rule 6).
- **Default:** true (`Filters.lua:23`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:42,67`
- **Readers:** `Filters.lua:207`
- **Flags:** none
- **Notes:** "Has a reward" means the game's reward text is not empty, not the addon's RewardType data.
- **See also:** WIN-057

### ROOT-079 Filter: Has Reward No
- **Category:** SETTING
- **Location:** `Filters.lua:24,224`
- **Clients:** Retail, Classic
- **Shape:** `HasReward.No: boolean`, every scope. Off hides achievements with empty reward text (rule 7).
- **Default:** true (`Filters.lua:24`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:43,68`
- **Readers:** `Filters.lua:224`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-057

### ROOT-080 Filter: Reward types
- **Category:** SETTING
- **Location:** `Filters.lua:26,54-58,210-221`
- **Clients:** Retail, Classic
- **Shape:** `RewardType = { [rewardTypeNumber] = boolean }`, keys 1-18 of `KrowiAF.Enum.RewardType` (ROOT-108), every scope. For an achievement with reward text: with RewardType data it is shown when any of its types is checked, else hidden; without data it is hidden when NotCategorized is unchecked (rule 6).
- **Default:** true for every type (`Filters.lua:54-58`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:25,50-57,69-70`
- **Readers:** `Filters.lua:214,221`
- **Flags:** none
- **Notes:** Saved by number: a new reward type is appended to the enum so old saved numbers keep their meaning (`Api/AchievementDataApi.lua:27`). A type added later defaults to on for existing profiles (only differences are saved).
- **See also:** WIN-058

### ROOT-081 Filter: Realm First!
- **Category:** SETTING
- **Location:** `Filters.lua:28,273`
- **Clients:** Retail, Classic
- **Shape:** `Special.RealmFirst: boolean`, every scope. Off hides achievements marked IsRealmFirst (rule 14).
- **Default:** false (`Filters.lua:28`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:177`
- **Readers:** `Filters.lua:273`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-061

### ROOT-082 Filter: Feats of Strength
- **Category:** SETTING
- **Location:** `Filters.lua:29,275`
- **Clients:** Retail, Classic
- **Shape:** `Special.FeatsOfStrength: boolean`, every scope. Off hides achievements worth 0 points that are not realm-first and not tracking (rule 15).
- **Default:** true (`Filters.lua:29`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:178` (label from `addon.GetCategoryInfoTitle(81)`)
- **Readers:** `Filters.lua:275`
- **Flags:** none
- **Notes:** Defined by 0 points, not by Blizzard's Feats of Strength category.
- **See also:** WIN-062

### ROOT-083 Filter: PvP
- **Category:** SETTING
- **Location:** `Filters.lua:30,279`
- **Clients:** Retail, Classic
- **Shape:** `Special.PvP: boolean`, every scope. Off hides achievements marked IsPvP (rule 17).
- **Default:** true (`Filters.lua:30`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:179` (label `addon.GetCategoryInfoTitle(95)`)
- **Readers:** `Filters.lua:279`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-063

### ROOT-084 Filter: Collapse Chain
- **Category:** SETTING
- **Location:** `Filters.lua:32,246-262,362-382`
- **Clients:** Retail, Classic
- **Shape:** `CollapseSeries: boolean`, every scope. On: a chain step whose next step is completed, or whose previous step is not completed, is hidden (rule 11), so a chain shows its last completed step and its first not-completed step. Selecting a hidden chain step jumps to the highest completed step (`GetHighestAchievementWhenCollapseSeries`).
- **Default:** true (`Filters.lua:32`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:180`
- **Readers:** `Filters.lua:248,367`; `Api/API.lua:55`
- **Flags:** none
- **Notes:** Uses the game's `completed`, not Earned By (`Globals.lua:251`, `Filters.lua:255`). Skipped in a category with `IgnoreFilters.CollapsedChainFilter`, and in every count: `addon.GetAchievementNumbers` always passes `ignoreCollapseSeries = true` (`Globals.lua:69`), so category counts include steps the list hides.
- **See also:** WIN-064

### ROOT-085 Filter: Excluded
- **Category:** SETTING
- **Location:** `Filters.lua:33,264`
- **Clients:** Retail, Classic
- **Shape:** `Excluded: boolean`, every scope. Off hides achievements the player excluded (rule 12).
- **Default:** false (`Filters.lua:33`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:184`
- **Readers:** `Filters.lua:264`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-066

### ROOT-086 Filter: Tracking
- **Category:** SETTING
- **Location:** `Filters.lua:34,72,277`
- **Clients:** Retail, Classic
- **Shape:** `Tracking: boolean`, every scope. Off hides "tracking" achievements (rule 16).
- **Default:** false; true in `TrackingAchievements`, and through the shared default table also in `CurrentZone` and `SelectedZone` (ROOT-067)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:181-183` (row shown only when `categories.trackingAchievements.doLoad`)
- **Readers:** `Filters.lua:277`
- **Flags:** UNCLEAR (Hypothesis: Tracking = true in the two zone categories is an accident of the shared default table, `Filters.lua:64-73`)
- **Notes:** none
- **See also:** WIN-065

### ROOT-087 Filter: Sort By
- **Category:** SETTING
- **Location:** `Filters.lua:35-38,473-502`
- **Clients:** Retail, Classic
- **Shape:** `SortBy.Criteria: string`, every scope. Values the menu writes: `'Default'`, `'Name'`, `'Completion'`, `'ID'`, `'Points'`. Sort reads the set `Filters:GetFilters()` gives for the selected category. Name: lower-cased game name; Completion: earned (Earned By) first; ID; Points: progressive points for a chain step (`AchievementButton_GetProgressivePoints`); ties keep the default order. Any other value sorts in default order.
- **Default:** `addon.L["Default"]` (`Filters.lua:36`), which is Blizzard's `CHAT_DEFAULT` string (`Localization/Shared.lua:124`), translated per client
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194-198`
- **Readers:** `Filters.lua:475`; indeterminate marker `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:190`; a radio shows checked when the saved value equals its key (`Libs/Krowi_Menu/Krowi_MenuBuilder.lua:40-43,195`)
- **Flags:** UNCLEAR (Hypothesis: the default was meant to be the key `'Default'`; where `CHAT_DEFAULT` is not the English word "Default", the untouched default sorts as Default but no Sort By radio shows checked)
- **Notes:** Sorting by default order with ReverseSort builds a reversed copy (`Filters.lua:487-494`); the others sort in place.
- **See also:** WIN-068

### ROOT-088 Filter: Reverse Sort
- **Category:** SETTING
- **Location:** `Filters.lua:37,476`
- **Clients:** Retail, Classic
- **Shape:** `SortBy.ReverseSort: boolean`, every scope
- **Default:** false (`Filters.lua:37`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:200`
- **Readers:** `Filters.lua:476`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-068

### ROOT-089 Filter: Build versions
- **Category:** SETTING
- **Location:** `Filters.lua:39,281-286`
- **Clients:** Retail, Classic (each client registers its own patches)
- **Shape:** `BuildVersion = { ["EEMMPP"] = boolean }`, every scope. Off for a patch hides achievements added in it (rule 18); an achievement without a build version is never hidden.
- **Default:** true for every registered patch (`Api/BuildVersionDataApi.lua:23-33`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:95,129,135,165`
- **Readers:** `Filters.lua:285`, `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:72`
- **Flags:** none
- **Notes:** A patch added in a later version defaults to on. An unchecked patch that a later version no longer registers stays saved (ROOT-M11).
- **See also:** WIN-059

### ROOT-090 Filter: Merge Small Categories
- **Category:** SETTING
- **Location:** `Filters.lua:44`
- **Clients:** Retail, Classic
- **Shape:** `MergeSmallCategories: boolean`, root of the filter profile only. On: a category marked CanMerge with fewer shown achievements than `categories.mergeSmallThreshold` (default 10) is folded into its parent.
- **Default:** true (`Filters.lua:44`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:219`
- **Readers:** `Objects/Category.lua:183,228`, `Api/API.lua:36`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:117`
- **Flags:** none
- **Notes:** The threshold is an options setting (`Settings/Declarations.lua:38`), the switch a filter-profile value.
- **See also:** WIN-051

### ROOT-091 Filter: Earned By
- **Category:** SETTING
- **Location:** `Filters.lua:45,161-166`
- **Clients:** Retail, Classic
- **Shape:** `EarnedBy: "Account" | "CharacterAccount" | "CharacterOnly"`, root only. CharacterOnly: earned = earned by this character; Account and CharacterAccount: earned = earned on the account; CharacterAccount only changes the rows' look.
- **Default:** "Account" (`Filters.lua:45`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:226-228` (a change recounts every tab, `:125-130`)
- **Readers:** `Filters.lua:162`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:460-473`, `Gui/WindowFrames/AchievementButton/TrackingSlots.lua:24,61`
- **Flags:** none
- **Notes:** Saved as a string, not a number by name like other dropdowns.
- **See also:** WIN-069

### ROOT-092 Filter: Show placeholders
- **Category:** SETTING
- **Location:** `Filters.lua:46,266-271`
- **Clients:** Retail, Classic
- **Shape:** `ShowPlaceholders: boolean`, root only. Placeholder achievements (unknown to the game) show only when `advanced.placeholdersFilter` is on and this is on (rule 13).
- **Default:** false (`Filters.lua:46`)
- **Lifetime:** saved (see ROOT-068)
- **Writers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:254` (row shown only when `advanced.placeholdersFilter`)
- **Readers:** `Filters.lua:270`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:230`
- **Flags:** none
- **Notes:** Two switches gate one behaviour: an account setting and a filter-profile value.
- **See also:** WIN-070

### ROOT-093 waitingForRecount
- **Category:** RUNTIME
- **Location:** `Filters.lua:112-130`
- **Clients:** Retail, Classic
- **Shape:** `setmetatable({}, {__mode = "k"})`: `{ [filterSetTable] = true }`, the filter sets whose categories recount at their next draw
- **Default:** empty
- **Lifetime:** session (weak keys)
- **Writers:** `filters.MarkRecount` (`Filters.lua:117-119`) from `Filters.lua:138`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:75,83,127`; `TakeRecount` clears (`Filters.lua:122-126`)
- **Readers:** `TakeRecount` from `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:75`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:120`; `WaitsForRecount` (`Filters.lua:128-130`)
- **Flags:** none
- **Notes:** Replaced a `Refresh` field that used to be saved in the filter profile (migration 3, `Settings/Migrations.lua:294-332`).

### ROOT-094 Filter validation scratch
- **Category:** RUNTIME
- **Location:** `Filters.lua:169-171,299-303`
- **Clients:** Retail, Classic
- **Shape:** file-level `isCompleted` (earned under Earned By), `hasReward` (reward text not empty), `infoPoints` (points), `ignoreChain` (skip rule 11), set per `Validate` call
- **Default:** nil
- **Lifetime:** session (overwritten every call)
- **Writers:** `filters.Validate` (`Filters.lua:300,303`)
- **Readers:** the rules (`Filters.lua:174-285`)
- **Flags:** none
- **Notes:** none

### ROOT-095 noIgnoreFilters
- **Category:** STATIC
- **Location:** `Filters.lua:170`
- **Clients:** Retail, Classic
- **Shape:** one empty read-only table used when the caller passes no `ignoreFilters`
- **Default:** `{}`
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Filters.lua:301`
- **Flags:** none
- **Notes:** none

### ROOT-096 Filter validation rules
- **Category:** STATIC
- **Location:** `Filters.lua:172-313`
- **Clients:** Retail, Classic
- **Shape:** an array of 18 functions (each returns true = hide); `Validate` returns `3` when the set has `Ignore`, `2` for `AlwaysVisible`, `4` for Always Show Completed on an earned one, `-i` for the first rule that hides it, else `1`; plus the earned flag second
  ```
  1 Completed  2 NotCompleted  3 CurrentObtainable  4 PastObtainable  5 FutureObtainable
  6 HasReward.Yes + RewardType  7 HasReward.No  8 Neutral  9 Alliance  10 Horde
  11 CollapseSeries  12 Excluded  13 placeholders  14 RealmFirst  15 FeatsOfStrength
  16 Tracking  17 PvP  18 BuildVersion
  ```
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `filters.Validate` (`Filters.lua:307-311`), used by `Globals.lua:69`, `Api/API.lua:56`, `Objects/Achievement.lua:83`, the GUI
- **Flags:** none
- **Notes:** The rule numbers are the negative verdicts the Filters suite checks.

### ROOT-097 watchListIgnoring
- **Category:** RUNTIME
- **Location:** `Filters.lua:315-319,348-352`
- **Clients:** Retail, Classic
- **Shape:** `setmetatable({Ignore = true}, {__index = <live root filter set>})`
- **Default:** built at file load
- **Lifetime:** session
- **Writers:** not found
- **Readers:** `filters:GetFilters` for the Watch List when `categories.watchList.ignoreFilters` (default true, `Settings/Declarations.lua:44`)
- **Flags:** none
- **Notes:** Keeps the `Ignore` flag out of the saved profile (it used to be saved; migration 3).

### ROOT-098 Earned By labels
- **Category:** STATIC
- **Location:** `Filters.lua:152-154`
- **Clients:** Retail, Classic
- **Shape:** `addon.Filters.Account = L["Account"]`, `addon.Filters.CharacterAccount = (GetCategoryInfo(92)) .. " / " .. L["Account"]`, `addon.Filters.CharacterOnly = L["Character only"]`
- **Default:** set in `filters:Load` (`Options/Profiles.lua:39`)
- **Lifetime:** static after load
- **Writers:** `Filters.lua:152-154`
- **Readers:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:226-228`
- **Flags:** UNCLEAR (Hypothesis: the game's name of achievement category 92 is meant to read as "Character"; not verified which name category 92 has)
- **Notes:** none

### ROOT-099 search (the search toggles object)
- **Category:** SETTING
- **Location:** `SearchOptions.lua:6-17`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { SearchIds: boolean, SearchNames: boolean, SearchDescriptions: boolean, SearchCriteria: boolean, SearchRewards: boolean }
  ```
  Declared `{Kind = "object", System = "filters"}`: follows the filter profile.
- **Default:** `SearchOptions.lua:7-13`
- **Lifetime:** saved (`KrowiAF_Settings.Filters.Profiles[<filter profile>].search`, per filter profile; differences only)
- **Writers:** the search options menu (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-14,26-31`)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:109-112,238`
- **Flags:** none
- **Notes:** Moved from `KrowiAF_SearchOptions` by migration 1. The per-toggle entries follow.

### ROOT-100 Search: Ids
- **Category:** SETTING
- **Location:** `SearchOptions.lua:8`
- **Clients:** Retail, Classic
- **Shape:** `SearchIds: boolean`: the query also matches the achievement id as a substring (menu label "Search Ids (#)")
- **Default:** false
- **Lifetime:** saved (see ROOT-099)
- **Writers:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:27`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:109`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-080

### ROOT-101 Search: Names
- **Category:** SETTING
- **Location:** `SearchOptions.lua:9`
- **Clients:** Retail, Classic
- **Shape:** `SearchNames: boolean`
- **Default:** true
- **Lifetime:** saved (see ROOT-099)
- **Writers:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:28`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:110`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-081

### ROOT-102 Search: Descriptions
- **Category:** SETTING
- **Location:** `SearchOptions.lua:10`
- **Clients:** Retail, Classic
- **Shape:** `SearchDescriptions: boolean`
- **Default:** true
- **Lifetime:** saved (see ROOT-099)
- **Writers:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:29`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:111`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-082

### ROOT-103 Search: Criteria
- **Category:** SETTING
- **Location:** `SearchOptions.lua:11`
- **Clients:** Retail, Classic
- **Shape:** `SearchCriteria: boolean` (menu label "Search Criteria (@)")
- **Default:** false
- **Lifetime:** saved (see ROOT-099)
- **Writers:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:30`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:238`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-083

### ROOT-104 Search: Rewards
- **Category:** SETTING
- **Location:** `SearchOptions.lua:12`
- **Clients:** Retail, Classic
- **Shape:** `SearchRewards: boolean`
- **Default:** false
- **Lifetime:** saved (see ROOT-099)
- **Writers:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:31`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:112`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-084

### ROOT-105 addon.SearchOptions.Changed
- **Category:** RUNTIME
- **Location:** `SearchOptions.lua:3` (module table); field set at `Filters.lua:140`
- **Clients:** Retail, Classic
- **Shape:** boolean flag: the search results must be rebuilt at the next search
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Filters.lua:140` (filter profile change), `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:14`
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:307`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-078

### ROOT-106 KrowiAF (public namespace)
- **Category:** EXTERNAL
- **Location:** `Api/API.lua:2`
- **Clients:** Retail, Classic
- **Shape:** global table, the addon's public surface for data files and plugins:
  ```
  KrowiAF = {
    Enum = { Faction, RewardType, EventType, EventSource },                       -- ROOT-107, 108, 133, 134
    AchievementData, CategoryData, BuildVersionData, CustomCriteriaData, EventData, EventSchedules,
    GuideData, PetBattleLinkData, TabData, TooltipData, TransmogSetData, ZoneData,  -- registration tables (STATIC entries below)
    ContentTimeline?,                                                               -- set by DataAddons/Classic/ContentTimeline.lua:8
    PluginsApi, UtilApi, CategoryTreeOrder,
    Ach, Guide, NewBuildVersion, NewZoneData, NewRootCategory, NewCategory, NewTabCategory, NewExpansion, NewInjection,  -- builders
    Add*/Get*/Create*/Inject*/Load*/Register*/Resolve*/Format*/Start*/Finish* functions   -- the processing functions
  }
  ```
- **Default:** `{}` at `Api/API.lua:2`, filled by the `Api/` files in load order (`Api/Files.xml:1-22`)
- **Lifetime:** session (data tables static once the data files loaded)
- **Writers:** every `Api/*.lua`; data files add their tables
- **Readers:** data files, `Data/`, loaders, plugins, the GUI
- **Flags:** none
- **Notes:** Third-party addons may read or extend it (plugins documented in `Api/ApiDocumentation.lua`, which does not load).

### ROOT-107 KrowiAF.Enum.Faction
- **Category:** STATIC
- **Location:** `Api/AchievementDataApi.lua:3-7`
- **Clients:** Retail, Classic
- **Shape:** `{ Alliance = 1, Horde = 2 }` (`EnumUtil.MakeEnum` = `tInvert` of the list, `wow-ui-source/live/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`, the same lines in `wow-ui-source/classic/Interface/AddOns/Blizzard_SharedXMLBase/EnumUtil.lua:3-5`)
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Api/AchievementDataApi.lua:76-78`, `Filters.lua:237,244`, data files (`:FactionSplit`), guide `:Faction`
- **Flags:** none
- **Notes:** Differs from the game's `PLAYER_FACTION_GROUP` (used in `Data/TooltipData.lua:13-14`).

### ROOT-108 KrowiAF.Enum.RewardType
- **Category:** STATIC
- **Location:** `Api/AchievementDataApi.lua:9-28`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { NotCategorized = 1, Other = 2, AlliedRace = 3, Garrison = 4, Mount = 5, Pet = 6, RemixBronze = 7, Tabard = 8,
    Teleport = 9, Title = 10, Toy = 11, TradersTender = 12, Transmog = 13, WarbandCampsite = 14,
    RemixInfiniteKnowledge = 15, HousingDecor = 16, KeystoneResilience = 17, TaleboundSilver = 18 }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** builder methods (`Api/AchievementDataBuilder.lua:70-82`), filter defaults (`Filters.lua:55`), rule 6 (`Filters.lua:221`), `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:7-70`
- **Flags:** none
- **Notes:** The numbers are saved in filter profiles (ROOT-080); new types are appended only (`Api/AchievementDataApi.lua:27`).

### ROOT-109 Global API functions
- **Category:** EXTERNAL
- **Location:** `Api/API.lua:4-162`
- **Clients:** Retail, Classic
- **Shape:** globals:
  ```
  KrowiAF_SelectAchievementWithCategory(achievement, category)   -- :18-24; clears achievement.AlwaysVisible after
  KrowiAF_SelectAchievement(achievement)                         -- :26-61; picks the merged category or, with window.tabPriority.enabled,
                                                                 --   the MoreCategories entry on the priority tab; forces AlwaysVisible when filtered out
  KrowiAF_SelectAchievementFromID(id)                            -- :63-70; loads Blizzard_AchievementUI first
  KrowiAF_SelectCategory(category, collapsed)                    -- :87-130; opens the tab, recounts a dirty top level,
                                                                 --   shows an empty category by setting AlwaysVisible on its tree for the redraw only
  KrowiAF_ToggleAchievementFrame(addonName, tabName, resetView, forceOpen)   -- :132-134
  KrowiAF_OpenCurrentZone(collapsed)                             -- :136-154; "Still loading" message during the login load;
                                                                 --   opens the first Current Zone category shown on a tab (categories.shownOnTab)
  KrowiAF_RegisterTabButton(addonName, tabName, button, selectFunc)  -- :156-162; writes addon.Gui.Tabs[addonName][tabName] = button and button.Select
  ```
- **Default:** defined at file load
- **Lifetime:** session
- **Writers:** `Api/API.lua`
- **Readers:** `Bindings.xml:3-21`, `Icon.lua:21`, `Globals.lua:300`, many GUI and feature callers (e.g. `Features/PopOut/AchievementPopoutMixin.lua:97`, `Gui/Gui.lua:23-33,129`)
- **Flags:** none
- **Notes:** `KrowiAF_SelectAchievement` errors when the achievement has no category and is not tracking (`Api/API.lua:50-54`: `category:GetTree()` on nil). `KrowiAF_RegisterTabButton` sets a `Select` field on Blizzard's own tab buttons (`Gui/Gui.lua:23-33`).

### ROOT-110 KrowiAF_GetOptions
- **Category:** EXTERNAL
- **Location:** `Api/API.lua:164-175`
- **Clients:** Retail, Classic
- **Shape:** global `{ GetTable(appName, tablePath) }`: walks a dotted path in the options table registered under `appName` (asserts the name is registered)
- **Default:** defined at file load
- **Lifetime:** session
- **Writers:** `Api/API.lua:165-174`
- **Readers:** `Options/Options.lua:101`, `Plugins/EllesmereUI.lua:913-926`, `Plugins/ElvUI.lua:643-645`, `Plugins/GW2_UI/GW2_UI.lua:1060-1062`
- **Flags:** none
- **Notes:** Plugins use it to grey out options rows they take over.

### ROOT-111 KrowiAF.AchievementData
- **Category:** STATIC
- **Location:** `Api/AchievementDataApi.lua:30`
- **Clients:** Retail, Classic (each client's data files fill their own)
- **Shape:** `{ ["EE_PP_SS[_suffix]"] = { builderRecord, ... } }`; each builder record is ROOT-114. The loader prepends a `{KrowiAF.SetAchievementPatch, major, minor, patch}` task derived from the key (`Data/Data.lua:44`).
- **Default:** `{}`
- **Lifetime:** static (data), turned into tasks at PLAYER_LOGIN
- **Writers:** data files (`DataAddons/`)
- **Readers:** `Data/Data.lua` (other slice)
- **Flags:** none
- **Notes:** none
- **See also:** BULK-001

### ROOT-112 achievementPatch
- **Category:** RUNTIME
- **Location:** `Api/AchievementDataApi.lua:32-35`
- **Clients:** Retail, Classic
- **Shape:** the BuildVersion object (ROOT-060) of the patch block being processed
- **Default:** nil
- **Lifetime:** session; set per patch block during the login data load
- **Writers:** `KrowiAF.SetAchievementPatch` (`Api/AchievementDataApi.lua:33-35`); asserts the patch is registered (`Api/BuildVersionDataApi.lua:12`)
- **Readers:** `AddAchievementData` (`Api/AchievementDataApi.lua:39`)
- **Flags:** none
- **Notes:** An `AutoFactionSplit` mirror gets the same patch.

### ROOT-113 handedOnFields
- **Category:** STATIC
- **Location:** `Api/AchievementDataApi.lua:52-53`
- **Clients:** Retail, Classic
- **Shape:** `{"HousingDecorId", "MountId", "PetSpeciesId", "CreatureDisplayId"}`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `KrowiAF.AddAchievementData` (`Api/AchievementDataApi.lua:70-74`)
- **Flags:** none
- **Notes:** These values go only to a started feature (ROOT-026); the `AutoPair` mirror does not get them (`Api/AchievementDataApi.lua:75-80`).

### ROOT-114 Ach() builder record
- **Category:** STATIC
- **Location:** `Api/AchievementDataBuilder.lua:1-151`
- **Clients:** Retail, Classic
- **Shape:** `KrowiAF.Ach(id)` returns `{ [1] = KrowiAF.AddAchievementData, [2] = id, [3] = extras? }` (`:144-146`), run by the task runner as `fn(id, extras)` (`Data/TaskRunner.lua:11`):
  ```
  extras = {
    [n] = { word, ... }                 -- Obtainable(...) argument lists; :PvE(s) -> {"PvE Season", s}; :PvP(s) -> {"PvP Season", s};
                                        --   :IsRealmFirst() -> {"Once"}; :Anniv20() -> From Date 2024-11-04 Until Date 2025-01-07
    [n].Weeks = { first, last }?        -- :Weeks(first[, last]) on the season just added
    IsPvP: true?, IsRealmFirst: true?,
    Faction: KrowiAF.Enum.Faction?, AltId: number?, AutoPair: true?,   -- :FactionSplit / :AutoFactionSplit
    RewardType: { number }?,            -- one method per RewardType name (:70-82), appended in call order
    HousingDecorId: number | { number }?, MountId: number | { number }?, PetSpeciesId: number | { number }?,
    CreatureDisplayId: { {Id = displayId, SpellId = spellId} }?
  }
  ```
- **Default:** none
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** `KrowiAF.AddAchievementData` (`Api/AchievementDataApi.lua:55-81`)
- **Flags:** none
- **Notes:** A RewardType name that clashes with a builder method asserts at load (`:71`). `:AutoFactionSplit` registers the mirror id with the opposite faction and the same rewards and windows.

### ROOT-115 Anniv20 window
- **Category:** STATIC
- **Location:** `Api/AchievementDataBuilder.lua:148-151`
- **Clients:** Retail, Classic
- **Shape:** `Obtainable("From", "Date", {2024, 11, 4}, "Until", "Date", {2025, 1, 7})`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** data files calling `:Anniv20()`
- **Flags:** none
- **Notes:** none

### ROOT-116 Api/ApiDocumentation.lua examples
- **Category:** STATIC
- **Location:** `Api/ApiDocumentation.lua:1-114`
- **Clients:** none (the file is not listed in `Api/Files.xml:1-22`)
- **Shape:** example V1 category tree `KrowiAF.CategoryData.Example1`, V2 injections into category 971 and a keyed root "MyAddon.MyCategory", an example `KrowiAF.AchievementData["03_00_02_Example1"]`
- **Default:** as written
- **Lifetime:** static (never loaded)
- **Writers:** not found
- **Readers:** not found (documentation for plugin authors)
- **Flags:** UNCLEAR (Hypothesis: kept as the documented plugin contract; if it were loaded it would add real categories)
- **Notes:** none

### ROOT-117 KrowiAF.BuildVersionData
- **Category:** STATIC
- **Location:** `Api/BuildVersionDataApi.lua:3`; builder `Api/BuildVersionDataBuilder.lua:1-51`
- **Clients:** Retail, Classic (each client's own `BuildVersionData.lua` files)
- **Shape:**
  ```
  { [key: string] = { Major: number, Minors = { { Minor: number, Patches = { { Patch: number, BuildVersionId: "EEMMPP", Name: string? } } } } } }
  ```
  Built by `KrowiAF.NewBuildVersion(key, major):Minor(n):Patch(p, name)`; minors and patches must ascend and an id may be registered once (`Api/BuildVersionDataBuilder.lua:7-51`).
- **Default:** `{}`
- **Lifetime:** static
- **Writers:** data files through the builder
- **Readers:** `KrowiAF.CreateBuildVersions`, `GroupBuildVersions`, `InjectDynamicBuildVersionFilters` (`Api/BuildVersionDataApi.lua:16-79`)
- **Flags:** none
- **Notes:** `Name` is the patch's display name (becomes BuildVersion.Description).
- **See also:** BULK-002

### ROOT-118 registeredBuildVersionIds
- **Category:** RUNTIME
- **Location:** `Api/BuildVersionDataBuilder.lua:1,15-17`
- **Clients:** Retail, Classic
- **Shape:** `{ ["EEMMPP"] = true }`, duplicate guard
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `MinorBVBuilder:Patch` (`Api/BuildVersionDataBuilder.lua:17`)
- **Readers:** `Api/BuildVersionDataBuilder.lua:15`
- **Flags:** none
- **Notes:** none

### ROOT-119 addon.Data.BuildVersionsGrouped
- **Category:** RUNTIME
- **Location:** `Api/BuildVersionDataApi.lua:16-21`
- **Clients:** Retail, Classic
- **Shape:** `{ [major - 2] = <the KrowiAF.BuildVersionData expansion record> }`
- **Default:** `{}` from `Data/Data.lua:13`, replaced at ADDON_LOADED by `KrowiAF.GroupBuildVersions` (`Filters.lua:85`)
- **Lifetime:** session
- **Writers:** `Api/BuildVersionDataApi.lua:17-19`
- **Readers:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:24-28`
- **Flags:** DUPLICATE (initialized twice: `Data/Data.lua:13` and `Api/BuildVersionDataApi.lua:17`; also a second view of `KrowiAF.BuildVersionData`)
- **Notes:** Two expansion records with the same major would overwrite each other. Iterated with `next`, so the key offset does not matter to the reader.
- **See also:** DATA-016

### ROOT-120 addon.Data.ContentTimeline
- **Category:** RUNTIME
- **Location:** `Api/BuildVersionDataApi.lua:35-58,84-90`
- **Clients:** Classic only in effect (Retail has no `KrowiAF.ContentTimeline`, so nil; the table comes from `DataAddons/Classic/ContentTimeline.lua:8`)
- **Shape:** `{ ["retail EEMMPP" | "own EEMMPP"] = BuildVersion }`: a Retail patch named by an anchor mapped to the Classic patch that reached that content; each own patch maps to itself
- **Default:** nil
- **Lifetime:** rebuilt by `KrowiAF.CreateBuildVersions` (`Api/BuildVersionDataApi.lua:78`)
- **Writers:** `CreateContentTimeline` (`Api/BuildVersionDataApi.lua:44-58`)
- **Readers:** `KrowiAF.ResolveVersionAnchor` (`Api/BuildVersionDataApi.lua:84-90`), used by `Objects/Achievement.lua:187`
- **Flags:** none
- **Notes:** A Retail anchor absent from the timeline resolves to nil on Classic (the window is "not reached yet").
- **See also:** DATA-017

### ROOT-121 KrowiAF.CategoryData
- **Category:** STATIC
- **Location:** `Api/CategoryDataApi.lua:3`
- **Clients:** Retail, Classic
- **Shape:** `{ [treeName] = rootNode }`: the five tab roots `Achievements`, `Expansions`, `Events`, `PvP`, `Specials` (V2 nodes, ROOT-127, or V1 positional tables), plugin trees, and `"_injection_<n>"` injection nodes (ROOT-129)
- **Default:** `{}`
- **Lifetime:** static (data); parsed at PLAYER_LOGIN
- **Writers:** data files; `InjectionBuilder:Register` (`Api/CategoryDataBuilder.lua:271-274`); plugins
- **Readers:** `KrowiAF.CreateCategoryTree`, `CreatePluginCategoryTrees`, `CreateCategories` (`Api/CategoryDataApi.lua:212-252`)
- **Flags:** none
- **Notes:** The V1 format stays only for plugins.
- **See also:** BULK-005

### ROOT-122 nextCategoryId
- **Category:** RUNTIME
- **Location:** `Api/CategoryDataApi.lua:37,111-114,160-163`
- **Clients:** Retail, Classic
- **Shape:** number, the next auto-allocated category id
- **Default:** 9000
- **Lifetime:** session; advances during the category parse
- **Writers:** `ParseCategoryV2`, `ParseCategory` (`Api/CategoryDataApi.lua:112-113,161-162`)
- **Readers:** same
- **Flags:** none
- **Notes:** Auto ids are parse positions and shift when data is reordered; this is why browsing history is not saved (ROOT-053).

### ROOT-123 deferredCategories
- **Category:** RUNTIME
- **Location:** `Api/CategoryDataApi.lua:90,176-193`
- **Clients:** Retail, Classic
- **Shape:** `{ [categoryId] = V1 node }`, a V1 root naming an id with no name that does not exist yet; parsed again once a category with that id is created
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `ParseCategory` (`Api/CategoryDataApi.lua:177,191`)
- **Readers:** `Api/CategoryDataApi.lua:189-193`
- **Flags:** none
- **Notes:** A deferred id that is never created stays unparsed without a report.

### ROOT-124 Category parse state (parsed, pluginTree)
- **Category:** RUNTIME
- **Location:** `Api/CategoryDataApi.lua:196-243`
- **Clients:** Retail, Classic
- **Shape:** `parsed = { [rootNode] = true }` during the build (nil outside it); `pluginTree` = the plugin tree being parsed under `xpcall`
- **Default:** nil
- **Lifetime:** session (between `StartCategories` and `FinishCategories`)
- **Writers:** `KrowiAF.StartCategories`, `ParseOnce`, `CreatePluginCategoryTrees`, `FinishCategories` (`Api/CategoryDataApi.lua:197-243`)
- **Readers:** same
- **Flags:** none
- **Notes:** A failing plugin tree is reported as `TaskFailed` and does not stop the others (`:226-230`).

### ROOT-125 addon.Data.CategoryKeys
- **Category:** RUNTIME
- **Location:** `Api/CategoryDataApi.lua:94-97,119-125`
- **Clients:** Retail, Classic
- **Shape:** `{ [key: string] = categoryId }`, from `:Key("...")`
- **Default:** nil until the first keyed node
- **Lifetime:** rebuilt at the login category build
- **Writers:** `ParseCategoryV2` (`Api/CategoryDataApi.lua:122-124`)
- **Readers:** injection resolution (`Api/CategoryDataApi.lua:95`)
- **Flags:** none
- **Notes:** A key can be used only by injections parsed after the keyed node.

### ROOT-126 KrowiAF.CategoryTreeOrder
- **Category:** STATIC
- **Location:** `Api/CategoryDataApi.lua:206`
- **Clients:** Retail, Classic
- **Shape:** `{ "Achievements", "Expansions", "Events", "PvP", "Specials" }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `KrowiAF.CreateCategories` (`Api/CategoryDataApi.lua:247`), `Data/Data.lua` (one task per tree, other slice)
- **Flags:** none
- **Notes:** The order fixes the auto-allocated ids.

### ROOT-127 V2 category node
- **Category:** STATIC
- **Location:** `Api/CategoryDataBuilder.lua:16-18,276-312`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { _v2 = true, Name: string, Achievements: { id }?, Children: { node },
    Id: number?,            -- :WithId(n), the plugin contract
    CanMerge: boolean?,     -- :Merge(); implicit for zone sub-containers (Quests, Exploration, PvP, Reputation) and the 13 profession helpers
    CategoryKey: string?,   -- :Key("...")
    TabName: string?,       -- NewTabCategory
    IgnoreFactionFilter, IgnoreCollapsedChainFilter: true?, Tooltip: string?,
    _injection = true?, TargetId: number | string?   -- NewInjection
  }
  ```
  Builders: `CategoryBuilder` (`Ids`, `Insert`, `Merge`, `WithId`, `Key`, `Named`, `ZoneNamed`, `InstanceNamed`), `ZonesBuilder:Zone`, `ZoneBuilder` (`Quests`, `Exploration`, `PvP`, `Reputation`), `RaidsBuilder:Raid`, `RaidBuilder` (`Glory`, `Mythic`), `DelvesBuilder` (`Seasonal`, `Delve`), `DungeonsBuilder` (`MythicPlus`, `Dungeon`), `ProfessionsBuilder` (13 professions), `ExpansionBuilder` (`Character`, `Zones`, `Delves`, `Dungeons`, `Raids`, `Professions`, `PetBattles`, each once).
- **Default:** none
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** `ParseCategoryV2` (`Api/CategoryDataApi.lua:91-148`)
- **Flags:** none
- **Notes:** Names come from the game at file load (`addon.GetMapName`, `addon.GetInstanceInfoName`, `addon.GetAreaPoiNameName`), so they are in the client's language. Root `CanMerge` defaults to false (`:277`).

### ROOT-128 CT proxy
- **Category:** STATIC
- **Location:** `Api/CategoryDataBuilder.lua:3-8`
- **Clients:** Retail, Classic
- **Shape:** a metatable proxy reading `addon.Data.CategoryData.Shared.CT[k]` (the shared category titles) at call time
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Api/CategoryDataBuilder.lua:99-102,190-202,210-258`
- **Flags:** none
- **Notes:** none

### ROOT-129 injectionCount
- **Category:** RUNTIME
- **Location:** `Api/CategoryDataBuilder.lua:266-274`
- **Clients:** Retail, Classic
- **Shape:** number; each `Register()` stores the injection as `KrowiAF.CategoryData["_injection_<n>"]`
- **Default:** 0
- **Lifetime:** session
- **Writers:** `InjectionBuilder:Register` (`Api/CategoryDataBuilder.lua:272`)
- **Readers:** same
- **Flags:** none
- **Notes:** Injections are parsed with the plugin trees, in `next` order (`Api/CategoryDataApi.lua:232-237`).

### ROOT-130 KrowiAF.CustomCriteriaData
- **Category:** STATIC
- **Location:** `Api/CustomCriteriaApi.lua:3-12`
- **Clients:** Retail, Classic
- **Shape:** registration table; `KrowiAF.AddCustomCriteriaData(achievementId, customCriteria)` with `customCriteria = { NumCriteria: number?, ReturnFunc: function(index)?, QuantityFunc: function(), ReqQuantity: number, CompletedFunc: function()? }`, stored as a closure `achievement.GetCustomCriteria` (ROOT-055)
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files (e.g. `DataAddons/Retail/07_Legion/CustomCriteriaData.lua`, `DataAddons/Retail/11_TheWarWithin/CustomCriteriaData.lua`)
- **Readers:** the loaders
- **Flags:** none
- **Notes:** An unregistered achievement is reported and skipped (`:6-9`).
- **See also:** BULK-016

### ROOT-131 KrowiAF_orig* globals
- **Category:** RUNTIME
- **Location:** `Api/CustomCriteriaApi.lua:21,27,37`
- **Clients:** Retail, Classic
- **Shape:** `KrowiAF_origGetAchievementCriteriaInfo`, `KrowiAF_origGetAchievementCriteriaInfoById`, `KrowiAF_origGetAchievementNumCriteria`: references to the game functions as they were when the file loaded
- **Default:** the game functions
- **Lifetime:** session
- **Writers:** `Api/CustomCriteriaApi.lua:21,27,37`
- **Readers:** `Objects/Achievement.lua:331`, `DataAddons/Retail/07_Legion/CustomCriteriaData.lua:10-11`, `DataAddons/Retail/11_TheWarWithin/CustomCriteriaData.lua:83`
- **Flags:** none
- **Notes:** Leftovers of the removed override of the game functions (commented code `:14-36`); now plain aliases.

### ROOT-132 Achievement tooltip pre-call (custom criteria)
- **Category:** EXTERNAL
- **Location:** `Api/CustomCriteriaApi.lua:39-98`
- **Clients:** Retail only, because `Api/CustomCriteriaApi.lua:39-41`
- **Shape:** `TooltipDataProcessor.AddTooltipPreCall(Enum.TooltipDataType.Achievement, fn)`: for an achievement with custom criteria, adds a blank line then the criteria two per line, green when completed, grey otherwise, into the tooltip data's `lines`
- **Default:** installed at file load
- **Lifetime:** session (cannot be removed)
- **Writers:** `Api/CustomCriteriaApi.lua:72`
- **Readers:** the game's tooltip pipeline
- **Flags:** none
- **Notes:** Writes into Blizzard's tooltip data table before it is processed; installed for every player, whatever the settings.

### ROOT-133 KrowiAF.Enum.EventType
- **Category:** STATIC
- **Location:** `Api/EventDataApi.lua:3-8`
- **Clients:** Retail, Classic
- **Shape:** `{ Calendar = 1, Widget = 2, World = 3 }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Api/EventDataApi.lua:38`, `Features/EventReminders/Data/EventData.lua:34,57,118,205`, `Features/EventReminders/Data/EventObserver.lua:50,100,177`
- **Flags:** none
- **Notes:** none

### ROOT-134 KrowiAF.Enum.EventSource
- **Category:** STATIC
- **Location:** `Api/EventDataApi.lua:9-16`
- **Clients:** Retail, Classic
- **Shape:** `{ Scheduler = 1, FixedSchedule = 2 }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Features/EventReminders/Data/EventData.lua:97,158-160`
- **Flags:** none
- **Notes:** none

### ROOT-135 KrowiAF.EventData
- **Category:** STATIC
- **Location:** `Api/EventDataApi.lua:18,23-41`
- **Clients:** Retail, Classic
- **Shape:** registration table; `KrowiAF.AddEventData(eventIds, eventType, categoryId, icon, eventName, eventGroup, groupOrder, expansionId, hideByDefault, mapId, source, place)` makes one Event object (ROOT-064) per id in `addon.Data.Events[eventType][id]`; a table name `{a, b}` becomes `"a: b"`
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** the loaders
- **Flags:** UNCLEAR (`eventGroup`, `groupOrder`, `expansionId`, `hideByDefault` are accepted and dropped, `Api/EventDataApi.lua:23,38`; Hypothesis: read by the Event reminders per-event options from the raw data instead)
- **Notes:** A category id no file declares is reported (`:31-34`) and the event is still made with a nil category.
- **See also:** BULK-010

### ROOT-136 KrowiAF.EventSchedules
- **Category:** STATIC
- **Location:** `Api/EventDataApi.lua:19`
- **Clients:** Retail (filled only by `DataAddons/Retail/*/EventSchedules.lua`); an empty table on Classic
- **Shape:** `{ [familyKey] = schedule }` (e.g. `LegionAssaults`, `FactionAssaults`, `NzothMajorAssaults`, `TimeRift`, `Superbloom`, `TheaterTroupe`; shapes defined by the data files)
- **Default:** `{}`
- **Lifetime:** static
- **Writers:** `DataAddons/Retail/07_Legion/EventSchedules.lua:8`, `DataAddons/Retail/08_BattleForAzeroth/EventSchedules.lua:7-26`, `DataAddons/Retail/09_Shadowlands/EventSchedules.lua:7`, `DataAddons/Retail/10_Dragonflight/EventSchedules.lua:9-79`, `DataAddons/Retail/11_TheWarWithin/EventSchedules.lua:8`
- **Readers:** `Features/EventReminders/Data/EventObserver.lua:60,231,273,286`, `Features/EventReminders/Data/EventSchedules.lua:35`
- **Flags:** none
- **Notes:** none
- **See also:** BULK-011

### ROOT-137 KrowiAF.GuideData and guide steps
- **Category:** STATIC
- **Location:** `Api/GuideDataApi.lua:3-13`; builder `Api/GuideDataBuilder.lua:1-61`
- **Clients:** Retail, Classic (data only in `DataAddons/Retail/07_Legion/GuideData.lua`)
- **Shape:** `KrowiAF.Guide(id)` returns `{KrowiAF.AddGuideData, id, steps}`; stored as `achievement.Guide = steps`:
  ```
  steps = {
    { Type = "Travel", SpellId, AreaId? }
    { Type = "Npc", NpcId, Name (English), MapId?, X?, Y? }
    { Type = "Poi", PoiId, MapId, X, Y }
    { Type = "Area", AreaId, MapId, X, Y }
    { Type = "Criteria", Operator = "Any"? }
    { Type = "Tip", Text }
    -- any step may get Faction = KrowiAF.Enum.Faction from :Faction(f)
  }
  ```
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files through the builder
- **Readers:** `Gui/Guide/Guide.lua:19,299-300`, `Gui/Guide/Content.lua:214`, `Gui/Guide/MenuEntry.lua:12`, `Gui/AchievementTooltip/Guide.lua:6`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:197`
- **Flags:** none
- **Notes:** A second guide for one achievement asserts (`Api/GuideDataApi.lua:11`). Coordinates are percent measured with `/kafwhere` (ROOT-018).
- **See also:** BULK-017

### ROOT-138 KrowiAF.PetBattleLinkData
- **Category:** STATIC
- **Location:** `Api/PetBattleLinkDataApi.lua:3`
- **Clients:** Retail, Classic
- **Shape:** registration table; `KrowiAF.AddPetBattleLinkData(achievementIds, link, criteria)` with `criteria = { {criteriaIndex | link, link | text, children = { {link, text} }?} }`
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** the loaders
- **Flags:** none
- **Notes:** none
- **See also:** BULK-013

### ROOT-139 addon.Data.PetBattleLinkData records
- **Category:** RUNTIME
- **Location:** `Api/PetBattleLinkDataApi.lua:5-51`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  addon.Data.PetBattleLinkData[achievementId] = {
    Link: string,                               -- the first registration's link
    Criteria = {
      { CriteriaIndex: number, Link: string, Children = { {Text, Link} }? }   -- numeric index form
      { Text: string, Link: string }                                           -- free-text form (criteriaIndex not a number)
    }
  }
  ```
- **Default:** the table itself from `DataAddons/Shared/PetBattleLinkData.lua:2`
- **Lifetime:** rebuilt at data load
- **Writers:** `AddPetBattleLinkData`, `AddPetBattleLinkDatum`, `AddCriteriumChildren` (`Api/PetBattleLinkDataApi.lua:5-51`)
- **Readers:** `Gui/PetBattleLinks/MenuEntry.lua:12,72,94`
- **Flags:** UNCLEAR (`Gui/PetBattleLinks/MenuEntry.lua:94` reads `.Text` on the record, a field this API never sets; Hypothesis: always nil, harmless or a bug)
- **Notes:** Stored even for an unregistered achievement (reported, `:34-36`). A second registration for the same id keeps the first `Link`.

### ROOT-140 KrowiAF.PluginsApi.Plugins
- **Category:** RUNTIME
- **Location:** `Api/PluginsApi.lua:1-7`
- **Clients:** Retail, Classic
- **Shape:** `{ [pluginName] = plugin }`; a plugin may define `OnEvent`, `LoadLocalization(L)`, `InjectOptions()`, `Load()`, `LoadWithBlizzard_AchievementUI()`, `AddAchievementRightClickMenuItems(menu, achievement, menuBuilder)`, `AddPart` (EllesmereUI, ElvUI, GW2_UI)
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `pluginsApi:RegisterPlugin` from `Plugins/AchievementsTabFixes.lua:3`, `Plugins/BetterWardrobe.lua:3`, `Plugins/EllesmereUI.lua:12`, `Plugins/ElvUI.lua:6`, `Plugins/GW2_UI/GW2_UI.lua:6`, `Plugins/InstanceAchievementTracker.lua:3`, `Plugins/ZygorGuidesViewer.lua:3`
- **Readers:** `Api/PluginsApi.lua:10-62`; `Features/RightClickMenu/TransmogSets.lua:18`; `Plugins/*/` parts
- **Flags:** none
- **Notes:** Iterated with `next`, so plugin order is not fixed. Plugin calls are not protected: one plugin's error stops the loop (`Api/PluginsApi.lua:39-45`).

### ROOT-141 PluginsApi event frame
- **Category:** EXTERNAL
- **Location:** `Api/PluginsApi.lua:9-21`
- **Clients:** Retail, Classic
- **Shape:** anonymous `Frame`; events registered on request: `PLAYER_LOGIN` (`Plugins/ElvUI.lua:7`, `Plugins/GW2_UI/GW2_UI.lua:7`), `ADDON_LOADED` (`Plugins/ZygorGuidesViewer.lua:4`); each event goes to every plugin's `OnEvent(event, arg1, arg2)`
- **Default:** no events until a plugin asks
- **Lifetime:** session
- **Writers:** `pluginsApi:RegisterEvent` (`Api/PluginsApi.lua:19-21`)
- **Readers:** the game
- **Flags:** none
- **Notes:** Every plugin gets every registered event, whichever plugin asked for it.

### ROOT-142 addon.Data.Seasons
- **Category:** RUNTIME
- **Location:** `Api/SeasonDataApi.lua:20-31`
- **Clients:** Retail, Classic (each registers its own seasons)
- **Shape:**
  ```
  { ["PvE Season" | "PvP Season"] = { [seasonNumber] = { Start = {year, month, day}?, End = {year, month, day}? } } }
  ```
- **Default:** nil until the first `KrowiAF.AddSeasonData`
- **Lifetime:** rebuilt at data load
- **Writers:** `KrowiAF.AddSeasonData` (`Api/SeasonDataApi.lua:20-31`)
- **Readers:** `Data/TemporaryObtainable.lua:56`
- **Flags:** none
- **Notes:** Overrides the game's season APIs, which report a season up to two weeks early and late (`:12-17`). Anchors are NA dates snapped to the client's region reset. An end on or before the start only prints a debug line.

### ROOT-143 KrowiAF.TabData
- **Category:** STATIC
- **Location:** `Api/TabDataApi.lua:3`; base tabs `DataAddons/Shared/TabData.lua:8-49`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF.TabData = {
    Base = {   -- KAF's five tabs
      { addonName, addonDisplayName, tabName, tabDisplayName, bindingName, showByDefault, IsRegistered?, IsLoaded? }, ...
      -- Achievements, Expansions, Events, PvP, Specials; bindings KrowiAF_OPEN_TAB_<name>; showByDefault true
    },
    [pluginKey] = { <same tuples> }
  }
  ```
  Plus three Blizzard tabs registered inline (`Api/TabDataApi.lua:6-8`): Achievements (binding `TOGGLEACHIEVEMENT`, show false), Guild (`KrowiAF_OPEN_TAB_Guild`, show true), Statistics (`TOGGLESTATISTICS`, show true).
- **Default:** `{}`; Base from `DataAddons/Shared/TabData.lua:8`
- **Lifetime:** static
- **Writers:** data files and plugins
- **Readers:** `KrowiAF.InjectTabDataDynamicOptions`, `KrowiAF.LoadTabs` (`Api/TabDataApi.lua:5-21,187-199`)
- **Flags:** none
- **Notes:** Blizzard's Achievements tab is hidden by default; KAF's Achievements tab takes its place.
- **See also:** BULK-018

### ROOT-144 KrowiAF_SavedData.Tabs
- **Category:** PERSISTED
- **Location:** `Api/TabDataApi.lua:23-36,166-168`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF_SavedData.Tabs = { [index] = { AddonName: string, Name: string, BindingName: string? } }   -- in first-registration order
  ```
- **Default:** `{}` (`Api/TabDataApi.lua:168`); first fill: Blizzard Achievements, Guild, Statistics, then KAF's five, then plugin tabs
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** `GetIndexOrInsertTab` (`Api/TabDataApi.lua:31`); removal of tabs of unloaded addons `Gui/Gui.lua:340-345`
- **Readers:** `Api/TabDataApi.lua:25,90,104`, `Api/API.lua:44`, `Globals.lua:291-298`, `Icon.lua:20`, `Gui/Gui.lua:364-369,409`, `Options/General.lua:50`, `Options/Window/Help/ShowMe.lua:177`, `Options/Window/Source.lua:405`
- **Flags:** none
- **Notes:** `window.microButtonTab` (default 1) and `window.tabPriority.tab` (default 5, KAF Expansions on a fresh install) store an index into this array (`Settings/Declarations.lua:104,111`). Removing a plugin's tabs shifts later indexes; only an index past the end is repaired (ROOT-M04).

### ROOT-145 KrowiAF_SavedData.TabKeys
- **Category:** PERSISTED
- **Location:** `Api/TabDataApi.lua:32-33,167`
- **Clients:** Retail, Classic
- **Shape:** `{ [index] = "<addonDisplayName> - <tabDisplayName>" }`, parallel to `Tabs`
- **Default:** `{}` (`Api/TabDataApi.lua:167`)
- **Lifetime:** saved (`KrowiAF_SavedData`, account)
- **Writers:** `Api/TabDataApi.lua:32`; `Gui/Gui.lua:343`
- **Readers:** `Gui/Gui.lua:387,401` (dropdown values of the tab order and micro-button tab rows), `Options/Layout.lua:1065-1066`
- **Flags:** DUPLICATE (display labels of `KrowiAF_SavedData.Tabs`, ROOT-144, in a parallel array)
- **Notes:** The labels are saved in the language of the client that first registered the tab and never refreshed, so they stay in that language after a client language change.

### ROOT-146 tabs.show defaults
- **Category:** SETTING
- **Location:** `Api/TabDataApi.lua:38-44`; declared `Settings/Declarations.lua:118`
- **Clients:** Retail, Classic
- **Shape:** map `[addonName][tabName] = boolean`, whether the tab shows in the achievement window
- **Default:** per tab `showByDefault` (nil → false): Blizzard Achievements false, Guild true, Statistics true, KAF tabs true (`Api/TabDataApi.lua:6-8`, `DataAddons/Shared/TabData.lua:15-47`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** `addon.Settings.RegisterEntryDefault` (`Api/TabDataApi.lua:43`); the toggle rows (ROOT-148) through `addon.Gui:ShowHideTabs` (`Api/TabDataApi.lua:150`); removal for unloaded addons `Gui/Gui.lua:339`
- **Readers:** `Api/TabDataApi.lua:149`; the GUI (other slice)
- **Flags:** none
- **Notes:** The Settings slice may list the declaration too.
- **See also:** SET-155

### ROOT-147 tabs.order defaults
- **Category:** SETTING
- **Location:** `Api/TabDataApi.lua:46-48,85-124`; declared `Settings/Declarations.lua:119`
- **Clients:** Retail, Classic
- **Shape:** map `[addonName][tabName] = position (number)`
- **Default:** the tab's index in `KrowiAF_SavedData.Tabs` (`Api/TabDataApi.lua:175`); the first-time setup swaps the Blizzard and KAF Achievements tabs (`Gui/Gui.lua:362-375`)
- **Lifetime:** saved (`KrowiAF_Settings.Options.Profiles[<options profile>]`, profile)
- **Writers:** `RegisterEntryDefault` (`Api/TabDataApi.lua:47`); `SetOrder` swaps two tabs' positions (`Api/TabDataApi.lua:100-124`); renumbering `Gui/Gui.lua:353-357`
- **Readers:** `GetOrder` (`Api/TabDataApi.lua:85-98`); the GUI
- **Flags:** none
- **Notes:** The order rows show one dropdown per position, each listing every tab label (ROOT-145).
- **See also:** SET-156

### ROOT-148 Tab options rows
- **Category:** UI
- **Location:** `Api/TabDataApi.lua:50-158`
- **Clients:** Retail, Classic
- **Shape:** rows injected into the options tables per registered tab:
  ```
  General.args.KeyBinding.args.Keybindings.args.Tabs.args:  <addonName>Header (header), Binding<n>Name (description "Toggle <tab> tab"),
                                                            Binding<n>Key1 / Key2 (keybinding rows reading GetBindingKey, writing addon.Options.SetKeyBinding)
  Layout.args.Tabs.args.Order.args.Order.args:              "<index>" (select of all tab labels)
  Layout.args.Tabs.args.Show.args.Show.args:                <addonName> (header), <addonName><tabName> (toggle)
  ```
- **Default:** built at ADDON_LOADED (`Krowi_AchievementFilter.lua:32`)
- **Lifetime:** session
- **Writers:** `InjectOptionsTable` (`Api/TabDataApi.lua:154-158`)
- **Readers:** the options window
- **Flags:** none
- **Notes:** Key binding rows only for tabs with a binding name (all 8 core tabs have one). Setting a key from here calls `SetBinding`/`SaveBindings` (accepted taint cost per `.claude/rules/taint.md`).

### ROOT-149 Tab key binding display names
- **Category:** EXTERNAL
- **Location:** `Api/TabDataApi.lua:178-180`
- **Clients:** Retail, Classic
- **Shape:** `_G["BINDING_NAME_" .. bindingName] = L["Toggle"] .. " " .. tabDisplayName .. " " .. L["tab"]` for each registered tab with a binding
- **Default:** set at ADDON_LOADED
- **Lifetime:** session
- **Writers:** `Api/TabDataApi.lua:179`
- **Readers:** Blizzard's Key Bindings window
- **Flags:** none
- **Notes:** Also overwrites Blizzard's own `BINDING_NAME_TOGGLEACHIEVEMENT` and `BINDING_NAME_TOGGLESTATISTICS` (from `Api/TabDataApi.lua:6,8`), renaming Blizzard's bindings in the Key Bindings window.

### ROOT-150 Tab registration flags
- **Category:** RUNTIME
- **Location:** `Api/TabDataApi.lua:161-163,182,202-204,211`
- **Clients:** Retail, Classic
- **Shape:** `tab.IsRegistered = true`, `tab.IsLoaded = true`, written onto the KrowiAF.TabData tuples
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Api/TabDataApi.lua:182,211`
- **Readers:** `Api/TabDataApi.lua:161,202`
- **Flags:** none
- **Notes:** Guard against Base being walked twice (once explicitly, once in the plugin loop).

### ROOT-151 addon.Tabs
- **Category:** RUNTIME
- **Location:** `Api/TabDataApi.lua:185,201-212`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  addon.Tabs = { [tabName] = {
    Name: string, Text: string (display name),
    Filters: <the tab's live filter set, ROOT-068 .Tabs[tabName]>,   -- Filters.lua:137,149
    Categories: { Category }, Category: Category,                   -- the tab root, Api/CategoryDataApi.lua:7-8
    Button: tab button (Gui/Gui.lua:128); the selection state lives on that button (e.g. SelectedCategory,
            Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:25)
  } }
  ```
- **Default:** `{}`
- **Lifetime:** session; filled at ADDON_LOADED by `KrowiAF.LoadTabs` (`Krowi_AchievementFilter.lua:27`)
- **Writers:** `KrowiAF.AddTabData` (`Api/TabDataApi.lua:208`), `Filters.lua:137,149`, `Api/CategoryDataApi.lua:7-8`, `Gui/Gui.lua:128`
- **Readers:** `Filters.lua:77,106-107,136,148,327-332`, `Api/API.lua:54`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:80-85,100-104,126-128,147-148,234`
- **Flags:** none
- **Notes:** Keyed by tab name only: two addons registering the same tab name would collide.

### ROOT-152 addon.TabsOrder
- **Category:** RUNTIME
- **Location:** `Api/TabDataApi.lua:186,209`
- **Clients:** Retail, Classic
- **Shape:** `{ tabName, ... }`, KAF's tabs first, then plugins' (registration order, not the player's order)
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `KrowiAF.AddTabData` (`Api/TabDataApi.lua:209`)
- **Readers:** `Gui/Gui.lua:41,123`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:102,142`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:233`, `Data/SpecialCategories.lua:239,248`
- **Flags:** none
- **Notes:** none

### ROOT-153 KrowiAF.TooltipData
- **Category:** STATIC
- **Location:** `Api/TooltipDataApi.lua:3,15-58`
- **Clients:** Retail, Classic
- **Shape:** registration table; `KrowiAF.AddTooltipData(achievementIds, properties?, criteria)` where `properties = ObjectType | {ObjectType, Faction}` and `criteria = { {criteriaIndex, objectId(s), objectType?, faction?} }`; `KrowiAF.AddTooltipDatum(achievementId, criteriaIndex, objectType, objectIds, faction)`
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** the loaders
- **Flags:** none
- **Notes:** none
- **See also:** BULK-012

### ROOT-154 addon.Data.TooltipData records
- **Category:** RUNTIME
- **Location:** `Api/TooltipDataApi.lua:5-13`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  addon.Data.TooltipData[objectId] = { { ObjectType, AchievementId, CriteriaIndex, Faction }, ... }   -- objectId: unit/item/spell id
  ```
- **Default:** the table from `DataAddons/Shared/TooltipData.lua:2`
- **Lifetime:** rebuilt at data load
- **Writers:** `AddTooltipDatum` (`Api/TooltipDataApi.lua:5-13`)
- **Readers:** `Data/TooltipData.lua:88,120,152`, reachable only through `tooltipData.Load` (`Data/TooltipData.lua:221-241`), whose call is commented out (`Krowi_AchievementFilter.lua:52`)
- **Flags:** UNCLEAR (built at every login but never read while `addon.TooltipData.Load()` stays disabled for issue #300; Hypothesis: kept for when the tooltip feature returns)
- **Notes:** Object ids of different types (unit, item, spell) share one key space.
- **See also:** DATA-064

### ROOT-155 KrowiAF.TransmogSetData
- **Category:** STATIC
- **Location:** `Api/TransmogSetDataApi.lua:3-11`
- **Clients:** Retail, Classic
- **Shape:** registration table; `KrowiAF.AddTransmogSetData(achievementId, transmogSetIds)` stores `achievement.TransmogSetIds = { setId, ... }`
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** the loaders; `TransmogSetIds` read by `Gui/AchievementTooltip/Objectives.lua:7`, `Gui/AchievementTooltip/TransmogObjectives.lua:30-40`, `Features/RightClickMenu/TransmogSets.lua:35-41` (filtered by `addon.GetUsableSets`, `Globals.lua:272-287`, to the player's class and faction)
- **Flags:** none
- **Notes:** A second call replaces the first list.
- **See also:** BULK-015

### ROOT-156 KrowiAF.UtilApi
- **Category:** EXTERNAL
- **Location:** `Api/UtilApi.lua:1-5`
- **Clients:** Retail, Classic
- **Shape:** `{ InjectOptions = addon.InjectOptions, MenuBuilder = addon.MenuBuilder }`
- **Default:** at file load
- **Lifetime:** session
- **Writers:** `Api/UtilApi.lua:3-5`
- **Readers:** `Plugins/GW2_UI/GW2_UI.lua:1062`; external plugins
- **Flags:** none
- **Notes:** none

### ROOT-157 KrowiAF.ZoneData
- **Category:** STATIC
- **Location:** `Api/ZoneDataApi.lua:3`; builder `Api/ZoneDataBuilder.lua:1-19`
- **Clients:** Retail, Classic
- **Shape:** `{ [key] = { {KrowiAF.AddZoneData, mapIds, ids, ids10?, ids25?}, ... } }`, built by `KrowiAF.NewZoneData(key):Zone(mapIds, ids, ids10, ids25)`; a key may be registered once
- **Default:** `{}`
- **Lifetime:** static (data)
- **Writers:** data files
- **Readers:** the loaders
- **Flags:** none
- **Notes:** none
- **See also:** BULK-008

### ROOT-158 addon.Data.Maps records
- **Category:** RUNTIME
- **Location:** `Api/ZoneDataApi.lua:5-49`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  addon.Data.Maps[uiMapId] = { Achievements: { Achievement }?, Achievements10: { Achievement }?, Achievements25: { Achievement }? }
  ```
  Nested id lists are flattened.
- **Default:** a list is created only when the first registration for it has ids
- **Lifetime:** rebuilt at data load
- **Writers:** `KrowiAF.AddZoneData` (`Api/ZoneDataApi.lua:24-49`)
- **Readers:** `addon.GetAchievementsInZone` (`Globals.lua:40-55`)
- **Flags:** none
- **Notes:** One map may be registered by several expansions' zone files; the lists are appended, not replaced (`Api/ZoneDataApi.lua:39-47`). Duplicate ids are not removed.
- **See also:** DATA-023

### ROOT-159 Benchmark constants and scenarios
- **Category:** STATIC
- **Location:** `Benchmark.lua:1-155`
- **Clients:** none (not listed in `Krowi_AchievementFilter.toc:29-68`)
- **Shape:** `ITERATIONS = 10000`; local replicas of the achievement builder (three variants) and parser; three scenario pairs comparing reward-type builder styles; a frame-budget runner at 50% of a frame at `targetFPS`
- **Default:** as written
- **Lifetime:** static (never loaded)
- **Writers:** not found
- **Readers:** not found
- **Flags:** UNCLEAR (Hypothesis: a developer tool added to the `.toc` by hand when needed, `Benchmark.lua:2-5`)
- **Notes:** Its builder replica keeps extras in `self[2]`; the real builder uses `self[3]` (`Api/AchievementDataBuilder.lua:7`).

### ROOT-160 Slash command /kafbench
- **Category:** EXTERNAL
- **Location:** `Benchmark.lua:157-174`
- **Clients:** none (file not loaded)
- **Shape:** `SLASH_KAFBENCH1 = "/kafbench"`; runs the benchmark queue and prints timings
- **Default:** not registered for players
- **Lifetime:** session (would be; the file is never loaded)
- **Writers:** `Benchmark.lua:157-158`
- **Readers:** not found
- **Flags:** UNCLEAR (as ROOT-159)
- **Notes:** Reads the `targetFPS` CVar (read only).

## Migrations

### ROOT-M01 Browsing history left by 100.3 and older
- **Location:** `BrowsingHistory.lua:9-13`
- **Trigger:** cleanup of a field older versions wrote and never read
- **What it does:** creates `KrowiAF_SavedData` as `{}` if nil, then sets `KrowiAF_SavedData.BrowsingHistory = nil` (deleting whatever records were there)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (ADDON_LOADED, `Krowi_AchievementFilter.lua:50`)

### ROOT-M02 Tab tables created if missing
- **Location:** `Api/TabDataApi.lua:165-168`
- **Trigger:** if-nil-then-set
- **What it does:** `KrowiAF_SavedData`, `.TabKeys`, `.Tabs` each set to `{}` when nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load, once per tab registration (ADDON_LOADED)

### ROOT-M03 New tabs appended to the saved tab list
- **Location:** `Api/TabDataApi.lua:23-36,172-175`
- **Trigger:** a registered tab not found in `KrowiAF_SavedData.Tabs`
- **What it does:** appends `{AddonName, Name, BindingName}` to `Tabs` and its label to `TabKeys`; the new index becomes the tab's default order. An existing tab keeps its index and its old `BindingName` and label (never updated)
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every load (ADDON_LOADED); only changes data for a new tab

### ROOT-M04 Micro-button tab index past the end
- **Location:** `Globals.lua:289-298`
- **Trigger:** `window.microButtonTab > #KrowiAF_SavedData.Tabs`
- **What it does:** after the tab cleanup (`Gui/Gui.lua:385-402`), sets `window.microButtonTab` to the index of KAF's Achievements tab. An index that is in range but points at a different tab after a removal is left alone
- **Saved variable(s):** `KrowiAF_Settings` (`window.microButtonTab`)
- **Runs:** every login (PLAYER_LOGIN), on a change of the micro-button option (`Options/General.lua:348-351`) and after an options-profile switch (`Options/General.lua:564-567`)

### ROOT-M05 Taint diagnostics sessions created and trimmed
- **Location:** `TaintDiagnostics.lua:153-174`
- **Trigger:** if-nil-then-set; cap
- **What it does:** creates `KrowiAF_DebugTable`, `.TaintDiagnostics`, `.Sessions` when nil; appends this session; removes the oldest sessions until at most 5 remain
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** every load while `advanced.taintDiagnostics` is on (default on)

### ROOT-M06 /kafwhere table created
- **Location:** `Globals.lua:236-237`
- **Trigger:** if-nil-then-set
- **What it does:** creates `KrowiAF_DebugTable` and `.Where` when nil
- **Saved variable(s):** `KrowiAF_DebugTable`
- **Runs:** on each `/kafwhere` in debug mode

### ROOT-M07 Excluded achievements table created
- **Location:** `Objects/Achievement.lua:137-149`
- **Trigger:** if-nil-then-set
- **What it does:** `Exclude` creates `KrowiAF_SavedData.ExcludedAchievements` when nil; `Include` returns early when it is nil
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** on each exclude/include

### ROOT-M08 Faction filters reset to the character's faction
- **Location:** `Filters.lua:93-110`, called from `Gui/WindowFrames/FilterButton/FilterButton.lua:22`
- **Trigger:** `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`)
- **What it does:** in the current filter profile, in the root set, `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]`: `Faction.Neutral = true`, `Faction.Alliance = addon.Faction.IsAlliance`, `Faction.Horde = addon.Faction.IsHorde`, overwriting whatever the player set
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[<profile>].filters`)
- **Runs:** once per session, when Blizzard's achievement window loads and the filter button is made (`Gui/Gui.lua:104`)

### ROOT-M09 Minimap icon hide flag rewritten
- **Location:** `Krowi_AchievementFilter.lua:47-49`, `Libs/Krowi_Util/Icon.lua:52-54`
- **Trigger:** every load
- **What it does:** `minimap.icon.hide = not minimap.showIcon`, written into the live saved `minimap.icon` table
- **Saved variable(s):** `KrowiAF_Settings` (`minimap.icon`)
- **Runs:** every load (ADDON_LOADED)

### ROOT-M10 Feature switch defaults
- **Location:** `Features.lua:74-76,88-90`
- **Trigger:** default for a missing value
- **What it does:** declares each feature's switch with default true; `IsOn` treats any value other than `false` (nil included) as on, and treats every feature as on before the settings store has loaded
- **Saved variable(s):** `KrowiAF_Settings` (options profile)
- **Runs:** every load (declaration at file load; read at StartAll)

### ROOT-M11 Filter defaults built from the current data
- **Location:** `Filters.lua:84-91`, `Api/BuildVersionDataApi.lua:23-33`
- **Trigger:** default construction at every load
- **What it does:** builds the filter defaults from the reward types, the registered patches and the loaded tabs of this load. Since only differences from the default are saved (`Settings/Store.lua:366`), a reward type, patch or tab that is new in this version reads as on in every existing profile. A saved value for a patch, reward type or tab no longer registered is merged into the live object (`Settings/Store.lua:37-46,346`) and, having no default to equal, is written back at every logout (`Settings/Store.lua:49-66`): it stays in the profile, unread
- **Saved variable(s):** `KrowiAF_Settings` (`Filters.Profiles[*].filters`)
- **Runs:** every load (ADDON_LOADED)

## Suggestion candidates

### ROOT-C01 Remember tabs by name, not by position
- **Current behaviour:** the micro-button tab and the tab-priority tab are saved as a position in `KrowiAF_SavedData.Tabs` (ROOT-144, `Settings/Declarations.lua:104,111`). When a plugin addon is removed its tabs are deleted from the list (`Gui/Gui.lua:340-345`), later tabs move up, and the saved positions then point at a different tab; only a position past the end is repaired (ROOT-M04).
- **Proposed behaviour:** save these choices as addon name + tab name.
- **Why more intuitive for the player:** the micro button and the minimap icon keep opening the tab the player picked after another addon is uninstalled.
- **Impact on existing saved data:** convert each saved index to the tab at that position in `KrowiAF_SavedData.Tabs` once.
- **Risk:** none found; a player who already lives with a shifted choice would see it go back to what they had picked.

### ROOT-C02 A Sort By default that matches its menu entry
- **Current behaviour:** the default sort is the game's translated `CHAT_DEFAULT` word (`Filters.lua:36`, `Localization/Shared.lua:124`), while the menu writes and checks the key `'Default'` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194`, `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:40-43`) (ROOT-087). Hypothesis: on a client where that word is not "Default", the untouched default sorts as Default but no radio shows checked.
- **Proposed behaviour:** store a language-independent key for every sort choice, the default included.
- **Why more intuitive for the player:** the Sort By menu shows which order is in use from the first open, in every language.
- **Impact on existing saved data:** a saved translated value can be read as Default; nothing else changes.
- **Risk:** none found.

### ROOT-C03 Explicit filter defaults per special category
- **Current behaviour:** Current Zone and Selected Zone get "Tracking" on by default only because they share one default table with Tracking Achievements (`Filters.lua:64-73`, ROOT-067, ROOT-086).
- **Proposed behaviour:** give each special category its own deliberate defaults; Krowi decides whether tracking achievements show in the two zone categories.
- **Why more intuitive for the player:** what the zone categories show by default is a choice, and the filter menu shows it.
- **Impact on existing saved data:** profiles hold only differences, so changing a default changes what players who never touched it see.
- **Risk:** if the default goes to off, players see fewer achievements in Current Zone and Selected Zone without having changed anything.

### ROOT-C04 Faction filters that respect the player's choice
- **Current behaviour:** with "Reset faction filters" on (default), every session's first opening of the window sets the faction filters to the character's faction in every scope (ROOT-M08), undoing a manual change from the last session. The faction is read once at load (ROOT-007); Hypothesis: a Pandaren who picks a faction in the same session gets both faction filters off until a reload.
- **Proposed behaviour:** reset only when the character's faction differs from the one the filters were last set for, and read the faction when the reset runs.
- **Why more intuitive for the player:** a manual faction choice survives a relog on the same character; a new Pandaren faction is picked up at once.
- **Impact on existing saved data:** needs the faction the filters were last reset for (new saved value per filter profile or per character).
- **Risk:** players who share one filter profile between Alliance and Horde characters still get a reset on every switch, as today.

### ROOT-C05 Taint diagnostics opt-in
- **Current behaviour:** the taint probe is on for every player by default (`Settings/Declarations.lua:29`); it chains the error handler, sweeps twice a second and saves the character name, realm and full loaded-addon list of the last 5 sessions (ROOT-036 to ROOT-039).
- **Proposed behaviour:** off by default, switched on when a player is asked to help with a taint report.
- **Why more intuitive for the player:** no background job and no personal data stored unless the player chooses it.
- **Impact on existing saved data:** existing sessions can be kept or dropped; no conversion.
- **Risk:** a player who reports a taint error has no data from before they switched it on.

### ROOT-C06 One switch for placeholder achievements
- **Current behaviour:** placeholders show only when the account option `advanced.placeholdersFilter` is on and the filter-menu checkbox "Show placeholders" is on (ROOT-092, `Filters.lua:266-271`); the checkbox only appears with the option on.
- **Proposed behaviour:** a single switch.
- **Why more intuitive for the player:** one place to look when wondering why upcoming achievements do not show.
- **Impact on existing saved data:** merge the two values (on only when both are on).
- **Risk:** none found.

## Files read
- `Api/API.lua` full
- `Api/AchievementDataApi.lua` full
- `Api/AchievementDataBuilder.lua` full
- `Api/ApiDocumentation.lua` full
- `Api/BuildVersionDataApi.lua` full
- `Api/BuildVersionDataBuilder.lua` full
- `Api/CategoryDataApi.lua` full
- `Api/CategoryDataBuilder.lua` full
- `Api/CustomCriteriaApi.lua` full
- `Api/EventDataApi.lua` full
- `Api/Files.xml` full
- `Api/GuideDataApi.lua` full
- `Api/GuideDataBuilder.lua` full
- `Api/PetBattleLinkDataApi.lua` full
- `Api/PluginsApi.lua` full
- `Api/SeasonDataApi.lua` full
- `Api/TabDataApi.lua` full
- `Api/TooltipDataApi.lua` full
- `Api/TransmogSetDataApi.lua` full
- `Api/UtilApi.lua` full
- `Api/ZoneDataApi.lua` full
- `Api/ZoneDataBuilder.lua` full
- `Benchmark.lua` full
- `Bindings.xml` full
- `BrowsingHistory.lua` full
- `Diagnostics.lua` full
- `Features.lua` full
- `Filters.lua` full
- `Globals.lua` full
- `Icon.lua` full
- `Krowi_AchievementFilter.lua` full
- `Krowi_AchievementFilter.toc` full
- `Objects/Achievement.lua` full
- `Objects/BuildVersion.lua` full
- `Objects/Category.lua` full
- `Objects/CompareFunc.lua` full
- `Objects/Event.lua` full
- `Objects/Files.xml` full
- `Objects/Objects.lua` full
- `Objects/SaturationStyle.lua` full
- `SearchOptions.lua` full
- `Slots.lua` full
- `TaintDiagnostics.lua` full
- `Libs/Krowi_Util/Icon.lua` full
- `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua` full
- `Gui/WindowFrames/FilterButton/FilterButton.lua` full
- `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua` full
- `DataAddons/Shared/TabData.lua` full
- `Plugins/AchievementsTabFixes.lua` full
- `Gui/Gui.lua` skimmed: outside the slice; read lines 1-112 and 320-419 for the tab list cleanup and button registration
- `Settings/Store.lua` skimmed: outside the slice; read lines 11-169, 333-383 and 530-561 for where objects are saved
- `Settings/Migrations.lua` skimmed: outside the slice; read lines 95-199 and 350-400 for the legacy variables
- `Options/General.lua` skimmed: outside the slice; read lines 186-224, 336-355 and 555-567
- `Data/Data.lua` skimmed: outside the slice; read lines 275-290 for the chain links
- `Libs/Krowi_Util/Krowi_Util.lua` skimmed: outside the slice; read lines 30-82 for the table helpers
- `Libs/Krowi_Menu/Krowi_MenuBuilder.lua` skimmed: outside the slice; read lines 19-45 and 187-200 for how a radio is checked

## Notes
- `Api/Files.xml:2` loads `Api.lua`; the file is `Api/API.lua`, found only because the file system ignores case.
- `Data/TooltipData.lua:4` and `DataAddons/Shared/TooltipData.lua:2` both set `addon.Data.TooltipData = {}`; the second wins (load order `Krowi_AchievementFilter.toc:59,61`).
- `Settings/Migrations.lua:294-332` (migration 3) drops the `Refresh` and `Ignore` flags older versions saved in filter profiles; the Settings slice owns it.
- `Tests/Tests.lua:42-44,540-556` and `Tests/Pictures.lua:361-364,878-880` write `KrowiAF_DebugTable.Tests`, `.TestRequest`, `.Pictures`, `.PicturesRestore`, `.PicturesRestoreProfile` into the shipped saved variable (Tests are in the `.toc`, line 68).
- Other slash commands outside this slice: `/kaf` (`Options/Window/Window.lua:147`), `/kaftest` (`Tests/Tests.lua:505`), `/kaftimeline` (`Features/EventReminders/Timeline/Timeline.lua:1899`).
- `Options/General.lua:194-205` installs another `WorldMapFrame.OnMapChanged` print hook each time the option is used with debug mode off.
- The Zygor plugin (`Plugins/ZygorGuidesViewer.lua:3-4`) targets an addon absent from `## OptionalDeps`. `Plugins/AchievementsTabFixes.lua:28-29,56-60` is KAF's own plugin: it declares `plugins.achievementsTabFixes.renameExplorationDragonIslesCategory` and replaces `addon.Data.LoadBlizzardTabAchievements` with a wrapper (Retail).
- `Options/General.lua:565-567` defines a global function `RefreshOptions`.
- This slice's `Api/` writes into tables the Data slice owns: `addon.Data.Achievements` and `AchievementIds` (`Api/AchievementDataApi.lua:39-40`), `Categories` (`Api/CategoryDataApi.lua:27`), `BuildVersions` (`Api/BuildVersionDataApi.lua:74`), `Events` (`Api/EventDataApi.lua:38`), `Maps` (`Api/ZoneDataApi.lua:39`).
- `addon.Gui.Tabs` (written by `KrowiAF_RegisterTabButton`, `Api/API.lua:157-158`) is created in `Gui/Gui.lua:2-5`.
- Feature-declared settings beyond the switches (`Defaults` in `AddOptions`, declared at `Features.lua:143-151,155-157`) belong to the Features slice.
- `KrowiAF_SelectAchievement` and `KrowiAF_SelectCategory` set and clear `AlwaysVisible` on achievement and category objects around a redraw (`Api/API.lua:23,57,113-127`); an error in between leaves it set until the next select of that achievement.