# Slice LIBS

## Entries

### LIBS-001 Krowi_Tooltip
- **Category:** UI
- **Location:** `Libs/Krowi_Util/Krowi_Util.xml:7`
- **Clients:** Retail, Classic (`Libs/Files.xml:2` includes `Krowi_Util.xml` unconditionally; `Krowi_AchievementFilter.toc:29`)
- **Shape:** A global `GameTooltip` frame named `Krowi_Tooltip`, inherits `GameTooltipTemplate`, parent `UIParent`, strata `TOOLTIP`, hidden at start. Holds no data of its own; its lines are rebuilt by every caller on each show.
- **Default:** hidden (`Libs/Krowi_Util/Krowi_Util.xml:7`)
- **Lifetime:** session (frame exists for the whole session; content rebuilt per hover)
- **Writers:** `icon:OnAddonCompartmentEnter` (`Libs/Krowi_Util/Icon.lua:65-70`), achievement tooltip (`Gui/AchievementTooltip/AchievementTooltip.lua:123-140`), browsing history buttons (`Gui/BrowsingHistory/BrowsingHistory.lua:48-86`), world map button (`Gui/WorldMapButton/WorldMapButtonMixin.lua:49-56`), header points tooltip (`Gui/WindowFrames/AchievementFrameHeader.lua:113-126`), reward preview (`Features/RewardPreview/WindowMixin.lua:32-58`, `:213-222`), event reminder alerts (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:78-85`), guide (`Gui/Guide/Content.lua:70-76`), and others found by grep for `Krowi_Tooltip` (about 30 files)
- **Readers:** `Gui/AchievementTooltip/TransmogObjectives.lua:86`, `:120`, `:196-201` (reads owner and lines back); `Gui/BrowsingHistory/BrowsingHistory.lua:27` (owner check); tests `Tests/Tooltip.lua:463`, `Tests/Pictures.lua:268-581`
- **Flags:** none
- **Notes:** Defined by the library but used as KAF's general-purpose tooltip in place of `GameTooltip`. The addon compartment tooltip uses it (`Libs/Krowi_Util/Icon.lua:66-69`); the minimap button does not (it uses LibDBIcon's own `LibDBIconTooltip`, LIBS-047).

### LIBS-002 LibStub (vendored copy)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Libs/LibStub.lua:3-35`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Libs/Files.xml:7`, included from `Libs/Krowi_Util/Krowi_Util.xml:9`)
- **Shape:** Global `LibStub` registry shared by every addon in the client:
  ```
  LibStub = {
    libs   = { [major: string] = libTable },   -- example: ["Krowi_Util_2"] = {...}
    minors = { [major: string] = number },     -- example: ["LibDBIcon-1.0"] = 44
    minor  = 2                                 -- LibStub's own version
  }
  ```
  `NewLibrary` returns nil when an equal or higher minor is already registered (`:18-19`).
- **Default:** empty `libs`/`minors` unless another addon created LibStub first (`:4-10`)
- **Lifetime:** session
- **Writers:** `LibStub:NewLibrary` (`Libs/Krowi_Util/Libs/LibStub.lua:14-23`), called by every library in this slice
- **Readers:** `LibStub:GetLibrary` / `LibStub(...)` (`:25-31`, `:35`); KAF calls e.g. `Features/RightClickMenu/WowheadLink.lua:5`, `Gui/WorldMapButton/WorldMapButton.lua:5`, `Features/DataManager/Transfer.lua:61-62`
- **Flags:** none
- **Notes:** Writes the global `LibStub` (`:11`). Which copy of each library wins is decided here: first-loaded wins at equal minors.

### LIBS-003 CallbackHandler-1.0 registries (vendored in Krowi_Util)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Libs/CallbackHandler.lua:3-197`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Libs/Files.xml:8`)
- **Shape:** Each `CallbackHandler:New(target)` builds one registry:
  ```
  registry = {
    recurse = number,                          -- nesting depth of Fire
    events = { [eventName: string] = { [selfOrAddonId] = function } },
    insertQueue = { ... }?                     -- registrations made during a Fire, applied after
  }
  ```
  and writes `RegisterCallback`, `UnregisterCallback`, `UnregisterAllCallbacks` onto the target (`:81`, `:144`, `:165`).
- **Default:** empty registry per target (`:46-47`)
- **Lifetime:** session
- **Writers:** `target.RegisterCallback` (`:81-141`), `UnregisterCallback` (`:144-161`), `UnregisterAllCallbacks` (`:165-193`)
- **Readers:** `registry:Fire` (`:50-74`), dispatching through `securecallfunction` (`:16-23`)
- **Flags:** none
- **Notes:** Registries created in KAF's load: LibDataBroker's (`Libs/Krowi_Util/Libs/LibDataBroker.lua:10`) and LibDBIcon's (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:18`). The only `RegisterCallback` calls on them in the shipped tree are LibDBIcon's own (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:44-48`); the other `RegisterCallback` hits are Blizzard callback registries (e.g. `Gui/TextFrame/TextFrame.lua:73`) or the unloaded `Libs/Krowi_Util/Options/Options.lua:55-57`.

### LIBS-004 LibDataBroker-1.1 data object storage (vendored in Krowi_Util)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Libs/LibDataBroker.lua:6-89`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Libs/Files.xml:9`)
- **Shape:**
  ```
  lib.attributestorage = { [dataObjectProxy] = { [attr: string] = any } }  -- the real attribute values
  lib.namestorage      = { [dataObjectProxy] = name: string }
  lib.proxystorage     = { [name: string] = dataObjectProxy }              -- example: ["Krowi_AchievementFilterLDB"] = proxy
  lib.callbacks        = CallbackHandler registry (LIBS-003)
  ```
  Data objects are proxies with metatable `lib.domt`; writing an attribute fires four `LibDataBroker_AttributeChanged*` callbacks (`:22-32`).
- **Default:** empty (`:11`)
- **Lifetime:** session
- **Writers:** `lib:NewDataObject` (`:36-51`), proxy `__newindex` (`:22-32`); KAF's only object is created by `icon:CreateIcon` (`Libs/Krowi_Util/Icon.lua:40-46`)
- **Readers:** proxy `__index` (`:17`); LibDBIcon reads `icon`, `iconCoords`, `iconR/G/B`, `OnClick`, `OnTooltipShow`, `OnEnter`, `OnLeave` from the object (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:70-95`, `:143-145`, `:207`, `:238-244`)
- **Flags:** none
- **Notes:** The same code ships a second time as `Libs/LibDataBroker-1.1/LibDataBroker-1.1.lua` (LIBS-052), which never runs past its guard.

### LIBS-005 AceLocale-3.0 application registry (vendored in Krowi_Util)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Libs/AceLocale-3.0.lua:5-133`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Libs/Files.xml:11`)
- **Shape:**
  ```
  AceLocale.apps     = { [appKey: string|table] = localeTable }   -- one per library/addon
  AceLocale.appnames = { [localeTable] = appKey }
  gameLocale: string    -- GetLocale(), with "enGB" mapped to "enUS" (:15-18); GAME_LOCALE global overrides it (:92)
  registering: table    -- the locale table currently being filled (:42)
  ```
  App keys in KAF's load: `"Krowi_Util_2"`, `"Krowi_PopupDialog_2"`, `"Krowi_Options_2"`, and for KAF itself the private `addon` table (see LIBS-016). `Krowi_Menu_2` gets helper functions but never calls `NewLocale`, so it is no key here.
- **Default:** empty (`:20-21`)
- **Lifetime:** session
- **Writers:** `AceLocale:NewLocale` (`:89-121`), the write proxies (`:48-69`), and the read metatables, which `rawset` every missing key to itself on first read (`:26`, `:35`)
- **Readers:** `AceLocale:GetLocale` (`:128-133`) via LocalizationHelper (`Libs/Krowi_Util/LocalizationHelper.lua:32-34`)
- **Flags:** none
- **Notes:** Non-default locales other than the game's are dropped (`:110-112`). A non-silent app (Krowi_Util_2) reports each missing key once to the error handler (`:24-30`); KAF's app is silent (`Libs/Libs.lua:9`), so a missing KAF key silently shows the key text. Default-locale writes never overwrite an existing value (`:62-69`).

### LIBS-006 KROWI_LIBMAN
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/LibMan.lua:8-120`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:10`)
- **Shape:** Global library manager (itself LibStub library `Krowi_LibMan`, minor 0, `:43`):
  ```
  KROWI_LIBMAN = {
    Name = "Krowi_LibMan", Version = 0,
    Util = Krowi_Util_2 lib,                 -- set by SetUtil (Krowi_Util.lua:14)
    CurrentLibrary = lib,                    -- last library created/claimed with SetCurrent
    CurrentAddon = addon,                    -- KAF's private namespace after Libs.lua
    Addons = { [addonName: string] = addonPrivateTable },  -- ["Krowi_AchievementFilter"] = addon
  }
  ```
- **Default:** `Addons` nil until first `NewAddon` (`:91`)
- **Lifetime:** session
- **Writers:** `NewLibrary` / `SetCurrentIfRequested` (`:10-41`), `SetUtil` (`:79-81`), `NewAddon` (`:90-120`, called from `Libs/Libs.lua:3-10`)
- **Readers:** `GetLibrary` (`:49-52`), `GetCurrentLibrary` (`:54-59`; used by the locale files of Krowi_Util, Krowi_PopupDialog and Krowi_Options, e.g. `Libs/Krowi_PopupDialog/Localization/enUS.lua:8`), `GetUtil` (`:83-88`), `NewSubmodule` (`:61-77`); KAF: `Options/Window/Window.lua:109`, `Options/Window/Help/Help.lua:75`
- **Flags:** none
- **Notes:** `Addons["Krowi_AchievementFilter"]` and `CurrentAddon` expose KAF's private namespace through a global for the session (not saved). `if KROWI_LIBMAN then return end` (`:8`): the first-loaded LibMan wins regardless of version. `NewLibrary` sets `CurrentLibrary` even when the copy does not win (`:23-25`), so submodules and locale files attach to whichever copy is registered.

### LIBS-007 Krowi_Util_2 client flags
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Krowi_Util.lua:16-28`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:12`)
- **Shape:** Booleans on the Util library (`addon.Util`, via `Libs/Libs.lua:5`, `Libs/Krowi_Util/LibMan.lua:102-104`), from the major number of `GetBuildInfo()` and `WOW_PROJECT_ID`:
  ```
  IsClassicEra   = major == "1"
  IsBCCClassic   = major == "2"
  IsWrathClassic = major == "3"
  IsCataClassic  = major == "4"
  IsMistsClassic = major == "5"
  IsClassicWithAchievements = Wrath or Cata or Mists
  IsTheWarWithin = major == "11"
  IsMidnight     = major == "12"
  IsMainline     = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
  IsForever      = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
  IsModern       = IsMainline or IsForever
  ```
- **Default:** computed once at file load (`:16-28`)
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Krowi_Util.lua:18-28` only
- **Readers:** about 160 reads in about 80 shipped files (grep `Util\.Is(...)`), e.g. `Gui/Gui.lua:26`, `Gui/BlizzardOverrides.lua:51-56`, `Features/RightClickMenu/WowheadLink.lua:34-38`, `Options/Options.lua:11`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:62`; `IsClassicEra`, `IsBCCClassic`, `IsTheWarWithin`, `IsMidnight` and `IsForever` are read nowhere in the shipped tree outside their definition (only `IsModern` uses `IsForever`, `:28`)
- **Flags:** DUPLICATE (Krowi_WorldMapButtons computes its own `IsForever`/`IsMainline` differently, LIBS-039)
- **Notes:** `string.match` on the build string returns the first capture, the major as a string (`:17`). `WOW_PROJECT_CAMELOT` is nil outside Forever, so `IsForever` is `WOW_PROJECT_ID == nil` = false there (`:27`). KAF does not load on Forever (`Krowi_AchievementFilter.toc:1`).

### LIBS-008 DelayObjects (DelayFunction debounce registry)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Krowi_Util.lua:101-111`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  lib.DelayObjects = { [delayObjectName: string] = C_Timer timer handle }   -- example: ["KAF_FilterRefresh"] = <timer>
  ```
  `DelayFunction(name, delay, func, ...)` does nothing while `DelayObjects[name]` is set; otherwise starts a `C_Timer.NewTimer` that calls `func(...)` and then clears the key.
- **Default:** `{}` (`:101`)
- **Lifetime:** session; each key lives from the call until its timer fires
- **Writers:** `lib.DelayFunction` (`:102-111`)
- **Readers:** `lib.DelayFunction` (`:103`). Keys used: `"KrowiAF_AchievementCalendarFrame_OnEvent"` (`Gui/AchievementCalendar/Frame/FrameMixin.lua:236`), `"KrowiAF_AchievementButton_OnSizeChanged"` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:273`), `"KrowiAF_AddToBrowsingHistory"` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:70`), `"KrowiAF_AchievementsFrame_OnEvent"` (`:97`), `"KrowiAF_CategoriesFrame_OnEvent"` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:50`), `"KAF_FilterRefresh"` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:89`), `"KrowiAF_SummaryFrame_OnEvent"` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:97`), `"Krowi_ProgressBar_OnSizeChanged"` (`Libs/Krowi_ProgressBar/Krowi_ProgressBarMixin.lua:19`)
- **Flags:** none
- **Notes:** First call wins: the arguments of later calls within the window are dropped (`:103-105`), not the last ones. The key is cleared only after `func` returns (`:108-109`); if `func` errors, the key stays set and every later call with that name is ignored for the rest of the session. The key name is global across every addon sharing this Util copy.

### LIBS-009 Constants
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Constants.lua:11-16`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:13`)
- **Shape:**
  ```
  Krowi_Util_2.Constants = {
    AceLocaleName = "AceLocale-3.0",
    DiscordInviteLink = "https://discord.gg/mdBFQJYeQZ",
    DiscordServerName = "Krowi's Addons",
    CurseForgeLinkBase = "https://www.curseforge.com/wow/addons/",
    WagoIoLinkBase = "https://addons.wago.io/addons/",
  }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Constants.lua:11-16`
- **Readers:** `Libs/Krowi_Util/LocalizationHelper.lua:11`, `Libs/Krowi_Util/MetaData.lua:14-15`, `Options/General.lua:254-255`
- **Flags:** none
- **Notes:** none

### LIBS-010 Colors (RGB tables and colour format strings)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Colors.lua:47-81`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:15`)
- **Shape:** On `addon.Util.Colors`:
  ```
  <Name>RGB = { R: number, G: number, B: number, Hex: string }   -- Hex "AARRGGBB", alpha first (:35-40, :72)
  <Name>    = "|cAARRGGBB%s|r"                                   -- format string, copied in by DeepCopyTable (:73-74, :80)
  Names: AddonBlue (0.11,0.57,0.76), TpInstr (0.5,0.8,1.0), Green/LightGreen (QuestDifficultyColors / HighlightColors 'standard'),
         Grey/LightGrey ('trivial'), Red/LightRed ('impossible'), Orange/LightOrange ('verydifficult'),
         Yellow (GameFontNormal colour), White (GameFontHighlight colour), Poor/Common/Uncommon/Rare/Epic (ITEM_QUALITY_COLORS[0..4])
  ```
- **Default:** values read from Blizzard globals once at file load (`:50-65`)
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Colors.lua:47-81`
- **Readers:** about 115 reads in 19 shipped files outside tests (grep `Util\.Colors|:SetColor\w+\(\)`), e.g. `Gui/Gui.lua:299-310`, `Gui/BlizzardOverrides.lua:25`, `Gui/AchievementTooltip/TransmogObjectives.lua:238-239`
- **Flags:** none
- **Notes:** A snapshot of Blizzard's colour tables at load; later changes by other addons are not seen.

### LIBS-011 string.SetColor<Name> extensions
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Colors.lua:68-79`
- **Clients:** Retail, Classic
- **Shape:** One function per colour of LIBS-010 written into Lua's global `string` table: `string.SetColorAddonBlue`, `SetColorRed`, `SetColorOrange`, ... each `function(self) return format(colorFormat, self) end`, usable as `("text"):SetColorRed()`.
- **Default:** set at file load (`:75-77`)
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Colors.lua:75-77`
- **Readers:** e.g. `Icon.lua:7-11`, `Gui/AchievementTooltip/MostProgress.lua:153-159`, `Libs/Krowi_Util/Localization/Shared.lua:27`
- **Flags:** none
- **Notes:** Modifies the `string` library shared by every addon in the client; the last copy loaded overwrites.

### LIBS-012 Strings lazy text caches
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Strings.lua:32-47`
- **Clients:** Retail, Classic
- **Shape:** File-local strings filled on first use from `Krowi_Util_2.L`: `reloadSuffix` = `"\n\n" .. L['Requires a reload']` (`:35`), `defaultValuePrefix` = `"\n\n" .. L['Default value'] .. ": "` (`:44`), `checkedText` = `L['Checked']` (`:45`), `uncheckedText` = `L['Unchecked']` (`:46`).
- **Default:** nil (`:32`, `:41`)
- **Lifetime:** session (set on first call)
- **Writers:** `sub.AddReloadRequired` (`:33-38`), `sub.AddDefaultValueText` (`:42-61`)
- **Readers:** same functions; reached through `string.K_AddReloadRequired`/`K_AddDefaultValueText` from e.g. `Features.lua:170`, `Options/Options.lua:70`, `Options/Window/Source.lua:63-64`
- **Flags:** none
- **Notes:** `L['Requires a reload']` is orange-coloured in `Libs/Krowi_Util/Localization/Shared.lua:27`.

### LIBS-013 string.K_ReplaceVars / K_AddReloadRequired / K_AddDefaultValueText
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Strings.lua:13-30`, `:39`, `:42-62`
- **Clients:** Retail, Classic
- **Shape:** Functions written into the global `string` table. `K_ReplaceVars(str, vars)` replaces `{name}` placeholders from a table (or all of them with one value); `K_AddReloadRequired(str)` appends the reload line; `K_AddDefaultValueText(str, startTbl, valuePath, values)` walks a dotted path in a defaults table and appends "Default value: <Checked|Unchecked|value>".
- **Default:** set at file load (`:30`, `:39`, `:62`)
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Strings.lua:30`, `:39`, `:62`
- **Readers:** about 300 uses of `K_*`/`KAF_*` string helpers in shipped `.lua` files (grep), e.g. `Features.lua:170`, `Options/General.lua:254`, `Options/Options.lua:37-38`, `:70`, `Options/Window/Source.lua:63-64`
- **Flags:** none
- **Notes:** KAF's own `KAF_AddDefaultValueText` (`Options/Options.lua:61-71`) looks the default up in the settings store and then calls `K_AddDefaultValueText({ value = default }, "value", values)` (`:70`), so Krowi_Util still writes the line. `Options/Window/Source.lua:63-64` calls `K_AddReloadRequired("")` and `K_AddDefaultValueText("", { v = "" }, "v")` to get the two suffix texts.

### LIBS-014 addon.Metadata and metadataCache
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/MetaData.lua:11-41`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:17`)
- **Shape:** File-local `metadataCache = { [addonName] = record }`; KAF's record is `addon.Metadata` (`Libs/Krowi_Util/LibMan.lua:114-116`, `Libs/Libs.lua:7`):
  ```
  {
    AddonName = "Krowi_AchievementFilter",
    Title = "Krowi's |cFF1D92C2Achievement Filter|r",   -- .toc:2
    Prefix = "KrowiAF",                                 -- .toc:3 X-Prefix
    Acronym = "KAF",                                    -- .toc:4 X-Acronym
    Build = "<GetBuildInfo() version string>",
    Version = "107.1",                                  -- .toc:5
    BuildVersion = Build .. "." .. Version,
    Author = "Krowi-Frostmane EU",                      -- .toc:6
    Icon = "interface/icons/achievement_dungeon_heroic_gloryoftheraider",  -- .toc:13 IconTexture
    CurseForge = "https://www.curseforge.com/wow/addons/krowi-achievement-filter",  -- .toc:25 X-Slug
    Wago = "https://addons.wago.io/addons/krowi-achievement-filter",
  }
  ```
- **Default:** built on first request (`:18-41`), from the `.toc` (`Krowi_AchievementFilter.toc:2-25`)
- **Lifetime:** static (cached for the session)
- **Writers:** `sub.GetAddOnMetadata` (`Libs/Krowi_Util/MetaData.lua:18-41`)
- **Readers:** about 55 reads (grep `Metadata\.`), e.g. `Libs/Krowi_Util/Icon.lua:26`, `:42-43`, `:71`, `Options/General.lua:241-273`, `Settings/Migrations.lua:427`, `Data/Data.lua:142`, `Gui/AchievementTooltip/AddedInVersion.lua:15`
- **Flags:** none
- **Notes:** The Wago link reuses `X-Slug`, not `X-Wago-ID` (`:37`).

### LIBS-015 Credits lists
- **Category:** STATIC
- **Location:** `Libs/Krowi_Util/Credits.lua:11-80`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:18`)
- **Shape:** Three file-local arrays of `{ Name, Realm?, Class, Text? | Language? }`: `specialThanks` (3 entries, `:11-15`), `donations` (9, `:33-43`), `localizations` (5, `:58-64`). Getters return arrays of strings `"|c<classColour>Name|r - Realm - Text/Language"`; class colour from `GetClassColor`, or `FFC0C0C0` when `Class` is `''`.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Credits.lua:11-64`
- **Readers:** `Options/Credits.lua:15`, `:24`, `:33`
- **Flags:** none
- **Notes:** none

### LIBS-016 LocalizationHelper app objects (Localization, localeIsLoaded)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/LocalizationHelper.lua:11-52`
- **Clients:** Retail, Classic (`Libs/Krowi_Util/Krowi_Util.xml:19`)
- **Shape:** For each app (library or addon), `app.Localization = { NewDefaultLocale(addMore), NewLocale(locale, addMore), GetLocale() }` and a closure-held `localeIsLoaded = { [locale: string] = true }`. App key: `appName or app.Name or app` (`:38`).
  - Apps initialised: `Krowi_Util_2` (`:52`, not silent), `Krowi_Menu_2` (`Libs/Krowi_Menu/Krowi_Menu.lua:11`), `Krowi_PopupDialog_2` (`Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua:10`), KAF (`Libs/Krowi_Util/LibMan.lua:118-120`, silent).
  - KAF's key is the `addon` table itself: `InitLocalization(addon, nil, true)` and no `addon.Name` is assigned anywhere in the shipped tree (grep `addon\.Name\s*=`: no match).
- **Default:** `localeIsLoaded = {}` (`:39`)
- **Lifetime:** session
- **Writers:** `sub.InitLocalization` (`:36-51`); `NewDefaultLocale`/`NewLocale` set `localeIsLoaded[...]` and `app.L` to AceLocale's write proxy (`:14-30`)
- **Readers:** locale files, e.g. `Localization/enUS.lua:2`, `Localization/Shared.lua:194-197` (sets `addon.L = addon.Localization.GetLocale(addon)`), `Libs/Krowi_PopupDialog/Localization/Shared.lua:13`
- **Flags:** none
- **Notes:** `app.L` briefly holds the write proxy (reading it asserts) until each `Shared.lua` replaces it with the read table. `GetLocale` ignores its argument (`:47-49`). `addMore` lets a second file extend an already registered locale (`:15`, `:24`).

### LIBS-017 Minimap launcher LDB data object (Krowi_AchievementFilterLDB)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Util/Icon.lua:17-47`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:48`)
- **Shape:** `addon.Icon.LdbObject`, a LibDataBroker launcher named `addonName .. 'LDB'` = `"Krowi_AchievementFilterLDB"` (`:22`):
  ```
  { type = "launcher", label = Metadata.Title, icon = Metadata.Icon,
    OnClick = function(_, button) icon:OnClick(button) end,          -- Left: icon.OnLeftClick, Right: icon.OnRightClick
    OnTooltipShow = function(tooltip) icon:SetTooltipContent(tooltip) end }
  ```
  The tooltip is cleared, gets `Title` / `BuildVersion` as a double line, a blank line, then `icon.SetMoreTooltipContent` (defined in `Icon.lua:6-12`, root, another slice).
- **Default:** created once by `icon:Load` (`:49-50`)
- **Lifetime:** session
- **Writers:** `icon:CreateIcon` (`:39-47`)
- **Readers:** LibDBIcon (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:70-77`, `:143-145`); any other broker display addon installed by the player can also read it through LibDataBroker (LIBS-004)
- **Flags:** none
- **Notes:** Left click runs a feature's modifier click or toggles the window on the tab `window.microButtonTab`; right click opens options (`Icon.lua:14-26`, other slice). `OnClick` checks only `LeftButton`/`RightButton` (`Libs/Krowi_Util/Icon.lua:31-37`); other buttons do nothing. `tooltip:ClearLines()` runs on LibDBIcon's tooltip (`:25`).

### LIBS-018 Minimap icon registration (icon:Load, Show, Hide)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Util/Icon.lua:49-63`
- **Clients:** Retail, Classic
- **Shape:** `icon:Load` reads `addon.Options.db.profile.Minimap` (the live `minimap.icon` settings object, LIBS-045) and `ShowMinimapIcon` (`minimap.showIcon`), sets `Minimap.hide = not ShowMinimapIcon`, then `LibDBIcon:Register("Krowi_AchievementFilterLDB", LdbObject, Minimap)`. `Show`/`Hide` call `LibDBIcon:Show/Hide` by name.
- **Default:** `Krowi_AchievementFilter.lua:45-47` builds a throwaway `addon.Options.db = { profile = { Minimap = addon.Settings.GetObject("minimap.icon"), ShowMinimapIcon = addon.Settings.Get("minimap.showIcon") } }`, calls `addon.Icon:Load()`, then sets `addon.Options.db = nil`
- **Lifetime:** registered once per session at `ADDON_LOADED` (`Krowi_AchievementFilter.lua:21`, `:45-47`)
- **Writers:** `Krowi_AchievementFilter.lua:45-47`; `Options/General.lua:32-38` (`minimap.showIcon` change calls `addon.Icon:Show()`/`Hide()`)
- **Readers:** LibDBIcon (LIBS-044)
- **Flags:** none
- **Notes:** `Show`/`Hide` never update `db.hide` (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:347-359`), so the saved `hide` field (LIBS-045) only changes at the next load (Migrations LIBS-M01). The registration is never refreshed after a settings profile switch, copy or reset (no `LibDBIcon:Refresh` call in the shipped tree).

### LIBS-019 Addon compartment entry (KrowiAF_OnAddonCompartment*)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Util/Icon.lua:65-82`; `Krowi_AchievementFilter.toc:10-12`
- **Clients:** functions defined on Retail and Classic; the compartment reads them through the `.toc` directives `AddonCompartmentFunc`, `...OnEnter`, `...OnLeave` (whether the Classic clients show the compartment: not established)
- **Shape:** Three globals named from `Metadata.Prefix`: `KrowiAF_OnAddonCompartmentEnter` (tooltip on `Krowi_Tooltip`, anchored TOPRIGHT of the compartment button to its BOTTOMRIGHT, same content as LIBS-017), `KrowiAF_OnAddonCompartmentLeave` (hides `Krowi_Tooltip`), `KrowiAF_OnAddonCompartmentClick` (same click handling as the minimap icon).
- **Default:** defined at file load (`:71`, `:77`, `:82`)
- **Lifetime:** static
- **Writers:** `Libs/Krowi_Util/Icon.lua:71`, `:77`, `:82`
- **Readers:** the game client, through `Krowi_AchievementFilter.toc:10-12`
- **Flags:** none
- **Notes:** Shown regardless of the `minimap.showIcon` setting.
- **See also:** ROOT-004

### LIBS-020 InjectOptions autoOrder counter
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Util/Options/InjectOptions.lua:25-35`
- **Clients:** Retail, Classic (`Libs/Files.xml:16`)
- **Shape:** File-local number `autoOrder`; `AutoOrderPlusPlus()` returns the current value then adds 1, `PlusPlusAutoOrder()` adds 1 then returns it. Used as the `order` of options rows built by KAF and plugins.
- **Default:** `1` (`:25`)
- **Lifetime:** session (only grows)
- **Writers:** `injectOptions.AutoOrderPlusPlus` (`:26-30`), `injectOptions.PlusPlusAutoOrder` (`:32-35`)
- **Readers:** same; callers e.g. `Api/TabDataApi.lua:52`, `:65-77`, `Libs/Krowi_Util/Options/InjectOptions.lua:89-110`, and the options pages (grep `AutoOrderPlusPlus`: `Options/Layout.lua`, `Options/General.lua`, `Features/EventReminders/Options.lua`)
- **Flags:** none
- **Notes:** `autoOrder + (1 or amount)` always adds 1; the `amount` argument is ignored (`:28`, `:33`). One counter is shared by every options page.

### LIBS-021 InjectOptions plugin options group (AddPluginTable)
- **Category:** UI
- **Location:** `Libs/Krowi_Util/Options/InjectOptions.lua:37-112`
- **Clients:** Retail, Classic
- **Shape:** `AddTable(path, key, table)` writes into `addon.Options.OptionsTable.args` at a dotted path (`:37-50`); `GetTable`/`TableExists` read it (`:52-68`). `AddPluginTable(name, displayName, desc, loadedFunc)` adds under `Plugins.args`:
  ```
  [pluginName] = { type = "group", name = displayName, args = {
    Loaded = { type = "toggle", width = "full", name = Util.L["Loaded"], desc = Util.L["Loaded Desc"], descStyle = "inline", get = loadedFunc, disabled = true },
    Line = { type = "header", name = "" },
    Description = { type = "description", name = desc, fontSize = "medium" } } }
  ```
  `AddDefaults`/`DefaultsExists` write/read `addon.Options.Defaults.profile` (`:70-86`). `AdjustedWidth(n)` = `n * (addon.Options.WidthMultiplier or 170)` (`:21-23`).
- **Default:** none (built on call)
- **Lifetime:** session (options tables rebuilt each load)
- **Writers:** `AddTable` callers: `Api/TabDataApi.lua:60-147`, and others found by grep in `Options/Layout.lua` and `Gui/WindowFrames/AchievementFrameHeader.lua`; `AddPluginTable` callers: `Plugins/AchievementsTabFixes.lua:31`, `Plugins/BetterWardrobe.lua:24`, `Plugins/EllesmereUI.lua:898`, `Plugins/ElvUI.lua:620`, `Plugins/GW2_UI/GW2_UI.lua:1017`, `Plugins/InstanceAchievementTracker.lua:15`, `Plugins/ZygorGuidesViewer.lua:85`
- **Readers:** the options window (`Options/Window/Source.lua`, other slice); `AddDefaults` target read by nothing (`Options/Options.lua:19-21`)
- **Flags:** none
- **Notes:** `AddDefaults` writes into `addon.Options.Defaults.profile`, which `Options/Options.lua:19-21` says nothing reads: dead runtime data, never saved. Exposed to third-party plugins as `KrowiAF.UtilApi.InjectOptions` (`Api/UtilApi.lua:4`). The "Loaded" checkbox is display-only (`disabled = true`).

### LIBS-022 Krowi_Menu shared dropdown frame
- **Category:** UI
- **Location:** `Libs/Krowi_Menu/Krowi_Menu.lua:16`, `:84-125`
- **Clients:** frame created on Retail and Classic; used only on Classic (KAF's builders use the Retail half on Retail, LIBS-027)
- **Shape:** Global frame `Krowi_Menu` from `UIDropDownMenuTemplate`. Fields set per open: `displayMode = "MENU"`, `xOffset`, `yOffset`, `point`, `relativePoint`, strata (default `FULLSCREEN_DIALOG`), optional frame level (`:88-99`); `selectedName2` (current radio selection by text), with `selectedName`, `selectedID`, `selectedValue` forced nil (`:119-125`).
- **Default:** `selectedName2` nil (`:16`)
- **Lifetime:** session
- **Writers:** `lib:Open` (`:84-103`), `lib:SetSelectedName` (`:119-125`, called from Classic `CreateRadio`/`CreateCustomRadio`/`CreateSubmenuRadio`, `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:378`, `:393`, `:455`)
- **Readers:** `lib:GetSelectedName` (`:127-129`), `lib:UIDropDownMenu_Refresh` (`:151-226`)
- **Flags:** none
- **Notes:** One frame and one selection shared by every menu of every addon using this copy. `lib:Toggle` hides `DropDownList1` if any dropdown is open instead of opening this menu (`:105-111`). `UIDropDownMenu_Refresh` writes `numButtons` on Blizzard's `DropDownList<level>` (`:158`). With nothing checked it sets the text to `VIDEO_QUALITY_LABEL6` (`:212-213`).

### LIBS-023 Krowi_Menu root item list (menu)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Menu/Krowi_Menu.lua:17-82`
- **Clients:** Retail, Classic (filled only on Classic)
- **Shape:** File-local array of UIDropDownMenu info tables converted from MenuItems (`Convert`, `:19-47`):
  ```
  { text = string ("INFO TEXT" if nil), checked, func, isTitle, disabled, isNotRadio,
    notCheckable = (NotCheckable == nil and true or NotCheckable), keepShownOnClick, ignoreAsMenuSelection,
    hasArrow = true?, menuList = { ...converted children }? , index = number }   -- or { IsSeparator = true }
  ```
- **Default:** `{}` (`:17`)
- **Lifetime:** rebuilt on every Classic `Show`/`ShowPopup` (`lib:Clear`, `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:298`, `:311`)
- **Writers:** `lib:Clear` (`:49-51`), `lib:Add`/`AddFull`/`AddTitle`/`AddSeparator` (`:53-70`), `Initialize` sets `index` (`:72-82`)
- **Readers:** `Initialize` via `UIDropDownMenu_Initialize`/`ToggleDropDownMenu` (`:101-102`)
- **Flags:** none
- **Notes:** Items are converted when added, so later changes to a root item are lost; `AddFull` returns nothing (`:57-59`).

### LIBS-024 ToggleDropDownMenu off-screen hook
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Menu/Krowi_Menu.lua:232-288`
- **Clients:** Classic only (`Libs/Krowi_Menu/Krowi_Menu.lua:228-230` returns on Mainline)
- **Shape:** `hooksecurefunc('ToggleDropDownMenu', ...)`: for level 2+ lists that extend above or below the screen, re-anchors `DropDownList<level>` beside its anchor and shifts it up to stay on screen.
- **Default:** installed at file load
- **Lifetime:** session (never removed; each upgrading copy adds another)
- **Writers:** `Libs/Krowi_Menu/Krowi_Menu.lua:232`
- **Readers:** runs on every dropdown submenu in the client, Blizzard's and other addons'
- **Flags:** none
- **Notes:** none

### LIBS-025 MenuItem objects
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Menu/Krowi_MenuItem.lua:8-47`
- **Clients:** Retail, Classic (used on Classic)
- **Shape:**
  ```
  menuItem = { Text, Func, Checked, IsTitle, Disabled, IsNotRadio, NotCheckable, KeepShownOnClick,
               IgnoreAsMenuSelection, IsSeparator, Children = { menuItem... }? }
  ```
  `New("text", hideOnClick)` gives `{ Text = text, KeepShownOnClick = not hideOnClick }` (`:14-19`).
- **Default:** `Children` nil until the first `Add` (`:27-29`)
- **Lifetime:** session; built each time a Classic menu is generated
- **Writers:** `sub:New`, `Add`, `AddFull`, `AddTitle`, `AddSeparator` (`:12-47`); Classic MenuBuilder (`Libs/Krowi_Menu/Krowi_MenuBuilder.lua:441-460`); `Tests/Menu.lua:364`
- **Readers:** `Convert` (`Libs/Krowi_Menu/Krowi_Menu.lua:19-47`)
- **Flags:** none
- **Notes:** `Krowi_MenuUtil.lua` (`Libs/Krowi_Menu/Krowi_MenuUtil.lua:11-71`) holds no state and nothing in the shipped tree calls it.

### LIBS-026 MenuBuilder default translations
- **Category:** STATIC
- **Location:** `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:47-51`
- **Clients:** Retail, Classic
- **Shape:** For each builder, `translations['Select All']`, `['Deselect All']`, `['Version']` default to the English text when the consumer's table lacks them.
- **Default:** English strings (`:48-50`)
- **Lifetime:** per builder instance
- **Writers:** `SetupDefaultTranslations` (`:47-51`)
- **Readers:** `CreateSelectDeselectAllButtons` (`:231-234`, `:414-417`)
- **Flags:** none
- **Notes:** The filter button passes `translations = addon.Util.L` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:25`), so the defaults are written back into Krowi_Util's shared locale table; those keys exist there (`Libs/Krowi_Util/Localization/enUS.lua:24`, `:39`, `:44`), so the value written is the one already present. `Version` is unused.

### LIBS-027 MenuBuilder instances
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:53-69`, `:112-115`, `:277-295`
- **Clients:** Retail (modern half), Classic (Classic half below `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:277`; KAF passes `modern = addon.Util.IsModern`, false on Classic)
- **Shape:**
  ```
  builder = {
    config = table, callbacks = { KeyIsTrue, KeyEqualsText, OnCheckboxSelect, OnRadioSelect, OnAllSelect, GetCheckBoxStateText },
    translations = table, uniqueTag = string,       -- config.uniqueTag or the instance's hex address or a random 6-digit number
    currentMenu = Blizzard menu description?,       -- Retail half (:113-114, :124, :142)
    rootMenu = Krowi_Menu_2 lib,                    -- Classic half (:294): the one shared menu
    CreateMenu = function?                          -- set by the consumer
  }
  ```
  KAF's builders: filter button (`uniqueTag = "KAF_FILTERS"`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:16-28`), search options (`"KAF_SEARCH_OPTIONS"`, `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:8-20`), achievement right-click menu (`Features/RightClickMenu/AchievementMenu.lua:10`), event reminder menu (`Features/EventReminders/Menu/EventReminderMenu.lua:6`), timeline (`Features/EventReminders/Timeline/Timeline.lua:689`), reward preview (`Features/RewardPreview/Window.lua:10`), tests (`Tests/Pictures.lua:615`).
- **Default:** `callbacks.KeyIsTrue`/`KeyEqualsText` default to `Util.ReadNestedKeys` lookups (`:29-45`)
- **Lifetime:** session; `currentMenu` replaced at each menu generation
- **Writers:** `sub:New` (`:53-69`), `Init` (`:112-115`, `:293-295`), `SetupMenuForModern` (`:117-129`), `ShowPopup` (`:134-148`, `:305-314`)
- **Readers:** all builder methods; plugins via `KrowiAF.UtilApi.MenuBuilder` (`Api/UtilApi.lua:5`)
- **Flags:** none
- **Notes:** On Classic every builder shares one menu (`self.rootMenu = parent`, `:294`). Retail `Show`, `Close`, `AddChildMenu` do nothing (`:131-132`, `:150-151`, `:270-271`).

### LIBS-028 Retail menu hooks (SetupMenu, CreateContextMenu, SetTag)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:117-148`
- **Clients:** Retail (and any builder with `config.modern`)
- **Shape:** `SetupMenuForModern(button)` calls Blizzard's `button:SetupMenu(generator)`; `ShowPopup` calls `MenuUtil.CreateContextMenu(anchor or UIParent, generator)` and, when an anchor is given, `SetPoint('TOPLEFT', anchor, 'BOTTOMLEFT', x, y)` on the returned menu; each generator calls `menu:SetTag(uniqueTag)`.
- **Default:** none
- **Lifetime:** session (the generator stays set on the button)
- **Writers:** `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:122-128`, `:140-147`
- **Readers:** Blizzard's menu system
- **Flags:** none
- **Notes:** Tags let other code recognise KAF's menus (`"KAF_FILTERS"`, `"KAF_SEARCH_OPTIONS"`).

### LIBS-029 KROWI_EXTERNAL_LINK static popup
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua:16-70`
- **Clients:** Retail, Classic (`Libs/Files.xml:10`)
- **Shape:** Entry added to Blizzard's global `StaticPopupDialogs["KROWI_EXTERNAL_LINK"]`: edit box 500 wide, no timeout, shown while dead, hides on Escape. `OnShow` fills the edit box with the link and selects it; any edit puts the link back; clearing the text clicks button1 (close); Escape in the box clicks button1; `OnHide` resets max letters to 0. `ShowExternalLink(link | {Link, Text, CloseText})` sets `text` (default `L['Copy and close']`) and `button1` (default `L['Close']`) on the shared dialog table, then `StaticPopup_Show`.
- **Default:** `text = ''`, `button1 = ''` (`:18-19`)
- **Lifetime:** session; `text`/`button1` overwritten on each show
- **Writers:** `Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua:17-55`, `lib.ShowExternalLink` (`:57-70`)
- **Readers:** Blizzard's StaticPopup system; callers `Features/RightClickMenu/WowheadLink.lua:47`, `Gui/PetBattleLinks/MenuEntry.lua:31`, `:42`, `:76`, `Options/General.lua:255`, `:267`, `:273`
- **Flags:** none
- **Notes:** The player cannot change the link text; the dialog exists only to copy it.

### LIBS-030 externalLink
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua:15`
- **Clients:** Retail, Classic
- **Shape:** File-local string, the URL shown in LIBS-029.
- **Default:** nil (`:15`); `''` if `ShowExternalLink` gets no link (`:68`)
- **Lifetime:** session (last link shown)
- **Writers:** `lib.ShowExternalLink` (`:68`)
- **Readers:** dialog `OnShow` and `EditBoxOnTextChanged` (`:27-28`, `:43-44`)
- **Flags:** none
- **Notes:** none

### LIBS-031 KROWI_NUMERIC_INPUT static popup and its state
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua:73-141`
- **Clients:** Retail, Classic
- **Shape:** `StaticPopupDialogs["KROWI_NUMERIC_INPUT"]` with accept/cancel and a numeric edit box; file-locals `numericInputCallback`, `numericInputMin` (default 1), `numericInputMax` (default 999), `numericInputDefault` (default Min). Accept calls the callback only for a number within [Min, Max].
- **Default:** locals nil until `ShowNumericInput` (`:73-75`)
- **Lifetime:** session
- **Writers:** `lib.ShowNumericInput` (`:120-141`)
- **Readers:** dialog handlers (`:85-117`)
- **Flags:** none
- **Notes:** Registered in Blizzard's table on every load but never used by KAF: grep for `ShowNumericInput` in the shipped `.lua` files finds only its definition. Not saved.

### LIBS-032 Krowi_ProgressBar frame counter (numFrames)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_ProgressBar/Krowi_ProgressBar.lua:14-18`
- **Clients:** Retail, Classic (`Libs/Files.xml:13`)
- **Shape:** File-local number; `lib:GetNew(parent)` increments it and creates frame `"Krowi_ProgressBar" .. numFrames` from `Krowi_ProgressBar_Template`.
- **Default:** `0` (`:14`)
- **Lifetime:** session
- **Writers:** `lib:GetNew` (`:15-18`)
- **Readers:** same
- **Flags:** none
- **Notes:** First bar (`Krowi_ProgressBar1`) is the tooltip bar created at load (`Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua:12`); the summary page's bars come from `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:52`. `addon.ProgressBarLib` is set in `Libs/Libs.lua:11`.

### LIBS-033 Krowi_ProgressBar_Template
- **Category:** UI
- **Location:** `Libs/Krowi_ProgressBar/Krowi_ProgressBar.xml:10-127`
- **Clients:** Retail, Classic
- **Shape:** Virtual frame 224x25 with mixin `Krowi_ProgressBarMixin`: nine border textures (`BorderLeftTop` ... `BorderMiddleMiddle`, achievement progress bar art, tinted 0.75), `TextLeft` and `TextRight` font strings (`GameFontHighlightSmall`), four fill textures in the `Fill` array named `KrowiAF_Fill1`..`KrowiAF_Fill4` (`UI-TargetingFrame-BarFill`), a black 50% `Background`; scripts `OnLoad`, `OnSizeChanged`.
- **Default:** as in the XML
- **Lifetime:** static (template)
- **Writers:** `Libs/Krowi_ProgressBar/Krowi_ProgressBar.xml:10-127`
- **Readers:** `lib:GetNew` (`Libs/Krowi_ProgressBar/Krowi_ProgressBar.lua:17`); skins re-texture it (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:45-49`, `Plugins/EllesmereUI.lua:547`, `Plugins/ElvUI.lua:54`, `Plugins/GW2_UI/GW2_UI.lua:241`)
- **Flags:** none
- **Notes:** The fill textures have fixed global names without `$parent` (`:103-111`), so every bar instance is created with the same four names `KrowiAF_Fill1-4`. Hypothesis: the global of each name points at the last bar created; nothing in the tree reads these globals (bars use `self.Fill[i]`).

### LIBS-034 Krowi_ProgressBarMixin and per-bar state
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_ProgressBar/Krowi_ProgressBarMixin.lua:11-90`
- **Clients:** Retail, Classic
- **Shape:** Global mixin `Krowi_ProgressBarMixin` (`:11`). Each bar holds:
  ```
  OffsetX = 4, OffsetY = 5,              -- OnLoad (:14-15); AdjustOffsets (:57-60)
  Min: number, Max: number,              -- SetMinMaxValues (:62-65)
  Values = { v1, v2, v3, v4 },           -- SetValues (:67-69)
  Colors = { {R,G,B} x4 }                -- SetColors; missing colours black (:71-78)
  ```
  `Resize` lays the four fills side by side, each `barWidth / (Max - Min) * Values[i]` wide, and tints them (`:22-55`); it returns early when the width is a secret value (`:23`).
- **Default:** `Reset`: Min 0, Max 0, Values `{0,0,0,0}`, all black (`:84-90`)
- **Lifetime:** session
- **Writers:** the mixin methods; callers `Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua:23-49`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:49-57`, `:280-295`
- **Readers:** `Resize` (`:22-55`); `Plugins/EllesmereUI.lua:860` hooks `UpdateTextures`
- **Flags:** none
- **Notes:** `OnSizeChanged` debounces through `DelayFunction` with one fixed key, `'Krowi_ProgressBar_OnSizeChanged'` (`:19`), shared by all bars: when several bars change size within 0.01 s, only the first one's `Resize` runs (LIBS-008). Values are not clamped; fills can exceed the bar.

### LIBS-035 Krowi_ProgressBarTooltip
- **Category:** UI
- **Location:** `Libs/Krowi_ProgressBar/Krowi_ProgressBar.xml:129-131`
- **Clients:** Retail, Classic
- **Shape:** Global `GameTooltip` frame, `GameTooltipTemplate`, parent `UIParent`, strata `TOOLTIP`, 128x64, hidden; exposed as `GameTooltipWithProgressBar.Tooltip` (`Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua:11`).
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `sub:Show` (`Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua:15-28`), `gui.ShowStatusBarTooltip` adds lines (`Gui/Gui.lua:301-310`), `Gui/BlizzardOverrides.lua:18-25`
- **Readers:** hide calls `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:20`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:71`, `Gui/WorldMapButton/WorldMapButtonMixin.lua:62`; tests `Tests/Tooltip.lua:85`, `:111`, `Tests/Pictures.lua:562-573`
- **Flags:** none
- **Notes:** none

### LIBS-036 GameTooltipWithProgressBar.ProgressBar
- **Category:** UI
- **Location:** `Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua:11-50`
- **Clients:** Retail, Classic
- **Shape:** One bar (`Krowi_ProgressBar1`) parented to `Krowi_ProgressBarTooltip`. `Show(owner, anchor, title, min, max, v1..v4, c1..c4, text)`: owner/anchor (default `ANCHOR_NONE` placed TOPLEFT at owner's TOPRIGHT -3,-3), title, min width 128 then 140, blank line, bar anchored to the last line (LEFT 0,-2; RIGHT -9), height 25, `TextLeft` = text.
- **Default:** created at file load (`:12`)
- **Lifetime:** session; reset on each `Show` (`:23`)
- **Writers:** `sub:Show` (`:15-28`), `progressBar:Add` (`:34-50`)
- **Readers:** `Gui/Gui.lua:301-304` (category and summary tooltips), `Gui/BlizzardOverrides.lua:25`, skins `Plugins/ElvUI.lua:54`, `Plugins/GW2_UI/GW2_UI.lua:241`, `Plugins/EllesmereUI.lua:312-313`
- **Flags:** none
- **Notes:** `Add` is defined on the frame instance itself (`:34`), so it exists only on this bar.

### LIBS-037 Krowi_Menu, Krowi_PopupDialog, Krowi_ProgressBar, Krowi_WorldMapButtons .toc metadata
- **Category:** STATIC
- **Location:** `Libs/Krowi_Menu/Krowi_Menu.toc:6-13`, `Libs/Krowi_PopupDialog/Krowi_PopupDialog.toc:6-13`, `Libs/Krowi_ProgressBar/Krowi_ProgressBar.toc:6-13`, `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.toc:6-15`, `Libs/Krowi_Util/Krowi_Util.toc:6-13`
- **Clients:** none (not loaded by this addon)
- **Shape:** Standalone-install metadata: versions Menu 2.2, PopupDialog 2.1, ProgressBar 2.3, WorldMapButtons 1.4.12, Util 2.8; interface lists; slugs and host ids.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** the files
- **Readers:** not found (KAF includes the libraries' `.xml` files, `Libs/Files.xml:2-14`; the game reads a `.toc` only for a top-level addon folder)
- **Flags:** none
- **Notes:** The library versions in play are the LibStub minors in each Lua file, not these.

### LIBS-038 Krowi_WorldMapButtons layout constants
- **Category:** UI
- **Location:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:22-32`
- **Clients:** Retail, Classic (`Libs/Files.xml:14`)
- **Shape:** `lib.AnchorPoint`, `lib.XOffset`, `lib.YOffset`: `"TOPLEFT", 3, 0` on Forever, otherwise `"TOPRIGHT", 4, -2`. Buttons stack 32 px apart: downwards where `lib.IsMainline`, rightwards otherwise (`:41-50`, `:77-82`). Anchored to `WorldMapFrame:GetCanvasContainer()`; x is negated for TOPRIGHT (`:34-37`).
- **Default:** as above (`:23-27`)
- **Lifetime:** session; never persisted
- **Writers:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:23-27`, `lib:SetOffsets` (`:29-32`; not called in the shipped tree)
- **Readers:** `SetButtonPoint` (`:34-37`), `lib.SetPoints` (`:39-51`), `AddButton` (`:76-93`)
- **Flags:** none
- **Notes:** The player cannot move the world map button; its place depends only on which buttons are shown before it.

### LIBS-039 Krowi_WorldMapButtons client flags
- **Category:** STATIC
- **Location:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:14-20`
- **Clients:** Retail, Classic
- **Shape:** From `GetBuildInfo()` major as a number: `IsForever = major <= 3 and WorldMapTrackingPinButtonMixin ~= nil`; `HasNoOverlay = major <= 3 and not IsForever`; `IsMainline = major >= 11 or IsForever`.
- **Default:** computed at load
- **Lifetime:** static
- **Writers:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:18-20`
- **Readers:** same file `:23`, `:44`, `:65`, `:78`, `:104-108`, `:120`, `:129`
- **Flags:** DUPLICATE (of `Libs/Krowi_Util/Krowi_Util.lua:26-28`, LIBS-007, with different rules: here Forever is detected by a mixin, and Mists (5.x) is neither `HasNoOverlay` nor `IsMainline`)
- **Notes:** Per client: Retail stacks downwards from top right; Wrath (3.x) has `HasNoOverlay` so buttons are children of `WorldMapFrame.ScrollContainer` at `TOOLTIP` strata and stack rightwards; Mists (5.x) is parented to `WorldMapFrame`, no strata change, stacks rightwards.

### LIBS-040 Krowi_WorldMapButtons button list (lib.Buttons, HookedDefaultButtons)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:57-111`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  lib.Buttons = { frame, ... }     -- Blizzard's tracking options button (not on Forever) and tracking pin button, adopted
                                   -- from WorldMapFrame.overlayFrames on the first Add, then each added addon button
  lib.HookedDefaultButtons = true  -- after the first Add (also when overlayFrames is nil)
  ```
- **Default:** `lib.Buttons` nil until the first `lib:Add` (`:96-98`)
- **Lifetime:** session (shared by every addon using this library copy)
- **Writers:** `HookDefaultButtons` (`:57-74`), `AddButton` (`:76-93`), `lib:Add` (`:95-111`); KAF's only call is `Gui/WorldMapButton/WorldMapButton.lua:22`
- **Readers:** `lib.SetPoints` (`:39-51`): only shown buttons take a slot; callers `Gui/WorldMapButton/WorldMapButton.lua` via `OnMapChanged` hook (LIBS-041) and `Options/General.lua:46` (after `worldMap.showIcon` changes)
- **Flags:** none
- **Notes:** KAF's button frame is named `"Krowi_WorldMapButtons" .. (#Buttons + 1)` (`:104`), so its global name depends on how many buttons (Blizzard's included) are in the list. `oldminor` upgrade blocks (`:115-139`) move runtime buttons when a newer copy loads: minor 1 renames `buttons` to `Buttons`; minor 3 re-parents to `ScrollContainer` on no-overlay clients; below 11 on Forever drops the adopted tracking options button and re-parents to `WorldMapFrame` at `HIGH`. They touch no saved data.

### LIBS-041 WorldMapFrame.OnMapChanged hook (per added button)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua:85-88`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc(WorldMapFrame, "OnMapChanged", function() button:Refresh(); lib.SetPoints() end)` for each added button.
- **Default:** installed in `AddButton`
- **Lifetime:** session
- **Writers:** `AddButton` (`:76-93`)
- **Readers:** runs on every map change; `button:Refresh` is KAF's world map button mixin (other slice; grep `function KrowiAF_WorldMapButtonMixin:Refresh` in `Gui/WorldMapButton/`)
- **Flags:** none
- **Notes:** none

### LIBS-042 LibDBIcon static tables (radius, minimapShapes)
- **Category:** STATIC
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:20`, `:103-118`
- **Clients:** Retail, Classic (`Libs/Files.xml:6`)
- **Shape:** `lib.radius = 5` (extra px beyond the minimap edge); `minimapShapes = { ["ROUND"] = {true,true,true,true}, ["SQUARE"] = {false x4}, CORNER-*, SIDE-*, TRICORNER-* }`, which quadrants are round.
- **Default:** as above
- **Lifetime:** static (`SetButtonRadius` can change `radius`, `:435-442`; not called in the shipped tree)
- **Writers:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:20`, `:103-118`
- **Readers:** `updatePosition` (`:121-139`), using `GetMinimapShape()` if another addon defines it
- **Flags:** none
- **Notes:** none

### LIBS-043 LibDBIcon registries (objects, notCreated, loggedIn, isDraggingButton)
- **Category:** RUNTIME
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:16-23`, `:283-321`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  lib.objects    = { [name] = minimapButtonFrame }       -- "Krowi_AchievementFilterLDB" once created
  lib.notCreated = { [name] = { dataObject, db } }       -- while registered hidden
  lib.loggedIn   = true after PLAYER_LOGIN               -- (:303)
  lib.callbackRegistered = true                          -- (:49)
  isDraggingButton: boolean (file-local)                 -- (:23, :181, :197)
  ```
- **Default:** empty tables, `isDraggingButton = false`
- **Lifetime:** session
- **Writers:** `lib:Register` (`:313-321`), `check` (`:283-288`), `createButton` (`:268`), login frame (`:303`), `onDragStart`/`onDragStop` (`:181`, `:197`)
- **Readers:** `Show`, `Hide`, `Refresh`, `IsRegistered`, `GetMinimapButton`, `GetButtonList`, `Lock`, `Unlock` (`:323-433`)
- **Flags:** none
- **Notes:** Registering with `db.hide = true` stores the icon in `notCreated` and creates no button (`:316-320`); `lib:Hide` on a not-yet-created icon does nothing (`:348`); `lib:Show` creates it (`:353`).

### LIBS-044 Minimap button frame (LibDBIcon10_Krowi_AchievementFilterLDB)
- **Category:** UI
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:216-279`
- **Clients:** Retail, Classic
- **Shape:** Button `"LibDBIcon10_" .. name` on `Minimap`, 31x31, strata `MEDIUM` fixed, level 8 fixed, tracking border, background and icon (17x17, icon coords inset 5% unless pressed), clicks any button up, drag with left button unless `db.lock`; fade-out animation (1 s delay, 0.2 s) used only when `showOnMouseover` is set (`ShowOnEnter`, not called by KAF). Position: `updatePosition(button, db.minimapPos)`, angle in degrees, default 225 (`:121-139`).
- **Default:** angle 225 (`:122`); shown only if `not db.hide` (`:272-276`, `:297-301`)
- **Lifetime:** session; created on register when visible, or on first `Show`
- **Writers:** `createButton` (`:216-279`), `onUpdate` during drag (`:160-174`), `lib:Show`/`Hide`/`Refresh` (`:347-384`), login frame (`:294-302`)
- **Readers:** the player; `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:386-388`
- **Flags:** none
- **Notes:** Dragging writes the angle into `button.db.minimapPos` on every frame of the drag (`:168`), i.e. straight into the live settings object (LIBS-045). The drag's `OnUpdate` is set in `onDragStart` and cleared in `onDragStop` (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:180`, `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:193`).

### LIBS-045 minimap.icon (LibDBIcon db table)
- **Category:** UI
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:166-172`, `:252`, `:271-276`, `:331`, `:343`; declared `Settings/Declarations.lua:126`
- **Clients:** Retail, Classic
- **Shape:** Settings object `minimap.icon` (Kind `object`, Scope default `profile`, System default `options`: `Settings/Store.lua:134-135`), the table LibDBIcon keeps as `button.db`:
  ```
  {
    hide = boolean,          -- true = icon hidden; rewritten from minimap.showIcon at every load (Libs/Krowi_Util/Icon.lua:53)
    minimapPos = number?,    -- angle in degrees 0-360 from the drag; nil until first drag (position 225 then)
    lock = boolean?          -- never written by KAF (Lock/Unlock not called); nil
  }
  ```
  Saved in `KrowiAF_Settings.Options.Profiles[<profile>]["minimap.icon"]` as its difference from the default (`Settings/Store.lua:361-373`, `:540-554`), written at `PLAYER_LOGOUT` (`Settings/Store.lua:533-536`, `:556-560`). Profile per character via `KrowiAF_Settings.Options.ProfileOf["<name> - <realm>"]`, default `"Default"` (`Settings/Store.lua:542`, `:550`).
- **Default:** `{ hide = true }` (`Settings/Declarations.lua:126`)
- **Lifetime:** saved (`KrowiAF_Settings`, profile scope of the options system)
- **Writers:** `icon:Load` (`Libs/Krowi_Util/Icon.lua:53`); drag `onUpdate` (`Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:168`); `Settings.GetObject` builds it (`Settings/Store.lua:333-358`)
- **Readers:** LibDBIcon `createButton` (`:252`, `:271-272`), login frame (`:296-297`), `Show` (`:357`), `Refresh` (`:371-377`)
- **Flags:** DUPLICATE (`hide` repeats `minimap.showIcon`, `Settings/Declarations.lua:58`, inverted; the comment there says "hide is not minimap.showIcon", but `Libs/Krowi_Util/Icon.lua:53` overwrites it from that setting every load and `Icon:Show/Hide` never update it, so during a session the saved `hide` can disagree with the shown state) ; LEAK (saved `hide` is never read: the only path to it, `Krowi_AchievementFilter.lua:45-46`, overwrites it at `Libs/Krowi_Util/Icon.lua:53` before LibDBIcon reads it) ; UNCLEAR (Hypothesis: the button not following a profile switch, copy or reset, see Notes, is unintended; only `minimap.showIcon` was wired to profile changes, `Options/General.lua:32-38`)
- **Notes:** Classified UI, not SETTING: the position is set by dragging the button, not through an option; the visibility option is `minimap.showIcon` (Settings slice). The button keeps the object it got at load (`Krowi_AchievementFilter.lua:45-46`). After a settings profile switch (`Settings/Store.lua:453-464`) the button keeps the first profile's position and further drags write into the first profile's object, which the logout save still writes back into that first profile (`built` is not cleared on switch). After a profile reset or copy into the current profile (`Settings/Store.lua:466-479`, `:502-510`) the store drops the built object (`built[store] = nil`), so drags in the rest of that session write into a table no longer saved, and the reset/copied position is not applied until the next load.
- **See also:** SET-160

### LIBS-046 LibDBIcon PLAYER_LOGIN positioning frame
- **Category:** EXTERNAL
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:292-307`
- **Clients:** Retail, Classic
- **Shape:** Anonymous frame registered for `PLAYER_LOGIN` (`:306`): positions and shows/hides every created button from its db, sets `lib.loggedIn = true`, then clears its own script.
- **Default:** created at file load when `lib.loggedIn` is unset
- **Lifetime:** fires once per session
- **Writers:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:293-306`
- **Readers:** game event
- **Flags:** none
- **Notes:** none

### LIBS-047 LibDBIconTooltip
- **Category:** UI
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:22`, `:60-96`
- **Clients:** Retail, Classic
- **Shape:** Global `GameTooltip` `LibDBIconTooltip` (shared with every addon using LibDBIcon), anchored by `getAnchors` to the button's screen third (`:52-58`), filled by the data object's `OnTooltipShow` (LIBS-017), hidden on leave and on drag start.
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `onEnter` (`:60-79`), `onLeave` (`:81-96`), `onDragStart` (`:182`)
- **Readers:** the player
- **Flags:** none
- **Notes:** KAF's minimap tooltip is on this frame, not `GameTooltip` nor `Krowi_Tooltip`.

### LIBS-048 Minimap OnEnter/OnLeave hooks
- **Category:** EXTERNAL
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:390-409`
- **Clients:** Retail, Classic
- **Shape:** `Minimap:HookScript("OnEnter")` / `("OnLeave")`: for buttons with `showOnMouseover`, stop the fade and show at alpha 1, or play the fade-out.
- **Default:** installed at file load
- **Lifetime:** session (each upgrading LibDBIcon copy adds another)
- **Writers:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:408-409`
- **Readers:** game (Blizzard's `Minimap` frame)
- **Flags:** none
- **Notes:** Has no effect on KAF's button, which never sets `showOnMouseover`.

### LIBS-049 LibDBIcon callbacks (LDB attribute listeners, LibDBIcon_IconCreated)
- **Category:** EXTERNAL
- **Location:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:18`, `:25-50`, `:278`
- **Clients:** Retail, Classic
- **Shape:** Listens to LibDataBroker `LibDataBroker_AttributeChanged__icon`, `__iconCoords`, `__iconR`, `__iconG`, `__iconB` (`:44-48`) and updates the button texture/colour. Fires `LibDBIcon_IconCreated(button, name)` on its own registry (`:278`).
- **Default:** registered once (`:43-50`)
- **Lifetime:** session
- **Writers:** `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua:43-50`
- **Readers:** `lib:IconCallback` (`:25-42`); `LibDBIcon_IconCreated`: no listener in the shipped tree (not found)
- **Flags:** none
- **Notes:** KAF never changes its data object's icon after creation, so the attribute listeners never fire for it.

### LIBS-050 Libs.lua addon wiring
- **Category:** RUNTIME
- **Location:** `Libs/Libs.lua:1-11`
- **Clients:** Retail, Classic (`Libs/Files.xml:17`)
- **Shape:** `KROWI_LIBMAN:NewAddon` with `SetCurrent`, `SetUtil`, `SetMenuBuilder`, `SetMetaData`, `InitLocalization`, `SilentLocalization` puts on KAF's private namespace: `addon.Util` (Krowi_Util_2), `addon.MenuBuilder` (`Krowi_Menu_2.MenuBuilder`), `addon.Metadata` (LIBS-014), `addon.Localization` (LIBS-016); and `addon.ProgressBarLib = Krowi_ProgressBar_2` (`:11`).
- **Default:** set at load
- **Lifetime:** session
- **Writers:** `Libs/Libs.lua:3-11`, `Libs/Krowi_Util/LibMan.lua:90-120`
- **Readers:** the whole addon (`addon.Util.*`, `addon.MenuBuilder:New`, `addon.Metadata.*`, `addon.ProgressBarLib.*`)
- **Flags:** none
- **Notes:** `NewAddon` returns at once if the addon name is already registered (`Libs/Krowi_Util/LibMan.lua:92`).

### LIBS-051 CallbackHandler-1.0 (second copy)
- **Category:** RUNTIME
- **Location:** `Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua:1-202`
- **Clients:** Retail, Classic (`Libs/Files.xml:4`)
- **Shape:** Same library and minor (8) as LIBS-003; `LibStub:NewLibrary` returns nil because the vendored copy already registered minor 8, so the file returns at its guard and holds no state.
- **Default:** none
- **Lifetime:** session (no state)
- **Writers:** not found
- **Readers:** not found
- **Flags:** none
- **Notes:** A second copy of `Libs/Krowi_Util/Libs/CallbackHandler.lua`, which loads first (`Libs/Krowi_Util/Libs/Files.xml:8`); holds no data. Skimmed. `CallbackHandler-1.0.xml` is not loaded (`Libs/Files.xml:4` loads the `.lua` directly).

### LIBS-052 LibDataBroker-1.1 (second copy)
- **Category:** RUNTIME
- **Location:** `Libs/LibDataBroker-1.1/LibDataBroker-1.1.lua:1-90`
- **Clients:** Retail, Classic (`Libs/Files.xml:5`)
- **Shape:** Byte-for-byte the same code as LIBS-004 apart from a diagnostic comment and a blank line; same minor (4), so `NewLibrary` returns nil and it holds no state.
- **Default:** none
- **Lifetime:** session (no state)
- **Writers:** not found
- **Readers:** not found
- **Flags:** none
- **Notes:** A second copy of `Libs/Krowi_Util/Libs/LibDataBroker.lua`, which loads first (`Libs/Krowi_Util/Libs/Files.xml:9`); holds no data.

### LIBS-053 TableToString (MetaLua)
- **Category:** STATIC
- **Location:** `Libs/MetaLua/MetaLua.lua:2-197`
- **Clients:** Retail, Classic (`Libs/Files.xml:9`)
- **Shape:** Global function `TableToString(t, ...)` that pretty-prints a table (options: line width, `nohash`, `notag`, `indent N`). Holds no state between calls.
- **Default:** none
- **Lifetime:** static
- **Writers:** `Libs/MetaLua/MetaLua.lua:2`
- **Readers:** `Diagnostics.lua:20`, `Options/General.lua:211`
- **Flags:** none
- **Notes:** Skimmed. Writes a bare global named `TableToString`.

### LIBS-054 LibSerialize
- **Category:** STATIC
- **Location:** `Libs/LibSerialize/LibSerialize.lua:311-1365`
- **Clients:** Retail, Classic (`Libs/Files.xml:19`)
- **Shape:** LibStub library `LibSerialize`, minor 4; serialization version 1, deserialization accepts up to 2 (`:322-323`). No persistent state found.
- **Default:** none
- **Lifetime:** static
- **Writers:** `Libs/LibSerialize/LibSerialize.lua:313-317`
- **Readers:** `Features/DataManager/Transfer.lua:61-63`, `:90`, `:101`
- **Flags:** none
- **Notes:** Skimmed. The export string format of the data manager depends on this library's serialization version.

### LIBS-055 LibDeflate
- **Category:** STATIC
- **Location:** `Libs/LibDeflate/LibDeflate.lua:83-128`
- **Clients:** Retail, Classic (`Libs/Files.xml:20`)
- **Shape:** LibStub library `LibDeflate`, minor 3 (version "1.0.2-release"); file-local, no globals. Internal lookup tables only; no persistent state found.
- **Default:** none
- **Lifetime:** static
- **Writers:** `Libs/LibDeflate/LibDeflate.lua:109-122`
- **Readers:** `Features/DataManager/Transfer.lua:62-65`, `:91-97` (`CompressDeflate`, `EncodeForPrint`, `DecodeForPrint`, `DecompressDeflate`)
- **Flags:** none
- **Notes:** Skimmed.

## Migrations

### LIBS-M01 Minimap hide rewritten from minimap.showIcon
- **Location:** `Libs/Krowi_Util/Icon.lua:53`
- **Trigger:** every load, unconditional
- **What it does:** sets the saved `minimap.icon.hide` to `not minimap.showIcon` before registering the icon. Before: whatever `hide` was saved (possibly stale from a session where the icon was shown or hidden through the setting, since `Icon:Show/Hide` never write it). After: `hide` matches `minimap.showIcon`. Deletes nothing; `minimapPos` and `lock` untouched.
- **Saved variable(s):** `KrowiAF_Settings.Options.Profiles[<profile of the logged-in character>]["minimap.icon"]` (written back at logout as a difference from `{ hide = true }`)
- **Runs:** every load (`ADDON_LOADED`, `Krowi_AchievementFilter.lua:45-46`)

## Suggestion candidates

### LIBS-C01 Minimap icon position follows the settings profile
- **Current behaviour:** The position (`minimapPos`) lives in the per-profile settings object `minimap.icon` (LIBS-045, `Settings/Declarations.lua:126`), but the button is bound to the object of the profile active at load (`Krowi_AchievementFilter.lua:45-46`). Switching profile does not move the icon; dragging afterwards saves into the old profile; after a profile reset or copy, drags in that session are not saved.
- **Proposed behaviour:** Keep the minimap icon position account-wide (or per character), independent of settings profiles; or, if it stays per profile, move the icon and rebind it on every profile switch, copy and reset.
- **Why more intuitive for the player:** Players see the minimap icon as part of their screen layout, not of the achievement filter's settings; a drag should always stick, and a profile switch should not silently save positions into another profile.
- **Impact on existing saved data:** Converting to account scope needs one value picked from the profiles (for example the `Default` profile's, or the current character's profile's) and the per-profile `minimapPos` removed. The saved `hide` field (never read, LIBS-045) can be dropped at the same time.
- **Risk:** A player who uses different profiles to place the icon differently per character would lose that.

### LIBS-C02 Classic filter/options menus open even when another dropdown is open
- **Current behaviour:** On Classic, `lib:Toggle` hides `DropDownList1` whenever any dropdown is open, Blizzard's or another addon's, instead of opening KAF's menu (`Libs/Krowi_Menu/Krowi_Menu.lua:105-111`); the player has to click twice.
- **Proposed behaviour:** Close only KAF's own menu on a second click; when another dropdown is open, close it and open KAF's menu in the same click.
- **Why more intuitive for the player:** One click on the filter button always opens the filter menu.
- **Impact on existing saved data:** none
- **Risk:** none found.

## Files read
- `Libs/Files.xml` full
- `Libs/Libs.lua` full
- `Libs/Krowi_Util/Krowi_Util.xml` full
- `Libs/Krowi_Util/Krowi_Util.toc` full
- `Libs/Krowi_Util/LibMan.lua` full
- `Libs/Krowi_Util/Krowi_Util.lua` full
- `Libs/Krowi_Util/Constants.lua` full
- `Libs/Krowi_Util/Colors.lua` full
- `Libs/Krowi_Util/Strings.lua` full
- `Libs/Krowi_Util/MetaData.lua` full
- `Libs/Krowi_Util/Credits.lua` full
- `Libs/Krowi_Util/LocalizationHelper.lua` full
- `Libs/Krowi_Util/Icon.lua` full
- `Libs/Krowi_Util/Options/InjectOptions.lua` full
- `Libs/Krowi_Util/Options/Options.lua` full (not loaded by this addon: no loader references it; `Options/Files.xml:2` loads the addon's own `Options/Options.lua`, which says it replaced this file, `Options/Options.lua:3-5`)
- `Libs/Krowi_Util/Options/Profiles.lua` full (not loaded by this addon, same evidence; no AceDB/AceConfig library is present under `Libs/`)
- `Libs/Krowi_Util/Libs/Files.xml` full
- `Libs/Krowi_Util/Libs/LibStub.lua` full
- `Libs/Krowi_Util/Libs/CallbackHandler.lua` full
- `Libs/Krowi_Util/Libs/LibDataBroker.lua` full
- `Libs/Krowi_Util/Libs/AceLocale-3.0.lua` full
- `Libs/Krowi_Menu/Krowi_Menu.toc` full
- `Libs/Krowi_Menu/Krowi_Menu.xml` full
- `Libs/Krowi_Menu/Krowi_Menu.lua` full
- `Libs/Krowi_Menu/Krowi_MenuItem.lua` full
- `Libs/Krowi_Menu/Krowi_MenuUtil.lua` full
- `Libs/Krowi_Menu/Krowi_MenuBuilder.lua` full
- `Libs/Krowi_PopupDialog/Krowi_PopupDialog.toc` full
- `Libs/Krowi_PopupDialog/Krowi_PopupDialog.xml` full
- `Libs/Krowi_PopupDialog/Krowi_PopupDialog.lua` full
- `Libs/Krowi_ProgressBar/Krowi_ProgressBar.toc` full
- `Libs/Krowi_ProgressBar/Krowi_ProgressBar.xml` full
- `Libs/Krowi_ProgressBar/Krowi_ProgressBar.lua` full
- `Libs/Krowi_ProgressBar/Krowi_ProgressBarMixin.lua` full
- `Libs/Krowi_ProgressBar/Krowi_GameTooltipWithProgressBar.lua` full
- `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.toc` full
- `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.xml` full
- `Libs/Krowi_WorldMapButtons/Krowi_WorldMapButtons.lua` full
- `Libs/Krowi_WorldMapButtons/_Packaging/ButtonTemplate.xml` full (not loaded: a sample template for library users; it names `WorldMapButton.lua` and `YourAddon_WorldMapButton_Template`; nothing includes it)
- `Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua` full
- `Libs/LibDataBroker-1.1/LibDataBroker-1.1.lua` full (by diff against `Libs/Krowi_Util/Libs/LibDataBroker.lua`: identical code)
- `Libs/CallbackHandler-1.0/CallbackHandler-1.0.xml` full
- `Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua` skimmed: header and guard only; same library and minor as the vendored copy read in full, so it never runs past its guard
- `Libs/LibDeflate/LibDeflate.lua` skimmed: third-party compression library, allowed by the prompt; registration and globals checked
- `Libs/LibDeflate/lib.xml` full
- `Libs/LibSerialize/LibSerialize.lua` skimmed: third-party serializer, allowed by the prompt; registration and version checked
- `Libs/LibSerialize/lib.xml` full
- `Libs/MetaLua/MetaLua.lua` skimmed: third-party table printer, allowed by the prompt; first 80 lines and end read, one global function
- Update to `19ea0037`: no file of the slice changed; re-checked the touched and short citations into `Krowi_AchievementFilter.lua:14-75`, `Icon.lua` (root, full), `Api/TabDataApi.lua` (diff and the `OrderPP` lines), `Options/General.lua:205-276`, `Features/DataManager/Transfer.lua` (the LibSerialize and LibDeflate lines), `Tests/Pictures.lua:266-270,578-583` and `Diagnostics.lua:15-24`
- Outside the slice, for writers/readers: `Krowi_AchievementFilter.toc`, `Krowi_AchievementFilter.lua:16-54`, `Icon.lua`, `Options/Files.xml`, `Options/Options.lua:1-65`, `Options/General.lua:25-50`, `Settings/Declarations.lua:1-30`, `:120-126`, `Settings/Store.lua:60-126`, `:325-430`, `:440-560`, `Gui/WorldMapButton/WorldMapButton.lua:1-31`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:15-35`, `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:1-25`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:45-60`, `Gui/Gui.lua:295-310`, `Libs/Krowi_Util/Localization/Files.xml`, plus greps

## Notes
- `Libs/Files.xml:12` loads `Libs/Krowi_Options/Krowi_Options.xml` (the options window library), which is not in this slice's file list; whoever owns it should cover it, including its locale attachment through `KROWI_LIBMAN:GetCurrentLibrary(true)` (`Libs/Krowi_Options/Localization/enUS.lua:9`).
- `Libs/Krowi_Util/Localization/*` and `Libs/Krowi_PopupDialog/Localization/*` are loaded (`Libs/Krowi_Util/Krowi_Util.xml:20`, `Libs/Krowi_PopupDialog/Krowi_PopupDialog.xml:8`) but excluded from this slice.
- `addon.Options.Defaults` (`Options/Options.lua:21`) is written by `InjectOptions:AddDefaults` and, per the comment at `Options/Options.lua:19-20`, never read.
- `minimap.icon` is profile-scoped by default (`Settings/Store.lua:134`), and the settings worker should note that the LibDBIcon binding is never refreshed on profile switch/copy/reset (LIBS-045).
- The root `Icon.lua:20` reads `KrowiAF_SavedData.Tabs[...]` for the icon's left click, through the saved-data owner (`addon.SavedVariables.SavedData.Get("Tabs")`, other slice), no longer directly.
- `Plugins/EllesmereUI.lua:860` hooks `Krowi_ProgressBarMixin.UpdateTextures`, a library mixin global.
- `Tests/Menu.lua:187-193` swaps `Krowi_PopupDialog_2.ShowExternalLink` at runtime during a test and puts it back.