# Slice SET

## Entries

### SET-001 options.OptionsTable.args.Credits
- **Category:** STATIC
- **Location:** `Options/Credits.lua:1-63`
- **Clients:** Retail, Classic (Options/Files.xml:8, loaded from `Krowi_AchievementFilter.toc:47` on every client)
- **Shape:** AceConfig-style group "Credits" with three inline groups whose rows are generated at `credits.PostLoad` from Krowi_Util's credit lists:
  ```
  { type = "group", name = L["Credits"], args = {
      SpecialThanks = { inline group, args = { Name<i> = { type = "description", name = <string> } } },
      Donations     = { ... same ... },
      Localizations = { ... same ... } } }
  ```
- **Default:** rows from `addon.Util.Credits.GetSpecialThanksAsTable/GetDonationsAsTable/GetLocalizationsAsTable` (`Options/Credits.lua:15,24,33`)
- **Lifetime:** rebuilt on every load (`credits.PostLoad`, `Options/Credits.lua:14-41`, run from `Options/Options.lua:28-30`)
- **Writers:** `credits.PostLoad` (`Options/Credits.lua:14-41`)
- **Readers:** options window section `about` (`Options/Window/Map.lua:226-234`); registry `KrowiAF_Credits` (`Options/Credits.lua:10-12`)
- **Flags:** none
- **Notes:** the name lists live in the embedded Krowi_Util library, not in this addon.

### SET-002 options.OptionsTable.args.General.args.Info (infoOptions)
- **Category:** STATIC
- **Location:** `Options/General.lua:231-278`
- **Clients:** Retail, Classic
- **Shape:** Version, Build, Author descriptions (from `addon.Metadata`), and three link buttons that open an external-link popup: Discord (`addon.Util.Constants.DiscordInviteLink`), CurseForge (`addon.Metadata.CurseForge`), Wago (`addon.Metadata.Wago`).
- **Default:** as built at file load (`Options/General.lua:231-278`)
- **Lifetime:** static
- **Writers:** not found (built once)
- **Readers:** options window section `about` > Links (`Options/Window/Map.lua:221-225`, Discord/CurseForge/Wago only); Version/Build/Author are not mapped in the window (the about help text shows them instead, `Options/Window/Help/Help.lua:286`)
- **Flags:** none
- **Notes:** each button calls `LibStub("Krowi_PopupDialog_2").ShowExternalLink(url)` (`Options/General.lua:255,267,273`).

### SET-003 BINDING_NAME_KrowiAF_OPEN_CAT_Current_Zone
- **Category:** EXTERNAL
- **Location:** `Options/General.lua:15-22`
- **Clients:** Retail, Classic
- **Shape:** global string `_G["BINDING_NAME_KrowiAF_OPEN_CAT_Current_Zone"]` = L["Open"] .. " " .. L["Current Zone"] .. " " .. L["Category"]; the same text kept in the file-local `openCurrentZoneCategoryName` (label of the custom key binding row, `Options/General.lua:408-411`).
- **Default:** set in `general.PostLoad` (`Options/General.lua:20-21`)
- **Lifetime:** session (set at every load)
- **Writers:** `general.PostLoad` (`Options/General.lua:16-22`)
- **Readers:** the game's Key Bindings UI (binding name); the custom key binding row (`Options/General.lua:410`)
- **Flags:** none
- **Notes:** the binding itself (`KrowiAF_OPEN_CAT_Current_Zone`) is declared outside this slice.

### SET-004 MicroButtonSetKeybindFunc (Set Keybind / "Bind to Y" button)
- **Category:** EXTERNAL
- **Location:** `Options/General.lua:49-55`, row `Options/General.lua:354-359`
- **Clients:** Retail, Classic
- **Shape:** execute button: binds the key `Y` to the `BindingName` of the tab chosen in `window.microButtonTab` (`KrowiAF_SavedData.Tabs[index].BindingName`, read through `addon.SavedVariables.SavedData.Get("Tabs")`, `Options/General.lua:50`), then `SaveBindings(GetCurrentBindingSet())`.
- **Default:** none
- **Lifetime:** writes the game's key bindings (saved by the game)
- **Writers:** `SetBinding("Y", tab.BindingName)` (`Options/General.lua:52`), `SaveBindings` (`Options/General.lua:53`)
- **Readers:** the game
- **Flags:** none
- **Notes:** shown in section `window` > Opening the window with button text L["Bind to Y"] (`Options/Window/Map.lua:48`). Does nothing when the chosen tab has no `BindingName` (`Options/General.lua:51`). Calls `SetBinding` directly with no binding context, unlike `options.SetKeyBinding` (SET-022).

### SET-005 screenshotModeFrame / screenshotModeCloseButton
- **Category:** UI
- **Location:** `Options/General.lua:57-81`
- **Clients:** Retail, Classic
- **Shape:** a full-screen black frame on `UIParent` (texture `Media/Black`) and a 200x22 "Close Screenshot Mode" button at TOPRIGHT; created on first use, shown again on later uses; the button hides both.
- **Default:** nil until the Screenshot Mode button is pressed (`Options/General.lua:57`)
- **Lifetime:** session
- **Writers:** `HandleScreenshotMode` (`Options/General.lua:58-81`), from the Debug row ScreenshotMode (`Options/General.lua:471-476`)
- **Readers:** not found (display only)
- **Flags:** none
- **Notes:** the close button text is hard-coded English (`Options/General.lua:71`). Shown in section `advanced` without the debug gate (`Options/Window/Map.lua:206`).

### SET-006 KrowiAF_ExportedCriteria
- **Category:** RUNTIME
- **Location:** `Options/General.lua:83-103`
- **Clients:** Retail, Classic
- **Shape:** global array of every criterion of every achievement id the addon knows:
  ```
  { { AchievementId = number, CriteriaIndex = number, CriteriaString = string, CriteriaType = number,
      Flags = number, AssetId = number, CriteriaId = number }, ... }
  ```
- **Default:** nil until Export Criteria is pressed
- **Lifetime:** session (a plain global, not a saved variable)
- **Writers:** `ExportCriteria` (`Options/General.lua:83-103`), debug row ExportCriteria (`Options/General.lua:483-488`)
- **Readers:** not found in code; meant for `/dump KrowiAF_ExportedCriteria` (`Options/General.lua:102`)
- **Flags:** none
- **Notes:** a developer tool, shown only while debug info is on (`Options/Window/Map.lua:208`).

### SET-007 Debug action buttons (General page, Debug group)
- **Category:** UI
- **Location:** `Options/General.lua:105-229`, rows `Options/General.lua:453-551`
- **Clients:** Retail, Classic
- **Shape:** execute rows, each opening or filling something:
  - Export Missing Achievements: text frame (`addon.Gui.TextFrame:Get`) with a Lua snippet per uncategorized achievement, reward type guessed from the reward text (English markers "Title:", "Mount:", ...) and a chat print of the count (`Options/General.lua:105-173`)
  - Export Removed Achievements: snippet per achievement id whose `GetAchievementInfo` 16th value is false, with the category path (`Options/General.lua:175-192`); prints "Missing achievements found:" (same wording as the missing export, `Options/General.lua:189`)
  - Export to CSV: `Id;Name;Description;Obtainable;Completed;Points;Rewards` for every existing non-guild, non-statistic achievement (`Options/General.lua:215-229`)
  - Export Taint Diagnostics: `KrowiAF_DebugTable.TaintDiagnostics.Sessions`, read through `addon.SavedVariables.DebugTable.Get("TaintDiagnostics")`, serialized (`Options/General.lua:207-213`), disabled while the probe has no data (`Options/General.lua:538`)
  - Map Verifier: `addon.Gui.MapVerifier.Open()` (`Options/General.lua:542-547`)
  - Screenshot Mode (SET-005), Export Criteria (SET-006), Print map info w/o reload (SET-008)
- **Default:** none
- **Lifetime:** session
- **Writers:** the button funcs listed above
- **Readers:** the player (text frames)
- **Flags:** none
- **Notes:** all but Screenshot Mode, Enable taint diagnostics and Export Taint Diagnostics are hidden unless `advanced.debugInfo` is on (`Options/Window/Map.lua:204-218`, `ShowIf`; `Options/Window/Source.lua:215-218`). The Map Verifier button text is hard-coded English (`Options/General.lua:544-545`).

### SET-008 PrintMapInfoWithoutReload hook (WorldMapFrame OnMapChanged)
- **Category:** EXTERNAL
- **Location:** `Options/General.lua:194-205`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc(WorldMapFrame, "OnMapChanged", ...)` printing `mapID` and map name to chat on every map change; then sets `advanced.printMapInfo` to true.
- **Default:** not hooked until the button is pressed
- **Lifetime:** session (the hook); the setting it writes is saved (SET-067)
- **Writers:** debug row PrintMapInfoWithoutReload (`Options/General.lua:514-519`)
- **Readers:** the game calls the hook
- **Flags:** none
- **Notes:** returns without hooking when debug info is on (`Options/General.lua:195-197`), because the login already hooked it then (`Krowi_AchievementFilter.lua:112-117`). Each press adds another hook (no guard), so pressing twice prints every map twice.

### SET-009 Open Current Zone Category key binding (two key slots)
- **Category:** SETTING
- **Location:** `Options/General.lua:404-425`
- **Clients:** Retail, Classic
- **Shape:** a description row plus two `keybinding` rows; get `GetBindingKey("KrowiAF_OPEN_CAT_Current_Zone")` (first or second key), set `options.SetKeyBinding(value, "KrowiAF_OPEN_CAT_Current_Zone", slot)`. Shown in section `keys` > Categories (`Options/Window/Map.lua:191-193`) as one row with two slots (`Options/Window/Source.lua:346-359`).
- **Default:** no key: `Bindings.xml:20-22` declares the binding (runs `KrowiAF_OpenCurrentZone(true)`) without a default key
- **Lifetime:** saved by the game in its key bindings (not in a KrowiAF saved variable)
- **Writers:** `options.SetKeyBinding` (`Options/Options.lua:78-98`)
- **Readers:** the game; the rows' get (`Options/General.lua:415,421`)
- **Flags:** none
- **Notes:** the tabs' own binding rows are injected by `Api/TabDataApi.lua:55-85` (outside this slice) into `General.args.KeyBinding.args.Keybindings.args.Tabs`.

### SET-010 options.OptionsTable.args.General (General page tree)
- **Category:** STATIC
- **Location:** `Options/General.lua:280-563`
- **Clients:** Retail, Classic
- **Shape:** tab group with Info (SET-002), Icon (Minimap, WorldMap rows), KeyBinding (General: ResetView, MicroButton, Modifiers; Keybindings: Tabs, Custom), Filters (ResetFilters), Debug (Debug). Option rows are the settings among SET-050..SET-160, listed under their keys; features add modifier rows to `KeyBinding.args.General.args.Modifiers` (`Options/General.lua:390`).
- **Default:** built at file load
- **Lifetime:** static tree, extended at load by injection (`addon.InjectOptions:AddTable`)
- **Writers:** this file; `Api/TabDataApi.lua:55-85` (tab key bindings); features (`Options/General.lua:390`)
- **Readers:** `options.Registry` under `addon.Metadata.Title` (`Options/General.lua:11-13`); `general.PostLoad` (`Options/General.lua:17`); the options window through `Options/Window/Map.lua` paths
- **Flags:** none
- **Notes:** `general.OnProfileChanged` re-runs `addon.ChangeAchievementMicroButtonOnClick()` after an options-profile switch, copy or reset (`Options/General.lua:26-28,566-568`).

### SET-011 Adjustable categories action buttons (Clear all, Copy Account Wide to Character, Include all)
- **Category:** UI
- **Location:** `Options/Layout.lua:87-98,117-128,153-159,199-219,238-244`
- **Clients:** Retail, Classic
- **Shape:** three execute rows:
  - Watch List Clear all: confirm question names the character's or the account-wide list depending on `categories.watchList.characterSpecific` (`Options/Layout.lua:123-126`); empties the Watch List tree and calls `addon.SpecialCategories.ClearWatchedAchievements()` (`Options/Layout.lua:87-98`), which unwatches every id in `KrowiAF_Achievements.Watched` that the data has through the owner's `SetWatched(achievement, false)` (`Data/SpecialCategories.lua:87-91`, `SavedVariables/Achievements.lua:290-321`): with Character Specific on only this character's id is removed from each entry, else only `AccountWide`; an id the data lacks is skipped (`SetWatched` returns on nil)
  - Watch List Copy Account Wide to Character: `addon.SpecialCategories.CopyAccountWideToCharacter`, disabled unless Character Specific is on (`Options/Layout.lua:153-159`); sets this character's id on every entry of `KrowiAF_Achievements.Watched`, not only the account-wide ones (`SavedVariables/Achievements.lua:282-288`), then reloads the Watch List (`Data/SpecialCategories.lua:94-101`)
  - Excluded Include all: confirm L["Include all Question"]; includes every id in the saved exclusions read through `addon.SavedVariables.SavedData.Get("ExcludedAchievements")` (each `achievement:Include()` clears `IsExcluded` and removes its id through the owner's `Include`, `Objects/Achievement.lua:137-140`), then removes the key with the owner's `ClearExcluded()` (`Options/Layout.lua:199-219`, `SavedVariables/SavedData.lua:202-208`)
- **Default:** none
- **Lifetime:** writes saved data owned by other slices through their owners (`KrowiAF_SavedData.ExcludedAchievements`, `KrowiAF_Achievements.Watched`)
- **Writers:** the row funcs above
- **Readers:** the player
- **Flags:** none
- **Notes:** Clear all and Include all refuse with a chat line while the special categories are still loading (`Options/Layout.lua:88-91,200-203`). Include all before the window was ever opened only deletes the saved list (`Options/Layout.lua:206-209`). While `KrowiAF_Achievements` waits for its conversion (migration 4 failed or migration 1 waits) the owner works on a stand-in, so Clear all and Copy change only that session's list and nothing of it is saved (`SavedVariables/Achievements.lua:21`, `SavedVariables/Owner.lua:187-198`, `Settings/Migrations.lua:447-452`). Shown in section `categories` > Watch List / Excluded (`Options/Window/Map.lua:77-82`).

### SET-012 Layout dropdown choice texts (achievementPointsDisplays, criteriaBehaviour, guideWaypointProviders, guideActionStyles)
- **Category:** STATIC
- **Location:** `Options/Layout.lua:297-322`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  achievementPointsDisplays = { [1] = L["Account wide (default)"], [2] = L["Character / Account wide"], [3] = L["Character only"] }
  criteriaBehaviour         = { [1] = L["Overflow"], [2] = L["Truncate"], [3] = L["Flexible"] }
  guideWaypointProviders    = { [1] = L["Map pin and TomTom"], [2] = L["Map pin"], [3] = "TomTom" }
  guideActionStyles         = { [1] = L["Icons"], [2] = L["Text links"] }
  ```
  keys are `addon.Enum` numbers (SET-161).
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** rows of `window.pointsFormat`, `achievements.objectives.criteriaBehaviour`, `guides.waypointProvider`, `guides.actionStyle` (`Options/Layout.lua:669-675,1030-1040,1009-1014,1003-1008`)
- **Flags:** none
- **Notes:** the label "Account wide (default)" sits on choice 1 (Account), but the declared default is 2, CharacterAndAccount (`Settings/Declarations.lua:106`).

### SET-013 Window position reset buttons (Achievement Window, Calendar)
- **Category:** UI
- **Location:** `Options/Layout.lua:550-560,567-577`
- **Clients:** Retail, Classic
- **Shape:** execute rows; each loads `Blizzard_AchievementUI` if needed, then `AchievementFrame:ResetPosition()` or `KrowiAF_AchievementCalendarFrame:ResetPosition()`, which write the default place into `KrowiAF_SavedData.RememberLastPosition` through the owner's `SetPosition` (`SavedVariables/SavedData.lua:225-232`; `Gui/Gui.lua:14-20`: AchievementWindow X=96, Y=-116; `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`: Calendar X=150, Y=-80) and move the frame there.
- **Default:** none
- **Lifetime:** writes `KrowiAF_SavedData.RememberLastPosition` (account-wide, owned by another slice)
- **Writers:** the two funcs above
- **Readers:** the player
- **Flags:** none
- **Notes:** drawn after the Remember position check boxes as their `With` option (`Options/Window/Map.lua:41-42`).

### SET-014 startTimeAndEndTimeDateTimeFormats / startTimeAndEndTimeDateTimeValues (date format presets)
- **Category:** STATIC
- **Location:** `Options/Layout.lua:485-513`
- **Clients:** Retail, Classic
- **Shape:** two parallel arrays built at file load:
  ```
  formats = { "%d/%m/%Y %R" (the declared default), L["%d/%m/%Y %I:%M %p"], L["%m/%d/%Y %R"], L["%m/%d/%Y %I:%M %p"],
              L["%Y/%m/%d %R"], L["%Y/%m/%d %I:%M %p"], L["%c"], L["%m/%d/%Y %R"] }
  values  = { date(format, time()) for the first 7 ..., "Custom" }
  ```
- **Default:** built at file load (`Options/Layout.lua:496-504`)
- **Lifetime:** static (the sample dates are the moment the file loaded)
- **Writers:** `AddFormat` (`Options/Layout.lua:487-490`)
- **Readers:** the Presets select row (`Options/Layout.lua:1250-1259`), `StartTimeAndEndTimePresetsGet` (`Options/Layout.lua:506-513`)
- **Flags:** none
- **Notes:** the 8th entry "Custom" (not translated) maps to the same format as entry 3 (`Options/Layout.lua:498,504`). Picking Custom writes `L["%m/%d/%Y %R"]`, and the get then returns 3, the first match (`Options/Layout.lua:507-511`), so the dropdown jumps to preset 3. The get shows Custom only for a format matching no preset (`Options/Layout.lua:512`).

### SET-015 options.OptionsTable.args.Layout (Layout page tree)
- **Category:** STATIC
- **Location:** `Options/Layout.lua:530-1419`
- **Clients:** Retail, Classic
- **Shape:** tab group with Window, Tabs, Header, Search, Summary, Categories, AdjustableCategories, Achievements (Style, Tooltip, TemporarilyObtainable), Calendar, Criteria; rows are the settings below. Dynamic parts: Tabs Order/Show (from `Api/TabDataApi.lua:128-153`), Header Tooltip SortPriority (from `Gui/WindowFrames/AchievementFrameHeader.lua:187-214`), AdjustableCategories (SET-157 rows, `Options/Layout.lua:268-295`).
- **Default:** built at file load
- **Lifetime:** static tree extended by injection at load
- **Writers:** this file; `Options/Options.lua:100-103` and `Data/Data.lua:142-144` change slider maxima at runtime; plugins disable rows (`Plugins/ElvUI.lua:643-645`, `Plugins/EllesmereUI.lua:913-926`, `Plugins/GW2_UI/GW2_UI.lua:1060`)
- **Readers:** registry `KrowiAF_Layout` (`Options/Layout.lua:11-13`); `KrowiAF_GetOptions.GetTable` (`Api/API.lua:164-175`); the options window
- **Flags:** none
- **Notes:** `layout.OnProfileChanged` runs `RefreshOptions` (`Options/Layout.lua:40-42,1424-1438`): fixes the first weekday (no calendar load), and when the achievement window is loaded redraws tabs, re-anchors the header, redraws Watch List, Tracking and Excluded trees. A commented-out option "Show Other Faction Warband as Completed" remains (`Options/Layout.lua:923-934`).

### SET-016 addon.Options.OptionsTables
- **Category:** RUNTIME
- **Location:** `Options/Options.lua:10`
- **Clients:** Retail, Classic
- **Shape:** array of page modules `{ RegisterOptionsTable = fn?, PostLoad = fn?, OnProfileChanged = fn? }` in load order: General, Layout, Profiles, Plugins, Credits (`Options/*.lua:6`), then the Features page (`Features.lua:97-101`).
- **Default:** `{}` (`Options/Options.lua:10`)
- **Lifetime:** session
- **Writers:** `tinsert` in each page file (`Options/General.lua:6`, `Options/Layout.lua:6`, `Options/Profiles.lua:5`, `Options/Plugins.lua:6`, `Options/Credits.lua:6`, `Features.lua:97`)
- **Readers:** `options:Load` (`Options/Options.lua:23-35`), which registers each page, runs its PostLoad and subscribes its OnProfileChanged to the options profile system
- **Flags:** none
- **Notes:** none

### SET-017 options.WidthMultiplier
- **Category:** STATIC
- **Location:** `Options/Options.lua:11`
- **Clients:** Retail, Classic
- **Shape:** number: `200 / 170` on Retail-interface clients (`addon.Util.IsModern`), `1` elsewhere.
- **Default:** as above
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `injectOptions.AdjustedWidth` (`Libs/Krowi_Util/Options/InjectOptions.lua:21-23`), which sizes every option row's `width` (`Options/General.lua:9`, `Options/Layout.lua:9`)
- **Flags:** none
- **Notes:** a width factor from the AceConfig pages (`Options/Options.lua:11` comment); the options window's sources (`Options/Window/Source.lua`) do not read `width`.

### SET-018 options.OptionsTable (root)
- **Category:** STATIC
- **Location:** `Options/Options.lua:12-17`
- **Clients:** Retail, Classic
- **Shape:** `{ name = addon.Metadata.Title, type = "group", childGroups = "tab", args = { General, Layout, Profiles, Plugins, Credits, Features } }`
- **Default:** empty args at `Options/Options.lua:12-17`, filled by the page files
- **Lifetime:** static tree, built at load
- **Writers:** page files (`Options/General.lua:553`, `Options/Layout.lua:1404`, `Options/Profiles.lua:43`, `Options/Plugins.lua:12`, `Options/Credits.lua:43`, `Features.lua:96`); `addon.InjectOptions` paths
- **Readers:** `Options/Window/Source.lua:12-14` (every window row resolves here), `Options/Window/Model.lua:31-37`
- **Flags:** none
- **Notes:** the options window reads the AceConfig-shaped tree itself; AceConfig is no longer loaded (`Options/Options.lua:41-44`).

### SET-019 options.Defaults
- **Category:** STATIC
- **Location:** `Options/Options.lua:19-21`
- **Clients:** Retail, Classic
- **Shape:** `{ profile = { Plugins = {}, Tabs = {}, AdjustableCategories = {}, EventReminders = {} } }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** `injectOptions:AddDefaults` (`Libs/Krowi_Util/Options/InjectOptions.lua:70-77`), exposed to other addons as `KrowiAF.UtilApi.InjectOptions` (`Api/UtilApi.lua:4`); no caller in the shipped tree
- **Readers:** `injectOptions:DefaultsExists` (`Libs/Krowi_Util/Options/InjectOptions.lua:79-86`); no settings code reads it ("nothing reads it", `Options/Options.lua:20`)
- **Flags:** none
- **Notes:** kept so an outside addon calling the old defaults API does not error (`Options/Options.lua:19-20`).

### SET-020 string.KAF_InjectAddonName / string.KAF_AddDefaultValueText
- **Category:** EXTERNAL
- **Location:** `Options/Options.lua:37-39,61-71`
- **Clients:** Retail, Classic
- **Shape:** two functions added to Lua's global `string` library table (so every string gets `:KAF_...` methods): `KAF_InjectAddonName` replaces `{addonName}` with the title; `KAF_AddDefaultValueText(str, key, values, a, b)` appends Krowi_Util's "Default value:" line from the declared default of `key` (a map entry's registered default, or element `a` of an object).
- **Default:** set at file load
- **Lifetime:** session
- **Writers:** `Options/Options.lua:37,61`
- **Readers:** nearly every option row description (`Options/General.lua`, `Options/Layout.lua`, `Api/TabDataApi.lua:150`, `Gui/WindowFrames/AchievementFrameHeader.lua:205`); `Options/Window/Source.lua:70-95` parses the line back out
- **Flags:** none
- **Notes:** `KAF_AddDefaultValueText` errors for an undeclared key (`Options/Options.lua:63`).

### SET-021 options.Registry (registered)
- **Category:** RUNTIME
- **Location:** `Options/Options.lua:45-55`
- **Clients:** Retail, Classic
- **Shape:** `registered = { [appName: string] = optionsTable }`; names: `addon.Metadata.Title` (General), `KrowiAF_Layout`, `KrowiAF_Profiles`, `KrowiAF_Plugins`, `KrowiAF_Credits`, `KrowiAF_Features`.
- **Default:** `{}` (`Options/Options.lua:47`)
- **Lifetime:** session
- **Writers:** each page's `RegisterOptionsTable` (`Options/General.lua:11-13`, `Options/Layout.lua:11-13`, `Options/Profiles.lua:38-41`, `Options/Plugins.lua:8-10`, `Options/Credits.lua:10-12`, `Features.lua:98-100`)
- **Readers:** `KrowiAF_GetOptions.GetTable` (`Api/API.lua:166-174`), `Data/Data.lua:142`, `Options/General.lua:17`, `Options/Layout.lua:1256`, `Options/Options.lua:101`
- **Flags:** none
- **Notes:** none

### SET-022 options.SetKeyBinding / strayContexts
- **Category:** EXTERNAL
- **Location:** `Options/Options.lua:73-98`
- **Clients:** Retail, Classic
- **Shape:** binds `key` to `command` in slot 1 or 2 in the command's binding context (`C_KeyBindings.GetBindingContextForAction`), keeping the other slot; an empty key clears the slot; clears keys the command has in the stray contexts `{ "HousingEditor", "HousingEditorBasicDecorMode" }`; then `SaveBindings(GetCurrentBindingSet())`.
- **Default:** none
- **Lifetime:** writes the game's key bindings
- **Writers:** `SetBinding` (`Options/Options.lua:82,87,93`), `SaveBindings` (`Options/Options.lua:97`)
- **Readers:** callers: `Options/General.lua:416,422`, `Api/TabDataApi.lua:74,82`, `Features/EventReminders/Options.lua:877`
- **Flags:** none
- **Notes:** the stray-context clean-up removes keys that an older version bound into housing contexts by passing the slot as context (`Options/Options.lua:74-77`).

### SET-023 options.OptionsTable.args.Plugins (Plugins page)
- **Category:** STATIC
- **Location:** `Options/Plugins.lua:1-16`
- **Clients:** Retail, Classic
- **Shape:** empty group "Plugins"; plugins inject their own groups (outside this slice).
- **Default:** `args = {}`
- **Lifetime:** static tree extended at load
- **Writers:** `KrowiAF.PluginsApi:InjectPluginOptions` (`Krowi_AchievementFilter.lua:36`, outside slice)
- **Readers:** options window section `plugins`, every child group as a heading (`Options/Window/Map.lua:195-197`; `Options/Window/Source.lua:433-442`)
- **Flags:** none
- **Notes:** none

### SET-024 Settings profile (options profile system) of the character
- **Category:** SETTING
- **Location:** `Options/Profiles.lua:18-36`; store `Settings/Store.lua:438-510`
- **Clients:** Retail, Classic
- **Shape:** Krowi_Options' Profiles element for the set `{ Id = "profiles.Options", NeedsReload = true, List, Current, Switch, Copy, Delete, Reset }` (`Options/Profiles.lua:18-29`). The choice is stored per character key `"<name> - <realm>"` in `KrowiAF_Settings.Options.ProfileOf`; a character on "Default" has no entry (`Settings/Store.lua:459`). Actions: Switch (creates the profile when the name is new, `Settings/Store.lua:453-463`), Copy From (wipes the current profile and merges the other in, `Settings/Store.lua:466-479`), Delete (not the active one; characters on it go back to Default, `Settings/Store.lua:482-499`), Reset (empties the current profile, `Settings/Store.lua:502-510`). The library asks before Copy From, Delete and Reset (`Options/Profiles.lua:7-9`).
- **Default:** "Default" (`Settings/Store.lua:550`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.ProfileOf[character]`, per character)
- **Writers:** `settings.SetProfile`, `CopyProfile`, `DeleteProfile`, `ResetProfile` (`Settings/Store.lua:453-510`), from the Profiles element
- **Readers:** `settings.Load` (`Settings/Store.lua:545-553`); `settings.Profiles`/`CurrentProfile` (`Settings/Store.lua:438-450`)
- **Flags:** none
- **Notes:** every action lights the window's reload bar (`NeedsReload`, `Options/Profiles.lua:21`), because features switch per profile. After each action the store fires change events for keys whose value differs and every page's OnProfileChanged (`Settings/Store.lua:393-426`; SET-010, SET-015 Notes). Shown in section `profiles` under L["Settings profile"] (`Options/Window/Map.lua:198-202`). Profile names are sorted, and the list always contains the current name (`Settings/Store.lua:438-445`).

### SET-025 Filters profile (filters profile system) of the character
- **Category:** SETTING
- **Location:** `Options/Profiles.lua:18-36`; store `Settings/Store.lua:438-510`
- **Clients:** Retail, Classic
- **Shape:** as SET-024 with `Id = "profiles.Filters"`, `NeedsReload = false` (`Options/Profiles.lua:21`); stored in `KrowiAF_Settings.Filters.ProfileOf`. A filters profile holds the `filters` and `search` objects declared in `Filters.lua:51` and `SearchOptions.lua:17` (outside this slice).
- **Default:** "Default" (`Settings/Store.lua:550`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Filters.ProfileOf[character]`, per character)
- **Writers:** as SET-024
- **Readers:** as SET-024; `Filters.lua:145` refreshes the filters on a filters-profile change
- **Flags:** none
- **Notes:** the filters database is created during the options load: `profiles.RegisterOptionsTable` calls `addon.Filters:Load()` (`Options/Profiles.lua:38-41`). Shown in section `profiles` under L["Filters profile"] (`Options/Window/Map.lua:201`). The Profiles page itself (`Options/Profiles.lua:43-47`) has no rows.

### SET-026 addon.Options.Window.Changelog
- **Category:** STATIC
- **Location:** `Options/Window/Changelog.lua:5-25`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { Version = "107.1", Parts = { { Heading = "Added"|"Changed"|"Fixed", Lines = { "- ..." } } } }
  ```
- **Default:** generated at release from the top entry of `_Packaging/Changelog.md` (`Options/Window/Changelog.lua:3-4`)
- **Lifetime:** static
- **Writers:** a release tool (outside the shipped code)
- **Readers:** `OverviewElements` (`Options/Window/Window.lua:90-97`)
- **Flags:** none
- **Notes:** English only, on every locale (`Options/Window/Changelog.lua:4`).

### SET-027 addon.Options.Window.Help (help pages per section)
- **Category:** STATIC
- **Location:** `Options/Window/Help/Help.lua:78-289`
- **Clients:** Retail, Classic (Retail-only blocks: Warband and Guide lines `Options/Window/Help/Help.lua:153,157`; GuidePanel picture `Options/Window/Help/Help.lua:218`)
- **Shape:**
  ```
  { [sectionId] = { Title = string, Blocks = { {Picture, Width, Height, TexCoords} | {Heading} | {Text} | {Term, Text} },
                    ShowMe = fn?, CanShowMe = fn?, ShowMeSecure = fn?, ShowMeNote = fn?, SecureLaid = fn? } }
  ```
  sections: overview, tabs, window, categories, summary, achievements, filters, search, tooltips, guides, calendar, maps, criteria, keys, plugins, profiles, advanced, about.
- **Default:** built at file load
- **Lifetime:** static; extended by features (`Features.lua:285`) and by ShowMe.lua (SET-031..SET-037)
- **Writers:** `Options/Window/Help/Help.lua:78-289`, `Options/Window/Help/ShowMe.lua:265-275,420-508`, `Features.lua:285,299,315`
- **Readers:** `window.Controller` `GetHelp` (`Options/Window/Window.lua:129`); `SectionCard` (`Options/Window/Window.lua:67`)
- **Flags:** none
- **Notes:** the criteria help says the feature is switched off (`Options/Window/Help/Help.lua:247-252`), matching SET-133..SET-136.

### SET-028 window.HelpMissingPictures
- **Category:** RUNTIME
- **Location:** `Options/Window/Help/Help.lua:17-26`
- **Clients:** Retail, Classic
- **Shape:** array of picture names asked for that `HelpPictures` lacks.
- **Default:** `{}` (`Options/Window/Help/Help.lua:17`)
- **Lifetime:** session
- **Writers:** `Picture` (`Options/Window/Help/Help.lua:22`)
- **Readers:** `Tests/Help.lua:123,260`
- **Flags:** none
- **Notes:** none

### SET-029 window.HelpBlocks
- **Category:** STATIC
- **Location:** `Options/Window/Help/Help.lua:68`
- **Clients:** Retail, Classic
- **Shape:** `{ Picture, Heading, Text, Term, Blocks, RetailOnly }` builder functions; `Text` may take a function, read each time the pane draws (`Options/Window/Help/Help.lua:32-41`).
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** feature help files (`Features/*/Help.lua`), `Features.lua:299,315`
- **Flags:** none
- **Notes:** none

### SET-030 addon.Options.Window.HelpPictures
- **Category:** STATIC
- **Location:** `Options/Window/Help/Pictures.lua:6-26`
- **Clients:** Retail, Classic
- **Shape:** `{ [name] = { Width = number, Height = number, TexCoords = { l, r, t, b } } }` for 19 pictures in `Media/Help` (CalendarDays ... Window).
- **Default:** generated (`Options/Window/Help/Pictures.lua:4-5`)
- **Lifetime:** static
- **Writers:** a generator tool (outside shipped code)
- **Readers:** `Picture` (`Options/Window/Help/Help.lua:19-26`)
- **Flags:** none
- **Notes:** MenuMain, PopOut, Reminders, RewardPreview are used by feature help files.

### SET-031 window.HelpScenes (Show me scenes) with tabPreference and ebonBladeResearch
- **Category:** STATIC
- **Location:** `Options/Window/Help/ShowMe.lua:15-18,168-263`
- **Clients:** Retail, Classic (the guides scene is wired only on Retail, `Options/Window/Help/ShowMe.lua:266`)
- **Shape:** `{ tabs, window, categories, summary, achievements, filters, search, tooltips, guides, calendar = fn(ready, arg) }`; `tabPreference = { "Expansions", "Achievements", "Events", "PvP", "Specials" }`; `ebonBladeResearch = 60962` (the achievement the guides scene opens).
- **Default:** static
- **Lifetime:** static; features add scenes (`Features.lua:302`)
- **Writers:** `Features.lua:302`
- **Readers:** the help pane's Show me (`Options/Window/Help/ShowMe.lua:265-275`); `Tests/Pictures.lua:29`
- **Flags:** none
- **Notes:** a scene picks the shown tab by `tabs.show` (`Options/Window/Help/ShowMe.lua:31-40`); the achievements and tooltips scenes pick an achievement the character earned recently (`GetLatestCompletedAchievements`), else any the addon knows (`Options/Window/Help/ShowMe.lua:87-101`). `ShowAchievement` (also in `window.ShowMeKit`) selects the achievement and waits for the list to draw its row with `WhenRowShown`, a retry of 20 tries every 0.05 s through `C_Timer.After`, then gives up silently (`Options/Window/Help/ShowMe.lua:134-141`, `Options/Window/Help/ShowMe.lua:58-71`, timer at `Options/Window/Help/ShowMe.lua:67`). Show me needs the cache built and no combat (`Options/Window/Help/ShowMe.lua:20-22`).

### SET-032 window.ShowMeKit
- **Category:** STATIC
- **Location:** `Options/Window/Help/ShowMe.lua:144-145`
- **Clients:** Retail, Classic
- **Shape:** `{ CanShow, Ready, PickAchievement, NotEarned, EarnedByMe, ShowAchievement, LoadAchievementUI }` functions.
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Features/*/Help.lua`, `Features.lua:303`
- **Flags:** none
- **Notes:** none

### SET-033 mapButton (Show me secure map button)
- **Category:** UI
- **Location:** `Options/Window/Help/ShowMe.lua:283,330-418,420-485`
- **Clients:** Retail, Classic
- **Shape:** `SecureActionButtonTemplate` button on `UIParent`, type "click", `clickbutton` = the minimap's map button (Retail-interface `MinimapCluster.ZoneTextButton`, else `MiniMapWorldMapButton`); laid by coordinates over the help pane's Show me button at DIALOG strata, level 2; fields `Owner`, `Close`, `ReleasePending`, `DebugTint` (red 35% texture shown in debug mode).
- **Default:** nil until the maps section's help is drawn (`Options/Window/Help/ShowMe.lua:447`)
- **Lifetime:** session
- **Writers:** `CreateMapButton`, `LayOver`, `PlaceOver`, `ReleaseMapButton`, `help.maps.ShowMeSecure` (`Options/Window/Help/ShowMe.lua:330-485`)
- **Readers:** `help.maps.SecureLaid` (`Options/Window/Help/ShowMe.lua:506-508`)
- **Flags:** none
- **Notes:** not laid while Blizzard's Settings window is open, the minimap button is missing, hidden, constrained or has no OnClick; then `ShowMeNote` shows the world-map key or "no key" text instead (`Options/Window/Help/ShowMe.lua:431-441,487-490`). PostClick closes the options window (`Options/Window/Help/ShowMe.lua:393-399`).

### SET-034 mapButton events (PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED)
- **Category:** EXTERNAL
- **Location:** `Options/Window/Help/ShowMe.lua:334-337,371,403-411`
- **Clients:** Retail, Classic
- **Shape:** `PLAYER_REGEN_DISABLED` registered while laid (`Options/Window/Help/ShowMe.lua:371`): releases the button before combat lockdown; `PLAYER_REGEN_ENABLED` registered when a release was asked in combat (`Options/Window/Help/ShowMe.lua:336`): releases after combat unless laid again.
- **Default:** none
- **Lifetime:** session
- **Writers:** `LayOver`, `ReleaseMapButton`
- **Readers:** OnEvent (`Options/Window/Help/ShowMe.lua:403-411`)
- **Flags:** none
- **Notes:** none

### SET-035 Show me button hooks (owner OnHide, OnEnter) and hookedOwners
- **Category:** EXTERNAL
- **Location:** `Options/Window/Help/ShowMe.lua:284,448-462`
- **Clients:** Retail, Classic
- **Shape:** `hookedOwners = setmetatable({}, {__mode = "k"})` (`[ownerFrame] = true`); per owner `HookScript("OnHide")` releases the secure button, `HookScript("OnEnter")` lays it again.
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `help.maps.ShowMeSecure` (`Options/Window/Help/ShowMe.lua:448-462`)
- **Readers:** same
- **Flags:** none
- **Notes:** the owner is the Krowi_Options library's pane button, not a Blizzard frame.

### SET-036 lastMapState
- **Category:** RUNTIME
- **Location:** `Options/Window/Help/ShowMe.lua:287-293`
- **Clients:** Retail, Classic
- **Shape:** string: the last debug message of the map route, printed once per change in debug mode.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `DebugMapState` (`Options/Window/Help/ShowMe.lua:288-293`)
- **Readers:** same
- **Flags:** none
- **Notes:** none

### SET-037 SettingsPanel OnShow / OnHide hooks
- **Category:** EXTERNAL
- **Location:** `Options/Window/Help/ShowMe.lua:494-503`
- **Clients:** Retail, Classic (only where `SettingsPanel.HookScript` exists)
- **Shape:** `SettingsPanel:HookScript("OnShow"/"OnHide", RefreshShowMe)`: refreshes the options window while it is shown.
- **Default:** hooked at file load
- **Lifetime:** session
- **Writers:** `Options/Window/Help/ShowMe.lua:501-502`
- **Readers:** the game
- **Flags:** none
- **Notes:** none

### SET-038 addon.Options.Window.Map.Groups
- **Category:** STATIC
- **Location:** `Options/Window/Map.lua:20-27`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { { Key = "window", Name = L["Achievement window"], Sections = { "tabs", "window", "categories", "summary", "achievements",
      "filters", "search", "tooltips", "guides", "calendar" }, Orders = { tabs = 10, ..., calendar = 120 } },
    { Key = "world", Name = L["Around the game"], Sections = { "maps", "criteria" }, Orders = {...} },
    { Key = "addon", Name = L["This addon"], Sections = { "keys", "plugins", "profiles", "advanced", "about" }, Orders = {...} } }
  ```
- **Default:** static
- **Lifetime:** static; features insert their sections at their Order (`Features.lua:103-115`)
- **Writers:** `Features.lua:106-115`
- **Readers:** `window.Controller` (`Options/Window/Window.lua:113`), `OverviewElements` (`Options/Window/Window.lua:98-103`)
- **Flags:** none
- **Notes:** none

### SET-039 addon.Options.Window.Map.Sections
- **Category:** STATIC
- **Location:** `Options/Window/Map.lua:28-236`
- **Clients:** Retail, Classic (no core entry carries `Retail`, so every core row shows on every client; `Options/Window/Source.lua:214,511-513`)
- **Shape:**
  ```
  { { Id, Name, Card, CardIcon?, CardPart?, ChangedIn?,
      Groups = { { Header, Note?, Kind? ("TabList"|"Grid"|"EachChild"|"Elements"), Entries = {
          { Path | Group | Families, Header?, With?, Pairs?, Parent?, ShowIf?, Label?, Button?, Indent?, Retail? } } } } } }
  ```
  `ChangedIn = "104.0"` only on `guides` (`Options/Window/Map.lua:153`).
- **Default:** static
- **Lifetime:** static; features append sections (`Features.lua:107`)
- **Writers:** `Features.lua:106-107`
- **Readers:** `Options/Window/Source.lua:516-529`, `Options/Window/Window.lua:33-45,83-85`, `Options/Window/Model.lua:40-59,65-116`
- **Flags:** none
- **Notes:** the debug rows' `ShowIf` hides them unless `advanced.debugInfo` is on (`Options/Window/Map.lua:207-217`); the Special categories grid has five fixed column titles (`Options/Window/Map.lua:67`).

### SET-040 window.Model (section Defaults, changed count) and resetOption
- **Category:** RUNTIME
- **Location:** `Options/Window/Model.lua:1-344`
- **Clients:** Retail, Classic
- **Shape:** functions over the window's options; the only state is `resetOption` (the option being reset, `Options/Window/Model.lua:242-260`). Player-facing: `ChangedCount(sectionId)` (rows differing from their derived default, the footer count) and `ResetSection(sectionId)` (sets each changed, settable row back to its derived default; returns whether one needs a reload) (`Options/Window/Model.lua:232-261`).
- **Default:** `resetOption = nil`
- **Lifetime:** session
- **Writers:** `model.ResetSection` (`Options/Window/Model.lua:247-261`)
- **Readers:** `window.Controller` (`Options/Window/Window.lua:130-131`); `Tests/Options.lua`
- **Flags:** none
- **Notes:** the rest (Coverage, CheckRoundTrip, Fingerprint, CheckDefaults, CheckDerivedDefaults, CheckChangedLines) serves the options test suite (`Options/Window/Model.lua:8-9`). A row whose reset raises still lets the others reset (`Options/Window/Model.lua:240-258`).

### SET-041 typeByAce / skippedKeys
- **Category:** STATIC
- **Location:** `Options/Window/Source.lua:97,313`
- **Clients:** Retail, Classic
- **Shape:** `typeByAce = { toggle, range, select, execute, input, keybinding = "key" }`; `skippedKeys = { SelectAll = true, DeselectAll = true }`.
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `source.NewOption`, `source.OptionAt`, `AddLeaves` (`Options/Window/Source.lua:128,301,340`)
- **Flags:** none
- **Notes:** none

### SET-042 Description suffix cache (reloadSuffix, defaultPrefix, reloadPlain)
- **Category:** RUNTIME
- **Location:** `Options/Window/Source.lua:60-67`
- **Clients:** Retail, Classic
- **Shape:** three strings: Krowi_Util's "requires reload" suffix, the "Default value:" prefix, and the uncoloured reload text.
- **Default:** nil until the first description is cleaned
- **Lifetime:** session
- **Writers:** `Suffixes` (`Options/Window/Source.lua:61-67`)
- **Readers:** `source.CleanDescription` (`Options/Window/Source.lua:70-95`)
- **Flags:** none
- **Notes:** a row is marked "needs reload" and its default text extracted by parsing its description (`Options/Window/Source.lua:70-95`).

### SET-043 byPath (option objects of the window)
- **Category:** RUNTIME
- **Location:** `Options/Window/Source.lua:99-304`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [path: string] = Option {
      Id, Path, Node, Chain, Type, Entry, Indent, Retail, Placeholder, Info, ParentPath, ShowIfPath, Confirm?,
      NeedsReload, DefaultText,           -- from the description, refreshed on each GetDescription
      DefaultComputed, HasDefault, Default -- the derived default, computed once } }
  ```
- **Default:** `{}` (`Options/Window/Source.lua:297`)
- **Lifetime:** session (built once per path)
- **Writers:** `source.OptionAt` (`Options/Window/Source.lua:298-304`), `Option:ComputeDefault` (`Options/Window/Source.lua:259-273`)
- **Readers:** window elements (`Options/Window/Source.lua:315-523`), `Options/Window/Model.lua`
- **Flags:** none
- **Notes:** the default of a row is derived by calling its own get with every setting at its default (`settings.WithDefaults`, `Options/Window/Source.lua:256-273`), not read from the declaration. `Option:Set` does nothing when the value equals the current one (`Options/Window/Source.lua:191-200`). A row is hidden when `Retail` and not Retail, when its ShowIf switch is off, or when a node is hidden; disabled when its Parent switch is off or a node is disabled (`Options/Window/Source.lua:213-228`). The tab list's arrows swap a slot with its neighbour (`Options/Window/Source.lua:394-419`).

### SET-044 Settings stub page frame
- **Category:** UI
- **Location:** `Options/Window/Stub.lua:10-42`
- **Clients:** Retail, Classic
- **Shape:** a frame with title, version, a line of text, an "Open options" button (calls `options.Open()`), and a line naming the other ways in (/kaf, minimap icon, filter menu).
- **Default:** created at file load (`Options/Window/Stub.lua:44`)
- **Lifetime:** session
- **Writers:** `CreateStub` (`Options/Window/Stub.lua:10-42`)
- **Readers:** Blizzard's Settings window (SET-045)
- **Flags:** none
- **Notes:** none

### SET-045 window.StubCategory (Settings > AddOns registration)
- **Category:** EXTERNAL
- **Location:** `Options/Window/Stub.lua:44-45`
- **Clients:** Retail, Classic
- **Shape:** `Settings.RegisterCanvasLayoutCategory(stubFrame, addon.Metadata.Title)` then `Settings.RegisterAddOnCategory`.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `Options/Window/Stub.lua:44-45`
- **Readers:** Blizzard's Settings window; `Tests/Options.lua:316`
- **Flags:** none
- **Notes:** the addon's one page in Blizzard's Settings; all options live in the addon's own window.

### SET-046 KrowiAF_SavedData.OptionsWindow
- **Category:** UI
- **Location:** `Options/Window/Window.lua:15-19,32-53,110-136`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    Seen = { [sectionId: string] = string },   -- addon version when the player last opened the section, e.g. ["guides"] = "107.1"
    LastSection = string?,                     -- written by Krowi_Options (Libs/Krowi_Options/WindowPage.lua:155)
    Window = {                                 -- written by Krowi_Options, shared by every Krowi addon
      Point = { point, relativePoint, x, y }?, Size = { w, h }?, PaneCollapsed = boolean?, SearchAll = boolean?,
      SearchBroad = boolean?, WideView = boolean?, Changed = number? }   -- Changed: time() of the change
  }
  ```
- **Default:** `{ Seen = {} }` created on first use: the owner's `Table("OptionsWindow")` makes the key (and the `KrowiAF_SavedData` table when absent), then `Seen` is filled in (`Options/Window/Window.lua:15-19`, `SavedVariables/Owner.lua:107-122`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow`, account); the key is declared with `Options/Window/Window.lua` as its writer (`SavedVariables/SavedData.lua:35`). When the saved file is from a newer format the owner is detached and this table is a session-only stand-in, nothing saved (`SavedVariables/Owner.lua:162-172`); it is not one of the keys that wait for migration 4 (`SavedVariables/SavedData.lua:18`), so it stays live while the conversion fails.
- **Writers:** `Saved` (`Options/Window/Window.lua:16-17`); `OnSectionShown` sets `Seen[id] = addon.Metadata.Version` (`Options/Window/Window.lua:121-123`); Krowi_Options writes `Window` and `LastSection` (`Libs/Krowi_Options/Krowi_Options.lua:65-72,275,380`; `Libs/Krowi_Options/WindowPage.lua:155`)
- **Readers:** `window.IsNew` (`Options/Window/Window.lua:33-38`), `window.Landing` (`Options/Window/Window.lua:48-53`), Krowi_Options (`Libs/Krowi_Options/Krowi_Options.lua:229-240,262-268`)
- **Flags:** DUPLICATE (`Window` is copied into every loaded Krowi addon's own options-window table, newest `Changed` wins: `Libs/Krowi_Options/Krowi_Options.lua:262-276`)
- **Notes:** a section is New while it has `ChangedIn` newer than its `Seen` version; only `guides` has one (`Options/Window/Map.lua:153`). The window lands on Overview while any section is New, else on `LastSection` (`Options/Window/Window.lua:48-53`). `Seen` entries are never removed. Krowi_Options keeps the table it first got from `Saved` for the session (`Libs/Krowi_Options/Krowi_Options.lua:137-143`).

### SET-047 window.Controller (the options window tab)
- **Category:** UI
- **Location:** `Options/Window/Window.lua:109-136`
- **Clients:** Retail, Classic
- **Shape:** Krowi_Options 2 window tab `CreateWindow{ TabName = "Achievement Filter", Saved, Groups, SectionName, IsNew, Landing, OnSectionShown, GetElements, GetHelp, ResetSection, ChangedCount, OnCreated }`; on creation the frame and its picture lightbox are registered to close on Escape (`Options/Window/Window.lua:132-135`).
- **Default:** created at file load
- **Lifetime:** session (its state in SET-046)
- **Writers:** `Options/Window/Window.lua:110`
- **Readers:** `options.Open` (`Options/Window/Window.lua:141-144`), `OpenSection` (`Options/Window/Window.lua:55-57`), `Options/Window/Help/ShowMe.lua:496-499`, `Features/DataManager/Transfer.lua:149`
- **Flags:** none
- **Notes:** the Overview page lists New sections as links, the changelog (SET-026), then every group as cards whose picture is the section's first help picture or its icon (`Options/Window/Window.lua:63-105`). The tab name is not translated.

### SET-048 /kaf slash command (SLASH_KAF1, SlashCmdList.KAF) and options.Open
- **Category:** EXTERNAL
- **Location:** `Options/Window/Window.lua:138-149`
- **Clients:** Retail, Classic
- **Shape:** `/kaf [sectionId]` opens the options window at that section when the first word, lower-cased, is "overview" or a known section id, else at the landing section.
- **Default:** registered at file load
- **Lifetime:** session
- **Writers:** `Options/Window/Window.lua:146-149`
- **Readers:** the game's chat; `options.Open` callers: `Icon.lua:25`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:213`, `Features/DataManager/DataManager.lua:18`, `Features/EventReminders/Options.lua:781`, `Features/PopOut/Options.lua:74`, stub button (`Options/Window/Stub.lua:32`)
- **Flags:** none
- **Notes:** none

### SET-049 Check records (old-to-new migration records)
- **Category:** RUNTIME
- **Location:** `Settings/Check.lua:1-237`
- **Clients:** Retail, Classic
- **Shape:** transient tables built during migration 1:
  ```
  record = { Section = "options"|"filters"|"search"|"profileOf"|"unread", Profile?, Path? = { segment... },
             System? = "options"|"filters", Character?, Variable? }
  old = { OptionsProfiles, OptionsProfileKeys, FiltersProfiles, FiltersProfileKeys, Search, CharacterProfile,
          FilterProfileNames, Unread = { { Variable, Path } } }
  ```
- **Default:** built per migration run (`Settings/Check.lua:81-131`)
- **Lifetime:** session (during `migrations.Load`)
- **Writers:** `check.Old`, `check.Records`, `check.Move` (`Settings/Check.lua:81-206`)
- **Readers:** `Settings/Migrations.lua:114-127,182-191,246` (SV slice)
- **Flags:** none
- **Notes:** an old account-scoped value is carried only from the logging-in character's old options profile; other profiles' copies are dropped as "account" (`Settings/Check.lua:169-198`). Search toggles (old `KrowiAF_SearchOptions`, Default profile only) are copied into every old filters profile (`Settings/Check.lua:91-101,145-147`). The migration itself is inventoried by the SV slice.

### SET-050 achievements.centerHeader
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:11`; row `Options/Layout.lua:913-917`
- **Clients:** Retail, Classic (no Retail flag on its row)
- **Shape:** boolean value, profile scope (options system). Shown: section `achievements` > Style and icons (`Options/Window/Map.lua:94-96`), label L["Center Header"], marked "requires a reload".
- **Default:** true (`Settings/Declarations.lua:11`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["achievements.centerHeader"]`, profile; only when not the default)
- **Writers:** row (`Options/Layout.lua:913`, store set `Settings/Store.lua:153`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `KrowiAF_AchievementButton_OnLoad` (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:4`): off left-aligns the achievement row's title
- **Flags:** none
- **Notes:** read only when a row button is created, hence the reload. Not the same as `window.centerHeader` (SET-142), which centres the window header.

### SET-051 achievements.compact
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:12`; row `Options/Layout.lua:908-912`
- **Clients:** Retail, Classic
- **Shape:** boolean value, profile scope. Shown: `achievements` > Style and icons, label L["Compact Achievements"], requires a reload.
- **Default:** false (`Settings/Declarations.lua:12`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row (`Options/Layout.lua:908`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `CreateScrollView` picks the Small or Normal row template (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:6`); `Tests/Pictures.lua:454`
- **Flags:** none
- **Notes:** none

### SET-052 achievements.factionIconAlpha
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:13`; row `Options/Layout.lua:946-951`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..1 step 0.01, profile scope. Shown: `achievements` > Style and icons, label L["Faction Icon Transparency"]; disabled while both faction icon toggles are off (`Options/Layout.lua:950`).
- **Default:** 0.2 (`Settings/Declarations.lua:13`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:507`; change listener redraws the list (`Options/Layout.lua:471-473`)
- **Flags:** none
- **Notes:** none

### SET-053 achievements.hideDateCompleted
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:14`; row `Options/Layout.lua:918-922`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Hide Date Completed"], requires a reload.
- **Default:** false (`Settings/Declarations.lua:14`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:454,466`
- **Flags:** none
- **Notes:** none

### SET-054 achievements.mouseWheelPanScalar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:15`; row `Options/Layout.lua:1047-1051`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `achievements` > Scrolling (`Options/Window/Map.lua:100-102`), label L["Mouse Wheel Scroll Speed"].
- **Default:** 1 (`Settings/Declarations.lua:15`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:83-84`; change listener (`Options/Layout.lua:426-440,445`)
- **Flags:** none
- **Notes:** none

### SET-055 achievements.objectives.criteriaBehaviour
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:16`; row `Options/Layout.lua:1030-1040`
- **Clients:** Retail, Classic
- **Shape:** number (dropdown drawn as radio), profile scope. Choices (`Settings/Enum.lua:11`, texts `Options/Layout.lua:307-311`): 1 = Overflow, 2 = Truncate, 3 = Flexible. Shown: `achievements` > Objectives (`Options/Window/Map.lua:97-99`), label L["Criteria Behaviour"].
- **Default:** 2 Truncate (`Settings/Declarations.lua:16`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:1039`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:318,320`
- **Flags:** none
- **Notes:** none

### SET-056 achievements.objectives.forceTwoColumns
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:17`; row `Options/Layout.lua:1019-1023`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Objectives, label L["Force two columns"], with its threshold drawn after the check box (`Options/Window/Map.lua:98`, Pairs).
- **Default:** true (`Settings/Declarations.lua:17`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:314`
- **Flags:** none
- **Notes:** none

### SET-057 achievements.objectives.forceTwoColumnsThreshold
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:18`; row `Options/Layout.lua:1024-1029`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..50 step 1, profile scope. Shown with SET-056, label L["Force two columns threshold"]; disabled while SET-056 is off.
- **Default:** 20 (`Settings/Declarations.lua:18`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:315` (two columns once the number of text criteria reaches it)
- **Flags:** none
- **Notes:** none

### SET-058 achievements.showAllianceFactionIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:19`; row `Options/Layout.lua:936-940`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Show Faction Faction Icon"] with "Alliance".
- **Default:** false (`Settings/Declarations.lua:19`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:508`; `Options/Layout.lua:950`; change listener (`Options/Layout.lua:471`)
- **Flags:** none
- **Notes:** none

### SET-059 achievements.showHordeFactionIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:20`; row `Options/Layout.lua:941-945`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Show Faction Faction Icon"] with "Horde".
- **Default:** false (`Settings/Declarations.lua:20`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:513`; `Options/Layout.lua:950`; change listener (`Options/Layout.lua:471`)
- **Flags:** none
- **Notes:** none

### SET-060 achievements.showTemporarilyObtainableIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:21`; row `Options/Layout.lua:953-957`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Show Temporarily obtainable Icon"].
- **Default:** true (`Settings/Declarations.lua:21`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:139`; change listener (`Options/Layout.lua:472`)
- **Flags:** none
- **Notes:** none

### SET-061 achievements.showWarbandIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:22`; row `Options/Layout.lua:963-967`
- **Clients:** Retail, Classic (the row shows on Classic too)
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Show Warband Icon"].
- **Default:** true (`Settings/Declarations.lua:22`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:160` (account-wide achievements only); change listener (`Options/Layout.lua:473`)
- **Flags:** none
- **Notes:** the help page's Warband line is Retail only (`Options/Window/Help/Help.lua:153`), the row is not.

### SET-062 achievements.temporarilyObtainableHeaderColors
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:23`; row `Options/Layout.lua:958-962`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Temporarily obtainable Header Colors"].
- **Default:** true (`Settings/Declarations.lua:23`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024); `Tests/Pictures.lua:381`
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:53`; change listener (`Options/Layout.lua:473`)
- **Flags:** none
- **Notes:** none

### SET-063 achievements.warbandHeaderColor
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:24`; row `Options/Layout.lua:968-972`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `achievements` > Style and icons, label L["Warband Header Color"].
- **Default:** true (`Settings/Declarations.lua:24`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024); `Tests/Pictures.lua:382`
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:32`; change listener (`Options/Layout.lua:473`)
- **Flags:** none
- **Notes:** none

### SET-064 advanced.debugInfo
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:25`; row `Options/General.lua:465-469`
- **Clients:** Retail, Classic
- **Shape:** boolean, account scope. Shown: section `advanced` > Debug (`Options/Window/Map.lua:205`), label L["Enable debug info"].
- **Default:** false (`Settings/Declarations.lua:25`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account["advanced.debugInfo"]`, account; only when not the default)
- **Writers:** row (`Options/General.lua:465`); section Defaults (SET-040); `Tests/Tests.lua:314,379,470,495,560,615`
- **Readers:** `diagnostics.DebugEnabled` (`Diagnostics.lua:34`), used e.g. by `Krowi_AchievementFilter.lua:112`, `Options/General.lua:195`, `Options/Window/Help/ShowMe.lua:372,474`; the window shows the debug-only rows only while it is on (`Options/Window/Map.lua:207-217`)
- **Flags:** none
- **Notes:** account scope: profile actions do not touch it (`Settings/Store.lua:92-95,398`).

### SET-065 advanced.experimental.collectionsAchievementWindow
- **Category:** PERSISTED
- **Location:** `Settings/Declarations.lua:26`
- **Clients:** Retail, Classic (declared on both; no row anywhere)
- **Shape:** boolean, account scope. Carried from the old option path `Experimental.CollectionsAchievementWindow` (`Settings/Renames.lua:117,196`).
- **Default:** false (`Settings/Declarations.lua:26`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account["advanced.experimental.collectionsAchievementWindow"]`, account; only when true)
- **Writers:** migration 1 only (SV slice); no option row (not found in `Options/`)
- **Readers:** `LoadCollections` (`Gui/Collections/Collections.lua:51`), which never loads: its include is commented out (`Gui/FilesModern.xml:12`)
- **Flags:** LEAK (saved state never read: the only reader is not loaded, and the player cannot set it)
- **Notes:** an old experimental achievements tab in the Collections journal.

### SET-066 advanced.placeholdersFilter
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:27`; row `Options/General.lua:489-493`
- **Clients:** Retail, Classic
- **Shape:** boolean, account scope. Shown: `advanced` > Debug, label L["Show placeholders filter"], only while debug info is on (`Options/Window/Map.lua:209`).
- **Default:** false (`Settings/Declarations.lua:27`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account`, account; only when not the default)
- **Writers:** row; section Defaults (SET-040)
- **Readers:** `Filters.lua:267` (off: achievements that do not exist are filtered out), `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:252` (adds the filter menu entry), `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:230`; `Tests/Filters.lua:337`
- **Flags:** none
- **Notes:** stays in force when debug info is switched off again (the row hides, the value stays).

### SET-067 advanced.printMapInfo
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:28`; row `Options/General.lua:501-505`
- **Clients:** Retail, Classic
- **Shape:** boolean, account scope. Shown: `advanced` > Debug, label L["Print map info"], only while debug info is on.
- **Default:** false (`Settings/Declarations.lua:28`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account`, account; only when not the default)
- **Writers:** row; `PrintMapInfoWithoutReload` (`Options/General.lua:204`); section Defaults (SET-040)
- **Readers:** `LoadPlayerLogin` hooks `WorldMapFrame.OnMapChanged` to print map ids (`Krowi_AchievementFilter.lua:112-117`)
- **Flags:** none
- **Notes:** takes effect at the next login; SET-008 applies it at once.

### SET-068 advanced.taintDiagnostics
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:29`; row `Options/General.lua:528-532`
- **Clients:** Retail, Classic
- **Shape:** boolean, account scope. Shown: `advanced` > Debug (always, `Options/Window/Map.lua:215`), label L["Enable taint diagnostics"], requires a reload.
- **Default:** true (`Settings/Declarations.lua:29`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account`, account; only when false)
- **Writers:** row; section Defaults (SET-040)
- **Readers:** `TaintDiagnostics.lua:181`; `Tests/Memory.lua:283,410`
- **Flags:** none
- **Notes:** on by default for every player.

### SET-069 advanced.traceInfo
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:30`; row `Options/General.lua:477-481`
- **Clients:** Retail, Classic
- **Shape:** boolean, account scope. Shown: `advanced` > Debug, label L["Enable trace info"], only while debug info is on.
- **Default:** false (`Settings/Declarations.lua:30`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Account`, account; only when not the default)
- **Writers:** row; section Defaults (SET-040)
- **Readers:** `diagnostics.TraceEnabled` (`Diagnostics.lua:37`)
- **Flags:** none
- **Notes:** none

### SET-070 calendar.firstWeekDay
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:31`; row `Options/Layout.lua:1340-1345`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope; choices are the game's `CALENDAR_WEEKDAY_NAMES` (1..7); -1 means "not set yet". Shown: section `calendar` > Calendar (`Options/Window/Map.lua:158-164`), label L["First day of the week"]; its description has no default line.
- **Default:** -1 (`Settings/Declarations.lua:31`), replaced by the game's `CALENDAR_FIRST_WEEKDAY` at login (SET-M02)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile)
- **Writers:** row; `FixFirstWeekDay` (`Options/Layout.lua:29`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:311,367`; `Options/Layout.lua:20`; change listener updates the calendar (`Options/Layout.lua:524-528`)
- **Flags:** none
- **Notes:** the calendar section's Defaults sets it to -1 (the derived default, `Options/Window/Source.lua:259-273`); nothing replaces -1 until the next login or a profile action while Blizzard_Calendar is loaded (`Options/Layout.lua:19-30,1426`), so meanwhile the dropdown shows no choice and the calendar computes its columns with -1 (`Gui/AchievementCalendar/Frame/FrameMixin.lua:311`). Because the game's weekday is written into the profile, the section always counts this row as changed (`Options/Window/Model.lua:232-238`).

### SET-071 calendar.lockAchievementMonth
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:32`; row `Options/Layout.lua:1322-1326`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `calendar` > Calendar, label L["Lock month when closed by achievement"].
- **Default:** true (`Settings/Declarations.lua:32`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:21`
- **Flags:** none
- **Notes:** none

### SET-072 calendar.lockMonth
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:33`; row `Options/Layout.lua:1328-1332`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `calendar` > Calendar, label L["Lock month"].
- **Default:** false (`Settings/Declarations.lua:33`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:247`
- **Flags:** none
- **Notes:** none

### SET-073 calendar.mouseWheelPanScalar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:34`; row `Options/Layout.lua:1352-1356`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `calendar` > Calendar, label L["Mouse Wheel Scroll Speed"] (group L["Side Window"] + scroll speed).
- **Default:** 1 (`Settings/Declarations.lua:34`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:29-30`; change listener (`Options/Layout.lua:446-448`)
- **Flags:** none
- **Notes:** none

### SET-074 categories.excluded.show
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:35`; row `Options/Layout.lua:226-234`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `categories` > Excluded (`Options/Window/Map.lua:80-82`), label L["Show Excluded Category"]; its set also loads or clears the Excluded tree (`Options/Layout.lua:186-197`).
- **Default:** true (`Settings/Declarations.lua:35`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:230-233`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/SpecialCategoryAchievements.lua:252`; `Options/Layout.lua:190,253`; `Tests/SpecialCategories.lua:555`
- **Flags:** none
- **Notes:** during the login load a toggle only saves and prints "still loading" (`Options/Layout.lua:49-57`).

### SET-075 categories.excluded.showSubCategories
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:36`; row `Options/Layout.lua:245-254`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Excluded, label L["Show Sub Categories"]; disabled while SET-074 is off.
- **Default:** false (`Settings/Declarations.lua:36`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set, which flips the stored value and ignores the value passed (`Options/Layout.lua:249-250`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/SpecialCategoryAchievements.lua:64,230`
- **Flags:** none
- **Notes:** the flip gives the right result only because the window calls set only with a value different from the current one (`Options/Window/Source.lua:197`).

### SET-076 categories.indentation
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:37`; row `Options/Layout.lua:845-849`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `categories` > Category list (`Options/Window/Map.lua:61-66`), label L["Indentation"].
- **Default:** 10 (`Settings/Declarations.lua:37`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:14`; `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:14` (not loaded); change listener (`Options/Layout.lua:450-454`)
- **Flags:** none
- **Notes:** pixels per category level.

### SET-077 categories.mergeSmallThreshold
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:38`; row `Options/Layout.lua:880-884`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `categories` > Category list, label L["Merge small categories threshold"].
- **Default:** 10 (`Settings/Declarations.lua:38`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Objects/Category.lua:186`; change listener (`Options/Layout.lua:456-460`)
- **Flags:** none
- **Notes:** none

### SET-078 categories.mouseWheelPanScalar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:39`; row `Options/Layout.lua:856-860`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `categories` > Category list, label L["Mouse Wheel Scroll Speed"].
- **Default:** 1 (`Settings/Declarations.lua:39`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:39-40`; `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:34-35` (not loaded); change listener (`Options/Layout.lua:444`)
- **Flags:** none
- **Notes:** none

### SET-079 categories.tooltip.showNotObtainable
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:40`; row `Options/Layout.lua:868-872`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Category list, label L["Show Not Obtainable"].
- **Default:** true (`Settings/Declarations.lua:40`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024); `Tests/Progress.lua:146,148`
- **Readers:** `Gui/Gui.lua:280` (category tooltip)
- **Flags:** none
- **Notes:** none

### SET-080 categories.trackingAchievements.doLoad
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:41`; row `Options/Layout.lua:168-172`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Tracking Achievements (`Options/Window/Map.lua:83-85`), label L["Load Tracking Achievements"], requires a reload.
- **Default:** false (`Settings/Declarations.lua:41`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/AchievementCache.lua:33`, `Data/Data.lua:308`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:181`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:229`
- **Flags:** none
- **Notes:** none

### SET-081 categories.trackingAchievements.showSubCategories
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:42`; row `Options/Layout.lua:174-182`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Tracking Achievements, label L["Show Sub Categories"]; set also redraws the Tracking tree.
- **Default:** false (`Settings/Declarations.lua:42`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:178-181`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/SpecialCategoryAchievements.lua:55`
- **Flags:** none
- **Notes:** none

### SET-082 categories.watchList.characterSpecific
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:43`; row `Options/Layout.lua:141-149`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Watch List (`Options/Window/Map.lua:77-79`), label L["Character Specific"]; set also reloads the watched achievements.
- **Default:** false (`Settings/Declarations.lua:43`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:145-148`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/SpecialCategories.lua:50` (which watches load into the Watch List), `SavedVariables/Achievements.lua:301,311` (whether a watch is set on the character's id or on `AccountWide`); `Options/Layout.lua:124,158`
- **Flags:** none
- **Notes:** a profile setting that chooses between account-wide and per-character watch data; characters sharing a profile share the switch, not the list. Per-character watches are keyed by the character registry's id, not the GUID (`SavedVariables/Achievements.lua:12`); a character not yet in the registry sees no per-character watches (`Data/SpecialCategories.lua:51`), though login registers it first (`Krowi_AchievementFilter.lua:79`).

### SET-083 categories.watchList.ignoreFilters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:44`; row `Options/Layout.lua:129-137`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Watch List, label L["Ignore Filters"]; set also redraws the Watch List.
- **Default:** true (`Settings/Declarations.lua:44`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Filters.lua:349`; `Tests/Filters.lua:577`
- **Flags:** none
- **Notes:** none

### SET-084 categories.watchList.showSubCategories
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:45`; row `Options/Layout.lua:105-113`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `categories` > Watch List, label L["Show Sub Categories"]; set also redraws the Watch List.
- **Default:** false (`Settings/Declarations.lua:45`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/SpecialCategoryAchievements.lua:43,157`
- **Flags:** none
- **Notes:** none

### SET-085 filtering.resetFactionFilters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:46`; row `Options/General.lua:439-447`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope (options system, not the filters system). Shown: section `filters` > Filters (`Options/Window/Map.lua:104-108`), label L["Reset Faction Filters"].
- **Default:** true (`Settings/Declarations.lua:46`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Filters.lua:100`
- **Flags:** none
- **Notes:** none

### SET-086 guides.actionStyle
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:47`; row `Options/Layout.lua:1003-1008`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope. Choices (`Settings/Enum.lua:12`, `Options/Layout.lua:319-322`): 1 = Icons, 2 = Text links. Shown: section `guides` > Where guides show (`Options/Window/Map.lua:153-157`), label L["Guide Action Style"].
- **Default:** 1 Icons (`Settings/Declarations.lua:47`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Guide/Content.lua:161,228`; change listener redraws an open guide panel and the list (`Options/Layout.lua:477-483`)
- **Flags:** none
- **Notes:** none

### SET-087 guides.expandedRow
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:48`; row `Options/Layout.lua:998-1002`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `guides`, label L["Show Guide in Expanded Achievement"].
- **Default:** false (`Settings/Declarations.lua:48`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Guide/Content.lua:214`; change listener (`Options/Layout.lua:483`)
- **Flags:** none
- **Notes:** none

### SET-088 guides.icon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:49`; row `Options/Layout.lua:987-991`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `guides`, label L["Show Guide Icon"].
- **Default:** true (`Settings/Declarations.lua:49`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Guide/MenuEntry.lua:23,28`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:197`; `Options/Layout.lua:996`; change listener (`Options/Layout.lua:483`)
- **Flags:** none
- **Notes:** the row icon and the side panel it opens.

### SET-089 guides.mouseoverShow
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:50`; row `Options/Layout.lua:992-997`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `guides`, label L["Show Guide on Mouseover"]; disabled while SET-088 is off.
- **Default:** true (`Settings/Declarations.lua:50`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:175,186`
- **Flags:** none
- **Notes:** none

### SET-090 guides.rightClickMenu
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:51`; row `Options/Layout.lua:982-986`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `guides`, label L["Show Guide in Right Click Menu"].
- **Default:** true (`Settings/Declarations.lua:51`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Guide/MenuEntry.lua:12`
- **Flags:** none
- **Notes:** none

### SET-091 guides.tooltip
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:52`; row `Options/Layout.lua:977-981`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `guides`, label L["Show Guide in Tooltip"].
- **Default:** true (`Settings/Declarations.lua:52`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/Guide.lua:6`
- **Flags:** none
- **Notes:** none

### SET-092 guides.waypointProvider
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:53`; row `Options/Layout.lua:1009-1014`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope. Choices (`Settings/Enum.lua:13`, `Options/Layout.lua:313-317`): 1 = Map pin and TomTom, 2 = Map pin, 3 = TomTom. Shown: `guides`, label L["Guide Waypoint"].
- **Default:** 1 Both (`Settings/Declarations.lua:53`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Guide/Waypoint.lua:109`, `Gui/Guide/Content.lua:228`; change listener (`Options/Layout.lua:483`)
- **Flags:** none
- **Notes:** none

### SET-093 keys.modifiers.pasteToChat
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:54`; row `Options/General.lua:366-371`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope. Choices `addon.Modifiers` (`Globals.lua:310-321`, numbers `Settings/Enum.lua:14-15`): 1 None, 2 Alt, 3 Ctrl, 4 Shift, 5 Right Alt, 6 Right Ctrl, 7 Right Shift, 8 Left Alt, 9 Left Ctrl, 10 Left Shift. Shown: section `keys` > Click modifiers (`Options/Window/Map.lua:182-184`), label L["Paste to Chat"].
- **Default:** 4 Shift (`Settings/Declarations.lua:54`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `achievementButton.ProcessModifiers` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:117`)
- **Flags:** none
- **Notes:** checked first; it stops the click only when a chat or social box takes the link, else the click falls through to the next modifier (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:117-127`). With the defaults Shift pastes while a chat line is open and toggles tracking otherwise (SET-095).

### SET-094 keys.modifiers.toggleExcluded
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:55`; row `Options/General.lua:384-389`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope, choices as SET-093. Shown: `keys` > Click modifiers, label L["Include"] .. " / " .. L["Exclude"].
- **Default:** 1 None (`Settings/Declarations.lua:55`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:141`
- **Flags:** none
- **Notes:** None never matches (`Globals.lua:324-325`), so by default no click excludes.

### SET-095 keys.modifiers.toggleTracking
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:56`; row `Options/General.lua:372-377`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope, choices as SET-093. Shown: `keys` > Click modifiers, label L["Toggle Tracking"].
- **Default:** 4 Shift (`Settings/Declarations.lua:56`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:129`
- **Flags:** none
- **Notes:** same default key as SET-093; see its note.

### SET-096 keys.modifiers.toggleWatchList
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:57`; row `Options/General.lua:378-383`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope, choices as SET-093. Shown: `keys` > Click modifiers, label L["Add to / Remove from Watch List"].
- **Default:** 2 Alt (`Settings/Declarations.lua:57`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:133`
- **Flags:** none
- **Notes:** none

### SET-097 minimap.showIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:58`; row `Options/General.lua:288-292`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `maps` > Minimap (`Options/Window/Map.lua:169-171`), label L["Show minimap icon"] (Krowi_Util string).
- **Default:** false (`Settings/Declarations.lua:58`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when true)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** at load copied into `minimap.icon.hide` as its inverse (`Krowi_AchievementFilter.lua:43`, `Libs/Krowi_Util/Icon.lua:53`); change listener shows or hides the icon (`Options/General.lua:32-38`)
- **Flags:** DUPLICATE (of `minimap.icon.hide`, SET-160, written as `not showIcon` at every load: `Libs/Krowi_Util/Icon.lua:53`)
- **Notes:** the minimap icon is hidden by default.

### SET-098 searchBox.clearOnRightClick
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:59`; row `Options/Layout.lua:747-751`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `search` > Search field (`Options/Window/Map.lua:109-112`), label L["Clear search field on Right Click"].
- **Default:** true (`Settings/Declarations.lua:59`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:335`
- **Flags:** none
- **Notes:** none

### SET-099 searchBox.excludeExcluded
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:60`; row `Options/Layout.lua:752-756`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `search` > Search field, label L["Exclude Excluded achievements"].
- **Default:** true (`Settings/Declarations.lua:60`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:228`; `Tests/Filters.lua:292`
- **Flags:** none
- **Notes:** none

### SET-100 searchBox.minimumCharactersToSearch
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:61`; row `Options/Layout.lua:763-767`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..10 step 1, profile scope. Shown: `search` > Search field, label L["Minimum characters to search"].
- **Default:** 3 (`Settings/Declarations.lua:61`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:87,294,306` (a text starting with "#" searches regardless)
- **Flags:** none
- **Notes:** none

### SET-101 searchBox.mouseWheelPanScalar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:62`; row `Options/Layout.lua:792-796`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `search` > Scrolling (`Options/Window/Map.lua:116-118`), label L["Mouse Wheel Scroll Speed"].
- **Default:** 5 (`Settings/Declarations.lua:62`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:34-35`; change listener (`Options/Layout.lua:442`)
- **Flags:** none
- **Notes:** the only scroll speed whose default is 5; the others are 1.

### SET-102 searchBox.numberOfSearchPreviews
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:63`; row `Options/Layout.lua:774-779`
- **Clients:** Retail, Classic
- **Shape:** number slider, profile scope. The declaration has no limits; the row says min 1, max 1000 (`Options/Layout.lua:778`), and the max is replaced by `17 + floor(window.achievementFrameHeightOffset / 29)` at load and on every height change (`Options/Options.lua:100-103`; 25 at the default height 250). Shown: `search` > Preview (`Options/Window/Map.lua:113-115`), label L["Number of search previews"], requires a reload.
- **Default:** 5 (`Settings/Declarations.lua:63`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; clamp to the max (SET-M03, `Options/Layout.lua:386-391`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:19` (number of preview buttons made), `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:56`
- **Flags:** none
- **Notes:** none

### SET-103 searchBox.onlySearchFiltered
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:64`; row `Options/Layout.lua:757-761`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `search` > Search field, label L["Only search filtered achievements"].
- **Default:** false (`Settings/Declarations.lua:64`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:115`; `Tests/Filters.lua:293,455`
- **Flags:** none
- **Notes:** none

### SET-104 searchBox.showAllResultsInCategory
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:65`; row `Options/Layout.lua:781-785`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `search` > Preview, label L["Show All Results in Category"].
- **Default:** true (`Settings/Declarations.lua:65`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:32`
- **Flags:** none
- **Notes:** none

### SET-105 summary.autoNumAchievements
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:66`; row `Options/Layout.lua:810-814`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `summary` > Summary (`Options/Window/Map.lua:87-92`), label L["Auto number of summary achievements"].
- **Default:** false (`Settings/Declarations.lua:66`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:353,360`; disables SET-107's row (`Options/Layout.lua:819`)
- **Flags:** none
- **Notes:** none

### SET-106 summary.mouseWheelPanScalar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:67`; row `Options/Layout.lua:827-831`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..50 step 1, profile scope. Shown: `summary` > Summary, label L["Mouse Wheel Scroll Speed"].
- **Default:** 1 (`Settings/Declarations.lua:67`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:92-93`; change listener (`Options/Layout.lua:443`)
- **Flags:** none
- **Notes:** none

### SET-107 summary.numAchievements
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:68`; row `Options/Layout.lua:815-820`
- **Clients:** Retail, Classic
- **Shape:** number slider, profile scope; declared 1..25 step 1, but the row's max is replaced by the number of achievement ids at the end of the login load (`Data/Data.lua:141-144`). Shown: `summary` > Summary, label L["Number of summary achievements"]; disabled while SET-105 is on.
- **Default:** 25 (`Settings/Declarations.lua:68`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `SavedVariables/Achievements.lua:229,241,253` (trims and fills the Summary's latest list, which is in memory only since format 2, `SavedVariables/Achievements.lua:225,262-272`), `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:341` (with a fallback `or 25` that never applies); change listener (`Options/Layout.lua:515-519`)
- **Flags:** none
- **Notes:** once data loaded, the slider goes far above the declared max of 25.

### SET-108 tabs.spacing
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:69`; row `Options/Layout.lua:617-625`
- **Clients:** Retail, Classic
- **Shape:** number slider -50..50 step 1, profile scope. Shown: section `tabs` > Tab strip (`Options/Window/Map.lua:31-33`), label L["Spacing"]; set also re-lays the tabs.
- **Default:** 0 (`Settings/Declarations.lua:69`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:621-624`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `gui:UpdateTabsLayout` (`Gui/Gui.lua:234`)
- **Flags:** none
- **Notes:** EllesmereUI's plugin disables the row (`Plugins/EllesmereUI.lua:924-926`).

### SET-109 tooltips.earnedBy.alwaysShowRealm
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:70`; row `Options/Layout.lua:1097-1101`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `tooltips` > Earned By (`Options/Window/Map.lua:121-123`), label L["Always show realm"].
- **Default:** false (`Settings/Declarations.lua:70`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/BlizzardDefault.lua:29`
- **Flags:** none
- **Notes:** none

### SET-110 tooltips.earnedBy.characters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:71`; row `Options/Layout.lua:1086-1090`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..100 step 1, profile scope. Shown: `tooltips` > Earned By, label L["Number of Earned By characters"].
- **Default:** 1 (`Settings/Declarations.lua:71`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/BlizzardDefault.lua:34,53`
- **Flags:** none
- **Notes:** none

### SET-111 tooltips.earnedBy.hideNotEarnedByIfEarnedByCurrentCharacter
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:72`; row `Options/Layout.lua:1103-1110`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Earned By, label L["Hide Not Earned By if current character earned the achievement"].
- **Default:** false (`Settings/Declarations.lua:72`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/BlizzardDefault.lua:79`
- **Flags:** none
- **Notes:** none

### SET-112 tooltips.earnedBy.notCharacters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:73`; row `Options/Layout.lua:1091-1096`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..100 step 1, profile scope. Shown: `tooltips` > Earned By, label L["Number of Not Earned By characters"].
- **Default:** 1 (`Settings/Declarations.lua:73`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (same as the store's, `Options/Layout.lua:1095`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/BlizzardDefault.lua:39,54`
- **Flags:** none
- **Notes:** none

### SET-113 tooltips.mostProgress.alwaysShowRealm
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:74`; row `Options/Layout.lua:1199-1203`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Most progress (`Options/Window/Map.lua:132-134`), label L["Always show realm"].
- **Default:** false (`Settings/Declarations.lua:74`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/MostProgress.lua:123`
- **Flags:** none
- **Notes:** none

### SET-114 tooltips.mostProgress.characters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:75`; row `Options/Layout.lua:1204-1208`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..100 step 1, profile scope; 0 hides the section. Shown: `tooltips` > Most progress, label L["Number of Most progress characters"].
- **Default:** 1 (`Settings/Declarations.lua:75`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/MostProgress.lua:9,140`; `Tests/Tooltip.lua:423`
- **Flags:** none
- **Notes:** none

### SET-115 tooltips.objectivesProgress.secondColumnThreshold
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:76`; row `Options/Layout.lua:1189-1194`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..100 step 1, profile scope. Shown: `tooltips` > Shown in the tooltip (`Options/Window/Map.lua:124-131`), label L["Second column threshold"]; disabled while SET-116 is off.
- **Default:** 25 (`Settings/Declarations.lua:76`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/AchievementTooltip.lua:111`
- **Flags:** none
- **Notes:** none

### SET-116 tooltips.objectivesProgress.show
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:77`; row `Options/Layout.lua:1178-1182`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Objectives progress"].
- **Default:** true (`Settings/Declarations.lua:77`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/MostProgress.lua:13`, `Gui/AchievementTooltip/Objectives.lua:11`, `Gui/AchievementTooltip/TransmogObjectives.lua:34`; `Tests/Tooltip.lua:419`
- **Flags:** none
- **Notes:** also hides the Most progress part (`Gui/AchievementTooltip/MostProgress.lua:13`).

### SET-117 tooltips.objectivesProgress.showWhenAchievementCompleted
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:78`; row `Options/Layout.lua:1183-1188`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["When achievement completed"]; disabled while SET-116 is off.
- **Default:** true (`Settings/Declarations.lua:78`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/Objectives.lua:14`, `Gui/AchievementTooltip/TransmogObjectives.lua:37`
- **Flags:** none
- **Notes:** none

### SET-118 tooltips.points.alwaysShowRealm
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:79`; row `Options/Layout.lua:709-713`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Achievement points tooltip (`Options/Window/Map.lua:139-151`), label L["Always show realm"].
- **Default:** false (`Settings/Declarations.lua:79`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:120`
- **Flags:** none
- **Notes:** none

### SET-119 tooltips.points.keepCurrentCharacter
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:80`; row `Options/Layout.lua:724-728`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Achievement points tooltip, label L["Keep current character"].
- **Default:** true (`Settings/Declarations.lua:80`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:71`
- **Flags:** none
- **Notes:** none

### SET-120 tooltips.points.maxNumCharacters
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:81`; row `Options/Layout.lua:719-723`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..100 step 1, profile scope. Shown: `tooltips` > Achievement points tooltip, label L["Maximum number of characters"].
- **Default:** 50 (`Settings/Declarations.lua:81`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:68`
- **Flags:** none
- **Notes:** none

### SET-121 tooltips.points.showFaction
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:82`; row `Options/Layout.lua:714-718`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Achievement points tooltip, label L["Show faction icon"].
- **Default:** true (`Settings/Declarations.lua:82`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:98`
- **Flags:** none
- **Notes:** none

### SET-122 tooltips.showAddedInVersion
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:83`; row `Options/Layout.lua:1115-1119`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Added in version"].
- **Default:** true (`Settings/Declarations.lua:83`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/AddedInVersion.lua:6`
- **Flags:** none
- **Notes:** none

### SET-123 tooltips.showCurrentCharacterIconsPartOfAChain
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:84`; row `Options/Layout.lua:1138-1146`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show current character icons"]; disabled while SET-126 is off.
- **Default:** false (`Settings/Declarations.lua:84`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/PartOfAChain.lua:17`
- **Flags:** none
- **Notes:** same label as SET-124.

### SET-124 tooltips.showCurrentCharacterIconsRequiredFor
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:85`; row `Options/Layout.lua:1156-1164`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show current character icons"]; disabled while SET-127 is off.
- **Default:** false (`Settings/Declarations.lua:85`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/RequiredFor.lua:17`; also the Other faction line (`Gui/AchievementTooltip/OtherFaction.lua:32`)
- **Flags:** none
- **Notes:** the Other faction line follows this Required for switch; it has none of its own.

### SET-125 tooltips.showOtherFaction
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:86`; row `Options/Layout.lua:1169-1173`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Other faction"].
- **Default:** true (`Settings/Declarations.lua:86`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/OtherFaction.lua:7`
- **Flags:** none
- **Notes:** none

### SET-126 tooltips.showPartOfAChain
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:87`; row `Options/Layout.lua:1133-1137`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Part of a chain"].
- **Default:** true (`Settings/Declarations.lua:87`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/PartOfAChain.lua:7`; `Options/Layout.lua:1145`
- **Flags:** none
- **Notes:** none

### SET-127 tooltips.showRequiredFor
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:88`; row `Options/Layout.lua:1151-1155`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Required for"].
- **Default:** true (`Settings/Declarations.lua:88`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/RequiredFor.lua:7`; `Options/Layout.lua:1163`
- **Flags:** none
- **Notes:** none

### SET-128 tooltips.showRewards
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:89`; row `Options/Layout.lua:1124-1128`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Shown in the tooltip, label L["Show Rewards"].
- **Default:** true (`Settings/Declarations.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/Rewards.lua:6`
- **Flags:** none
- **Notes:** none

### SET-129 tooltips.temporarilyObtainable.dateTimeFormat.startTimeAndEndTime
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:90`; rows `Options/Layout.lua:1250-1263`
- **Clients:** Retail, Classic
- **Shape:** string, a Lua `date()` format, profile scope. Two rows: Presets select (index into SET-014; writes through the Custom row's set) and the Custom text input. Shown: `tooltips` > Temporarily obtainable (`Options/Window/Map.lua:135-138`), labels L["Presets"] and L["Custom"]; a formatting guide description follows (`Options/Layout.lua:1266-1308`).
- **Default:** "%d/%m/%Y %R" (`Settings/Declarations.lua:90`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** Custom row (`Options/Layout.lua:1260`); Presets set (`Options/Layout.lua:1255-1258`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TemporaryObtainable.lua:291,416-417`; `Options/Layout.lua:508`
- **Flags:** none
- **Notes:** the preset strings come from `addon.L`, so a preset saved in one game language is a custom string in another. The Custom choice: SET-014.

### SET-130 tooltips.temporarilyObtainable.numberOfLines
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:91`; row `Options/Layout.lua:1239-1243`
- **Clients:** Retail, Classic
- **Shape:** number slider 1..10 step 1, profile scope. Shown: `tooltips` > Temporarily obtainable, label L["Number of lines"] (row key `EarnedByCharacters`).
- **Default:** 5 (`Settings/Declarations.lua:91`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/NotObtainable.lua:15`
- **Flags:** none
- **Notes:** none

### SET-131 tooltips.temporarilyObtainable.show
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:92`; row `Options/Layout.lua:1221-1225`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Temporarily obtainable, label L["Show Temporarily obtainable"].
- **Default:** true (`Settings/Declarations.lua:92`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementTooltip/NotObtainable.lua:10`; `Options/Layout.lua:1237`
- **Flags:** none
- **Notes:** none

### SET-132 tooltips.temporarilyObtainable.showDateTime
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:93`; row `Options/Layout.lua:1226-1238`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `tooltips` > Temporarily obtainable, label L["Show Start Time & End Time"]; disabled while SET-131 is off.
- **Default:** true (`Settings/Declarations.lua:93`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TemporaryObtainable.lua:325`, `Gui/AchievementTooltip/NotObtainable.lua:20`
- **Flags:** none
- **Notes:** none

### SET-133 unitTooltips.criteria.show
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:94`; row `Options/Layout.lua:1370-1377`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `criteria` > Unit tooltips (`Options/Window/Map.lua:173-180`), label L["Show Criteria"]; its description is a function naming criterion 1 of achievement 1206.
- **Default:** true (`Settings/Declarations.lua:94`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TooltipData.lua:70,103,135`, which run only through `tooltipData.Load` (`Data/TooltipData.lua:221-241`), whose call is commented out (`Krowi_AchievementFilter.lua:48`)
- **Flags:** LEAK (saved state never read in play: the unit, item and spell tooltip feature is switched off)
- **Notes:** the section's help says the feature is off and these options change nothing (`Options/Window/Help/Help.lua:247-252`, L["Help Criteria Off"]).

### SET-134 unitTooltips.criteria.showIf.achievementIsCompleted
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:95`; row `Options/Layout.lua:1383-1387`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `criteria` > Show criteria if, label L["Achievement is Completed"]; disabled while SET-133 is off (`Options/Window/Map.lua:178`).
- **Default:** false (`Settings/Declarations.lua:95`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TooltipData.lua:29` (never runs; see SET-133)
- **Flags:** LEAK (never read in play, as SET-133)
- **Notes:** none

### SET-135 unitTooltips.criteria.showIf.achievementWasNotEarnedByMe
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:96`; row `Options/Layout.lua:1388-1392`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `criteria` > Show criteria if, label L["Achievement was Not Earned by Me"]; disabled while SET-133 is off.
- **Default:** true (`Settings/Declarations.lua:96`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TooltipData.lua:25` (never runs; see SET-133)
- **Flags:** LEAK (never read in play, as SET-133)
- **Notes:** none

### SET-136 unitTooltips.criteria.showIf.criteriaIsCompleted
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:97`; row `Options/Layout.lua:1393-1397`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `criteria` > Show criteria if, label L["Criteria is Completed"]; disabled while SET-133 is off.
- **Default:** false (`Settings/Declarations.lua:97`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Data/TooltipData.lua:47` (never runs; see SET-133)
- **Flags:** LEAK (never read in play, as SET-133)
- **Notes:** none

### SET-137 window.achievementFrameHeightOffset
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:98`; row `Options/Layout.lua:595-599`
- **Clients:** Retail, Classic
- **Shape:** number slider -50..750 step 1, profile scope. Shown: section `window` > Size (`Options/Window/Map.lua:36-38`), label L["Achievement window height offset"], requires a reload.
- **Default:** 250 (`Settings/Declarations.lua:98`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `gui:SetAchievementFrameHeight` (`Gui/Gui.lua:149`); `options.SetMaxNumberOfSearchPreviews` (`Options/Options.lua:102`); change listener resizes the window and re-clamps the previews (`Options/Layout.lua:393-398`)
- **Flags:** none
- **Notes:** marked "requires a reload" although its change listener applies it at once.

### SET-138 window.achievementsFrameWidthOffset
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:99`; row `Options/Layout.lua:590-594`
- **Clients:** Retail, Classic
- **Shape:** number slider 0..500 step 1, profile scope. Shown: `window` > Size, label L["Achievements width offset"].
- **Default:** 0 (`Settings/Declarations.lua:99`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Gui.lua:140`; change listener (`Options/Layout.lua:375-384`)
- **Flags:** none
- **Notes:** none

### SET-139 window.calendarButton.offsetX
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:100`; row `Options/Layout.lua:693-697`
- **Clients:** Retail, Classic
- **Shape:** number slider -50..50 step 1, profile scope. Shown: `window` > Header, label L["Calendar button: horizontal position"] (`Options/Window/Map.lua:56`).
- **Default:** 0 (`Settings/Declarations.lua:100`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/Calendar.lua:8`; change listener (`Options/Layout.lua:418-423`)
- **Flags:** none
- **Notes:** the ElvUI, GW2_UI and EllesmereUI plugins disable the row (`Plugins/ElvUI.lua:643`, `Plugins/GW2_UI/GW2_UI.lua:1060`, `Plugins/EllesmereUI.lua:913`).

### SET-140 window.calendarButton.offsetY
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:101`; row `Options/Layout.lua:698-702`
- **Clients:** Retail, Classic
- **Shape:** number slider -50..50 step 1, profile scope. Shown: `window` > Header, label L["Calendar button: vertical position"] (`Options/Window/Map.lua:57`).
- **Default:** 0 (`Settings/Declarations.lua:101`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/AchievementCalendar/Calendar.lua:8`; change listener (`Options/Layout.lua:418-423`)
- **Flags:** none
- **Notes:** disabled by the same plugins as SET-139 (`Plugins/ElvUI.lua:644`, `Plugins/EllesmereUI.lua:914`).

### SET-141 window.categoriesFrameWidthOffset
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:102`; row `Options/Layout.lua:585-589`
- **Clients:** Retail, Classic
- **Shape:** number slider -125..250 step 1, profile scope. Shown: `window` > Size, label L["Categories width offset"].
- **Default:** 50 (`Settings/Declarations.lua:102`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024); `Tests/Navigation.lua:519`
- **Readers:** `Gui/Gui.lua:140`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:34`; change listener (`Options/Layout.lua:369-373`)
- **Flags:** none
- **Notes:** none

### SET-142 window.centerHeader
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:103`; row `Options/Layout.lua:663-668`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Header (`Options/Window/Map.lua:52-58`), label L["Center header"]; set also re-anchors the header (`Options/Layout.lua:400-403`).
- **Default:** true (`Settings/Declarations.lua:103`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:400-403`); `RefreshOptions` sets it again after a profile action (`Options/Layout.lua:1434`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:146`
- **Flags:** none
- **Notes:** none

### SET-143 window.microButtonTab
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:104`; row `Options/General.lua:344-353`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope: an index into the account-wide tab list `KrowiAF_SavedData.Tabs`; choices are `KrowiAF_SavedData.TabKeys` ("<addon> - <tab>" texts) from `gui:TabsOrderGetActiveKeys` (`Gui/Gui.lua:381-398`); every reader goes through `addon.SavedVariables.SavedData.Get("Tabs")`/`Get("TabKeys")`, the keys are declared with `Api/TabDataApi.lua` as their writer (`SavedVariables/SavedData.lua:31-32`, appends at `Api/TabDataApi.lua:26-36`), and the tab clean-up removes entries through the owner's `RemoveAddonTabs` (`Gui/Gui.lua:340`). Shown: `window` > Opening the window (`Options/Window/Map.lua:44-51`), label L["Rebind Micro Button"]; set also rewires the micro button (`Options/General.lua:349-352`).
- **Default:** 1 (`Settings/Declarations.lua:104`). On a new install index 1 is Blizzard's Achievements tab (`Api/TabDataApi.lua:7`); the first-time tab switch sets this addon's Achievements tab (`Gui/Gui.lua:370`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not 1)
- **Writers:** row's own set; `SwitchAchievementTabs` (`Gui/Gui.lua:370`); `addon.ChangeAchievementMicroButtonOnClick` resets it to this addon's Achievements tab when the index is past the end of the list (`Globals.lua:293-298`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Globals.lua:293,300` (micro button OnClick), `Gui/Gui.lua:405` (the Y binding move), `Icon.lua:20` (minimap icon left click), `Options/General.lua:50` (Bind to Y), `Options/Window/Help/ShowMe.lua:177`; `Tests/Timeline.lua:1065`
- **Flags:** none
- **Notes:** the profile keeps only the number, so the tab it names changes when the account-wide tab list loses an entry (`Gui/Gui.lua:340`, `SavedVariables/SavedData.lua:214-222`); only an index past the end is repaired (`Globals.lua:293-298`). The default line in its description is added at PostLoad (`Options/General.lua:17-18`). The window's section Defaults resets it to 1 (Blizzard's tab on a new install), not to this addon's tab.

### SET-144 window.movable
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:105`; row `Options/Layout.lua:538-542`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Position (`Options/Window/Map.lua:39-43`), label L["Make windows movable"].
- **Default:** true (`Settings/Declarations.lua:105`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Krowi_AchievementFilter.lua:59`; change listener (`Options/Layout.lua:335-341`)
- **Flags:** none
- **Notes:** none

### SET-145 window.pointsFormat
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:106`; row `Options/Layout.lua:669-675`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope. Choices (`Settings/Enum.lua:10`, texts SET-012): 1 = Account wide (default), 2 = Character / Account wide, 3 = Character only. Shown: `window` > Header, label L["Achievement Points"] .. " - " .. L["Format"].
- **Default:** 2 CharacterAndAccount (`Settings/Declarations.lua:106`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:674`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:236-239`; `Plugins/GW2_UI/GW2_UI.lua:874`
- **Flags:** none
- **Notes:** the choice labelled "(default)" is not the default (SET-012).

### SET-146 window.rememberPosition.achievementWindow
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:107`; row `Options/Layout.lua:544-549`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Position, label L["Remember frame position"] (Achievement Window), with its Reset position button after it (SET-013).
- **Default:** false (`Settings/Declarations.lua:107`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** `AchievementWindowRememberPositionSet` (`Options/Layout.lua:347-361`): turning it off also resets the saved place and loads Blizzard's window when needed; section Defaults (SET-040); profile copy/reset (SET-024); no change listener (`Options/Layout.lua:343-346`)
- **Readers:** the drag stop of a movable frame, by a key built from "AchievementWindow" (`Gui/MovableFrames.lua:49-50`); `Options/Layout.lua:348`
- **Flags:** none
- **Notes:** gates only the saving of a drag. The saved place (`KrowiAF_SavedData.RememberLastPosition.AchievementWindow`, account-wide) is applied whenever the window loads, whatever this setting (`Gui/Gui.lua:110-111,439-452`); a drag is saved through the owner's `SetPosition` (`Gui/MovableFrames.lua:49-56`, `SavedVariables/SavedData.lua:225-232`), and the first read makes an empty `RememberLastPosition` table (`Gui/Gui.lua:444`).

### SET-147 window.rememberPosition.calendar
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:108`; row `Options/Layout.lua:561-566`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Position, label L["Remember frame position"] (Achievement Calendar), with its Reset position button (SET-013).
- **Default:** false (`Settings/Declarations.lua:108`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** `CalendarRememberPositionSet` (`Options/Layout.lua:363-367`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/MovableFrames.lua:49-50` (key built from "Calendar"); `Options/Layout.lua:348`
- **Flags:** none
- **Notes:** as SET-146, for `KrowiAF_SavedData.RememberLastPosition.Calendar`.

### SET-148 window.resetViewOnOpen
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:109`; row `Options/General.lua:327-331`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Opening the window, label L["Reset view on open"].
- **Default:** false (`Settings/Declarations.lua:109`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Gui.lua:207,217,220`; disables SET-151's row (`Options/General.lua:336`); `Tests/Plugins.lua:295`
- **Flags:** none
- **Notes:** none

### SET-149 window.tabPriority.enabled
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:110`; row `Options/Layout.lua:1058-1062`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Opening the window (`Options/Window/Map.lua:49`), label L["Enable Tab Priority"].
- **Default:** false (`Settings/Declarations.lua:110`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Api/API.lua:42` (which tab an achievement in several categories opens on)
- **Flags:** none
- **Notes:** the row sits on the Layout page's Achievements tab, but the window shows it under Window.

### SET-150 window.tabPriority.tab
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:111`; row `Options/Layout.lua:1063-1069`
- **Clients:** Retail, Classic
- **Shape:** number dropdown, profile scope: an index into `KrowiAF_SavedData.Tabs`, choices `KrowiAF_SavedData.TabKeys`. Shown: `window` > Opening the window, label L["Tab Priority"]; disabled while SET-149 is off (`Options/Window/Map.lua:50`).
- **Default:** 5 (`Settings/Declarations.lua:111`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row's own set (`Options/Layout.lua:1068`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Api/API.lua:44`
- **Flags:** UNCLEAR (Hypothesis: 5 means this addon's Expansions tab, the fifth tab registered on a new install after Blizzard's Achievements, Guild and Statistics and this addon's Achievements, `Api/TabDataApi.lua:7-14`, `DataAddons/Shared/TabData.lua:8-25`; an older install's list can be in another order)
- **Notes:** same index drift as SET-143.

### SET-151 window.toggleWindow
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:112`; row `Options/General.lua:332-337`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Opening the window, label L["Toggle window once opened"]; disabled while SET-148 is on.
- **Default:** true (`Settings/Declarations.lua:112`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Gui.lua:207,217`
- **Flags:** none
- **Notes:** none

### SET-152 window.trackBrowsingHistory
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:113`; row `Options/Layout.lua:682-686`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `window` > Header, label L["Track achievement browsing history"].
- **Default:** true (`Settings/Declarations.lua:113`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/BrowsingHistory/BrowsingHistory.lua:91`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:69`; change listener shows or hides the back and forward buttons (`Options/Layout.lua:405-416`); `Tests/Navigation.lua:458`
- **Flags:** none
- **Notes:** none

### SET-153 worldMap.addAddonName
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:114`; row `Options/General.lua:305-309`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: section `maps` > World map (`Options/Window/Map.lua:166-168`), label L["Add addon name to world map icon"].
- **Default:** false (`Settings/Declarations.lua:114`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WorldMapButton/WorldMapButtonMixin.lua:47,52`
- **Flags:** none
- **Notes:** none

### SET-154 worldMap.showIcon
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:115`; row `Options/General.lua:299-303`
- **Clients:** Retail, Classic
- **Shape:** boolean, profile scope. Shown: `maps` > World map, label L["Show world map icon"].
- **Default:** true (`Settings/Declarations.lua:115`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; only when not the default)
- **Writers:** row; section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/WorldMapButton/WorldMapButtonMixin.lua:101`; change listener refreshes the button and re-lays Krowi_WorldMapButtons (`Options/General.lua:40-47`); `Tests/WorldMap.lua:174`
- **Flags:** none
- **Notes:** none

### SET-155 tabs.show
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:118`; rows `Api/TabDataApi.lua:141-153` (outside slice)
- **Clients:** Retail, Classic
- **Shape:** map two levels deep, profile scope: `[addonName][tabName] = boolean`; no default of its own, each entry's default registered when the tab registers (`Api/TabDataApi.lua:41-46`). Shown: section `tabs` > Tabs and their order as the check boxes of the tab list (`Options/Window/Map.lua:30`; `Options/Window/Source.lua:394-419`).
  ```
  { ["Blizzard_AchievementUI"] = { Achievements = false, Guild = true, Statistics = true },     -- registered defaults
    ["Krowi_AchievementFilter"] = { Achievements = true, Expansions = true, Events = true, PvP = true, Specials = true },
    [pluginAddon] = { [tab] = boolean } }
  ```
- **Default:** per entry: Blizzard's Achievements false, Guild and Statistics true (`Api/TabDataApi.lua:7-9`); this addon's five tabs true (`DataAddons/Shared/TabData.lua:8-49`); a tab with no flag false (`Api/TabDataApi.lua:42-45`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["tabs.show"]`, profile; only entries that differ from their registered default)
- **Writers:** `gui:ShowHideTabs` flips an entry, whatever value the row passes (`Gui/Gui.lua:241-246`); `RemoveEntries` for a tab addon that is not loaded (`Gui/Gui.lua:339`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Gui/Gui.lua:243,256-257`; `Options/Window/Help/ShowMe.lua:32,36`; `Api/TabDataApi.lua:151`
- **Flags:** none
- **Notes:** the tab clean-up `AssignProperTabsOrder` runs once per session, at the first `gui:TabsOrderGetActiveKeys` call (`Gui/Gui.lua:380-398`), which is `general.PostLoad` during this addon's own ADDON_LOADED (`Options/General.lua:18`, `Options/Options.lua:28-30`, `Krowi_AchievementFilter.lua:36`). A tab addon not loaded by then (other than Blizzard_AchievementUI) loses its show and order entries in the current profile and its tab record (`Gui/Gui.lua:328-341`; the record through `SavedVariables/SavedData.lua:214-222`). Hypothesis: a separate tab-providing addon that loads after this one is treated as not loaded.
- **See also:** ROOT-146

### SET-156 tabs.order
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:119`; rows `Api/TabDataApi.lua:128-137` (outside slice)
- **Clients:** Retail, Classic
- **Shape:** map two levels deep, profile scope: `[addonName][tabName] = position` (1..n). Default per entry: the tab's index in `KrowiAF_SavedData.Tabs` when it registered (`Api/TabDataApi.lua:48-50`). Shown: `tabs` > Tabs and their order as one select per position plus up/down arrows that swap neighbours (`Options/Window/Source.lua:394-419`).
- **Default:** per entry, registration index (`Api/TabDataApi.lua:168-172`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["tabs.order"]`, profile; only entries that differ from their registered default)
- **Writers:** `SetOrder` (`Api/TabDataApi.lua:103-126`); `AssignProperTabsOrder` renumbers 1..n, once per session at this addon's load (`Gui/Gui.lua:326-355`, timing in SET-155); first-time swap of Blizzard's and this addon's Achievements tabs (`Gui/Gui.lua:357-371`); `RemoveEntries` (`Gui/Gui.lua:338`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Api/TabDataApi.lua:89-90,109,113-114`; `Gui/Gui.lua:261,328-330`
- **Flags:** none
- **Notes:** the first-time swap (once per account, `KrowiAF_SavedData.FirstTimeSetUp.AchievementTabsSwitched`, `Gui/Gui.lua:388-393`) writes only into the profile current at that time; other profiles keep the registered order.
- **See also:** ROOT-147

### SET-157 categories.shownOnTab
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:120`; rows `Options/Layout.lua:268-295`
- **Clients:** Retail, Classic
- **Shape:** map two levels deep, profile scope: `[categoryType][tabIndex] = boolean`. categoryType: Summary, WatchList, CurrentZone, SelectedZone, SearchResults, TrackingAchievements, Excluded, Uncategorized (the special categories without a parent, `Data/SpecialCategories.lua:154-274,319-333`); tabIndex: position in `addon.TabsOrder` (this addon's tabs, then plugin tabs; `Api/TabDataApi.lua:183-206`). Shown: section `categories` > Special categories per tab, a grid with the note L["Changes need a reload."] (`Options/Window/Map.lua:67-76`); each cell's description is "Requires a reload".
  ```
  { Summary = { [1] = true, [2] = true, ... }, WatchList = { [5] = true }, ... }   -- registered defaults
  ```
- **Default:** per entry (`Options/Layout.lua:269`, from `Data/SpecialCategories.lua:328-329`): Summary true on every tab (`ShowByDefault`, `Data/SpecialCategories.lua:164`); every other type true only on the Specials tab
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["categories.shownOnTab"]`, profile; only entries that differ from their registered default)
- **Writers:** grid cells (`Options/Layout.lua:293`); section Defaults (SET-040); profile copy/reset (SET-024)
- **Readers:** `Api/API.lua:149`, `Data/Data.lua:236`, `Data/SpecialCategories.lua:160`, `Data/SpecialCategoryAchievements.lua:180,195,209,254`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:8,13`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:32,37`; `Tests/SpecialCategories.lua:133,144,158`
- **Flags:** none
- **Notes:** keyed by tab position, not tab name: a plugin tab added or removed shifts which saved column a value applies to (Hypothesis, from `Api/TabDataApi.lua:206` building the list in load order). The grid's column titles are five fixed names (`Options/Window/Map.lua:67`).

### SET-158 tooltips.points.sortPriority
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:123-124`; rows `Gui/WindowFrames/AchievementFrameHeader.lua:187-197` (outside slice)
- **Clients:** Retail, Classic
- **Shape:** object (live table), profile scope: array of five `PointsSortBy` numbers (`Settings/Enum.lua:16`: 1 Points, 2 Name, 3 Realm, 4 Faction, 5 Class). Rows Priority1..5 (selects); picking a value swaps it with the slot holding it, together with the reverse flags (`Gui/WindowFrames/AchievementFrameHeader.lua:168-183`). Shown: `tooltips` > Achievement points tooltip, labels L["Sort priority"] 1..5 (`Options/Window/Map.lua:141-150`).
- **Default:** `{ 1, 2, 3, 4, 5 }` (`Settings/Declarations.lua:123-124`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["tooltips.points.sortPriority"]`, profile; as its difference from the default, written at logout, e.g. `{ [1] = 2, [2] = 1 }`)
- **Writers:** `SetPriority` on the live table (`Gui/WindowFrames/AchievementFrameHeader.lua:168-183`); logout flush (`Settings/Store.lua:361-373`); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:49,169,195`
- **Flags:** none
- **Notes:** in-place edits fire no change event (`Settings/Store.lua:331-358`).
- **See also:** WIN-019

### SET-159 tooltips.points.sortReverse
- **Category:** SETTING
- **Location:** `Settings/Declarations.lua:125`; rows `Gui/WindowFrames/AchievementFrameHeader.lua:202-208` (outside slice)
- **Clients:** Retail, Classic
- **Shape:** object (live table), profile scope: array of five booleans, one per sort slot of SET-158. Rows Reverse1..5, label L["Reverse Sort"], indented under each priority (`Options/Window/Map.lua:142-150`).
- **Default:** `{ true, false, false, false, false }` (`Settings/Declarations.lua:125`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]`, profile; as its difference from the default, written at logout)
- **Writers:** row set writes the live table directly (`Gui/WindowFrames/AchievementFrameHeader.lua:207`); `SetPriority` swaps flags (`Gui/WindowFrames/AchievementFrameHeader.lua:180-182`); logout flush (`Settings/Store.lua:361-373`); profile copy/reset (SET-024)
- **Readers:** `Gui/WindowFrames/AchievementFrameHeader.lua:50,170,206`
- **Flags:** none
- **Notes:** none
- **See also:** WIN-020

### SET-160 minimap.icon
- **Category:** UI
- **Location:** `Settings/Declarations.lua:126`
- **Clients:** Retail, Classic
- **Shape:** object (live table), profile scope: LibDBIcon's own db table `{ hide = boolean, minimapPos = number?, lock = boolean? }` (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:168,252,272,331,343`).
- **Default:** `{ hide = true }` (`Settings/Declarations.lua:126`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["minimap.icon"]`, profile; as its difference from the default, written at logout)
- **Writers:** `hide = not minimap.showIcon` at load (`Krowi_AchievementFilter.lua:43`, `Libs/Krowi_Util/Icon.lua:53`); LibDBIcon on drag (`minimapPos`, `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:168`); logout flush (`Settings/Store.lua:361-373`)
- **Readers:** LibDBIcon (registered with this table, `Libs/Krowi_Util/Icon.lua:54`)
- **Flags:** DUPLICATE (`hide` is the inverse of `minimap.showIcon`, SET-097, `Settings/Declarations.lua:58`; copied at `Libs/Krowi_Util/Icon.lua:53`)
- **Notes:** the table is handed to LibDBIcon once, at load (`Krowi_AchievementFilter.lua:43-47`). After a settings-profile switch LibDBIcon keeps the old profile's table, so the icon's position stays the one from the profile current at load and later drags go into that profile (`Settings/Store.lua:331-358,453-463`). After a profile copy or reset, the store drops its own copy of the live table (`Settings/Store.lua:474,506`) while LibDBIcon keeps writing into the dropped one, which the logout save no longer writes (Hypothesis from the code paths; not proven in game).
- **See also:** LIBS-045

### SET-161 addon.Enum
- **Category:** STATIC
- **Location:** `Settings/Enum.lua:8-16`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { PointsFormat = { Account = 1, CharacterAndAccount = 2, Character = 3 },
    CriteriaBehaviour = { Overflow = 1, Truncate = 2, Flexible = 3 },
    GuideActionStyle = { Icons = 1, Links = 2 },
    GuideWaypointProvider = { Both = 1, MapPin = 2, TomTom = 3 },
    Modifier = { None = 1, Alt = 2, Ctrl = 3, Shift = 4, RightAlt = 5, RightCtrl = 6, RightShift = 7, LeftAlt = 8, LeftCtrl = 9, LeftShift = 10 },
    PointsSortBy = { Points = 1, Name = 2, Realm = 3, Faction = 4, Class = 5 } }
  ```
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Settings/Declarations.lua:8-124`, `Options/Layout.lua:299-322`, `Globals.lua:309-345`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:318,320`, `Gui/Guide/Content.lua:161`, `Plugins/GW2_UI/GW2_UI.lua:874`
- **Flags:** none
- **Notes:** the numbers are what saved files hold for the dropdown settings.

### SET-162 sectionOf
- **Category:** STATIC
- **Location:** `Settings/Store.lua:11`
- **Clients:** Retail, Classic
- **Shape:** `{ options = "Options", filters = "Filters" }`: profile system name to its section key in `KrowiAF_Settings`.
- **Default:** static
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `settings.Declare` (`Settings/Store.lua:136`), `Section` (`Settings/Store.lua:430-435`), `settings.Load` (`Settings/Store.lua:545`)
- **Flags:** none
- **Notes:** none

### SET-163 declarations
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:13,131-146`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { [key: string] = { Key, Kind = "value"|"map"|"object", Type?, Default?, Min?, Max?, Step?,
                      Scope = "profile"|"account", System = "options"|"filters", Depth? = 1|2 } }
  ```
- **Default:** `{}`
- **Lifetime:** session (filled by every Declare at file load, by features at load, `Features.lua:89,146-148`, and by plugins, `Plugins/AchievementsTabFixes.lua:29`, `Plugins/InstanceAchievementTracker.lua:13`)
- **Writers:** `settings.Declare` (`Settings/Store.lua:131-142`)
- **Readers:** every store call through `Declared` (`Settings/Store.lua:83-90`); `settings.Declaration`, `settings.Declared`, `settings.Row` (`Settings/Store.lua:144-165`)
- **Flags:** none
- **Notes:** defaults are filled: Kind "value", Scope "profile", System "options", map Depth 1 (`Settings/Store.lua:133-139`). Reading an undeclared key errors (`Settings/Store.lua:85`).

### SET-164 entryDefaults
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:14,276-286`
- **Clients:** Retail, Classic
- **Shape:** `{ [mapKey] = { [a] = value } | { [a] = { [b] = value } } }`, the registered default of each map entry.
- **Default:** `{}`; one empty table per declared map (`Settings/Store.lua:139`)
- **Lifetime:** session (rebuilt every load as tabs and special categories register)
- **Writers:** `settings.RegisterEntryDefault` (`Settings/Store.lua:277-286`); `settings.RemoveEntries` (`Settings/Store.lua:298`)
- **Readers:** `EntryDefault`, `settings.GetEntry`, `settings.Entries` (`Settings/Store.lua:216-327`); `string.KAF_AddDefaultValueText` (`Options/Options.lua:66`)
- **Flags:** none
- **Notes:** `Entries` lists registered and saved entries together, so a saved entry of an unregistered tab still shows up (`Settings/Store.lua:305-327`).

### SET-165 listeners / profileListeners
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:15-16,119-124,377-389`
- **Clients:** Retail, Classic
- **Shape:** `listeners = { [key] = { fn(key), ... } }`; `profileListeners = { options = { fn(system, name) }, filters = { ... } }`.
- **Default:** `{}`, `{ options = {}, filters = {} }`
- **Lifetime:** session
- **Writers:** `settings.OnChange` (`Settings/Store.lua:377-384`; callers `Options/General.lua:32,40`, `Options/Layout.lua:329-528`), `settings.OnProfileChanged` (`Settings/Store.lua:386-389`; callers `Options/Options.lua:32`, `Filters.lua:145`)
- **Readers:** `Fire` (`Settings/Store.lua:119-124`), `Before`/`After` (`Settings/Store.lua:393-426`)
- **Flags:** none
- **Notes:** a value change fires only when the effective value changed (`Settings/Store.lua:197,273`); after a profile switch, copy or reset, value keys fire only when they differ, map and object keys always fire, then the profile listeners run (`Settings/Store.lua:393-426`). Nothing fires inside `WithDefaults` (`Settings/Store.lua:120`).

### SET-166 Store load state (root, characterKey, account, current, currentName)
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:18-22,540-561`
- **Clients:** Retail, Classic
- **Shape:** `root` = the `KrowiAF_Settings` table; `characterKey` = "<name> - <realm>"; `account` = `root.Account`; `current = { options = profileTable, filters = profileTable }`; `currentName = { options = string, filters = string }`.
- **Default:** nil / `{}` until `settings.Load` (`Settings/Store.lua:540-561`)
- **Lifetime:** session (bound at ADDON_LOADED through `Settings/Migrations.lua:439`)
- **Writers:** `settings.Load`, `settings.SetProfile` (`Settings/Store.lua:461`), `settings.WithDefaults` (swaps them for throwaway tables, `Settings/Store.lua:519-523`)
- **Readers:** `StoreOf`, `Writable`, `Section`, `settings.IsLoaded` (`Settings/Store.lua:92-101,167-169,430-435`)
- **Flags:** none
- **Notes:** before `Load`, `Get` returns the declared default and `Set` errors (`Settings/Store.lua:97-101,173-182`).

### SET-167 built / snapshots (live objects)
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:23,25,331-373`
- **Clients:** Retail, Classic
- **Shape:** `built = { [savedProfileTable] = { [objectKey] = liveTable } }`; `snapshots = { [savedProfileTable] = { [objectKey] = { Mark = string, Copy = table } } }` (only while a failed migration waits).
- **Default:** `{}` each, reset at `Load` (`Settings/Store.lua:554`)
- **Lifetime:** session; flushed into the saved profile tables at logout
- **Writers:** `settings.GetObject` builds a live table from a copy of the default merged with the saved difference (`Settings/Store.lua:333-358`); `CopyProfile`, `DeleteProfile`, `ResetProfile` drop a profile's built objects (`Settings/Store.lua:474,490,506`)
- **Readers:** `Flush` (`Settings/Store.lua:361-373`), `settings.Save` (`Settings/Store.lua:533-536`)
- **Flags:** none
- **Notes:** an object stays bound to the profile it was built in until logout, also after a switch (`Settings/Store.lua:331-332`); objects of every profile built this session are written at logout.

### SET-168 touched (KrowiAF_Settings.MigrationFailed.Touched)
- **Category:** PERSISTED
- **Location:** `Settings/Store.lua:24,103-117,555`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  { ["account:<key>"] = true, ["<system>:<profile>:<key>"] = true, ["<system>:<profile>:*"] = true,
    ["profileOf:<system>:<character>"] = true }
  ```
- **Default:** nil; the table exists only inside a failed migration-1 record (`Settings/Migrations.lua:238,256`)
- **Lifetime:** saved (`KrowiAF_Settings.MigrationFailed.Touched`, account) while migration 1 waits for a retry; gone when the retry passes (`Settings/Migrations.lua:195`)
- **Writers:** `Touch`/`TouchKey` on every Set, SetEntry, RemoveEntries, profile action (`Settings/Store.lua:196,272,299,460,477,492,496,508`); `Flush` marks objects changed in place (`Settings/Store.lua:367-371`)
- **Readers:** the migration retry, which skips what the player set since (`Settings/Migrations.lua:144-155,184-186`, SV slice)
- **Flags:** none
- **Notes:** writes inside `WithDefaults` are not marked (`Settings/Store.lua:107,111`).

### SET-169 inDefaults / readCount
- **Category:** RUNTIME
- **Location:** `Settings/Store.lua:26,512-527`
- **Clients:** Retail, Classic
- **Shape:** boolean and counter: inside `settings.WithDefaults`, reads count settings read, writes go to throwaway tables, events are suppressed.
- **Default:** false, 0
- **Lifetime:** session (only during one `WithDefaults` call)
- **Writers:** `settings.WithDefaults` (`Settings/Store.lua:517-527`); reads increment `readCount` (`Settings/Store.lua:175,230,307,335`)
- **Readers:** `Touch`, `Fire`, `GetObject`, `RemoveEntries` (`Settings/Store.lua:107,120,298,350`)
- **Flags:** none
- **Notes:** used to derive each option row's default (`Options/Window/Source.lua:263`).

### SET-170 logoutFrame (PLAYER_LOGOUT)
- **Category:** EXTERNAL
- **Location:** `Settings/Store.lua:27,556-560`
- **Clients:** Retail, Classic
- **Shape:** a plain frame registered for `PLAYER_LOGOUT`, handler `settings.Save`.
- **Default:** created at the first `Load`
- **Lifetime:** session
- **Writers:** `settings.Load` (`Settings/Store.lua:556-560`)
- **Readers:** the game fires the event; `settings.Save` flushes every built object (`Settings/Store.lua:533-536`)
- **Flags:** none
- **Notes:** none

### SET-171 KrowiAF_Settings (the settings store's saved table)
- **Category:** PERSISTED
- **Location:** `Settings/Store.lua:540-553`; declared in `Krowi_AchievementFilter.toc:7`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    Version = number?,                   -- migrations run, 1..4 (SV slice, Settings/Migrations.lua:360-365,385)
    MigrationFailed = table?,            -- SV slice; holds Touched (SET-168) for migration 1, Step = n for a later one
    Account = { [key] = value },         -- account-scoped values, e.g. ["advanced.debugInfo"] = true
    Options = {                          -- the "options" profile system
      Profiles = { [profileName] = {
        [valueKey] = value,              -- e.g. ["window.movable"] = false
        [mapKey] = { [a] = { [b] = value } },        -- e.g. ["tabs.show"]["Blizzard_AchievementUI"]["Achievements"] = true
        [objectKey] = { ...difference from default } -- e.g. ["minimap.icon"] = { minimapPos = 210.5 }
      } },
      ProfileOf = { ["<name> - <realm>"] = profileName }   -- only characters not on "Default"
    },
    Filters = { Profiles = { [profileName] = { filters = {...}, search = {...} } }, ProfileOf = { ... } }
  }
  ```
- **Default:** `Account`, both sections, `Profiles`, `ProfileOf` and the current profile are created when missing at load (SET-M01)
- **Lifetime:** saved (`KrowiAF_Settings`, account; profiles inside are named sets chosen per character)
- **Writers:** `settings.Set`, `SetEntry`, `RemoveEntries`, `Flush`, profile functions (`Settings/Store.lua:185-510`); migrations (SV slice)
- **Readers:** `settings.Get`, `GetEntry`, `Entries`, `GetObject` (`Settings/Store.lua:173-358`); `Version` is handed to every saved-variable owner's `Load` after the migrations (`Settings/Migrations.lua:442-446`), where below 1 it makes `KrowiAF_SavedData`'s own `Version` count as absent (`SavedVariables/Owner.lua:156-158`)
- **Flags:** none
- **Notes:** a failing migration 4 (the saved-data conversion) leaves `Version` at 3 and `MigrationFailed = { Step = 4, AddonVersion, Error }`, retried at every load, and the player gets a chat line plus an error to the game's error handler at every login (`Settings/Migrations.lua:364,374-381`, `Krowi_AchievementFilter.lua:85-91`). Only what differs from a default is saved (`Settings/Store.lua:190-195,250-259,361-373`). `KrowiAF_Options` versus `KrowiAF_Settings`: `KrowiAF_Options` is the old AceDB options database, read only during migration 1 by `Settings/Check.lua:81-131` (in this slice) and `Settings/Migrations.lua:115`; no option row or runtime code reads it. Its shape as Check reads it: `{ profiles = { [profileName] = { <old nested option paths> = value } }, profileKeys = { ["<name> - <realm>"] = profileName } }`; any other leaf (an AceDB `global` or `char` section, a profile that is not a table) is an "unread" record that fails the migration (`Settings/Check.lua:102-123,154-156,211`). `KrowiAF_Filters` has the same `profiles`/`profileKeys` shape, and `KrowiAF_SearchOptions` is read only at `profiles.Default` (`Settings/Check.lua:86-92,124-129`). A passed migration sets all three to nil (`Settings/Migrations.lua:131,436`). It stays declared on the .toc so a player who returns late is still migrated (`Settings/Migrations.lua:16-19`). Features and plugins declare more keys into the same table (`Features.lua:89,146-148`, `Filters.lua:51`, `SearchOptions.lua:17`, `Plugins/AchievementsTabFixes.lua:29`, `Plugins/InstanceAchievementTracker.lua:13`).
- **See also:** SV-002

## Migrations

### SET-M01 Settings store structure fill
- **Location:** `Settings/Store.lua:543-553`
- **Trigger:** if-nil-then-set
- **What it does:** `root.Account = root.Account or {}`; for each of `Options` and `Filters`: the section, its `Profiles` and `ProfileOf` tables created when missing; the character's current profile (`ProfileOf[character]` or "Default") created as `{}` when missing. Deletes nothing.
- **Saved variable(s):** `KrowiAF_Settings`
- **Runs:** every load (ADDON_LOADED, through `Settings/Migrations.lua:439`)

### SET-M02 First weekday of the calendar filled from the game
- **Location:** `Options/Layout.lua:19-30`, called from `Options/Layout.lua:32-36` (mayLoad true) and `Options/Layout.lua:1424-1426` (mayLoad false)
- **Trigger:** if-unset-then-set (value outside 1..7, the declared -1)
- **What it does:** when `calendar.firstWeekDay` is not 1..7: at login loads `Blizzard_Calendar` if needed (commented "breaks Blizzard_Calendar", `Options/Layout.lua:27`) and sets the current options profile's value to `CALENDAR_FIRST_WEEKDAY`; after a profile switch, copy or reset it does so only when `Blizzard_Calendar` is already loaded, else leaves -1 for the next login.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["calendar.firstWeekDay"]`)
- **Runs:** every load (options PostLoad) and after every options-profile action

### SET-M03 Search preview count clamped to the window height
- **Location:** `Options/Layout.lua:386-391`, called from `Options/Layout.lua:393-398` and `Options/Layout.lua:1430`
- **Trigger:** clamp
- **What it does:** recomputes the slider max of `searchBox.numberOfSearchPreviews` (`17 + floor(heightOffset / 29)`, `Options/Options.lua:100-103`); when the saved count is above it, sets the count to the max.
- **Saved variable(s):** `KrowiAF_Settings` (`Options.Profiles[<current>]["searchBox.numberOfSearchPreviews"]`)
- **Runs:** on every change of `window.achievementFrameHeightOffset`, and after an options-profile action before the achievement window loaded. Not at login: PostLoad only sets the max (`Options/Layout.lua:35`).

### SET-M04 Options window saved table
- **Location:** `Options/Window/Window.lua:15-19`
- **Trigger:** if-nil-then-set
- **What it does:** `addon.SavedVariables.SavedData.Table("OptionsWindow")` makes `KrowiAF_SavedData.OptionsWindow = {}` when absent (and the `KrowiAF_SavedData` table itself when the variable is nil, `SavedVariables/Owner.lua:107-122`), then `.Seen = .Seen or {}`. Deletes nothing. On a detached owner (saved file from a newer format) it fills a session-only stand-in instead (`SavedVariables/Owner.lua:162-172`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** every time the window asks for its saved table (first open, IsNew, Landing, OnSectionShown)

### SET-M05 Live objects written back as their difference from the default
- **Location:** `Settings/Store.lua:361-373,533-536`
- **Trigger:** clean-up at logout
- **What it does:** for every object built this session, replaces its saved value with `Diff(live, default)`: fields equal to the default are dropped; an object equal to its default is removed (nil).
- **Saved variable(s):** `KrowiAF_Settings` (objects in any options or filters profile, and account objects)
- **Runs:** every logout (`PLAYER_LOGOUT`) and on `CopyProfile` for the source profile (`Settings/Store.lua:471`)

### SET-M06 Stray housing-context key bindings removed
- **Location:** `Options/Options.lua:77,89-96`
- **Trigger:** clean-up of an old bug (an older version passed the slot as binding context, binding keys in the "HousingEditor" contexts)
- **What it does:** whenever a key binding row is set, removes every key the command has in the `HousingEditor` and `HousingEditorBasicDecorMode` binding contexts (unless that is the command's own context), then saves the bindings.
- **Saved variable(s):** none (the game's key bindings)
- **Runs:** on every key binding change through `options.SetKeyBinding`, only where `Enum.BindingContext` exists

## Suggestion candidates

### SET-C01 Points format choices say "(default)" on the wrong choice
- **Current behaviour:** the dropdown lists "Account wide (default)" for choice 1, but the default is choice 2, Character / Account wide (SET-012, SET-145; `Options/Layout.lua:302`, `Settings/Declarations.lua:106`).
- **Proposed behaviour:** no "(default)" in a choice's text; the window's default line already names the default.
- **Why more intuitive for the player:** the label contradicts what the addon does on a new install.
- **Impact on existing saved data:** none.
- **Risk:** none.

### SET-C02 Date format presets: "Custom" jumps back to a preset
- **Current behaviour:** picking Custom writes the same format as preset 3, and the dropdown then shows preset 3 (SET-014; `Options/Layout.lua:498,504,506-513`). Presets are translated strings, so a saved preset is "custom" in another language (SET-129).
- **Proposed behaviour:** Custom keeps the current string and only focuses the text field; presets are stored as the format text the player saw.
- **Why more intuitive for the player:** choosing Custom should not change the format or snap to another preset.
- **Impact on existing saved data:** none; the saved value is already the format string.
- **Risk:** none known.

### SET-C03 First weekday: Defaults leaves the calendar on "-1"
- **Current behaviour:** the stored -1 means "use the game's", filled at login (SET-M02). The calendar section's Defaults puts -1 back, which leaves the dropdown empty and the calendar computing with -1 until the next login (SET-070; `Options/Layout.lua:19-30`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:311`). The section also always counts the row as changed.
- **Proposed behaviour:** an explicit "Game default" choice that follows the game's first weekday at read time, without writing it into the profile.
- **Why more intuitive for the player:** Defaults does what it says, and the row is not marked changed when the player never touched it.
- **Impact on existing saved data:** a stored weekday equal to the game's could be read as "Game default"; -1 maps to it.
- **Risk:** a player who deliberately picked the same day as the game's would follow future game changes.

### SET-C04 Tab choices saved as list positions
- **Current behaviour:** `window.microButtonTab`, `window.tabPriority.tab` and `categories.shownOnTab` store indexes into account-wide or load-order tab lists, per profile (SET-143, SET-150, SET-157). Defaults resets the micro button to index 1, Blizzard's tab on a new install.
- **Proposed behaviour:** store the tab by its addon and tab name; Defaults gives this addon's Achievements tab for the micro button and Expansions for tab priority.
- **Why more intuitive for the player:** the choice stays on the same tab when a plugin tab comes or goes, and Defaults gives what a new install gives.
- **Impact on existing saved data:** each index converted to the tab it points at now (`KrowiAF_SavedData.Tabs[index]`, `addon.TabsOrder[index]`).
- **Risk:** a saved index already pointing at the wrong tab is carried over as that wrong tab.

### SET-C05 Minimap icon place tied to the profile active at login
- **Current behaviour:** the icon's position and hide flag live in the options profile, but LibDBIcon keeps the table of the profile current at load; a profile switch does not move the icon, and later drags go into the old profile (SET-160). `hide` duplicates `minimap.showIcon` (SET-097).
- **Proposed behaviour:** keep the icon's place account-wide (or follow the profile switch) and derive hidden from Show minimap icon alone.
- **Why more intuitive for the player:** the icon stays where it was dragged, whatever the profile.
- **Impact on existing saved data:** take `minimapPos` from the profile of the character that logs in first; drop `hide`.
- **Risk:** players with different icon places per profile lose that.

### SET-C06 Options that change nothing
- **Current behaviour:** the four Criteria on units options are saved and shown although the feature is off (SET-133..SET-136); the experimental Collections setting is saved but unreachable (SET-065).
- **Proposed behaviour:** leave the criteria section out until the feature returns; drop the Collections value.
- **Why more intuitive for the player:** no switches that do nothing.
- **Impact on existing saved data:** the saved values can be dropped or kept dormant for the feature's return.
- **Risk:** a player's choices are lost if the feature comes back and the values were dropped.

### SET-C07 Slider limits that change under the player
- **Current behaviour:** Number of summary achievements is declared 1..25 but its slider max becomes the total number of achievements after login (SET-107); Number of search previews' max depends on the window height and silently lowers the saved value when the height shrinks (SET-102, SET-M03). Window height offset says "requires a reload" yet applies at once (SET-137).
- **Proposed behaviour:** fixed, documented limits; a lower height trims the shown previews without overwriting the saved count; reload markers only where a reload is needed.
- **Why more intuitive for the player:** a slider's range and the saved value stay as set.
- **Impact on existing saved data:** values above a new fixed max are clamped once.
- **Risk:** players relying on more than 25 summary rows would be capped.

### SET-C08 Remember position only gates saving
- **Current behaviour:** with Remember frame position off, the window and calendar still open at the last saved place (account-wide), and only new drags are not saved; turning it off resets the place (SET-146, SET-147; `Gui/Gui.lua:439-452`, `Gui/MovableFrames.lua:49-56`).
- **Proposed behaviour:** off means the default place on every open; the setting and the place have the same scope.
- **Why more intuitive for the player:** the option's name says whether the window comes back where it was left.
- **Impact on existing saved data:** none; saved places stay for when it is on.
- **Risk:** players who moved the window once and then turned the option off would see it at the default place.

### SET-C09 Shift click pastes or tracks depending on chat
- **Current behaviour:** Paste to Chat and Toggle Tracking both default to Shift; Shift pastes while a chat line is open, otherwise toggles tracking (SET-093, SET-095).
- **Proposed behaviour:** keep the behaviour but say it in both option descriptions, or warn when two actions share a modifier.
- **Why more intuitive for the player:** the overlap is invisible today.
- **Impact on existing saved data:** none.
- **Risk:** none.

## Files read
- `Options/Credits.lua` full
- `Options/Files.xml` full
- `Options/General.lua` full
- `Options/Layout.lua` full
- `Options/Options.lua` full
- `Options/Plugins.lua` full
- `Options/Profiles.lua` full
- `Options/Window/Changelog.lua` full
- `Options/Window/Files.xml` full
- `Options/Window/Help/Files.xml` full
- `Options/Window/Help/Help.lua` full
- `Options/Window/Help/Pictures.lua` full
- `Options/Window/Help/ShowMe.lua` full
- `Options/Window/Map.lua` full
- `Options/Window/Model.lua` full
- `Options/Window/Source.lua` full
- `Options/Window/Stub.lua` full
- `Options/Window/Window.lua` full
- `Settings/Check.lua` full
- `Settings/Declarations.lua` full
- `Settings/Enum.lua` full
- `Settings/Files.xml` full
- `Settings/Store.lua` full
- `Settings/Migrations.lua` skimmed: SV slice's file; read lines 1-399 only to understand root keys, Touched and when `KrowiAF_Options` is cleared, and at 19ea0037 the diff (migration 4, the owners' load at 419-455), not inventoried
- `Settings/Conversion.lua` not read: SV slice's file (loaded by `Settings/Files.xml:5`)
- update to 19ea0037: `git diff 71729da4 19ea0037` of every changed file in this slice (`Options/General.lua`, `Options/Layout.lua`, `Options/Window/Help/ShowMe.lua`, `Options/Window/Source.lua`, `Options/Window/Window.lua`, `Settings/Files.xml`) and of the outside files cited here; `Options/Window/Window.lua` full again; `SavedVariables/SavedData.lua` full, `SavedVariables/DebugTable.lua` full, `SavedVariables/Owner.lua:86-230`, `SavedVariables/Achievements.lua:1-40,222-345`, `Data/SpecialCategories.lua:1-175,268-340`, `Api/TabDataApi.lua` full, `Libs/Krowi_Options/Krowi_Options.lua` (grep for Saved)
- `Settings/Renames.lua` skimmed: SV slice's file; grepped for two keys only
- outside-slice excerpts read to find readers and writers: `Krowi_AchievementFilter.lua:25-113`, `Globals.lua:287-343`, `Gui/Gui.lua:1-30,100-115,200-265,320-408,436-457`, `Gui/MovableFrames.lua:38-61`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:270-284`, `Api/TabDataApi.lua` (full), `Api/API.lua:160-175`, `Data/SpecialCategories.lua:154-174,289-339`, `Data/Data.lua:136-150`, `Data/TooltipData.lua` (function list), `DataAddons/Shared/TabData.lua`, `Gui/WindowFrames/AchievementFrameHeader.lua:151-214`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:108-150`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:336-366`, `Features.lua:90-110`, `Libs/Krowi_Util/Icon.lua` (grep), `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:345-358` (and grep), `Libs/Krowi_Options/Krowi_Options.lua:55-80,215-280`, `Libs/Krowi_Util/Options/InjectOptions.lua:15-90`, `Bindings.xml:20-22`, `Gui/FilesModern.xml`, `Gui/FilesClassic.xml`

## Notes
- Every option row of this slice is also written by the options window's section Defaults (`Options/Window/Model.lua:247-261`) and by settings-profile copy/reset (`Settings/Store.lua:466-510`); the store saves a value only when it differs from its declared default (`Settings/Store.lua:190-195`).
- Settings declared outside this slice into the same store (FEAT and others should list them): feature switches and feature settings (`Features.lua:89,146-148`), `filters` and `search` objects in the filters system (`Filters.lua:51`, `SearchOptions.lua:17`), `plugins.achievementsTabFixes.renameExplorationDragonIslesCategory` (`Plugins/AchievementsTabFixes.lua:29`), `plugins.instanceAchievementTracker.addToRightClickMenu` (`Plugins/InstanceAchievementTracker.lua:13`).
- `addon.ChangeAchievementMicroButtonOnClick` silently resets `window.microButtonTab` when it is past the end of `KrowiAF_SavedData.Tabs` (`Globals.lua:293-298`), and `AssignProperTabsOrder` deletes `tabs.order`/`tabs.show` entries and tab records of unloaded tab addons (`Gui/Gui.lua:326-355`): whoever owns `Gui/Gui.lua` and `Globals.lua` should list these under Migrations.
- `KrowiAF_SavedData.RememberLastPosition` (account-wide) is read on window load regardless of the profile-scoped remember settings (`Gui/Gui.lua:439-452`); writers, all through the owner's `SetPosition` (`SavedVariables/SavedData.lua:225-232`), in `Gui/Gui.lua:14-20`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`, `Gui/MovableFrames.lua:49-56`, `Gui/TextFrame/TextFrameMixin.lua:53-60`.
- `KrowiAF_SavedData.FirstTimeSetUp` (`AchievementTabsSwitched`, `YBindingPending`) is written at `Gui/Gui.lua:388-393`.
- `Gui/Collections/` is never loaded (`Gui/FilesModern.xml:12` commented out), yet still holds readers of `categories.indentation` and `categories.mouseWheelPanScalar`.
- The Excluded "Include all" button removes `KrowiAF_SavedData.ExcludedAchievements` through the owner's `ClearExcluded()` (`Options/Layout.lua:207,218`, `SavedVariables/SavedData.lua:202-208`); the owner of that saved data should list it as a caller.
- The Watch List's Copy Account Wide to Character copies every watched entry to the character, including entries only other characters watch (`SavedVariables/Achievements.lua:282-288`; the same before the owners); the comment at `SavedVariables/Achievements.lua:281` says account-wide only.
- `Settings/Files.xml:5` now loads `Settings/Conversion.lua` (migration 4's conversion) between `Check.lua` and `Migrations.lua`; the SV slice inventories it.
- `addon.TooltipData.Load` is commented out (`Krowi_AchievementFilter.lua:50`), so `Data/TooltipData.lua`'s hooks never run.
- `Options/Window/Map.lua:67` hard-codes five tab columns for the special-categories grid while `categories.shownOnTab` has one column per tab in `addon.TabsOrder`, plugins' tabs included.