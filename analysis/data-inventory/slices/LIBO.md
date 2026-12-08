# Slice LIBO

## Entries

### LIBO-001 lib.Internal.Geometry
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Kinds.lua:45-65`
- **Clients:** Retail, Classic (the whole library loads on every client: `Krowi_AchievementFilter.toc:29` includes `Libs/Files.xml` without a game-type condition, which includes `Krowi_Options/Krowi_Options.xml` at `Libs/Files.xml:12`)
- **Shape:** shared layout numbers, each written whole by Kinds.lua only.
  ```
  {
    CardPictureHeight = 86,                -- Kinds.lua:48
    CardBorderColor   = { 1, 1, 1, 0.12 }, -- r,g,b,a; Kinds.lua:51
    TabCheckX         = 34,                -- Kinds.lua:54
    SliderWidth       = 250,               -- Kinds.lua:56
    WithSliderWidth   = 214,               -- Kinds.lua:57
    HelpWidth         = 380,               -- help pane width; Kinds.lua:60
    MinHeight         = 560,               -- window least height; Kinds.lua:61
    WideWidth         = 1618,              -- window width in wide view with pane open; Kinds.lua:65
  }
  ```
- **Default:** as above (`Libs/Krowi_Options/Kinds.lua:48-65`)
- **Lifetime:** static
- **Writers:** file load (`Libs/Krowi_Options/Kinds.lua:45-65`)
- **Readers:** `RowFrames.lua:251` (SliderWidth), `RowFrames.lua:406` (TabCheckX), `RowFrames.lua:459-485` (card), `RowMixins.lua:569,584` (slider widths), `RowMixins.lua:1266` (TabCheckX), `RowMixins.lua:1347,1367,1436` (card), `WindowHelp.lua:76` (HelpWidth), `WindowLayout.lua:36-37,169,239,245` (HelpWidth, WideWidth, MinHeight), `Libs/Krowi_Options/WindowMixin.lua:66` (MinHeight)
- **Flags:** none
- **Notes:** WideWidth 1618 is Retail's talent frame width, used on Classic too.

### LIBO-002 lib.Internal.Kinds
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Kinds.lua:67-295`
- **Clients:** Retail, Classic
- **Shape:** the element kinds a section's page can contain (the contract with the addon). Each kind: `Build` (builder name on `lib.Internal.Build`), `Height` (number or function(window, element)), optional `Expand(element, list, window)`, `Hidden(element)`, `Names(element)`, `Descriptions(element)`, `Options(element)`, `Cells(element)`, `Search = { Heading = 1|2, Indented, BringsMembers, Columns, UnderColumns }`.
  ```
  {
    Header       = { Build="HeaderRow", Height=34, Search={Heading=1} },          -- :71
    SubHeading   = { Build="SubHeadingRow", Height=26, Search={Heading=2} },      -- :72
    Note         = { Build="NoteRow", Height=fn(measured text + 8) },             -- :74-76
    Option       = { Build="OptionRow", Height=30, Hidden, Names, Descriptions, Options, Search={Indented=true} }, -- :88-107
    Sub          = { Build="SubRow", Height=28, Names, Search={Indented, BringsMembers} },                       -- :110-115
    Grid         = { Expand -> GridHeader + GridRow per row },                    -- :118-123
    GridHeader   = { Build="GridHeaderRow", Height=34, Search={Columns=true} },   -- :124
    GridRow      = { Build="GridRow", Height=28, Names, Cells, Search={UnderColumns=true} }, -- :125-131
    TabList      = { Expand -> TabRow per item },                                 -- :134-138
    TabRow       = { Build="TabRow", Height=28, Names, Options },                 -- :139-151
    Table        = { Expand -> TableHeader + TableRow per row },                  -- :156-166
    TableHeader  = { Build="TableHeaderRow", Height=34, Search={Columns=true} },  -- :167
    TableRow     = { Build="TableRow", Height=28, Names, Cells, Search={UnderColumns=true} }, -- :168-183
    Link         = { Build="LinkRow", Height=26 },                                -- :186
    Cards        = { Expand -> CardRow per N cards },                             -- :199-210
    CardRow      = { Build="CardRow", Height=fn(lib.Internal.CardRowHeight) },    -- :211-213
    Profiles     = { Expand -> five Option rows (LIBO-003) },                     -- :283-292
    SearchHeading= { Build="SearchHeadingRow", Height=45 },                       -- :295
  }
  ```
  Element shapes the addon passes (from the contract comment `RowMixins.lua:8-40`): Header/SubHeading/Note `{Text}`; Option `{Option, With}`; Sub `{Text, Members}`; Grid `{Columns, Rows={{Label, Cells}}}`; TabList `{Items={{Position, Show, Name, Source, MoveUp, MoveDown}}}`; Link `{Text, Detail, OnClick}`; Cards `{Cards={{Name, Text, IsNew, OnClick, Picture, Width, Height, TexCoords, Part | Icon}}}`; Profiles `{Profiles=set}`; Table `{Columns={{Title, Width, Align, Help, Sorted}}, Rows={{Key, Name, Cells}}, OnSort}`.
- **Default:** as above (`Libs/Krowi_Options/Kinds.lua:71-295`)
- **Lifetime:** static
- **Writers:** file load (`Libs/Krowi_Options/Kinds.lua:67-295`)
- **Readers:** `lib.Internal.Flatten` (`Kinds.lua:302-315`), `InitList` (`Kinds.lua:319-323,353`), Search (`Libs/Krowi_Options/Search.lua:52-67`), `WindowHelp.lua:293` (RowShows), `WindowPage.lua:121,188,351` (Flatten, Signature, ShowsOption), `WindowLayout.lua:132` (page list); addon test `Tests/Options.lua:773` (reads the submodule)
- **Flags:** none
- **Notes:** The addon builds elements of every library kind except SearchHeading (internal): Header, SubHeading, Note, Option, Sub, Grid, TabList (`Options/Window/Source.lua:311-504`), Link, Cards (`Options/Window/Window.lua:60,102`), Table (`Features/DataManager/Options.lua:171`), Profiles (`Options/Profiles.lua:35`). A kind the library does not know is dropped by `Flatten` on the page (`Kinds.lua:310`) but kept in the search's flatten (known=nil, `Libs/Krowi_Options/Search.lua:116`), where it has no Names and is never matched. Card count per row is 3 on the normal page, more in the wide view (`Kinds.lua:193-197`, `RowMixins.lua:1330-1334`).

### LIBO-003 profileRows
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/Kinds.lua:221-292`
- **Clients:** Retail, Classic
- **Shape:** weak-keyed cache: profile set table → its five option-row elements, made once per set (`Kinds.lua:286-290`). Each row is `{ Kind="Option", Option=setmetatable(fields, ProfileOption) }` with `fields.Profiles = set`, `fields.Id = set.Id .. "." .. key` (`Kinds.lua:254-257`).
  ```
  {
    [set: table (weak key)] = {
      { current: Type="select", Phrase="Current profile", Get=set.Current, Set=set.Switch, GetValues=choices incl. current }, -- :259-262
      { new:     Type="input",  Phrase="New profile", Get="" , Set=Switch(name) when name ~= "" },                             -- :263-265
      { copy:    Type="select", Phrase="Copy From", Placeholder=L["Choose a profile"], Get=nil, Set=set.Copy, Confirm },      -- :266-270
      { delete:  Type="select", Phrase="Delete a Profile", Placeholder, Get=nil, Set=set.Delete, Confirm },                  -- :271-275
      { reset:   Type="execute", Phrase="Reset Profile", GetButtonText=L["Reset"], Set=set.Reset, Confirm },                 -- :276-279
    }
  }
  ```
  ProfileOption methods: label from `lib.L[Phrase]`, never hidden or disabled, `IsChanged` false, `Reset` no-op, `GetNeedsReload` = `set.NeedsReload == true` (`Kinds.lua:243-251`).
- **Default:** empty table (`Libs/Krowi_Options/Kinds.lua:221`)
- **Lifetime:** session; an entry lives while its set table lives
- **Writers:** `kinds.Profiles.Expand` (`Kinds.lua:283-292`)
- **Readers:** the page and search through `Flatten` (`Kinds.lua:307`); option row reads/writes via LIBO-030
- **Flags:** none
- **Notes:** The addon passes two sets, made once (`Options/Profiles.lua:18-31`): `Id="profiles.Options"` (NeedsReload true) and `Id="profiles.Filters"` (NeedsReload false); their functions call `addon.Settings.Profiles/CurrentProfile/SetProfile/CopyProfile/DeleteProfile/ResetProfile` (`Options/Profiles.lua:22-27`). Choices are sorted by name, without the current profile for Copy/Delete (`Kinds.lua:232-241`). "Current profile" has no Confirm, so choosing it switches at once; "New profile" switches to (and so creates) the typed name on Enter or focus loss. Questions are `lib.L` phrases with `{current}`/`{profile}` (`Kinds.lua:225-227`).

### LIBO-004 InitList row pools (free)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/Kinds.lua:333-373`
- **Clients:** Retail, Classic
- **Shape:** one closure-local pool per list (three lists: navigation `WindowLayout.lua:129`, page `WindowLayout.lua:132`, help `WindowHelp.lua:90`).
  ```
  { [kind: string] = { row frame, ... } }   -- rows not hung on a list frame; host.Row holds the hung one
  ```
- **Default:** `{}` (`Kinds.lua:334`)
- **Lifetime:** session (rows are never destroyed)
- **Writers:** `Release` (`Kinds.lua:335-343`), element factory (`Kinds.lua:345-363`)
- **Readers:** element factory (`Kinds.lua:351`)
- **Flags:** none
- **Notes:** Each list frame carries `frame.Row` (the row) and each row `row.ListKind` (`Kinds.lua:354,359`). Returns the managed scroll-bar behaviour object (`Kinds.lua:372`), kept for nav (local) and help (`self.HelpBar`).

### LIBO-005 lib (Krowi_Options_2) and its LibStub/LibMan registrations
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:20-42`; submodules: `Kinds.lua:35`, `Libs/Krowi_Options/Search.lua:18`, `RowMixins.lua:74`, `RowFrames.lua:16`, `Libs/Krowi_Options/WindowMixin.lua:19`, `WindowHelp.lua:16`, `WindowSearch.lua:14`, `WindowPage.lua:16`, `WindowLayout.lua:15`, `WindowFrame.lua:13`
- **Clients:** Retail, Classic
- **Shape:** the library table registered in LibStub through `KROWI_LIBMAN:NewLibrary('Krowi_Options_2', 1, { SetCurrent = true, InitLocalization = true })` (`Krowi_Options.lua:21-24`). LibMan sets `lib.Name`, `lib.Version` (`Libs/Krowi_Util/LibMan.lua:28-29`) and the localization (`LibMan.lua:37-38`); each submodule registers `Krowi_Options_2_<Name>` and sets `lib[<Name>]` (`Libs/Krowi_Util/LibMan.lua:71-74`).
  ```
  lib = {
    Name = "Krowi_Options_2", Version = 1,
    Localization, L,                 -- from LibMan InitLocalization
    Internal = { Tabs, Mixins, Build, Kinds, Geometry, Search, Flatten, InitList, RowGeometry, RowX,
                 CardColumns, CardsPerRow, CardWidth, CardCrop, CardRowHeight, WindowWidth,
                 Frame?, Shared?, SetShared, GetFrame },
    WindowName, Markup, CreateWindow, GetStrings,
    ElementKinds (minor 2), SearchModule (0), RowMixins (2), RowFrames (2), WindowMixin (1),
    WindowHelp (0), WindowSearch (0), WindowPage (1), WindowLayout (1), WindowFrame (1)   -- submodule tables
  }
  ```
- **Default:** created at load (`Krowi_Options.lua:21-42`)
- **Lifetime:** static (session-long; a newer embedded copy upgrades the same table)
- **Writers:** file loads above
- **Readers:** `KROWI_LIBMAN:GetLibrary("Krowi_Options_2")` at `Options/Window/Window.lua:109`, `Options/Window/Help/Help.lua:75`, `Tests/Escape.lua:257`, `Tests/Options.lua:175,236,260,523,551,721`, `Tests/Pictures.lua:1300`; `LibStub:GetLibrary("Krowi_Options_2_RowMixins"/"_ElementKinds")` at `Tests/Options.lua:772-773`
- **Flags:** none
- **Notes:** `SetCurrent = true` sets `KROWI_LIBMAN.CurrentLibrary` to this library (`Libs/Krowi_Util/LibMan.lua:10-14,24,31`) and leaves it set after the file, so every submodule after it attaches to `Krowi_Options_2`; libraries loaded later in `Libs/Files.xml:13-14` see it as current until they set their own. Every file returns silently without `KROWI_LIBMAN` (`Krowi_Options.lua:20`). The addon itself never reads `lib.Version`.

### LIBO-006 lib.Internal.Tabs (registered tabs)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:33,122-215,365-385`
- **Clients:** Retail, Classic
- **Shape:** array of tab objects, sorted by `Config.TabName` (`Krowi_Options.lua:213-215`); metatable `lib.Internal.Mixins.Tab` (methods `GetSaved`, `GetFrame`, `Open`, `Toggle`, `IsShown`, `Refresh`, `Unregister`, `Krowi_Options.lua:150-211`).
  ```
  {
    {
      Config = {                       -- the library's own copy, defaults filled (Krowi_Options.lua:369-375)
        TabName: string, Saved: table|function, Groups: {{Name, Sections={sectionId,...}}},
        SectionName: fn, GetElements: fn, IsNew: fn, Landing: fn, OnSectionShown: fn,
        GetHelp: fn, ResetSection: fn, ChangedCount: fn, OnCreated: fn?
      },
      Saved: table?,                   -- the addon's table once config.Saved gave one (Krowi_Options.lua:141)
      SavedFailed: true?,              -- config.Saved errored once while another tab asked (Krowi_Options.lua:165)
    }, ...
  }
  ```
- **Default:** `{}` (`Krowi_Options.lua:33`)
- **Lifetime:** session
- **Writers:** `lib.CreateWindow` (`Krowi_Options.lua:376-377`), `tab:Unregister` (`Krowi_Options.lua:198-211`, tests only), `FindSaved` (`Krowi_Options.lua:137-144`), `OtherSaved` (`Krowi_Options.lua:162-167`)
- **Readers:** `Shared`/`WriteShared` (`Krowi_Options.lua:261,273`), `GetFrame` (`Krowi_Options.lua:433,440`), `RefreshTabs` (`Libs/Krowi_Options/WindowMixin.lua:89-121`), `UpdateSearchAll` (`Libs/Krowi_Options/WindowMixin.lua:127`), `Open` (`Libs/Krowi_Options/WindowMixin.lua:232`), Search (`Libs/Krowi_Options/Search.lua:233`), `SearchElements` (`WindowSearch.lua:57`); addon: `Tests/Options.lua:523-528`
- **Flags:** none
- **Notes:** KAF registers one tab, `TabName = "Achievement Filter"` (`Options/Window/Window.lua:110-136`), and keeps the returned tab object as `addon.Options.Window.Controller` (`Options/Window/Window.lua:110`), read at `Options/Window/Window.lua:56,143`, `Options/Window/Help/ShowMe.lua:496-498`, `Features/DataManager/Transfer.lua:149-151`. Other Krowi addons (Krowi_ExtendedVendorUI) add their own tabs to the same table when loaded. Config `Saved` is a function in KAF (`Options/Window/Window.lua:15-19,112`).

### LIBO-007 lib.Internal.Mixins and lib.Internal.Build
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:37-38,122-124`; filled by `RowMixins.lua:136-1450`, `RowFrames.lua:22-504`, `Libs/Krowi_Options/WindowMixin.lua:44`, `WindowHelp.lua:37-71`, `WindowSearch.lua:29`, `WindowPage.lua:41-94`, `WindowLayout.lua:43`, `WindowFrame.lua:21-187`
- **Clients:** Retail, Classic
- **Shape:** `Mixins = { Tab, KeyButton, TextRow, OptionRow, SubRow, GridHeaderRow, GridRow, TableHeaderRow, TableRow, TabRow, SearchHeadingRow, LinkRow, CardRow, Card, HelpText, HelpPicture, Window, NavButton, NavHeader }`; `Build = { Text, Color, Finish, Row, CheckButton, KeyButton, Select, HeaderRow, SubHeadingRow, NoteRow, OptionRow, SubRow, GridHeaderRow, GridRow, TableHeaderRow, TableRow, TableTitle, TableCell, TabRow, SearchHeadingRow, LinkRow, Card, CardRow, NavButton, NavHeader, NavSpacer, HelpText, HelpPicture, Window }`. Code tables, no data.
- **Default:** `{}` each, filled at load
- **Lifetime:** static
- **Writers:** file loads above
- **Readers:** `InitList` (`Kinds.lua:353`), every builder's `Finish` (`RowFrames.lua:52-59`), `GetFrame` (`Krowi_Options.lua:435`)
- **Flags:** none
- **Notes:** Each table is "added to, never replaced" so two embedded copies mix per file by minor.

### LIBO-008 lib.WindowName
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:42`
- **Clients:** Retail, Classic
- **Shape:** string `"Krowi_Options_2_Window"`: the global frame name of the window (`WindowFrame.lua:107`). Blizzard templates add `$parent` globals under it (SearchBoxTemplate children, `UIPanelButtonNoTooltipTemplate` text; on Classic `SettingsFrameTemplate`'s TitleBg) — not verified in code beyond the template names at `WindowFrame.lua:107,140,87`.
- **Default:** `"Krowi_Options_2_Window"` (`Krowi_Options.lua:42`)
- **Lifetime:** static
- **Writers:** `Krowi_Options.lua:42`
- **Readers:** `build.Window` (`WindowFrame.lua:107`); addon tests `Tests/Escape.lua:257-258`, `Tests/Options.lua:721`
- **Flags:** none
- **Notes:** The only global the library itself creates.

### LIBO-009 lib.Markup
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:47-51`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  {
    Changed = "|TInterface\\Buttons\\WHITE8X8:12:3:0:0:8:8:0:8:0:8:255:209:0|t",  -- gold bar
    Reload  = "|TInterface\\Buttons\\UI-RefreshButton:12:12|t",
    Reset   = "|A:common-icon-undo:12:12|a",
  }
  ```
- **Default:** as above
- **Lifetime:** static
- **Writers:** `Krowi_Options.lua:47-51`
- **Readers:** `Libs/Krowi_Options/WindowMixin.lua:185` (reload bar text), `WindowHelp.lua:241,243` (hover lines); addon `Options/Window/Help/Help.lua:76,83-84`, `Tests/Options.lua:552`
- **Flags:** none

### LIBO-010 anchors (valid SetPoint names)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:219-225`
- **Clients:** Retail, Classic
- **Shape:** set `{ TOPLEFT, TOP, TOPRIGHT, LEFT, CENTER, RIGHT, BOTTOMLEFT, BOTTOM, BOTTOMRIGHT = true }`; `IsPoint` checks a saved point is `{ anchor, anchor, number, number }`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** `Krowi_Options.lua:219-220`
- **Readers:** `IsPoint` (`Krowi_Options.lua:222-225`) from `ReadWindow` (`Krowi_Options.lua:233`)
- **Flags:** none

### LIBO-011 saved.Window.Point
- **Category:** UI
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:233`; written `WindowLayout.lua:377-380`
- **Clients:** Retail, Classic
- **Shape:** `{ point: string, relativePoint: string, x: number, y: number }` relative to UIParent; example `{ "TOPLEFT", "BOTTOMLEFT", 412.5, 900 }` after `ApplyWidth(true)` (`WindowLayout.lua:179`) or whatever `GetPoint(1)` returns after a drag.
- **Default:** nil → window at `CENTER` of UIParent (`WindowFrame.lua:111`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.Point`, account-wide; copied into every registered Krowi addon's table)
- **Writers:** `SavePoint` via `lib.Internal.SetShared("Point", ...)` (`WindowLayout.lua:377-380`), called from `OnDragStop` (`WindowLayout.lua:371-375`), resize end (`WindowLayout.lua:159`), `ApplyWidth` when the window moves or rescales (`WindowLayout.lua:191`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:233`) → `WindowMixin:Init` (`Libs/Krowi_Options/WindowMixin.lua:74-77`)
- **Flags:** DUPLICATE (of `lib.Internal.Shared.Point`, LIBO-018, and of the `Window` block in every other loaded Krowi addon's saved table)
- **Notes:** Player changes it by dragging the window (`WindowLayout.lua:122,367-369`); classified UI (frame placement), not SETTING. The window is clamped to screen (`WindowFrame.lua:117`).

### LIBO-012 saved.Window.Size
- **Category:** UI
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:234`; written `WindowLayout.lua:158`
- **Clients:** Retail, Classic
- **Shape:** `{ width: number, height: number }`; ReadWindow keeps `{ tonumber(Size[1]) or 0, Size[2] }` only when `Size[2]` is a number.
- **Default:** nil → frame size 1300 x 720 (`WindowFrame.lua:110`), width then set by `ApplyWidth` (`WindowLayout.lua:182`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.Size`, account-wide; copied into every Krowi addon's table)
- **Writers:** resize button OnMouseUp `lib.Internal.SetShared("Size", { self:GetWidth(), self:GetHeight() })` (`WindowLayout.lua:156-158`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:234`); `WindowMixin:Init` reads only `Size[2]` (`Libs/Krowi_Options/WindowMixin.lua:66`)
- **Flags:** LEAK (Size[1], the width, is saved and never read: the width always follows `lib.Internal.WindowWidth`, `WindowLayout.lua:170,182`) ; DUPLICATE (of `lib.Internal.Shared.Size`, LIBO-018)
- **Notes:** Height is clamped to at least 560 on open (`Libs/Krowi_Options/WindowMixin.lua:66`) and at most the screen height / scale (`WindowLayout.lua:183-184`); resize is height-only (`WindowLayout.lua:155`, `SetResizeBounds` with equal min/max width at `WindowLayout.lua:186`). The Classic-era fallback `SetMinResize/SetMaxResize` (`WindowLayout.lua:187-189`).

### LIBO-013 saved.Window.PaneCollapsed
- **Category:** UI
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:235-237`; written `WindowLayout.lua:344-350`
- **Clients:** Retail, Classic
- **Shape:** boolean; true = help pane collapsed to a 30 px strip reading "How it works".
- **Default:** nil → false (`Libs/Krowi_Options/WindowMixin.lua:67`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.PaneCollapsed`, account-wide; shared by all Krowi addons)
- **Writers:** `SetPaneCollapsed` (`WindowLayout.lua:344-350`) from the « and » buttons (`WindowLayout.lua:134-135`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:236`) → `Init` (`Libs/Krowi_Options/WindowMixin.lua:67`)
- **Flags:** DUPLICATE (of `lib.Internal.Shared.PaneCollapsed` LIBO-018 and the frame field `PaneCollapsed` LIBO-054)
- **Notes:** Classified UI rather than SETTING: it is the visibility of a frame part toggled by a chevron, not an option row. While collapsed, hovering a row shows a `Krowi_Tooltip` instead of filling the pane (`WindowHelp.lua:254-266`) and Show me is hidden (`WindowHelp.lua:200`).

### LIBO-014 saved.Window.SearchAll (Search all tabs)
- **Category:** SETTING
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:235-237`; written `WindowSearch.lua:39-43`
- **Clients:** Retail, Classic
- **Shape:** boolean; check box "Search all tabs" in the window's bottom row.
- **Default:** nil → false (`Libs/Krowi_Options/WindowMixin.lua:78`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.SearchAll`, account-wide; shared by all Krowi addons)
- **Writers:** `SearchAll` OnClick → `lib.Internal.SetShared("SearchAll", ...)` (`WindowSearch.lua:39-43`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:236`) → `Init` (`Libs/Krowi_Options/WindowMixin.lua:78-79`)
- **Flags:** DUPLICATE (of LIBO-018 and frame field `SearchEveryTab`, LIBO-064)
- **Notes:** The check box shows only when more than one tab is registered (`Libs/Krowi_Options/WindowMixin.lua:126-129`) and is used only then (`WindowSearch.lua:57`). With KAF as the only Krowi addon loaded it is never visible and has no effect.

### LIBO-015 saved.Window.SearchBroad (Search descriptions)
- **Category:** SETTING
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:235-237`; written `WindowSearch.lua:45-49`
- **Clients:** Retail, Classic
- **Shape:** boolean; check box "Search descriptions": the search also matches option descriptions (every typed word must appear, `Libs/Krowi_Options/Search.lua:87-90,178`).
- **Default:** nil → false (`Libs/Krowi_Options/WindowMixin.lua:80`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.SearchBroad`, account-wide; shared)
- **Writers:** `SearchBroad` OnClick (`WindowSearch.lua:45-49`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:236`) → `Init` (`Libs/Krowi_Options/WindowMixin.lua:80-81`)
- **Flags:** DUPLICATE (of LIBO-018 and frame field `BroadSearch`, LIBO-064)

### LIBO-016 saved.Window.WideView (Wide view)
- **Category:** SETTING
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:235-237`; written `WindowLayout.lua:354-361`
- **Clients:** Retail, Classic
- **Shape:** boolean; check box "Wide view": window 1618 wide with the pane open (`Kinds.lua:65`, `WindowLayout.lua:35-39`) instead of 920 + pane.
- **Default:** nil → ON (`self.WideView = self.WideCheck ~= nil and window.WideView ~= false`, `Libs/Krowi_Options/WindowMixin.lua:71`); only an explicit false turns it off.
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.WideView`, account-wide; shared)
- **Writers:** `SetWideView` from `WideCheck` OnClick (`WindowLayout.lua:137-139,354-361`)
- **Readers:** `ReadWindow` (`Krowi_Options.lua:236`) → `Init` (`Libs/Krowi_Options/WindowMixin.lua:71-72`)
- **Flags:** DUPLICATE (of LIBO-018 and frame field `WideView`, LIBO-054)
- **Notes:** The window is scaled down when wider than the screen minus 40 (`WindowLayout.lua:171-172`), so on small screens the wide view shrinks everything rather than clipping.

### LIBO-017 saved.Window.Changed
- **Category:** PERSISTED
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:232,282-287`
- **Clients:** Retail, Classic
- **Shape:** number, `time()` of the last change to any Window field.
- **Default:** nil (counts as oldest, `Krowi_Options.lua:263`)
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.Window.Changed`, account-wide)
- **Writers:** `lib.Internal.SetShared` (`Krowi_Options.lua:285`)
- **Readers:** `Shared` newest-block pick (`Krowi_Options.lua:263`)
- **Flags:** none
- **Notes:** Exists only to reconcile the copies across addons (M02).

### LIBO-018 lib.Internal.Shared
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:258-287`
- **Clients:** Retail, Classic
- **Shape:** the window's state for the session, same shape as the saved block: `{ Point?, Size?, PaneCollapsed?, SearchAll?, SearchBroad?, WideView?, Changed? }`.
- **Default:** on first need: the newest valid `Window` block among all tabs' saved tables, else `{}` (`Krowi_Options.lua:259-266`)
- **Lifetime:** session (never re-read from saved tables after first build)
- **Writers:** `Shared()` (`Krowi_Options.lua:265`), `lib.Internal.SetShared` (`Krowi_Options.lua:282-287`)
- **Readers:** `WriteShared` (`Krowi_Options.lua:271-277`), `GetFrame` → `frame:Init(window)` (`Krowi_Options.lua:434,437`), `CreateWindow` for a late tab (`Krowi_Options.lua:380`)
- **Flags:** DUPLICATE (of each addon's `saved.Window`, LIBO-011..017, written whole on every change by `WriteShared`)
- **Notes:** Every change writes a fresh copy into every registered addon's saved table (`Krowi_Options.lua:271-277`), so the data lives once per addon in SavedVariables.

### LIBO-019 configFields
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:291-297`
- **Clients:** Retail, Classic
- **Shape:** ordered list `{ name, type1, type2? }`: required TabName(string), Saved(table|function), Groups(table), SectionName(function), GetElements(function); optional (function|nil) IsNew, Landing, OnSectionShown, GetHelp, ResetSection, ChangedCount, OnCreated.
- **Default:** as above
- **Lifetime:** static
- **Writers:** `Krowi_Options.lua:291-297`
- **Readers:** `Suggestion` (`Krowi_Options.lua:311-322`), `CheckConfig` (`Krowi_Options.lua:326-361`), `CreateWindow` (`Krowi_Options.lua:370`)
- **Flags:** none
- **Notes:** CreateWindow errors on a missing/mistyped field, an unknown key, ResetSection without ChangedCount or vice versa, or a Groups entry without a Sections table (`Krowi_Options.lua:326-361`).

### LIBO-020 configDefaults
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:300-307`
- **Clients:** Retail, Classic
- **Shape:** `{ IsNew = false, Landing = "overview", OnSectionShown = no-op, GetHelp = nil, ResetSection = no-op, ChangedCount = 0 }` (all functions).
- **Default:** as above
- **Lifetime:** static
- **Writers:** `Krowi_Options.lua:300-307`
- **Readers:** `CreateWindow` (`Krowi_Options.lua:372`)
- **Flags:** none
- **Notes:** KAF passes every field (`Options/Window/Window.lua:110-136`), so none of these defaults apply to it.

### LIBO-021 strings (lib.GetStrings)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:387-425`
- **Clients:** Retail, Classic
- **Shape:** localized window texts, built once on first call from `lib.L`:
  ```
  { Overview, Search, SearchAll, SearchBroad, WideView, SearchHelp ("Help Search Names"), SearchHelpBroad ("Help Search Broad"),
    SearchResults, NoResults, Defaults, ResetSection ("... {section} ..." -> %s), ChangedCount ("{count} changed" -> %d),
    ReloadText, ReloadNow, ShowMe, HowItWorks, All, None, NotBound, PressAKey, Default ("Default: {value}" -> %s),
    NeedsReload ("Requires a reload"), NotInCombat }
  ```
- **Default:** nil until first `lib.GetStrings()` (`Krowi_Options.lua:394-396`)
- **Lifetime:** session cache of static strings
- **Writers:** `lib.GetStrings` (`Krowi_Options.lua:395-425`)
- **Readers:** `ShowTab` (`Libs/Krowi_Options/WindowMixin.lua:144`) → `window.Strings` used across `Libs/Krowi_Options/WindowMixin.lua:162-188`, `WindowHelp.lua:147-178,238-243`, `WindowPage.lua:107,148,300-303,418`, `WindowSearch.lua:76,91`, `RowMixins.lua:526-528,725-726`; addon `Options/Window/Window.lua:115`, `Options/Window/Help/Help.lua:84`, `Tests/Options.lua:555`
- **Flags:** DUPLICATE ("Requires a reload" also exists in Krowi_Util's locale, which KAF deliberately does not use: `Options/Window/Help/Help.lua:72-74`)
- **Notes:** Also uses Blizzard globals `CLOSE`, `SETTINGS_TITLE`, `NO`, `YES`, `RESET_TO_DEFAULT`, `GRAY_FONT_COLOR`, `NORMAL_FONT_COLOR` (`Libs/Krowi_Options/WindowMixin.lua:51-52,187`, `WindowPage.lua:296`, `WindowHelp.lua:161,243`, `RowMixins.lua:528`). Profile row phrases are read directly from `lib.L` (`Kinds.lua:226,245,266,271,277`). Phrase files `Libs/Krowi_Options/Localization/*.lua` load at `Krowi_Options.xml:8` but are not in this slice.

### LIBO-022 lib.Internal.Frame (the options window)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:431-447`; built `WindowFrame.lua:106-187`
- **Clients:** Retail, Classic
- **Shape:** one frame `Krowi_Options_2_Window`, parent UIParent, inherits `SettingsFrameTemplate`, strata HIGH, toplevel, mouse, movable, resizable, clamped (`WindowFrame.lua:107-117`); initial size 1300 x 720 at CENTER (`WindowFrame.lua:110-111`). Children (`WindowFrame.lua:119-183`): PageTitle, ChangedText, ReloadText, ShowMeNote, SearchAllLabel, SearchBroadLabel, WideLabel, Divider, HelpBackground, ReloadBackground, Body, InnerFrame, SearchBox (SearchBoxTemplate, max 60 letters), SearchAll / SearchBroad / WideCheck check boxes, Nav/Page/Help ScrollBox + ScrollBar, CollapseButton, ExpandButton, ShowMeButton, DefaultsButton, CancelButton, ReloadButton, CloseButton, Lightbox (LIBO-047), ResizeButton; plus `Measure` font string (`WindowLayout.lua:125-127`) and InnerSlices (LIBO-052).
- **Default:** nil until first `GetFrame` (first `tab:Open`/`Toggle`/`GetFrame`) (`Krowi_Options.lua:432-445`)
- **Lifetime:** session (made once, never released)
- **Writers:** `lib.Internal.GetFrame` (`Krowi_Options.lua:436`)
- **Readers:** tab methods (`Krowi_Options.lua:169-195,205-209`), `CreateWindow` (`Krowi_Options.lua:378-383`); addon `Tests/Pictures.lua:1301`
- **Flags:** none
- **Notes:** On creation: `frame:Init(Shared())`, then `WriteShared()` (rewrites every tab's `Window`), then each tab's `OnCreated(frame)` protected (`Krowi_Options.lua:437-443`). KAF's OnCreated registers the frame and its Lightbox for Escape (`Options/Window/Window.lua:132-135`). The window is not closed by the library on Escape. Close buttons use a plain `Hide` (`Libs/Krowi_Options/WindowMixin.lua:49-50`).

### LIBO-023 Krowi_Options.toc / Krowi_Options.xml metadata and load order
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/Krowi_Options.toc:6-15`, `Libs/Krowi_Options/Krowi_Options.xml:7-18`
- **Clients:** the `.toc` is never loaded by KAF (only a standalone install); the `.xml` loads on Retail, Classic (`Libs/Files.xml:12`)
- **Shape:** TOC: Interface `120107, 50504, 20506, 16001, 11509, 38002`, Title, Version `2.2`, X-Slug `krowi-options`, X-CurseForge-ID `1783244`, X-Wago-ID `aN0a7A6j`. XML load order: Krowi_Options.lua, Localization/Files.xml, Kinds, Search, RowMixins, RowFrames, WindowMixin, WindowHelp, WindowSearch, WindowPage, WindowLayout, WindowFrame.
- **Default:** as above
- **Lifetime:** static
- **Writers:** none
- **Readers:** game client at load; `## Version` not read by any code in this slice
- **Flags:** none

### LIBO-024 Row art constants (key button, dropdown arrows, cards)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/RowFrames.lua:88-101,150,451-456`
- **Clients:** Retail, Classic
- **Shape:** `silver` texture path and `keyCorners` / `keyEdges` tex-coord tables for the key button (`RowFrames.lua:88-101`); `iconButtonScripts` list (`RowFrames.lua:150`); `cardEdges` (`RowFrames.lua:451-456`). Atlases used: `checkbox-minimal`, `checkmark-minimal`, `checkmark-minimal-disabled` (`RowFrames.lua:79-82`), `common-dropdown-icon-next/back[-disabled]` (`RowFrames.lua:171-172`), `common-icon-undo` (`RowFrames.lua:242-243`).
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `build.KeyButton`, `build.Select`, `build.Card` (`RowFrames.lua:103-179,458-498`)
- **Flags:** none

### LIBO-025 Text rows (Header, SubHeading, Note)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:183-205`; mixin `RowMixins.lua:157-162`
- **Clients:** Retail, Classic
- **Shape:** pooled frames with one font string `Text` (GameFontHighlightLarge / GameFontHighlight / GameFontDisable); state: none besides the text.
- **Default:** hidden (`RowFrames.lua:64-68`)
- **Lifetime:** session (pooled, LIBO-004)
- **Writers:** `TextRowMixin:Init` (`RowMixins.lua:160-162`)
- **Readers:** none (display)
- **Flags:** none

### LIBO-026 Option row (frame and per-row state)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:217-277`; mixin `RowMixins.lua:165-699`
- **Clients:** Retail, Classic
- **Shape:** frame with Hover, Label (max 2 lines), ReloadIcon, ChangedBar (2 px gold line), Reset (undo arrow), Toggle (check box), Range (`MinimalSliderWithSteppersTemplate`, 250 wide), Select (dropdown with arrows, LIBO-024), Execute (200 x 22 button), Go (29 x 28 "»" button for a select's execute With), Input (`InputBoxTemplate`, 240 wide), Key1/Key2 (key buttons) (`RowFrames.lua:217-277`). Per-row fields:
  ```
  {
    Element, Window, Option, With,       -- RowMixins.lua:548-560
    Geometry,                            -- RowGeometry(option.Indent); :561-562
    Choices = { [2i-1]=value, [2i]=text, Count },  -- select menu choices kept flat; :254,382-390
    SelectShown,                         -- value the dropdown shows; :455,478-482
    Repaired: bool, RepairedFrom,        -- select repair guard; :416-417
    InputKept: bool, InputStart: string, -- input focus bookkeeping; :293-309,547
    Capturing: 1|2|nil,                  -- key slot waiting for a key; :637-659
    Updating: true|nil,                  -- slider set from code; :344-359
  }
  ```
- **Default:** fields reset in `Init` (`RowMixins.lua:541-547`)
- **Lifetime:** session (pooled)
- **Writers:** `OptionRowMixin:OnLoad/Init/Refresh/StartKeyCapture/EndKeyCapture/OnKeyCaptured` (`RowMixins.lua:253-672`)
- **Readers:** same; `WindowPage.lua:247-254,374-379`; `WindowHelp.lua:290-300`
- **Flags:** none
- **Notes:** Option types: toggle, range, select, execute, input, key (`RowMixins.lua:426-536`); KAF maps AceConfig `keybinding` to `key` (`Options/Window/Source.lua:97`). A With is drawn only on a toggle (any type: range slider 214 wide or execute button) or on a select (execute only, as the » button) and never when hidden (`RowMixins.lua:552-560`). Disabled controls still fire hover (`RowMixins.lua:171-173`). Input saves on Enter or focus loss, Escape restores (`RowMixins.lua:224-235,291-309`). Key capture: the next key (with ALT-/CTRL-/SHIFT- prefix), mouse button 3-5 or wheel; Escape clears the binding (`RowMixins.lua:662-672`); not in combat (`RowMixins.lua:640,665`; buttons greyed `RowMixins.lua:519,531`). Undo arrow shows only while changed and under the mouse (`RowMixins.lua:618,677,697`).

### LIBO-027 Sub row (family heading with All / None)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:281-291`; mixin `RowMixins.lua:702-727`
- **Clients:** Retail, Classic
- **Shape:** frame with Text, All and None buttons (70 x 20); fields `Element`, `Window`.
- **Default:** hidden
- **Lifetime:** session (pooled)
- **Writers:** `SubRowMixin:Init` (`RowMixins.lua:720-727`)
- **Readers:** All/None click (`RowMixins.lua:706-717`)
- **Flags:** none
- **Notes:** All / None set every non-disabled member to true / false; disabled members are skipped (`RowMixins.lua:709`).

### LIBO-028 Grid rows (GridHeaderRow, GridRow)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:295-309`; mixins `RowMixins.lua:730-798`
- **Clients:** Retail, Classic
- **Shape:** header: 5 column titles (`Columns[1..5]`, 72 wide from x=200); row: Hover, Label (180 wide), `Cells[1..5]` check boxes; fields `Element`, `Window`.
- **Default:** hidden
- **Lifetime:** session (pooled)
- **Writers:** `GridHeaderRowMixin:OnLoad/Init`, `GridRowMixin:OnLoad/Init/Refresh` (`RowMixins.lua:735-786`)
- **Readers:** same
- **Flags:** none
- **Notes:** Hard limit of 5 columns (`RowMixins.lua:730`): a 6th column/cell is silently not drawn.

### LIBO-029 Table rows (TableHeaderRow, TableRow, TableTitle, TableCell)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:317-380`; mixins `RowMixins.lua:800-1213`
- **Clients:** Retail, Classic
- **Shape:** header: Line, ColumnHover band, `Titles[i]` buttons (Text, Arrow); fields `Element`, `Window`, `Xs` (column starts + end), `Widths`. Row: Hover, ColumnHover, `Slots[i] = { Hit, Icon, Text, Sub, Tag, TagBorder[1..4], Check, Button, Dressed }`; fields `Element`, `Window`, `Xs`, `Widths`, `HoverColumn`; an OnUpdate script while the mouse is on the row (`RowMixins.lua:1204`).
- **Default:** hidden; titles/slots made on first need (`RowMixins.lua:860-869,959-981`)
- **Lifetime:** session (pooled)
- **Writers:** `TableHeaderRowMixin:Init/LightColumn`, `TableRowMixin:Init/Refresh/OnEnter/OnLeave` (`RowMixins.lua:892-1213`)
- **Readers:** same; `LightColumn` walks page frames (`RowMixins.lua:841-850`)
- **Flags:** none
- **Notes:** The library never sorts: a title click calls `OnSort(index)` then re-reads the section (`RowMixins.lua:926-931`). Columns stretch proportionally to fill a wider page, never shrink (`RowMixins.lua:808-819`). Used by KAF's Data Manager character table (`Features/DataManager/Options.lua:171`); its sort state lives in that feature, not here.

### LIBO-030 Tab list row (TabRow)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:384-411`; mixin `RowMixins.lua:1217-1272`
- **Clients:** Retail, Classic
- **Shape:** frame with Hover, Position, Label, Source, ShowCheck (at x=34), Up and Down arrow buttons; fields `Element`, `Window`.
- **Default:** hidden
- **Lifetime:** session (pooled)
- **Writers:** `TabRowMixin:Init/Refresh` (`RowMixins.lua:1241-1261`)
- **Readers:** clicks (`RowMixins.lua:1221-1233`)
- **Flags:** none
- **Notes:** Up/Down call the item's `MoveUp`/`MoveDown` and re-read the section (`RowMixins.lua:1226-1233`); KAF's are slot swaps on its tab order settings (`Options/Window/Source.lua:415-416`).

### LIBO-031 SearchHeadingRow and LinkRow
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:417-444`; mixins `RowMixins.lua:1275-1307`
- **Clients:** Retail, Classic
- **Shape:** SearchHeadingRow: button with MouseoverOverlay and Title (section name in results; click opens the section). LinkRow: button with Text, Detail, highlight; click runs `element.OnClick`. Field `Element`.
- **Default:** hidden
- **Lifetime:** session (pooled)
- **Writers:** `Init` (`RowMixins.lua:1278-1281,1299-1303`)
- **Readers:** OnClick (`RowMixins.lua:1283-1285,1305-1307`)
- **Flags:** none
- **Notes:** KAF's links open sections via `window.Controller:Open` (`Options/Window/Window.lua:55-61`).

### LIBO-032 Card rows (CardRow, Card)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/RowFrames.lua:451-504`; mixins `RowMixins.lua:1309-1450`
- **Clients:** Retail, Classic
- **Shape:** CardRow: `Cards[i]` card frames (3 made in OnLoad, more on need, `RowMixins.lua:1374-1390`), field `Element`. Card: Fill, PictureArea (86 high), Hover, Picture, Icon (48), Name, Line, PictureLine, Edges[1..4], NewFeature (`NewFeatureLabelTemplate`, scale 0.8); field `Card`.
- **Default:** hidden
- **Lifetime:** session (pooled)
- **Writers:** `CardRowMixin:Init`, `CardMixin:Init/SetHovered` (`RowMixins.lua:1384-1438`)
- **Readers:** `CardMixin:OnClick` (`RowMixins.lua:1448-1450`)
- **Flags:** none
- **Notes:** KAF's Overview shows one Cards element per group (`Options/Window/Window.lua:98-103`); the picture is cropped object-fit-cover style with optional `Part` (`RowMixins.lua:1346-1356`).

### LIBO-033 placement (row control column)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/RowMixins.lua:93-99,128`
- **Clients:** Retail, Classic
- **Shape:** `controlColumn = 330`, `selectIn = 18.5`, `inputIn = 6`; `placement = { Toggle/Range/Execute/Key/Sub/TabArrows = {"RIGHT", -330}, Select = {"RIGHT", -311.5}, Input = {"RIGHT", -324}, NameRight = {"RIGHT", -342}, NameLeft = 16, Indent = 20 }`; `placedControls` maps place → row control key.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `lib.Internal.RowGeometry` (`RowMixins.lua:102-113`)
- **Flags:** none

### LIBO-034 geometries (RowGeometry cache)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/RowMixins.lua:100-113`
- **Clients:** Retail, Classic
- **Shape:** `{ [indent: number] = { NameLeft = {"LEFT", 16 + indent*20}, <placement entries> } }`
- **Default:** `{}`
- **Lifetime:** session (memo)
- **Writers:** `lib.Internal.RowGeometry` (`RowMixins.lua:105-111`)
- **Readers:** `OptionRowMixin:Init` (`RowMixins.lua:561`), `SubRowMixin:Init` (`RowMixins.lua:723`), `TabRowMixin:Init` (`RowMixins.lua:1247`)
- **Flags:** none

### LIBO-035 mouseButtons and ignoredKeys (key capture)
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/RowMixins.lua:182,661`
- **Clients:** Retail, Classic
- **Shape:** `mouseButtons = { MiddleButton="BUTTON3", Button4="BUTTON4", Button5="BUTTON5" }`; `ignoredKeys = { LSHIFT, RSHIFT, LCTRL, RCTRL, LALT, RALT, UNKNOWN = true }`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** key button scripts (`RowMixins.lua:314-316`), `OnKeyCaptured` (`RowMixins.lua:663`)
- **Flags:** none

### LIBO-036 optionTypes
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/RowMixins.lua:426-536`
- **Clients:** Retail, Classic
- **Shape:** `{ toggle|range|select|execute|input|key = { Place = <placement key>, Init = fn(row, option, window), Refresh = fn(row, option, disabled, strings) } }`
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `OptionRowMixin:Init/Refresh/OnEnter` (`RowMixins.lua:572,607,689`)
- **Flags:** none
- **Notes:** A type not listed draws no control (the row still shows its label).

### LIBO-037 Option value flow (library ↔ addon option objects)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Options/RowMixins.lua:43-50` (interface), call sites below
- **Clients:** Retail, Classic
- **Shape:** the library stores no option values. It calls the addon's option objects:
  - read: `Get` (`RowMixins.lua:263,298,336,403,433,504,525,762,782,968,1155,1223,1258`), `IsChanged` (`RowMixins.lua:189`; `WindowHelp.lua:242,309`), `IsDisabled`, `IsHidden`, `GetLabel`, `GetDescription`, `GetDefault`/`FormatValue` (`WindowHelp.lua:231-245`), `GetNeedsReload`, `GetValues`, `GetRange`, `Format`, `GetButtonText`, `GetParent`, `Indent`, `Id`.
  - write: `Set` from toggle (`RowMixins.lua:263`), slider (`:270`), execute/Go/table button (`:243` via RunExecute), input Enter / focus loss (`:229,292`), dropdown radio (`:462`), select repair (`:418`, M05), key capture `Slots[n]:Set(combo)` (`:670`), All/None (`:710`), grid cell (`:762`), table check (`:968`), tab Show (`:1223`), profile rows (`Kinds.lua:261-279`); `Reset` from the undo arrow (`RowMixins.lua:257-258`); config `ResetSection(id)` on Defaults → Yes (`WindowPage.lua:423-426`); `ChangedCount(id)` for the header count (`WindowPage.lua:300`); `OnSort`, `MoveUp`, `MoveDown`, element `OnClick`.
  - Questions: `option.Confirm(value)` is asked in the window's footer before Set (`RowMixins.lua:246-250,466`; `WindowPage.lua:385-394`).
- **Default:** none
- **Lifetime:** n/a
- **Writers:** the library calls above; KAF's adapter `Option:Set` writes through the AceConfig node's `set`/`func` (`Options/Window/Source.lua:191-199`), `Option:Reset` (`Options/Window/Source.lua:285-288`), `source.NewKeyOption` (`Options/Window/Source.lua:291-292`)
- **Readers:** KAF adapter `Option:Get` (`Options/Window/Source.lua:184-187`), `Option:IsChanged` (`Options/Window/Source.lua:280-283`); `Model.ResetSection` / `Model.ChangedCount` passed as config (`Options/Window/Window.lua:130-131`)
- **Flags:** none
- **Notes:** After every write the window calls `OnOptionChanged`, which re-reads the section and rebuilds the page only when its signature changed (`WindowPage.lua:325-346`). KAF's Set skips a value equal to the current one (`Options/Window/Source.lua:197`).

### LIBO-038 Dropdown tooltip suppression
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Options/RowMixins.lua:184-186,331`
- **Clients:** Retail, Classic
- **Shape:** `self.Select.Dropdown.ShouldShowTooltip = NoTooltip` (returns false) on each option row's `WowStyle2DropdownTemplate` dropdown.
- **Default:** set at row OnLoad
- **Lifetime:** session
- **Writers:** `OptionRowMixin:OnLoad` (`RowMixins.lua:331`)
- **Readers:** Blizzard's `DropdownSelectionTextMixin` (per the comment, `RowMixins.lua:328-330`)
- **Flags:** none
- **Notes:** Prevents GameTooltip being shown/hidden from addon rows (taint path of KAF issue #300 per the comment). The field is set on an addon-created frame that uses a Blizzard template.

### LIBO-039 Grid, table and card layout constants
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/RowMixins.lua:730,804,997-1002,1319-1327`
- **Clients:** Retail, Classic
- **Shape:** grid `gridLeft=200, gridColumn=72, gridColumns=5`; table `tableLeft=16`, `tagEdges`; cards `lib.Internal.CardColumns=3`, `cardGap=12, cardBorder=1, cardTextInset=10, nameTop=8, lineGap=3, cardBottom=10, newGap=6, cardLeast=170`, `borderHoverColor={1,0.82,0,0.6}`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** grid/table/card mixins (`RowMixins.lua:737-797,808-819,1004-1018,1330-1438`), `Kinds.lua:196` (CardColumns); addon test `Tests/Options.lua:176` (CardColumns)
- **Flags:** none

### LIBO-040 headerOf
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/RowMixins.lua:823`
- **Clients:** Retail, Classic
- **Shape:** weak-keyed `{ [columns table] = TableHeaderRow frame }`
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `TableHeaderRowMixin:Init` (`RowMixins.lua:907`)
- **Readers:** `LightColumn` (`RowMixins.lua:842-843`)
- **Flags:** none

### LIBO-041 Search results (lib.Internal.Search)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/Search.lua:114-251`
- **Clients:** Retail, Classic
- **Shape:** no index is kept: every call flattens every section of every searched tab anew (`Libs/Krowi_Options/Search.lua:116,233-245`). Result:
  ```
  { { Tab = tab, Sections = { { Id, Name, Index, Score, Rows = { <copy of element> + { Tab, SectionId, Heading, HeadingAt } } } } } }
  ```
  Scoring: name hit 1,000,000 + matched words * 1000 + longest matched word length (`Libs/Krowi_Options/Search.lua:93-95`); text is upper-cased with icons, colour codes, link data and |K codes stripped (`Libs/Krowi_Options/Search.lua:34-37`); words split on space and comma (`Libs/Krowi_Options/Search.lua:231`).
- **Default:** `{}` for empty text (`Libs/Krowi_Options/Search.lua:229`)
- **Lifetime:** rebuilt on each keystroke (`WindowSearch.lua:36`), each search option toggle, and each option change while searching (`WindowPage.lua:332-334`)
- **Writers:** `lib.Internal.Search` (`Libs/Krowi_Options/Search.lua:227-251`)
- **Readers:** `WindowMixin:SearchElements` (`WindowSearch.lua:56-78`)
- **Flags:** none
- **Notes:** The "overview" section is never searched (only `Groups[].Sections`, `Libs/Krowi_Options/Search.lua:236-237`). A section that errors is skipped (`Libs/Krowi_Options/Search.lua:239-240`). Scope is the current tab unless SearchAll is on and there is more than one tab (`WindowSearch.lua:57`).

### LIBO-042 Navigation rows (NavButton, NavHeader, NavSpacer)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowFrame.lua:31-60`; mixins `WindowPage.lua:41-89`; list `WindowPage.lua:105-116`
- **Clients:** Retail, Classic
- **Shape:** list data: `{ {Kind="NavButton", Id="overview", Text=Overview, IsNew=false}, {Kind="NavSpacer"}, {Kind="NavHeader", Text=group.Name, Index=1..3}, {Kind="NavButton", Id, Text, IsNew}, ... }`. NavButton fields `Element`, `Window`, `Selected`, `Over`; NavFeature "NEW" label.
- **Default:** filled on every section show / search (`WindowPage.lua:152`, `WindowSearch.lua:94`)
- **Lifetime:** session
- **Writers:** `RefreshNav` (`WindowPage.lua:105-116`), `NavButtonMixin:Init/OnEnter/OnLeave` (`WindowPage.lua:44-77`)
- **Readers:** NavButton click → `ShowSection` (`WindowPage.lua:79-81`)
- **Flags:** none
- **Notes:** The New mark comes from config `IsNew` (KAF: section changed in a version newer than the one recorded in `Seen`, `Options/Window/Window.lua:33-38`). Header art cycles `Options_CategoryHeader_1..3` (`WindowPage.lua:88,110`).

### LIBO-043 navKinds and helpKinds
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/WindowLayout.lua:49-57`; `Libs/Krowi_Options/WindowHelp.lua:75-86`
- **Clients:** Retail, Classic
- **Shape:** `navKinds = { NavHeader={Build,Height=30}, NavButton={Height=20}, NavSpacer={Height=18} }`, `navLeftPad = 50`; `helpKinds = { HelpText = {Height = measured + Gap or 6}, HelpPicture = {Height = DrawHeight + 10} }`, help inner width `HelpWidth - 52` = 328.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `InitList` (`WindowLayout.lua:129`, `WindowHelp.lua:90`)
- **Flags:** none

### LIBO-044 Help pane blocks (HelpText, HelpPicture)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowFrame.lua:64-82`; mixins `WindowHelp.lua:37-66`; data `WindowHelp.lua:131-183,248-276`
- **Clients:** Retail, Classic
- **Shape:** list data `{ Kind="HelpText", Text, Font, Gap }` / `{ Kind="HelpPicture", Picture, DrawWidth, DrawHeight, TexCoords, Width, Height }`; picture row shows the magnifier cursor and opens the lightbox on click.
- **Default:** filled when a section, search or hovered option is shown
- **Lifetime:** session
- **Writers:** `FillHelp` (`WindowHelp.lua:131-133`) from `ShowSectionHelp` (`WindowHelp.lua:142-168`), `ShowSearchHelp` (`WindowHelp.lua:171-183`), `OnRowEnter` (`WindowHelp.lua:267-275`)
- **Readers:** display; `HelpPictureMixin:OnClick` (`WindowHelp.lua:56-58`)
- **Flags:** none
- **Notes:** Help comes from config `GetHelp(id)` = `{ Title, Blocks, ShowMe, CanShowMe, ShowMeSecure, ShowMeNote }`; KAF's are `addon.Options.Window.Help[id]` (`Options/Window/Window.lua:129`). Blocks: `{Heading}`, `{Text}`, `{Term, Text}`, `{Picture, Width, Height, TexCoords}` (`WindowHelp.lua:152-165`). A section without help shows only its title.

### LIBO-045 Help pane / hover state
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowHelp.lua:8-11,89-94,142-318`
- **Clients:** Retail, Classic
- **Shape:** window fields: `Help` (current section help table or nil), `HoverOption`, `HoverRow`, `HoverRowOption`, `HoverControlX`, `HoverChanged`, `TooltipShown` (Krowi_Tooltip while shown), `HelpBar` (scroll bar behaviour), Collapse button label text (kicker).
- **Default:** nil; reset on tab switch (`Libs/Krowi_Options/WindowMixin.lua:145`)
- **Lifetime:** session
- **Writers:** `ShowSectionHelp`, `ShowSearchHelp`, `OnRowEnter`, `OnRowLeave`, `HideTooltip`, `RefreshHover` (`WindowHelp.lua:142-318`), `LoadHelp` (`WindowHelp.lua:90`)
- **Readers:** `UpdateShowMe` (`WindowHelp.lua:198-228`), `RefreshHover` (`WindowHelp.lua:306-312`)
- **Flags:** none
- **Notes:** Hover help lists the description, "Default: X", "Requires a reload" and the undo line (`WindowHelp.lua:231-245`). In the collapsed pane the same text goes to `Krowi_Tooltip` anchored above the row (`WindowHelp.lua:254-265`).

### LIBO-046 Show me state (SecureHelp)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowHelp.lua:101-110,185-228`
- **Clients:** Retail, Classic
- **Shape:** `window.SecureHelp`: the help table whose `ShowMeSecure(button, close)` currently has a secure button laid over Show me, or nil.
- **Default:** nil
- **Lifetime:** session; released on hide, tab switch, section change, hover, collapse (`Libs/Krowi_Options/WindowMixin.lua:142,208`, `WindowHelp.lua:191-202`)
- **Writers:** `UpdateShowMe` (`WindowHelp.lua:209`), `ReleaseShowMe` (`WindowHelp.lua:191-196`)
- **Readers:** `UpdateShowMe`, `ReleaseShowMe`
- **Flags:** none
- **Notes:** Show me hides the window then calls `help.ShowMe()`; returning false (or erroring) shows the window again; not in combat (`WindowHelp.lua:104-110`). KAF sets `CanShowMe` (`Options/Window/Help/ShowMe.lua:267`, `Features.lua:304`), `ShowMeSecure` and `ShowMeNote` for the maps section (`Options/Window/Help/ShowMe.lua:422,487`). `UpdateShowMe` also reruns on drag, resize, scale/resolution change and size change (`WindowLayout.lua:161,364,374`; `Libs/Krowi_Options/WindowMixin.lua:215`).

### LIBO-047 Lightbox
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowFrame.lua:169-175`; `WindowHelp.lua:96-99,119-129`
- **Clients:** Retail, Classic
- **Shape:** button child of the window, strata FULLSCREEN, all of UIParent, Scrim (black 0.75) and Picture; shows a help picture at its own size, scaled to fit the screen minus 80.
- **Default:** hidden (`WindowFrame.lua:171`)
- **Lifetime:** session
- **Writers:** `ShowPicture` (`WindowHelp.lua:119-129`); click hides it (`WindowHelp.lua:99`)
- **Readers:** KAF's OnCreated registers it for Escape (`Options/Window/Window.lua:134`); `Tests/Escape.lua:264`
- **Flags:** none
- **Notes:** Public surface (`frame.Lightbox`, `Krowi_Options.lua:98-100`).

### LIBO-048 Blizzard templates, mixins and API the window uses
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Options/WindowFrame.lua:107,140,150-151,87`; `RowFrames.lua:159,173,176,250,255,266,492`; `Libs/Krowi_Options/WindowMixin.lua:93,102,195,203`; `WindowPage.lua:100`; `WindowLayout.lua:74`; `WindowHelp.lua:61,65,255`
- **Clients:** Retail, Classic
- **Shape:** inherited templates: `SettingsFrameTemplate` (window), `SearchBoxTemplate`, `WowScrollBoxList`, `MinimalScrollBar`, `UIPanelButtonNoTooltipTemplate`, `MinimalTabTemplate` (tab buttons), `MinimalSliderWithSteppersTemplate`, `WowStyle2DropdownTemplate`, `InputBoxTemplate`, `NewFeatureLabelTemplate`; mixins mixed into addon frames: `WowStyle2IconButtonMixin`, `DropdownWithSteppersMixin` (`RowFrames.lua:159,176`); API: `CreateScrollBoxListLinearView`, `ScrollUtil`, `CreateDataProvider`, `C_Texture.GetAtlasInfo("Options_InnerFrame")` (stored only as slice tex coords, LIBO-052), `PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN/CLOSE/TAB)`, `ReloadUI()` (Reload now button, out of combat only, `WindowPage.lua:100`), `SetCursor/ResetCursor`, `GetBindingText`, `InCombatLockdown`, `Krowi_Tooltip` (Krowi_Util's tooltip, never GameTooltip).
- **Default:** none
- **Lifetime:** n/a
- **Writers:** none
- **Readers:** none
- **Flags:** none
- **Notes:** No `hooksecurefunc` in the library; `HookScript` is used only on its own child frames (`RowMixins.lua:177-178,302-303,314,765-766,976-977,1236-1237`, `WindowSearch.lua:36-37`). No hook into Blizzard's `SettingsPanel`, no slash command, no key binding, no addon compartment, no LDB object: not found in this slice.

### LIBO-049 shownEvents (window event registrations)
- **Category:** EXTERNAL
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:192-228`
- **Clients:** Retail, Classic
- **Shape:** while the window is shown: `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED` (refresh rows, end key capture at combat start; key buttons, Reload now and Show me grey out), `UI_SCALE_CHANGED`, `DISPLAY_SIZE_CHANGED` (re-apply width/scale, re-lay secure Show me).
- **Default:** unregistered until OnShow
- **Lifetime:** registered OnShow (`Libs/Krowi_Options/WindowMixin.lua:196`), unregistered OnHide (`Libs/Krowi_Options/WindowMixin.lua:204`)
- **Writers:** `OnShow`/`OnHide`
- **Readers:** `OnEvent` (`Libs/Krowi_Options/WindowMixin.lua:212-224`)
- **Flags:** none

### LIBO-050 window.CombatStarting
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:220-228`
- **Clients:** Retail, Classic
- **Shape:** boolean, true only during the refresh triggered by `PLAYER_REGEN_DISABLED` (lockdown not yet active then).
- **Default:** nil
- **Lifetime:** set and cleared inside one `OnEvent` call
- **Writers:** `OnEvent` (`Libs/Krowi_Options/WindowMixin.lua:220,223`)
- **Readers:** `InCombat` (`Libs/Krowi_Options/WindowMixin.lua:226-228`)
- **Flags:** none

### LIBO-051 Window layout constants
- **Category:** STATIC
- **Location:** `Libs/Krowi_Options/WindowLayout.lua:23-31,65-71,92,203-207`
- **Clients:** Retail, Classic
- **Shape:** `navWidth=199, stripWidth=30, gameWidth=920, dividerWidth=630, pageInsets={Left=1, Right=24, Pad=25}, bodyInsets={Left=18, Top=-76, Right=-18, Bottom=46}, navBarSpace=16, navBarX=2.5`; inner-frame atlas cuts `innerColumns`, `innerRows`, `innerSlices`, `innerRowAnchors`.
- **Default:** as above
- **Lifetime:** static
- **Writers:** file load
- **Readers:** `lib.Internal.WindowWidth`, `CreateInnerFrame`, `LayoutInnerFrame`, `NavEnd`, `PageWidth`, `Layout` (`WindowLayout.lua:35-342`)
- **Flags:** none
- **Notes:** Window width = 920 (or 1618 - 380 in wide view) + 380 pane or 30 strip (`WindowLayout.lua:35-39`).

### LIBO-052 InnerSlices
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowLayout.lua:73-117`
- **Clients:** Retail, Classic
- **Shape:** `{ ["<Key><Row>"] = texture }` for Key in Left, Nav, Divider, Page, HelpDivider, Help, Right and Row in Top, Middle, Bottom (21 textures cut from atlas `Options_InnerFrame`).
- **Default:** nil when the atlas is missing (`WindowLayout.lua:75`)
- **Lifetime:** session
- **Writers:** `CreateInnerFrame` (`WindowLayout.lua:78-88`), `LayoutInnerFrame` (`WindowLayout.lua:94-117`)
- **Readers:** same
- **Flags:** none

### LIBO-053 window.Measure
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowLayout.lua:125-127,194-199`
- **Clients:** Retail, Classic
- **Shape:** hidden font string `window.Measure` used to measure wrapped text height.
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `MeasureText` (`WindowLayout.lua:194-199`)
- **Readers:** `Kinds.lua:75` (Note height), `RowMixins.lua:1364-1365` (card height), `WindowHelp.lua:83` (help text height)
- **Flags:** none

### LIBO-054 Window layout state (PaneCollapsed, WideView, NavScrollShown, Filling, LayoutPending)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowLayout.lua:8-11,130,215-234,344-361`; `Libs/Krowi_Options/WindowMixin.lua:67,71`
- **Clients:** Retail, Classic
- **Shape:** window fields: `PaneCollapsed: bool`, `WideView: bool`, `NavScrollShown: bool` (navigation scroll bar shows, shifts the divider by 16), `Filling: true?` (a section or search fill in progress), `LayoutPending: true?` (layout deferred to end of fill).
- **Default:** `PaneCollapsed`/`WideView` from the shared block (`Libs/Krowi_Options/WindowMixin.lua:67,71`); `NavScrollShown` from the bar at load (`WindowLayout.lua:130`)
- **Lifetime:** session (the first two mirrored to saved, LIBO-013, LIBO-016)
- **Writers:** `Init`, `SetPaneCollapsed`, `SetWideView`, `OnNavScrollBarShown`, `EndFill`, `ShowSection` (`WindowPage.lua:151`), `OnSearch` (`WindowSearch.lua:93`)
- **Readers:** `ApplyWidth`, `NavEnd`, `PageWidth`, `Layout` (`WindowLayout.lua:168-342`), `UpdateShowMe` (`WindowHelp.lua:200`), `OnRowEnter`/`OnRowLeave` (`WindowHelp.lua:254,280`)
- **Flags:** DUPLICATE (`PaneCollapsed` of LIBO-013; `WideView` of LIBO-016; both also in LIBO-018)

### LIBO-055 Open tab and tab buttons (Tab, Config, Strings, Saved, AppliedStrings, TabButtons)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:53,88-155`
- **Clients:** Retail, Classic
- **Shape:** window fields: `Tab` (open tab object), `Config` (its config), `Strings` (LIBO-021), `Saved` (the tab's saved table), `AppliedStrings`; `TabButtons[i]` (`MinimalTabTemplate` buttons, 37 high, text = TabName, each with `.Tab`).
- **Default:** nil / `{}` (`Libs/Krowi_Options/WindowMixin.lua:53`)
- **Lifetime:** session; which tab is open is not persisted
- **Writers:** `ShowTab` (`Libs/Krowi_Options/WindowMixin.lua:138-155`), `RefreshTabs` (`Libs/Krowi_Options/WindowMixin.lua:88-122`)
- **Readers:** throughout the window mixins (`WindowPage.lua:106,138,155`, `WindowSearch.lua:60`, `WindowHelp.lua:144,269`); `tab:IsShown` (`Krowi_Options.lua:190`)
- **Flags:** none
- **Notes:** A second open of the window shows the tab it was last on in the session (`Libs/Krowi_Options/WindowMixin.lua:231-233` for `window:Open`), but `tab:Open` always switches to the calling addon's tab (`Krowi_Options.lua:173-176`). Clicking the open tab does nothing (`Libs/Krowi_Options/WindowMixin.lua:101`).

### LIBO-056 window.SectionId (open section)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowPage.lua:136-159`
- **Clients:** Retail, Classic
- **Shape:** section id string, `"overview"` or an id from `Groups[].Sections`.
- **Default:** nil; set on first `ShowTab` to the requested id, else `config.Landing()`, else `"overview"` (`Libs/Krowi_Options/WindowMixin.lua:154`)
- **Lifetime:** session (persisted separately as `LastSection`, LIBO-057)
- **Writers:** `ShowSection` (`WindowPage.lua:143`), reset on tab switch (`Libs/Krowi_Options/WindowMixin.lua:145`)
- **Readers:** `FillPage`, `ReloadSection`, `RefreshFooter`, `OnDefaultsClick`, `AskConfirm`, `ConfirmingHere` (`WindowPage.lua`), `RefreshNav` via NavButton Init (`WindowPage.lua:54`), `ShowSectionHelp` (`WindowHelp.lua:144-149`), `OnShow` (`Libs/Krowi_Options/WindowMixin.lua:199`)
- **Flags:** DUPLICATE (of `saved.LastSection`, LIBO-057, written together)
- **Notes:** A section whose elements error does not open while another is open (`WindowPage.lua:139-142`). `config.OnSectionShown(id)` runs on every show (`WindowPage.lua:147`); KAF records `Seen[id] = addon.Metadata.Version` there (`Options/Window/Window.lua:121-123`). ShowSection also empties the search box (`WindowPage.lua:146`).

### LIBO-057 saved.LastSection
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowPage.lua:155` (contract `Krowi_Options.lua:72`)
- **Clients:** Retail, Classic
- **Shape:** section id string, e.g. `"maps"`.
- **Default:** nil
- **Lifetime:** saved (`KrowiAF_SavedData.OptionsWindow.LastSection`, account-wide; per addon, not shared)
- **Writers:** `ShowSection` when the page filled (`WindowPage.lua:154-155`)
- **Readers:** not read by the library; KAF `window.Landing` (`Options/Window/Window.lua:48-53`) opens it unless any section is New (then Overview) or the id no longer exists; addon tests `Tests/Options.lua:1101,1207,1242,1295`
- **Flags:** DUPLICATE (of `window.SectionId`, LIBO-056)
- **Notes:** "overview" is saved too when shown.

### LIBO-058 window.Elements and window.Signature
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowPage.lua:161-227`
- **Clients:** Retail, Classic
- **Shape:** `Elements`: the flattened rows on the page (section or search results); `Signature`: one string, a line per row `Kind:<id|label + "+withId"|key|text>[drawn parts]` (`WindowPage.lua:185-196`).
- **Default:** `{}` / `""` when the page could not be read (`WindowPage.lua:222-223`)
- **Lifetime:** rebuilt on `FillPage` (`WindowPage.lua:215-227`)
- **Writers:** `FillPage`
- **Readers:** `OnOptionChanged` (`WindowPage.lua:338`), `ScrollToOption` (`WindowPage.lua:364`)
- **Flags:** UNCLEAR (Hypothesis: `ScrollToOption` and option `Id` matching serve a future "open at option" entry point; no shipped caller reaches it)
- **Notes:** A change that keeps the same signature only refreshes rows, so a slider drag is not interrupted (`WindowPage.lua:320-346`). `ScrollToOption` is reachable only through `ShowTab(tab, sectionId, optionId)`, which no shipped caller passes an optionId to (`Krowi_Options.lua:175`, `WindowSearch.lua:65`; no `ShowTab` call in the addon tree): UNCLEAR whether used.

### LIBO-059 window.ReloadPending (reload bar)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowPage.lua:308-313,326,424`; `RowMixins.lua:216`
- **Clients:** Retail, Classic
- **Shape:** boolean; true shows the gold bar "Some changes take effect after a reload." with "Reload now" (`WindowPage.lua:308-313`).
- **Default:** nil
- **Lifetime:** session; set to true only, never cleared in shipped code (only the library's own tests reset it)
- **Writers:** `OnOptionChanged` (`WindowPage.lua:326`), `ResetSection` (`WindowPage.lua:424`), `ChangedQuietly` (`RowMixins.lua:216`)
- **Readers:** `RefreshFooter` (`WindowPage.lua:308`), `UpdateSearchAll` (`Libs/Krowi_Options/WindowMixin.lua:134`)
- **Flags:** none
- **Notes:** Lights on any change to an option whose `GetNeedsReload()` is true, even when the player sets it straight back; stays lit across tabs, sections and window close/open until the UI reloads. For profile rows of the Options set every action lights it (`Options/Profiles.lua:21`).

### LIBO-060 window.Confirming (in-window question)
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowPage.lua:381-419`
- **Clients:** Retail, Classic
- **Shape:** `{ Search = true, Text, OnYes }` or `{ SectionId, Text, OnYes }`; the Defaults button turns into Yes with a No button and the question text.
- **Default:** nil
- **Lifetime:** session; cleared on section show, new search, hide, tab switch, No, Yes (`WindowPage.lua:145,287,405,411`; `WindowSearch.lua:90`; `Libs/Krowi_Options/WindowMixin.lua:145,206`)
- **Writers:** `AskConfirm` (`WindowPage.lua:385-394`), `CancelConfirm`, `OnDefaultsClick`, `RefreshFooter`
- **Readers:** `ConfirmingHere` (`WindowPage.lua:396-401`), `RefreshFooter`, `OnDefaultsClick`
- **Flags:** none
- **Notes:** Used for Defaults ("Set every option of {section} back to its default?"), any option with `Confirm` (KAF's AceConfig `confirm` nodes, `Options/Window/Source.lua:115-119,142`), and the profile Copy/Delete/Reset rows. Not a StaticPopup by design (`WindowPage.lua:381-384`).

### LIBO-061 Page header and footer (Defaults, changed count)
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowPage.lua:127-131,284-314`
- **Clients:** Retail, Classic
- **Shape:** PageTitle (section name or "Search results"), ChangedText ("{count} changed" from `config.ChangedCount`), DefaultsButton (96 wide min; disabled at count 0; hidden on Overview and search results), CancelButton (No), reload bar (ReloadBackground, ReloadText, ReloadButton).
- **Default:** none
- **Lifetime:** rebuilt on every fill and refresh
- **Writers:** `RefreshFooter`, `ShowSection` (`WindowPage.lua:148-149`), `OnSearch` (`WindowSearch.lua:91`), `FitReloadText` (`WindowPage.lua:273-282`)
- **Readers:** display
- **Flags:** none

### LIBO-062 Search box text
- **Category:** UI
- **Location:** `Libs/Krowi_Options/WindowSearch.lua:36-37,83-98`; `WindowFrame.lua:140-143`
- **Clients:** Retail, Classic
- **Shape:** the SearchBox text (max 60 letters), trimmed before searching.
- **Default:** `""`
- **Lifetime:** session; emptied when the window hides (`WindowSearch.lua:37`) and when a section is shown (`WindowPage.lua:146`); not persisted
- **Writers:** player typing; `SetText("")` above
- **Readers:** `OnTextChanged` → `OnSearch` (`WindowSearch.lua:36`), `ReloadSection` (`WindowPage.lua:233`), `OnOptionChanged` (`WindowPage.lua:333`), search option clicks (`WindowSearch.lua:42,48`)
- **Flags:** none

### LIBO-063 window.Searching
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowSearch.lua:83-98`
- **Clients:** Retail, Classic
- **Shape:** true while the page shows search results.
- **Default:** nil
- **Lifetime:** session; cleared by `ShowSection` (`WindowPage.lua:144`) and tab switch (`Libs/Krowi_Options/WindowMixin.lua:145`)
- **Writers:** `OnSearch` (`WindowSearch.lua:89`)
- **Readers:** `WindowPage.lua:130,232,300,327,332,386,399`, `WindowHelp.lua:285`, `WindowPage.lua:54` (nav selection), `WindowSearch.lua:36,42,48,86`
- **Flags:** none

### LIBO-064 window.SearchEveryTab and window.BroadSearch
- **Category:** RUNTIME
- **Location:** `Libs/Krowi_Options/WindowSearch.lua:38-49`; `Libs/Krowi_Options/WindowMixin.lua:78-81`
- **Clients:** Retail, Classic
- **Shape:** booleans mirroring the two search check boxes.
- **Default:** from the shared block, false when absent (`Libs/Krowi_Options/WindowMixin.lua:78,80`)
- **Lifetime:** session
- **Writers:** `Init` (`Libs/Krowi_Options/WindowMixin.lua:78,80`), check box OnClick (`WindowSearch.lua:40,46`)
- **Readers:** `SearchElements` (`WindowSearch.lua:57-59`)
- **Flags:** DUPLICATE (of `saved.Window.SearchAll` / `SearchBroad`, LIBO-014, LIBO-015, and LIBO-018)

## Migrations

### LIBO-M01 Window block sanitised and rewritten on first window build
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:229-239,431-438`
- **Trigger:** first `GetFrame` in the session (first open of the window by any Krowi addon)
- **What it does:** `ReadWindow` copies only valid fields of `saved.Window`: `Point` only if `{anchor, anchor, number, number}`, `Size` only if `Size[2]` is a number (width coerced with `tonumber(...) or 0`), the four flags only if boolean, `Changed` only if a number; anything else (unknown keys, wrong types) is dropped. `WriteShared` then replaces `saved.Window` in every registered addon's table with a fresh copy of the chosen block (`Krowi_Options.lua:271-277,438`), deleting dropped keys from the saved data.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window` (and the equivalent table of every other loaded Krowi addon)
- **Runs:** once per session, at first window build

### LIBO-M02 Newest Window block wins across addons
- **Location:** `Libs/Krowi_Options/Krowi_Options.lua:258-268,378-381`
- **Trigger:** first need of the shared state; a tab registered after the window exists
- **What it does:** picks the `Window` block with the highest `Changed` among all tabs' tables (no `Changed` counts as 0; a tie keeps the first tab in name order) and uses it for the session; WriteShared (M01) copies it over the others. A tab registered after the window exists gets `saved.Window = copy of Shared()` overwriting its own (`Krowi_Options.lua:379-380`).
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window`
- **Runs:** once per session (plus once per late-registered tab)

### LIBO-M03 Height and position clamped on open
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:66`; `WindowLayout.lua:168-192`; `Libs/Krowi_Options/WindowMixin.lua:197`
- **Trigger:** window Init, every OnShow, UI scale / display size change
- **What it does:** height raised to at least 560 (`Libs/Krowi_Options/WindowMixin.lua:66`) and lowered to at most screen height / scale (`WindowLayout.lua:183-184`) on the frame only (Size is not rewritten). When `ApplyWidth(true)` changes the scale or width it re-anchors the window TOPLEFT to UIParent BOTTOMLEFT and saves that as `Point` (`WindowLayout.lua:174-180,191`), so simply opening the window on a different screen/scale can rewrite the saved Point.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.Point`, `.Changed`
- **Runs:** every show and on scale/resolution events while shown

### LIBO-M04 WideView missing means on
- **Location:** `Libs/Krowi_Options/WindowMixin.lua:71`
- **Trigger:** Init with a block that has no `WideView` (pre-2.2 data or never toggled)
- **What it does:** treats nil as true; nothing is written until the player toggles it.
- **Saved variable(s):** `KrowiAF_SavedData.OptionsWindow.Window.WideView` (read only)
- **Runs:** every window build

### LIBO-M05 Select value repaired while the row is drawn
- **Location:** `Libs/Krowi_Options/RowMixins.lua:392-421`
- **Trigger:** a select option whose saved value is not among its current choices, is not nil, is not its default, and has no Placeholder and no Confirm
- **What it does:** calls the addon's `option:Set(default)` (or the first choice when there is no default) while the page draws the row, once per stale value (`Repaired`/`RepairedFrom` guard); lights the reload bar when the option needs a reload (`RowMixins.lua:418`, `ChangedQuietly` `:215-217`). The player is not told.
- **Saved variable(s):** whatever store the addon's option writes (KAF: through the AceConfig setter, `Options/Window/Source.lua:191-199`, into `addon.Settings`)
- **Runs:** every draw/refresh of such a row

## Suggestion candidates

### LIBO-C01 Reload bar that never goes away
- **Current behaviour:** LIBO-059: once any reload-needing option changes, the reload bar stays for the rest of the session, even after the option is set back (`WindowPage.lua:326`; never cleared).
- **Proposed behaviour:** show the bar only while at least one reload-needing option differs from the value it had at login (or since the last reload).
- **Why more intuitive for the player:** a player who tries a setting and undoes it is not told to reload for nothing.
- **Impact on existing saved data:** none (session state).
- **Risk:** needs a per-option baseline; a player could miss a reload if the baseline is wrong for options with side effects at Set time (feature switches).

### LIBO-C02 Silent repair of a select's value
- **Current behaviour:** LIBO-M05: drawing a dropdown whose saved value is no longer a choice silently writes the default or first choice (`RowMixins.lua:402-421`).
- **Proposed behaviour:** show the dropdown empty or with a "no longer available" note until the player picks, or repair once at load through a settings migration.
- **Why more intuitive for the player:** settings do not change just because a page was opened.
- **Impact on existing saved data:** none; stale values would be handled by a migration instead.
- **Risk:** a player who relied on the auto-fix to clear a broken value would now see an empty dropdown.

### LIBO-C03 Window width saved but ignored
- **Current behaviour:** LIBO-012: resize is height-only, width follows the pane and wide view; `Size[1]` is saved and never read.
- **Proposed behaviour:** store only the height (or let the player resize width in the wide view and honour it).
- **Why more intuitive for the player:** a wide-screen player could size the window as they like.
- **Impact on existing saved data:** `Window.Size` would be read as height only; old width ignored.
- **Risk:** none for the height-only variant.

### LIBO-C04 "Search all tabs" is invisible with one addon
- **Current behaviour:** LIBO-014: the check box shows only with two or more Krowi addons; its saved value is shared across addons.
- **Proposed behaviour:** keep hidden with one addon (no change), but reset the scope to "this tab" when only one tab exists, so a value set with KEVU loaded does not surprise later.
- **Why more intuitive for the player:** scope matches what is visible.
- **Impact on existing saved data:** none.
- **Risk:** low.

## Files read
- `Libs/Krowi_Options/Kinds.lua` full
- `Libs/Krowi_Options/Krowi_Options.lua` full
- `Libs/Krowi_Options/Krowi_Options.toc` full
- `Libs/Krowi_Options/Krowi_Options.xml` full
- `Libs/Krowi_Options/RowFrames.lua` full
- `Libs/Krowi_Options/RowMixins.lua` full
- `Libs/Krowi_Options/Search.lua` full
- `Libs/Krowi_Options/WindowFrame.lua` full
- `Libs/Krowi_Options/WindowHelp.lua` full
- `Libs/Krowi_Options/WindowLayout.lua` full
- `Libs/Krowi_Options/WindowMixin.lua` full
- `Libs/Krowi_Options/WindowPage.lua` full
- `Libs/Krowi_Options/WindowSearch.lua` full
- Update to `19ea0037`: no file of the slice changed; re-checked the touched citations into `Options/Window/Window.lua` (full again), the diff of `Options/Window/Source.lua` (one line, `Options/Window/Source.lua:405`), `Features/DataManager/Transfer.lua:136-160`, `Tests/Options.lua:1288-1308`, `SavedVariables/SavedData.lua` and `SavedVariables/Owner.lua:96-138`
- Outside the slice, for writers/readers only: `Options/Window/Window.lua` full; `Options/Window/Stub.lua` full; `Options/Profiles.lua` full; `Options/Window/Source.lua:110-199` skimmed (adapter); `Options/Window/Help/ShowMe.lua:480-509`, `Options/Window/Help/Help.lua:68-92`, `Features/DataManager/Transfer.lua:147-153`, `Tests/Options.lua:1280-1319`, `Libs/Files.xml`, `Libs/Krowi_Util/LibMan.lua:10-85` skimmed: only the lines that touch the library.

## Notes
- Entries are numbered in the order of `LIBO.files.txt`, then line order; entries of a file whose objects are built in one file and driven in another sit under the builder file except where the brief's focus put them with the saved key.
- `Libs/Krowi_Options/Localization/*.lua` (11 locales + `Shared.lua`) loads at `Libs/Krowi_Options/Krowi_Options.xml:8` but is not in any list I was given: the phrase table `lib.L` is uninventoried here.
- KAF's saved table for the window is `KrowiAF_SavedData.OptionsWindow` = `{ Window, LastSection, Seen = { [sectionId] = version } }`, made on demand by `Saved()` (`Options/Window/Window.lua:15-19`) through the saved-data owner's `Table("OptionsWindow")`, which makes the key's table (and `KrowiAF_SavedData` itself) when absent (`SavedVariables/Owner.lua:107-122`); the owner declares `OptionsWindow` as `Options/Window/Window.lua`'s (`SavedVariables/SavedData.lua:35`). `Seen` is KAF's own (written `Options/Window/Window.lua:122`, read `Options/Window/Window.lua:36`).
- The Blizzard Settings > AddOns stub page that opens the window is KAF's (`Options/Window/Stub.lua:10-45`); other entry points: `/kaf [section]` (`Options/Window/Window.lua:146-149`), minimap icon (`Icon.lua:25`), filter menu (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:213`), feature links (`Features/EventReminders/Options.lua:781`, `Features/PopOut/Options.lua:74`, `Features/DataManager/DataManager.lua:18`).
- KAF post-hooks `SettingsPanel` OnShow/OnHide to refresh the window (`Options/Window/Help/ShowMe.lua:494-503`): a Blizzard hook outside this slice.
- `Tests/Options.lua:1293-1305` wipes and restores the whole `KrowiAF_SavedData.OptionsWindow` table (Window block included) after an in-game test run.