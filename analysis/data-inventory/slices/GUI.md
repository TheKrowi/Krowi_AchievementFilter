# Slice GUI

Scope: `Gui/AchievementCalendar`, `Gui/AchievementTooltip`, `Gui/Collections`, `Gui/Guide`, `Gui/MapVerifier`.

Load facts for the whole slice: `Gui/FilesModern.xml` (Retail) and `Gui/FilesClassic.xml` (Wrath/Cata/Mists) both include `AchievementTooltip\Files.xml` (`Gui/FilesModern.xml:10`, `Gui/FilesClassic.xml:10`), `Guide\Guide.xml` (`:14` / `:13`), `AchievementCalendar\Files.xml` (`:15` / `:14`) and `MapVerifier\MapVerifier.xml` (`:17` / `:16`). `Collections\Files.xml` is commented out in `Gui/FilesModern.xml:12` and absent from `Gui/FilesClassic.xml`, so **nothing under `Gui/Collections` loads on any client**. `Gui/Collections/AchievementFrame/AchievementFrame.lua` is also fully commented out (`Gui/Collections/AchievementFrame/AchievementFrame.lua:1-12`).

Premises from the task prompt that the code does not match:
- The calendar does **not hook Blizzard's calendar**. It only reads `C_Calendar.GetMonthInfo` (`Gui/AchievementCalendar/MonthCursor.lua:33,37`), `C_Calendar.GetMinDate` (`Gui/AchievementCalendar/Frame/FrameMixin.lua:293`), `C_Calendar.GetMaxCreateDate` (`FrameMixin.lua:302`) and `C_DateAndTime.GetCurrentCalendarTime`, and keeps its own month cursor so it never changes Blizzard's selected month (`MonthCursor.lua:6-8`). Its one hook into Blizzard is `AchievementFrame:HookScript("OnShow")` (`Gui/AchievementCalendar/Calendar.lua:37`).
- The achievement tooltip **hooks no tooltip**. All lines go to `Krowi_Tooltip`, a `GameTooltip` the library Krowi_Util creates (`Libs/Krowi_Util/Krowi_Util.xml:7`), shown from three addon callers (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:99,641`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:10`).
- **BetterWardrobe** is not handled in this slice. It lives in `Plugins/BetterWardrobe.lua` and `Features/RightClickMenu/TransmogSets.lua:10-19`. The Collections code here does not touch the wardrobe or BetterWardrobe.

## Entries

### GUI-001 addon.Gui.Calendar
- **Category:** RUNTIME
- **Location:** `Gui/AchievementCalendar/Calendar.lua:2-3`, `Gui/AchievementCalendar/MonthCursor.lua:2`
- **Clients:** Retail, Classic (both Files lists include `AchievementCalendar\Files.xml`)
- **Shape:** A module table holding `Load` (`Calendar.lua:43`) and `MonthCursor` (GUI-009). `calendar:Load()` sets `addon.Gui.Calendar = nil` when it is done (`Calendar.lua:47`).
- **Default:** `{}` (`Calendar.lua:2`)
- **Lifetime:** from file load until `calendar:Load()` runs, at `Blizzard_AchievementUI` load (`Gui/Gui.lua:107`)
- **Writers:** `Calendar.lua:2`, `MonthCursor.lua:2-3`, `calendar:Load` (`Calendar.lua:47`)
- **Readers:** `gui:LoadWithBlizzard_AchievementUI` (`Gui/Gui.lua:107`); `Gui/AchievementCalendar/Frame/FrameMixin.lua:2` (captures `MonthCursor` at file load); `Tests/Pictures.lua:21`
- **Flags:** none
- **Notes:** Code that reads `addon.Gui.Calendar` after the achievement window has loaded gets nil. This is why `FrameMixin.lua` and `Tests/Pictures.lua:20-21` capture `MonthCursor` at load time.

### GUI-002 KrowiAF_AchievementFrameCalendarButton
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Calendar.lua:5-36`
- **Clients:** Retail, Classic
- **Shape:** A named 40x40 `Button` on `AchievementFrame.Header` (`Calendar.lua:6,9`). It is anchored `LEFT` to `AchievementFrame.Header.PointBorder` `RIGHT`, at the offsets of the settings `window.calendarButton.offsetX` / `offsetY` (`Calendar.lua:8`; declared in `Settings/Declarations.lua:100-101`, default 0, range -50..50). Its textures are `Interface/Calendar/UI-Calendar-Button` (normal and pushed) and `Interface/Minimap/UI-Minimap-ZoomButton-Highlight` (`Calendar.lua:11-27`). Its text is today's day of the month (GUI-003). A click shows the calendar frame (`Calendar.lua:33-35`).
- **Default:** created at `calendar:Load()` (`Calendar.lua:46`)
- **Lifetime:** session; created once the achievement window loads
- **Writers:** `CreateCalendarButton` (`Calendar.lua:5-41`); position re-applied by the settings change handler (`Options/Layout.lua:422-423`)
- **Readers:** the EventReminders Timeline button anchors to it (`Features/EventReminders/Timeline/Button.lua:55-65`)
- **Flags:** none
- **Notes:** The position is not saved separately: it is the two settings. A line left commented out shows an older hard-coded offset of 10, 30 (`Calendar.lua:7`).

### GUI-003 AchievementFrame OnShow hook (calendar button date)
- **Category:** EXTERNAL
- **Location:** `Gui/AchievementCalendar/Calendar.lua:37-40`
- **Clients:** Retail, Classic
- **Shape:** `AchievementFrame:HookScript("OnShow", ...)` sets the calendar button's text to `C_DateAndTime.GetCurrentCalendarTime().monthDay`.
- **Default:** none
- **Lifetime:** session; installed at `calendar:Load()`
- **Writers:** `CreateCalendarButton` (`Calendar.lua:37`)
- **Readers:** not found (it is display only)
- **Flags:** none
- **Notes:** The day number refreshes only when the achievement window is shown, so it stays stale past midnight while the window stays open. This is a `HookScript` on a Blizzard frame, a pattern the repo's taint rules flag for review (`.claude/rules/taint.md`).

### GUI-004 KrowiAF_AchievementCalendarFrame
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Calendar.lua:44-45`, `Gui/AchievementCalendar/Frame/Frame.xml:4-314`
- **Clients:** Retail, Classic
- **Shape:** A named frame from `KrowiAF_AchievementCalendarFrame_Template`, parent `UIParent`. It is toplevel, uses the mouse and keyboard, has strata `HIGH`, is 659x624 and starts hidden (`Frame.xml:4-5`). It holds:
  - Blizzard calendar art (`Frame.xml:7-96`);
  - 7 weekday header backgrounds (`WeekDayBackgrounds`) and names (`WeekDayNames`) (`Frame.xml:98-188`);
  - the month name and year (`MonthName`, `YearName`), and the month total `MonthAchievementsAndPoints` (`Frame.xml:191-221`);
  - `LastDayDarkTexture` and `WeekdaySelectedTexture` (`Frame.xml:222-230`);
  - `TodayFrame` (GUI-007), `PrevMonthButton` / `NextMonthButton` (GUI-008) and `CloseButton` (`Frame.xml:297-305`);
  - 42 day buttons (GUI-012) and the side frame (GUI-015), created in `OnLoad` (`FrameMixin.lua:217-230`).

  The mouse wheel moves a month back (wheel up) or forward (`FrameMixin.lua:262-272`). Its position comes from `KrowiAF_SavedData.RememberLastPosition.Calendar` through `addon.Gui:SetFrameToLastPosition` (`Calendar.lua:45`, `Gui/Gui.lua:439-452`; GUI-014). It is registered for closing with Escape (`FrameMixin.lua:218`). Sounds play on show and hide (`FrameMixin.lua:254,259`).
- **Default:** hidden; the position defaults to X=150, Y=-80 TOPLEFT (GUI-014)
- **Lifetime:** session; created at `Blizzard_AchievementUI` load (`Gui/Gui.lua:107`)
- **Writers:** `calendar:Load` (`Calendar.lua:44`); movable / static setup (`Gui/MovableFrames.lua:24,66`)
- **Readers:** the calendar button (`Calendar.lua:34`); `Options/Layout.lua:365,447,525-526,575`; `Options/Window/Help/ShowMe.lua:261-262`; `Plugins/ElvUI.lua:506-554`; `Plugins/EllesmereUI.lua:730-766`; `Tests/Escape.lua:267-268,326`; `Tests/Pictures.lua:715-737,902-908`
- **Flags:** none
- **Notes:** The frame stays movable or static according to the `window.movable` setting (`Gui/MovableFrames.lua:24,66`).

### GUI-005 darkFlag constants and darkDayTopTexCoords / darkDayBottomTexCoords
- **Category:** STATIC
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:4-65`
- **Clients:** Retail, Classic
- **Shape:** Bit flags `PrevMonth=0x1, NextMonth=0x2, Corner=0x4, SideLeft=0x8, SideRight=0x10, SideTop=0x20, SideBottom=0x40`, and their sums (`FrameMixin.lua:5-34`). Two lookup tables map a flag sum to texture coordinates on `Interface\Calendar\CalendarShadows`:
  ```
  { [flagSum: number] = { left: number, right: number, top: number, bottom: number } }
  ```
  Top has 15 keys (`:35-51`); bottom has 12 keys (`:52-65`). The comment says they were taken from `Blizzard_Calendar.lua` "line 160" and renamed (`:4`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found (file-local constants)
- **Readers:** `UpdateDay` (`FrameMixin.lua:341`); `GetPrevMonthDarkFlags` / `GetNextMonthDarkFlags` (`:353-441`)
- **Flags:** none
- **Notes:** A flag sum with no key gives nil coordinates. `SetDarkFrameCoords` then treats the day as not dark (`Gui/AchievementCalendar/DayButton/DayButtonMixin.lua:60-63`). That matters for counting, because only days that are not dark count toward the month total (GUI-013).

### GUI-006 KrowiAF_AchievementCalendarFrameMixin.MaxDaysPerMonth
- **Category:** STATIC
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:98-100`
- **Clients:** Retail, Classic
- **Shape:** number, 42 (6 weeks x 7 days)
- **Default:** 42
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `LoadDayButtons` (`FrameMixin.lua:199`); `SetNextMonthDays` (`:450`); `GetEarnedAchievementsInRange` (`:462`)
- **Flags:** none
- **Notes:** `SetMonthDays` also has a hard-coded 36 (`FrameMixin.lua:404`) that decides where the last-day shadow goes.

### GUI-007 TodayFrame (pulsing today marker)
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Frame/Frame.xml:234-264`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:67-78,327-335`
- **Clients:** Retail, Classic
- **Shape:** A 145x140 child frame with a glow (`Interface\Calendar\CurrentDay`). It is re-parented onto today's day button on every update (`SetToday`, documented as public for skinning, `FrameMixin.lua:327`). Its KeyValues are `Timer=0`, `FadeTime=1.5`, `FadeIn=true` (`Frame.xml:256-260`). `OnUpdate` fades the glow in and out on a 1.5 s cycle (`FrameMixin.lua:69-78`).
- **Default:** hidden (`Frame.xml:234`)
- **Lifetime:** session
- **Writers:** `SetToday` (`FrameMixin.lua:327-335`); `HideAttributes` (`:321-325`); `OnUpdate` (`:69-78`)
- **Readers:** `Plugins/ElvUI.lua:531-540` (also `hooksecurefunc` on `SetToday`)
- **Flags:** none
- **Notes:** The OnUpdate runs only while the marker is shown, and the marker only shows while the calendar is open on the current month.

### GUI-008 PrevMonthButton / NextMonthButton
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Frame/Frame.xml:265-296`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:80-90,292-308`
- **Clients:** Retail, Classic
- **Shape:** Two 32x32 buttons with the KeyValue `MonthOffset` (-1 or +1, `Frame.xml:270-272,286-288`). A click plays a sound, moves the month cursor (GUI-009) by the offset and redraws (`FrameMixin.lua:82-86`). Prev is disabled when the viewed year <= `C_Calendar.GetMinDate().year` and the viewed month <= its month (`:292-299`). Next is disabled when the viewed year >= `C_Calendar.GetMaxCreateDate().year` and the viewed month >= its month (`:301-308`).
- **Default:** enabled
- **Lifetime:** session
- **Writers:** `UpdatePrevMonthButtons` / `UpdateNextMonthButtons` (`FrameMixin.lua:292-308`)
- **Readers:** `OnMouseWheel` (`FrameMixin.lua:262-272`); `Plugins/ElvUI.lua:520-521`
- **Flags:** none
- **Notes:** The limits are those of Blizzard's calendar: the earliest date it shows and the latest date it lets players create events on.

### GUI-009 MonthCursor month, year
- **Category:** RUNTIME
- **Location:** `Gui/AchievementCalendar/MonthCursor.lua:8-38`
- **Clients:** Retail, Classic
- **Shape:** Two file-local numbers, `month` (1-12) and `year`. `SetMonth(offset)` adds the offset and wraps across years (`:10-20`). `SetAbsMonth` sets both (`:22-25`). `ResetAbsMonth` sets today's month (`:27-30`). `GetMonthInfo(offset)` turns the cursor into an offset from the month that `C_Calendar` currently has selected, and returns `C_Calendar.GetMonthInfo(thatOffset)` (`:32-38`), which has `{month, year, numDays, firstWeekday}`.
- **Default:** nil until `ResetAbsMonth()` runs in the frame's `OnLoad` (`Gui/AchievementCalendar/Frame/FrameMixin.lua:220`)
- **Lifetime:** session
- **Writers:** `KrowiAF_AchievementCalendarFrameMixin:OnLoad` (`FrameMixin.lua:220`); `OnShow` (`:249`); the Prev/Next click (`:84`); `Tests/Pictures.lua:21` (test)
- **Readers:** `GetMonthInfo` in the frame mixin (`FrameMixin.lua:282-285`)
- **Flags:** none
- **Notes:** It is kept apart from Blizzard's `C_Calendar` selection on purpose (`MonthCursor.lua:6-7`). `Data/EventData.lua:86-108` moves Blizzard's selected month itself; the cursor survives that because the offset is computed fresh on every call.

### GUI-010 Calendar viewed month (ViewedMonth, ViewedYear) and dead lowercase fields
- **Category:** RUNTIME
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:225-229,490-502`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  frame.ViewedMonth: number (1-12)   -- from C_Calendar.GetMonthInfo via MonthCursor
  frame.ViewedYear:  number
  frame.selectedMonth / selectedDay / selectedYear  -- always nil
  ```
- **Default:** nil (`FrameMixin.lua:225-229`)
- **Lifetime:** session; rebuilt by `Update()` (`FrameMixin.lua:500-501`)
- **Writers:** `OnLoad` (`:225-229`); `Update` (`:500-501`)
- **Readers:** `UpdateTitle` (`:288-289`, month name from `addon.MonthNames`, `Globals.lua:345`); `UpdatePrevMonthButtons` / `UpdateNextMonthButtons` (`:294,303`)
- **Flags:** UNCLEAR (Hypothesis: the lowercase `selectedMonth/selectedDay/selectedYear` set to nil in `OnLoad` are leftovers of an earlier naming; the live fields are `SelectedDay/SelectedMonth/SelectedYear` in GUI-011)
- **Notes:** The lowercase fields are read nowhere (grep found only `FrameMixin.lua:225-227`).

### GUI-011 Calendar day selection and highlight state
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:102-166,174-182,209-214,337-351`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  frame.SelectedDayButton: Button?         -- the clicked (locked) day
  frame.SelectedDay / SelectedMonth / SelectedYear: number?
  frame.HighlightedDayButton: Button?      -- the day the side frame currently shows
  frame.HighlightedDay / HighlightedMonth / HighlightedYear: number?
  frame.HighlightedAchievements: {achievementId}?  -- the day button's list
  frame.HighlightedPoints: number?
  ```
  Hovering a day sets the highlight and shows the side frame when the day has achievements. Leaving the day clears the highlight, unless a day is selected, which locks it (`:102-121,174-179`). Clicking a day with achievements selects it, and clicking it again deselects it (`DayButtonMixin.lua:25-32`, `FrameMixin.lua:157-166`). Selecting also moves `WeekdaySelectedTexture` under the weekday column (`:138-142`). Hiding the side frame deselects the day, unless `LockMonth` is set (`:209-214`). `Update()` re-selects the day whose date matches `SelectedDay/Month/Year` (`:343-346`), so the selection follows a date, not a cell.
- **Default:** nil
- **Lifetime:** session; not saved
- **Writers:** `SetHighlightedDay` (`:102-121`); `SelectDay` (`:133-144`); `DeselectDay` (`:146-155`); `UpdateDay` (`:343-346`)
- **Readers:** `KrowiAF_AchievementCalendarSideFrameMixin:Update` (`Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:44-47`); `OnEvent` (`FrameMixin.lua:238`)
- **Flags:** none
- **Notes:** **Bug:** `OnEvent` calls `self:SetSelectedDay(self.SelectedDayButton, true, true)` (`FrameMixin.lua:239`), but no `SetSelectedDay` is defined anywhere in the shipped tree (grep: only this line). So when an achievement is earned while the calendar is open with a day selected, the delayed callback raises "attempt to call method 'SetSelectedDay' (a nil value)" after `self:Update()` has already run.

### GUI-012 DayButtons (42 day cells) and KrowiAF_AchievementCalendarDayButton_Template
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:168-202`, `Gui/AchievementCalendar/DayButton/DayButton.xml:4-119`, `Gui/AchievementCalendar/DayButton/DayButtonMixin.lua:1-97`
- **Clients:** Retail, Classic
- **Shape:** `frame.DayButtons[1..42]` are named buttons `KrowiAF_AchievementCalendarFrameDayButton<i>`, 91x91, laid out 7 per row under the weekday headers (`FrameMixin.lua:169-194`). Each holds:
  - `DateFrame.Date` (the day number);
  - `DarkFrame` (Top / Bottom shadow textures) for days outside the month;
  - 4 icon frames `AchievementButtons[1..4]` from `KrowiAF_CalendarDayButtonAchievement_Template` (41x41, placed bottom-right, bottom-left, top-right, top-left);
  - `More` (the `Media\MoreArrow` texture) shown from the 5th achievement on (`DayButton.xml:20-104`, `DayButtonMixin.lua:82-96`).

  The background texture coordinates are picked at random from 4 quadrants in `OnLoad` (`DayButtonMixin.lua:3-16`). The per-button state:
  ```
  button.Year, button.Month, button.Day: number   -- SetDate
  button.Achievements: {achievementId}?            -- nil when none
  button.Points: number                            -- 0 after Clear
  button.IsSelected: true?
  button.Dark: boolean?                            -- day outside the viewed month
  ```
- **Default:** `Points = 0`, the rest nil (`DayButtonMixin.lua:46-57`)
- **Lifetime:** session; rebuilt on every `Update()` (`FrameMixin.lua:337-351,490-518`)
- **Writers:** `UpdateDay` (`FrameMixin.lua:337-351`); `AddAchievementsToDays` (`:470-488`); `Clear` / `Select` / `Deselect` / `SetDate` / `SetDarkFrameCoords` / `AddAchievement` (`DayButtonMixin.lua`)
- **Readers:** `SetHighlightedDay` (`FrameMixin.lua:106-111`); `GetEarnedAchievementsInRange` (`:460-464`); `Plugins/ElvUI.lua:524`
- **Flags:** none
- **Notes:** `OnEnter` in the mixin does nothing (`DayButtonMixin.lua:18-23`); the hover behaviour comes from `HookScript`s added by the frame (`FrameMixin.lua:174-182`). `GetSecondsSince` is `time{year, month, day}` with no hour (`DayButtonMixin.lua:78-80`), so Lua's default of 12:00 applies. That matches how earn dates are stored, at 12:00 of the earn date (`SavedVariables/Achievements.lua:44-53`).

### GUI-013 Month totals (NumAchievements, TotalPoints) and the calendar's data query
- **Category:** RUNTIME
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:460-488`
- **Clients:** Retail, Classic
- **Shape:** `frame.NumAchievements` and `frame.TotalPoints` are numbers, shown as "`<n>` Achievements (`<p>` Points)" in `MonthAchievementsAndPoints` (`:466-468`). The data comes from `addon.SavedVariables.Achievements.GetEarnedByCharacterWithinDateRange(UnitGUID("player"), firstCellNoon, lastCellNoon)` (`:460-464`), which turns the GUID into the registry's character id (`SavedData.IdOf`) and returns `{ {Id, Date} }` (`SavedVariables/Achievements.lua:161-175`). The date is `KrowiAF_Achievements.Completed[id].EarnedBy[characterId]` or, failing that, `.FirstCompletedOn` (`SavedVariables/Achievements.lua:166`). Each achievement goes to cell `floor((Date - firstCellNoon)/86400 + 0.5) + 1` (`FrameMixin.lua:479`), with its icon and points from `addon.GetAchievementInfo` (`:477`). Only achievements on non-dark cells (inside the viewed month) count toward the totals (`:482-485`).
- **Default:** 0, 0 (`FrameMixin.lua:473`)
- **Lifetime:** session; rebuilt on every `Update()`
- **Writers:** `AddAchievementsToDays` (`FrameMixin.lua:473,483-484`)
- **Readers:** `SetAchievementsAndPoints` (`:487`)
- **Flags:** none
- **Notes:** A character the registry does not know (no id) gets the `FirstCompletedOn` date for every achievement, since `EarnedBy[nil]` is nil (`SavedVariables/Achievements.lua:163,166`). Because of the `FirstCompletedOn` fallback, every achievement completed on the account shows on the calendar of every character, including ones this character never earned. They show on the date the account first earned them. Achievements earned on days of the previous or next month that are visible in the grid show their icons but do not count toward the totals.

### GUI-014 KrowiAF_SavedData.RememberLastPosition.Calendar (written by the calendar)
- **Category:** PERSISTED
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  KrowiAF_SavedData.RememberLastPosition.Calendar = {
    X: number,       -- 150 on reset; the frame's left edge after a drag
    Y: number,       -- -80 on reset; top minus UIParent top after a drag
    Point: string?   -- nil for the calendar (MakeMovable is called without point)
  }
  ```
- **Default:** `{X = 150, Y = -80}` (`FrameMixin.lua:275-278`), applied as `TOPLEFT` (`Gui/Gui.lua:451`)
- **Lifetime:** saved (`KrowiAF_SavedData`, account-wide: one position for all characters)
- **Writers:** `KrowiAF_AchievementCalendarFrameMixin:ResetPosition` (`Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280`); the drag end in `addon.MakeMovable`, only while `window.rememberPosition.calendar` is on (`Gui/MovableFrames.lua:45-57`; setting `Settings/Declarations.lua:108`, default false). Both write through the owner's `SetPosition` (`SavedVariables/SavedData.lua:225-232`), which makes `RememberLastPosition` when absent and replaces the `Calendar` entry whole.
- **Readers:** `gui:SetFrameToLastPosition` (`Gui/Gui.lua:439-452`), from `calendar:Load` (`Calendar.lua:45`) and `Gui/MovableFrames.lua:9,33`
- **Flags:** LEAK (a default position is written into the saved variable: on first load, `SetFrameToLastPosition` finds no entry and calls `ResetPosition`, which saves `{150, -80}`, so a default and a remembered position look the same)
- **Notes:** The key `RememberLastPosition` is declared as `Gui/Gui.lua`'s (`SavedVariables/SavedData.lua:33`); this entry covers the `Calendar` key, whose default lives in this slice. The read in `SetFrameToLastPosition` goes through `savedData.Table`, which makes an empty `RememberLastPosition` table on the first read (`Gui/Gui.lua:444`). `SetFrameToLastPosition` never checks `window.rememberPosition.calendar`: a stored position is always applied. Turning the option off resets the position through `ResetPosition` (`Options/Layout.lua:363-367`).

### GUI-015 KrowiAF_AchievementCalendarFrameSideFrame
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/SideFrame/SideFrame.xml:4-40`, `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:1-47`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:204-215`
- **Clients:** Retail, Classic
- **Shape:** A named frame (`<calendar>SideFrame`) from `KrowiAF_AchievementCalendarSideFrame_Template`: toplevel, strata `HIGH`, width 504. It is anchored to the calendar's right edge, 24 px down, and stretched to the calendar's bottom (`FrameMixin.lua:205-208`). Children: `Border` (`DialogBorderDarkTemplate`); `Header` (`DialogHeaderTemplate`) with the text "`<short date>` (`<n>` Achievements - `<p>` Points)" (`SideFrameMixin.lua:47`); `AchievementsFrame` (`KrowiAF_AchievementsFrameLight_Template`, a list of the highlighted day's achievement ids, `SideFrameMixin.lua:46`); and `CloseButton`. The scroll speed is the setting `calendar.mouseWheelPanScalar` (`SideFrameMixin.lua:29-30`; declared in `Settings/Declarations.lua:34`, default 1, range 1..50). It is registered for Escape (`SideFrameMixin.lua:27`).
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `LoadSideFrame` (`FrameMixin.lua:204-215`); `SetHighlightedDay` / `DeselectDay` show and hide it (`FrameMixin.lua:113-120,152-154`)
- **Readers:** `Options/Layout.lua:446-447`; `Plugins/ElvUI.lua:548-554`; `Plugins/EllesmereUI.lua:762-766`; `Tests/Escape.lua:267`
- **Flags:** none
- **Notes:** A left click on an achievement row in the side frame closes the calendar (GUI-016) and, through the row's own handler, selects the achievement in the main window.

### GUI-016 Calendar LockMonth flag and firstTimeOpen
- **Category:** RUNTIME
- **Location:** `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:15-24`, `Gui/AchievementCalendar/Frame/FrameMixin.lua:244-255`
- **Clients:** Retail, Classic
- **Shape:**
  - `calendarFrame.LockMonth` is a boolean. It is set from the setting `calendar.lockAchievementMonth` when a side-frame row is left-clicked, just before the calendar hides (`SideFrameMixin.lua:17-23`; setting `Settings/Declarations.lua:32`, default true).
  - `firstTimeOpen` is a file-local boolean (`FrameMixin.lua:244`).
  - On show, the calendar jumps to the current month unless `LockMonth` is set or `calendar.lockMonth` is on (`Settings/Declarations.lua:33`, default false), except on the first open of the session, which always jumps (`FrameMixin.lua:247-252`). `LockMonth` is cleared on every show (`:253`).
- **Default:** `LockMonth` nil; `firstTimeOpen = true` (`FrameMixin.lua:244`)
- **Lifetime:** session
- **Writers:** `OnAchievementsFrameViewAcquiredFrame` (`SideFrameMixin.lua:21`); `OnShow` (`FrameMixin.lua:251,253`)
- **Readers:** `OnShow` (`FrameMixin.lua:247`); the side frame `OnHide` hook (`FrameMixin.lua:210`)
- **Flags:** none
- **Notes:** The jump to the current month is the only redraw on show. With either lock in effect, the calendar shows the old grid, last drawn by `Update()`, and only `ACHIEVEMENT_EARNED` redraws it.

### GUI-017 Calendar ACHIEVEMENT_EARNED registration
- **Category:** EXTERNAL
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:232-260`
- **Clients:** Retail, Classic
- **Shape:** `ACHIEVEMENT_EARNED` is registered in `OnShow` (`:246`) and unregistered in `OnHide` (`:258`). The handler debounces through `addon.Util.DelayFunction("KrowiAF_AchievementCalendarFrame_OnEvent", 1, ...)` (`:236`, `Libs/Krowi_Util/Krowi_Util.lua:102`), then runs `Update()` and calls the missing `SetSelectedDay` when a day is selected (GUI-011).
- **Default:** none
- **Lifetime:** while the calendar is shown
- **Writers:** `OnShow` / `OnHide`
- **Readers:** `OnEvent` (`:232-242`)
- **Flags:** none
- **Notes:** The 1-second delay comes before the saved data is updated elsewhere; this slice does not establish whether 1 s is always enough.

### GUI-018 CalendarViewHolidayInfoTexture (global texture)
- **Category:** UI
- **Location:** `Gui/AchievementCalendar/SideFrame/SideFrame.xml:7-14`
- **Clients:** Retail, Classic
- **Shape:** A hidden texture in the side frame's BORDER layer, created under the global name `CalendarViewHolidayInfoTexture`, with no file.
- **Default:** hidden
- **Lifetime:** session
- **Writers:** not found
- **Readers:** not found
- **Flags:** UNCLEAR (Hypothesis: left over from copying Blizzard's holiday-info frame XML; a grep of `wow-ui-source` found no current Blizzard use of this name, so it collides with nothing today, but it puts a global into `_G`)
- **Notes:** none

### GUI-019 addon.Gui.AchievementTooltip.Sections
- **Category:** STATIC
- **Location:** `Gui/AchievementTooltip/AchievementTooltip.lua:2-5`, `Gui/AchievementTooltip/Files.xml:2-15`
- **Clients:** Retail, Classic (both Files lists include `AchievementTooltip\Files.xml`)
- **Shape:** An ordered list of section objects, each `{CheckAdd(achievement) -> truthy, Add(achievement)}`, appended in load order. The order is the order on screen, and `Gui/AchievementTooltip/Files.xml:2` says it matters: NotObtainable (GUI-022), BlizzardDefault (GUI-023), AddedInVersion (GUI-024), Rewards (GUI-025), PartOfAChain (GUI-026), RequiredFor (GUI-027), OtherFaction (GUI-028), Objectives (GUI-029), TransmogObjectives (GUI-030), MostProgress (GUI-032), Guide (GUI-033), DebugInfo (GUI-034).
- **Default:** `{}` then filled at load
- **Lifetime:** static (built at file load)
- **Writers:** each section file, through `tinsert(... .Sections, section)` (line 3 of each)
- **Readers:** `tooltip:ShowTooltip` (`AchievementTooltip.lua:125-132`)
- **Flags:** none
- **Notes:** none

### GUI-020 Tooltip status icons and colours
- **Category:** STATIC
- **Location:** `Gui/AchievementTooltip/AchievementTooltip.lua:7-36,61-71`
- **Clients:** Retail, Classic
- **Shape:** File ids `136814` (completed, green check), `136813` (past and no longer obtainable, red) and `136815` (not completed, grey). The colours come from `addon.Util.Colors`: Green / Red / Grey, or LightGreen / LightRed / LightGrey on the line of the achievement the tooltip belongs to (`sameAchievement`). Each achievement line is `icon .. spacer .. [current-character icon .. spacer] .. name .. suffix` (`:48`). Criteria lines show "`<text>` (q/req)", or "q/req `<description>`" when the criterion has no text (`:73-94`). From `tooltips.objectivesProgress.secondColumnThreshold` criteria on (`Settings/Declarations.lua:76`, default 25), criteria print in two columns (`:110-120`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `tooltip:AddAchievementLine` (`:38-49`); `tooltip:AddCriteria` (`:110-120`)
- **Flags:** none
- **Notes:** `AddAchievementLine` lets `otherFactionAchievementCompleted` override the game's `completed` (`:41`).

### GUI-021 Achievement tooltip (Krowi_Tooltip content and anchor)
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/AchievementTooltip.lua:122-140`
- **Clients:** Retail, Classic
- **Shape:** `Krowi_Tooltip` (owned by Krowi_Util, `Libs/Krowi_Util/Krowi_Util.xml:7`) is owned by the hovered row and anchored `ANCHOR_BOTTOMRIGHT` at offset (0, row height). Each section whose `CheckAdd` passes adds its lines, with a blank line between sections (`:125-132`).
- **Default:** hidden
- **Lifetime:** while hovered
- **Writers:** `tooltip:ShowTooltip`
- **Readers:** callers `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:99,641`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:10`; `TransmogObjectives.lua:86,141,201` (owner check)
- **Flags:** none
- **Notes:** A commented-out debug block once wrote the achievement id into `GameTooltip` (`:134-138`).

### GUI-022 Tooltip section NotObtainable
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/NotObtainable.lua:1-23`
- **Clients:** Retail, Classic
- **Shape:** Shown when `achievement.TemporaryObtainable` is set (`:5-7`). `Add` returns nothing while `tooltips.temporarilyObtainable.show` is off (`:10-12`, `Settings/Declarations.lua:92`). It lists the records of `addon.Data.TemporaryObtainable:GetNotObtainableTexts(achievement)` from newest to oldest, at most `tooltips.temporarilyObtainable.numberOfLines` (default 5) of them, each `{Text, Color{R,G,B}, Occurrence?}`. The occurrence line shows only when `tooltips.temporarilyObtainable.showDateTime` is on (`:13-23`).
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip` (GUI-021)
- **Flags:** none
- **Notes:** The visibility setting is checked in `Add`, not `CheckAdd`. Because this section is first, no stray blank line follows from that.

### GUI-023 Tooltip section BlizzardDefault (Earned by / Not earned by)
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/BlizzardDefault.lua:1-81`
- **Clients:** Retail, Classic
- **Shape:** Always shown (`:6-8`). For an account-wide achievement it shows only `ACCOUNT_WIDE_ACHIEVEMENT_COMPLETED` or `ACCOUNT_WIDE_ACHIEVEMENT` (`:65-72`). Otherwise it walks `KrowiAF_SavedData.CharacterList`, read through `addon.SavedVariables.SavedData.Get("CharacterList")`, starting with the current character (`:4,47-62`). It skips characters with `ExcludeFromEarnedByAchievementTooltip` (`:21-23`). Each name is shown in its class colour, with " (Faction)" when the achievement has an other-faction twin and the faction differs, and " - Realm" when the realm differs or `tooltips.earnedBy.alwaysShowRealm` is on (`:24-32`). A character goes on the earned list when `addon.SavedVariables.Achievements.IsEarnedById(character.Id, ...)` is truthy for the achievement or its other-faction twin (`:33`): the record's `Completed[id].EarnedBy[characterId]`, or `FirstCompletedOn` for an account-wide record (`SavedVariables/Achievements.lua:131-143`). Otherwise it goes on the not-earned list when the factions match, the achievement has no faction, or it has a twin (`:38`). The lists are capped by `tooltips.earnedBy.characters` and `tooltips.earnedBy.notCharacters` (defaults 1 and 1, `Settings/Declarations.lua:71,73`). The not-earned line is hidden when `tooltips.earnedBy.hideNotEarnedByIfEarnedByCurrentCharacter` is on and the current character earned it, asked by GUID through `IsEarnedByCharacter` (`:74,79`; `SavedVariables/Achievements.lua:145-147`).
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** none
- **Notes:** `pairs()` over `CharacterList` means which other characters fill the capped slots is not ordered. `thisCharacter` is indexed without a nil check (`:51-52`), so a missing current-character entry would error. A character record without an `Id` (none after migration 4 gives every record one, `SavedVariables/SavedData.lua:77-87`) would count as not earned for every achievement that is not account-wide.

### GUI-024 Tooltip section AddedInVersion
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/AddedInVersion.lua:1-19`
- **Clients:** Retail, Classic
- **Shape:** Shown when `tooltips.showAddedInVersion` is on (`Settings/Declarations.lua:83`, default true) and the achievement is not a tracking achievement (`:5-10`). It shows the header "Added in version" and `BuildVersion.Name` plus " (Description)" (`:13-19`). When `achievement.BuildVersion` is nil it shows `addon.Metadata.Build`, the game client's current version string from `GetBuildInfo()` (`Libs/Krowi_Util/MetaData.lua:23,31`).
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** UNCLEAR (Hypothesis: achievements the cache adds without curated data, through `addon.Data.AddAchievementIfNil` in `Data/AchievementCache.lua:31`, have no `BuildVersion`, and showing the current game version is meant as "new in this build")
- **Notes:** none

### GUI-025 Tooltip section Rewards
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/Rewards.lua:1-24`
- **Clients:** Retail, Classic
- **Shape:** Shown when `tooltips.showRewards` is on (default true), the achievement is not a tracking achievement and it has `RewardType` (a list of `KrowiAF.Enum.RewardType` values). One white line per type through `addon.GetRewardTypeName(rType, enumName)`. `getTypeName` is a file-local, lazily built `EnumUtil.GenerateNameTranslation` cache (`:12,17-19`).
- **Default:** `getTypeName = nil`
- **Lifetime:** per hover; `getTypeName` for the session
- **Writers:** `section:Add` (`:18`)
- **Readers:** `section:Add`
- **Flags:** none
- **Notes:** The `if rewardType then` inside `Add` (`:16`) can never be false after `CheckAdd`.

### GUI-026 Tooltip section PartOfAChain
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/PartOfAChain.lua:1-40`
- **Clients:** Retail, Classic
- **Shape:** Shown when `tooltips.showPartOfAChain` is on and the chain's first achievement (`addon.GetFirstAchievementId`) has `NextAchievements` (`:6-13`). It walks the chain recursively from the first achievement, one line per achievement (GUI-020 format). It adds " (Faction)" to a following achievement with a faction when the node has more than one next achievement (`:26-33`). The current-character icons follow `tooltips.showCurrentCharacterIconsPartOfAChain` (default false). File-local values carried between calls: `firstAchievement` (from `CheckAdd` to `Add`) and `getFactionName` (lazy).
- **Default:** nil
- **Lifetime:** per hover
- **Writers:** `CheckAdd` (`:11`); `AddPartOfAChainAchievement` (`:24`)
- **Readers:** `Add` (`:40`)
- **Flags:** none
- **Notes:** `nameSuffix` stays set for the following achievements of a branch once a faction suffix was set, because the variable is reused across the loop (`:26-34`). `addon.Data.Achievements[id]` is indexed without a nil check (`:12,18`).

### GUI-027 Tooltip section RequiredFor
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/RequiredFor.lua:1-18`
- **Clients:** Retail, Classic
- **Shape:** Shown when `tooltips.showRequiredFor` is on and `achievement:GetRequiredForIds()` is not empty. It shows one achievement line per id; the current-character icons follow `tooltips.showCurrentCharacterIconsRequiredFor`. The file-local `requiredForIds` carries the ids from `CheckAdd` to `Add`.
- **Default:** nil
- **Lifetime:** per hover
- **Writers:** `CheckAdd` (`:10`)
- **Readers:** `Add` (`:16`)
- **Flags:** none
- **Notes:** none

### GUI-028 Tooltip section OtherFaction
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/OtherFaction.lua:1-32`
- **Clients:** Retail, Classic
- **Shape:** Shown when `tooltips.showOtherFaction` is on and the achievement has `OtherFactionAchievementId`. Header "Other faction (Horde|Alliance|Neutral)", from the player's own faction (`:24-30`). One line for the twin achievement, marked completed when `KrowiAF_Achievements.Completed[twinId].FirstCompletedOn` exists, read through `addon.SavedVariables.Achievements.Get("Completed")` (`:4,13-21`).
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** none
- **Notes:** Its current-character icons follow `tooltips.showCurrentCharacterIconsRequiredFor`, the Required For option, not an option of its own (`:32`).

### GUI-029 Tooltip section Objectives
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/Objectives.lua:1-23`
- **Clients:** Retail, Classic
- **Shape:** Shown for achievements without `TransmogSetIds` when all of these hold:
  - `tooltips.objectivesProgress.show` is on;
  - the state is not "Past";
  - the achievement is not completed, or `tooltips.objectivesProgress.showWhenAchievementCompleted` is on;
  - `addon.GetAchievementNumCriteria > 0` (`:6-19`).

  It shows the header "Objectives progress" and the criteria of the current character, from the game (`addon.GetAchievementCriteriaInfo`). The file-local `numCriteria` is carried from `CheckAdd` to `Add`.
- **Default:** nil
- **Lifetime:** per hover
- **Writers:** `CheckAdd` (`:17`)
- **Readers:** `Add` (`:23`)
- **Flags:** none
- **Notes:** none

### GUI-030 Tooltip section TransmogObjectives
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/TransmogObjectives.lua:28-239`
- **Clients:** Retail, Classic
- **Shape:** Shown for achievements with `TransmogSetIds` under the same visibility rules as GUI-029 (`:29-42`). The sets are filtered to those the player's class and faction can use (`addon.GetUsableSets`, `Globals.lua:274-289`). With no usable set it shows two red lines saying this character cannot earn it (`:238-239`). Otherwise it adds "Collecting data" and, in a coroutine, gathers per set and per slot whether each primary appearance is collected (`C_TransmogSets.GetSetInfo`, `GetSetPrimaryAppearances`, `C_TransmogCollection.GetSourceInfo`, `C_Item.GetItemInfo`, `:44-83`). It yields while item data is not cached. It then rebuilds the tooltip and adds one line per slot, sorted by `invType`: "icon `<slot name>`: set1desc, set2desc, ..." (`:166-193`). Each description is green when collected and grey when not; "Not part of set" fills the gaps (`:94-105`). A slot's icon is the check when the most-collected set has that slot collected (`:153-188`).
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** none
- **Notes:** The rebuild (`CopyPrevTooltipLines`, `:139-151`) copies all lines but the last, and compares `lineRight == ""` where `lineRight` is a table (`:145`). So that test is always false and every copied line becomes a double line. When item data was already cached, the dropped line is "Collecting data". When the coroutine yielded, the later sections (MostProgress, Guide, DebugInfo) had already been added, so their last line is dropped instead, "Collecting data" stays, and the slot lines end up after all of them. A tooltip that has moved to another owner stops the lookup (`:85-92,209-211`).

### GUI-031 TransmogObjectives coroutine and item-data listener
- **Category:** EXTERNAL
- **Location:** `Gui/AchievementTooltip/TransmogObjectives.lua:5-26,28,198,223-230`
- **Clients:** Retail, Classic
- **Shape:** A file-local frame `transmogCriteriaHelper`, plus file locals `co` (the running coroutine or nil) and `transmogSetIds` (usable set ids from `CheckAdd`). `GET_ITEM_INFO_RECEIVED` is registered when a lookup starts (`:198`) and unregistered when it ends, changes owner or fails (`:17,88,223`). Each event resumes the coroutine (`:21-25`). A coroutine error goes to `CallErrorHandler` with the coroutine's stack (`:10-19`).
- **Default:** `co = nil`
- **Lifetime:** session; the registration lasts only while a lookup runs
- **Writers:** `AddTransmogCriteriaAsync` (`:227-230`); `ResumeCriteria` (`:16`); `AchievementHasChanged` (`:89`); `AddCriteria` (`:224`); `CheckAdd` (`:40`)
- **Readers:** `OnEvent` (`:22`); `AnalyzeTransmogSets` (`:48`); `AddMissingItems` (`:95`); `Add` (`:234`)
- **Flags:** none
- **Notes:** A new hover while a lookup is still waiting replaces `co`, so the old coroutine is abandoned without cleanup.

### GUI-032 Tooltip section MostProgress (and sortFuncs)
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/MostProgress.lua:1-165`
- **Clients:** Retail, Classic
- **Shape:** Shown when all of these hold (`:8-18`):
  - the achievement is not completed and not account-wide;
  - `tooltips.mostProgress.characters > 0` (default 1);
  - `tooltips.objectivesProgress.show` is on;
  - the state is not "Past";
  - `GetAchievementNumCriteria > 0` (Blizzard's global API, not the addon wrapper).

  It reads the achievement's row `KrowiAF_Achievements.NotCompleted[achievementId]` once per tooltip, through `addon.SavedVariables.Achievements.Get("NotCompleted")` (`:4,96`). The row is indexed by the registry's character id: a slot is `true` (not earned, no criteria progress saved), `false` or nil (earned or not tracked), or `{[criteriaIndex] = true | number}` (`SavedVariables/Achievements.lua:8-11`). With no row at all the section returns no characters at once (`:97-99`). Otherwise, for each character in `KrowiAF_SavedData.CharacterList` (through `SavedData.Get`) that does not have `ExcludeFromMostProgressAchievementTooltip`, its slot `row[character.Id]` gives a score: `true` scores 0, a table the sum of its true flags (1 each) and numbers, `false` or nil leaves the character out (`:22-43,100-112`). Characters are sorted by Score (descending), then Name, Realm, Faction and Class. The file-local `sortFuncs` list (`addon.Objects.CompareFunc`, `:72-78`) gets `Reverse` and `Fallback` set again on every call (`:80-92`). The section lists up to N names as "`<class-coloured name>` [(faction)] [- realm] (score)" (`:117-146`), then the best character's criteria, rebuilt from its saved progress (looked up again by GUID through `SavedData.IdOf`) merged with the game's criteria text (`:46-70,157-165`); a best character whose slot is `true` gets the empty read-only table `noProgress` (`:7,52-54`), so its rows are the current character's state from the game. If no character has data it shows "No characters found" or "No data found" in red.
- **Default:** none
- **Lifetime:** per hover
- **Writers:** `Sort` (mutates `sortFuncs`, `:81-87`); `CheckAdd` sets `numCriteria` (`:16`)
- **Readers:** `ShowTooltip`
- **Flags:** UNCLEAR (Hypothesis: `addon.L[character.Faction]` (`:121`) indexes the locale table with the numeric faction enum, written by `SavedVariables/SavedData.lua:104` from `Api/AchievementDataApi.lua:4-7`, so the faction text is whatever the locale table returns for a number key and not "Alliance" or "Horde"; BlizzardDefault uses a name function, `BlizzardDefault.lua:10-18`)
- **Notes:** `numCriteria` comes from the game for the current character, while the criteria rows come from the best character's saved progress. A character that has not earned the achievement and has no criteria progress is listed with score 0, as before format 2, when its old slot was an empty table (`Settings/Conversion.lua:134-136`).

### GUI-033 Tooltip section Guide
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/Guide.lua:1-17`
- **Clients:** Retail, Classic
- **Shape:** Shown when `achievement.Guide ~= nil` and `guides.tooltip` is on (`Settings/Declarations.lua:52`, default true). It shows the header "Guide", then each line of `addon.Gui.Guide.GetLines` (GUI-042) as "`<n>`. `<text>`" in white, and each detail indented in grey (0.6), all wrapped.
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** none
- **Notes:** The waypoint actions are not shown in the tooltip.

### GUI-034 Tooltip section DebugInfo (and infoNames)
- **Category:** UI
- **Location:** `Gui/AchievementTooltip/DebugInfo.lua:1-30`
- **Clients:** Retail, Classic
- **Shape:** Shown only while `addon.Diagnostics.DebugEnabled()` is true (the setting `advanced.debugInfo`, `Diagnostics.lua:32-34`). It shows the 16 return values of `addon.GetAchievementInfo`, named by the static list `infoNames` (`:10-11`), then every field of the achievement object, one level deep.
- **Default:** none
- **Lifetime:** per hover
- **Writers:** not found
- **Readers:** `ShowTooltip`
- **Flags:** none
- **Notes:** It accepts `achievement.AchievementId` as a fallback id (`:14`).

### GUI-035 Collections loader (loadHelper, ADDON_LOADED Blizzard_Collections)
- **Category:** EXTERNAL
- **Location:** `Gui/Collections/Collections.lua:3-4`, `Gui/Collections/Collections.lua:50-75` (handler set as `OnEvent` at `Gui/Collections/Collections.lua:74`)
- **Clients:** none (`Gui/FilesModern.xml:12` comments out `Collections\Files.xml`; it is absent from `Gui/FilesClassic.xml`)
- **Shape:** A frame registers `ADDON_LOADED` at file load. When `CollectionsJournal` already exists, or `Blizzard_Collections` loads, it builds the Achievements tab (GUI-036) and frame (GUI-037). This is gated on the setting `advanced.experimental.collectionsAchievementWindow` once settings are loaded (`:51-53`; `Settings/Declarations.lua:26`, account scope, default false).
- **Default:** n/a
- **Lifetime:** n/a (never loaded)
- **Writers:** n/a
- **Readers:** n/a
- **Flags:** UNCLEAR (Hypothesis: an unfinished experimental "achievements in the Collections journal" view, parked by commenting out its include)
- **Notes:** The handler never unregisters `ADDON_LOADED` (`:67-74`). When settings are not loaded yet, the gate passes (`addon.Settings.IsLoaded() and ...`, `:51`).

### GUI-036 Collections journal Achievements tab and CollectionsJournal_SetTab hook
- **Category:** EXTERNAL
- **Location:** `Gui/Collections/Collections.lua:6-44`
- **Clients:** none (see GUI-035)
- **Shape:** It creates `CollectionsJournalTab<numTabs+1>` from the `CollectionsJournalTab` template on `CollectionsJournal` (`:32`). It calls `PanelTemplates_SetNumTabs` and `PanelTemplates_SetTab` on Blizzard's journal (`:33-34`). It reads the CVar `petJournalTab` (`:34`). It installs `hooksecurefunc("CollectionsJournal_SetTab", ...)`, which shows its frame on its tab and then, on the next frame, sets the journal's title to "Achievements" and its portrait to the addon icon (`:14-27,39-41`).
- **Default:** n/a
- **Lifetime:** n/a
- **Writers:** n/a
- **Readers:** n/a
- **Flags:** none
- **Notes:** Were it loaded, it would write fields on Blizzard's journal (its tab count, title and portrait), which the repo's taint rules forbid (`.claude/rules/taint.md`).

### GUI-037 KrowiAF_Collections_AchievementFrame
- **Category:** UI
- **Location:** `Gui/Collections/Collections.lua:46-48`, `Gui/Collections/AchievementFrame/AchievementFrame.xml:5-278`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:90-172`
- **Clients:** none (see GUI-035; `AchievementFrame.xml` is included only by `Gui/Collections/Files.xml:3`)
- **Shape:** A named frame filling `CollectionsJournal`, with an `Inset` that holds a categories scroll box and bar and an achievements scroll box and bar (`AchievementFrame.xml:175-226`); the search box, filter dropdown and progress bar are commented out (`:7-174,227-270`). `OnLoad` creates one `PanelTopTabButtonTemplate` tab per `addon.TabsOrder` entry (`AchievementFrameMixin.lua:102-138`), with button fields:
  ```
  { SelectedAchievement: nil, Categories: table?, SelectedCategory: category?, Filters: table?, WaterMark: string }
  ```
  `OnEvent`, `OnShow`, `OnHide` and the search box mixin are empty (`:149-160,174-182`). `UpdateProgressBar` reads `KrowiAF_SavedData.CharacterList[guid].Points` (through `addon.SavedVariables.SavedData.Get("CharacterList")`, `:167`) and `GetTotalAchievementPoints()` (`:166-172`), but `self.ProgressBar` is commented out of the XML and nothing calls it.
- **Default:** hidden
- **Lifetime:** n/a
- **Writers:** n/a
- **Readers:** n/a
- **Flags:** DUPLICATE (the `waterMarks` list, `AchievementFrameMixin.lua:93-100`, repeats `Gui/Gui.lua:115-122`)
- **Notes:** `Gui/Collections/AchievementFrame/AchievementFrame.lua` holds only comments.

### GUI-038 KrowiAF_Collections_CategoriesFrameMixin
- **Category:** UI
- **Location:** `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:3-88`
- **Clients:** none (see GUI-035)
- **Shape:** A category list built on a `CreateScrollBoxListLinearView` with `KrowiAF_CategoryButton_Template`. The indent is `2 + (Level-1) * categories.indentation` (`:5-17`) and the scroll speed is `categories.mouseWheelPanScalar` (`:34-35`). `Update` lists the visible categories (`NotHidden`, `AlwaysVisible` or `HasFlexibleData`, with achievement counts above 0) and recurses into children (`:41-88`).
- **Default:** n/a
- **Lifetime:** n/a
- **Writers:** n/a
- **Readers:** n/a
- **Flags:** DUPLICATE (the visible-category rule mirrors the main categories frame; this slice does not establish where that lives)
- **Notes:** `AddManagedScrollBarVisibilityBehavior` is defined but never called (`:19-31,38`). `Update` is called on the mixin table, not an instance (`:122,140`).

### GUI-039 addon.Gui.Guide (DetailSeparator and constants)
- **Category:** STATIC
- **Location:** `Gui/Guide/Guide.lua:2-14,59-62`
- **Clients:** Retail, Classic (both Files lists include `Guide\Guide.xml`)
- **Shape:** `guide.DetailSeparator = " · "` (a middle dot between spaces, `:11`). File locals: `criteriaTypeGarrisonTalent = 198` (`:13`); `maxHiddenCriteria = 32` (`:14`); `tierNames = {"I".."X"}`, roman numerals in every locale, with a fallback to the number (`:59-62`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetPlace` (`:213`); `GetCriteriaTalents` (`:137,142`); `GetTierName` (`:60-62`); `Gui/Guide/Content.lua:140`
- **Flags:** none
- **Notes:** none

### GUI-040 Guide NPC name cache (npcNames)
- **Category:** RUNTIME
- **Location:** `Gui/Guide/Guide.lua:269-311`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  npcNames = { [npcId: number] = name: string }  -- localized name the client gave
  ```
  It is filled from `C_TooltipInfo.GetHyperlink("unit:Creature-0-0-0-0-<npcId>-0000000000").lines[1].leftText`, after `canaccesstable` / `canaccessvalue` checks (`:253-267`). The data's English `step.Name` is used while the cache is empty (`:274-280`).
- **Default:** `{}` (`:271`)
- **Lifetime:** session
- **Writers:** `GetNpcName` (`:275-277`); `guide.RequestNpcNames` (`:303`), called once at the end of the login load (`Data/Data.lua:168-171`)
- **Readers:** `GetNpcName`; `guide.GetNpcNames` (`:284-292`), used as part of the expanded-row cache key (GUI-043)
- **Flags:** none
- **Notes:** On clients without `C_TooltipInfo` (`:254`), names always stay English.

### GUI-041 Guide game-API reads
- **Category:** EXTERNAL
- **Location:** `Gui/Guide/Guide.lua:28-30,97-148,205-236,253-267,321-344`
- **Clients:** Retail, Classic (each call guarded for missing API)
- **Shape:** Read-only calls, results not stored except the NPC names (GUI-040):
  - `UnitFactionGroup` (`:29`) and `UnitClass` (`:319`);
  - `C_Garrison.GetTalentTreeIDsByClassID` (`:101`), `C_Garrison.GetTalentTreeInfo` (`:112`) and `C_Garrison.GetTalentInfo` (`:142`);
  - `GetAchievementCriteriaInfo(id, i, true)` under `pcall`, up to 32 criteria (`:137-146`), and `GetAchievementInfo` (`:169`);
  - `C_CurrencyInfo.GetCurrencyInfo` (`:82`);
  - `C_Map.GetMapInfo` (`:206`) and `C_Map.GetAreaInfo` (`:231`);
  - `C_Spell.GetSpellName` and `C_Spell.GetSpellTexture` (`:216-226`);
  - `C_AreaPoiInfo.GetAreaPOIInfo` (`:336`);
  - `C_TooltipInfo.GetHyperlink` (`:257`).
- **Default:** none
- **Lifetime:** per render
- **Writers:** not found
- **Readers:** `guide.GetLines` and helpers
- **Flags:** none
- **Notes:** The talent research state is computed from garrison data, not from `achievement.IsCompleted`, which the comment calls a display cache (`:167-169`).

### GUI-042 Guide line list (guide.GetLines result)
- **Category:** RUNTIME
- **Location:** `Gui/Guide/Guide.lua:17-25,150-203,238-243,313-350`
- **Clients:** Retail, Classic
- **Shape:** Built fresh on every call from `achievement.Guide` (steps from `Api/GuideDataBuilder.lua`), filtered by the player's faction: a step without `Faction` shows to both (`:17-25`), and a neutral player sees none of the faction steps (`:27-30`). Each step type gives:
  - **Travel:** "Go to `<area>`" plus the spell, or "Travel `<spell>`".
  - **Npc:** "Talk to `<npc>`" plus the place, with a waypoint.
  - **Poi / Area:** "Go to `<name>`", or "Go to the marked spot", plus the place, with a waypoint.
  - **Criteria:** the garrison research lines (tiers still missing, then the target talents with their state).
  - **Tip:** the data's text.

  Schema:
  ```
  { {
      Kind: "Travel"|"Npc"|"Poi"|"Area"|"Tiers"|"Criteria"|"Tip",
      Number: number,            -- 1-based, after filtering
      Text: string,
      Details: {string}?,        -- place "<map> · x.x, y.y", spell, talents, state
      State: "researched"|"researching"|"locked"|"cost"|"not-yet"|nil,  -- Criteria only
      Waypoint: {MapId, X, Y, PoiId?, Title}?   -- X/Y in percent 0-100
  } }
  ```
- **Default:** none
- **Lifetime:** per call
- **Writers:** `guide.GetLines`
- **Readers:** the tooltip section (GUI-033); `Content.Render` (`Gui/Guide/Content.lua:163`); the menu entry (`Gui/Guide/MenuEntry.lua:16`); `Tests/Guide.lua`
- **Flags:** none
- **Notes:** `guide.GetTalentState` (`:35-56`) and `guide.GetSteps` are also called by `Tests/Guide.lua:44,303-306`.

### GUI-043 Guide content layout (Content constants, pools, GuideBlock)
- **Category:** UI
- **Location:** `Gui/Guide/Content.lua:13-21`, `Gui/Guide/Content.lua:23-38`, `Gui/Guide/Content.lua:40-108` (pool element factories: the icon and link action buttons at `Gui/Guide/Content.lua:87` and `Gui/Guide/Content.lua:97`), `Gui/Guide/Content.lua:155-237` (the `GuideBlock` frame at `Gui/Guide/Content.lua:221`)
- **Clients:** Retail, Classic
- **Shape:**
  - **Constants:** `numberWidth=18`, `textIndent=24`, `stepGap=8`, `detailGap=1`, `iconSize=16`, `iconGap=4`, `linkHeight=14`. The icon atlases are MapPin/Poi = "Waypoint-MapPin-Untracked" and TomTom = "Navigation-Tracked-Arrow" (`:13-20`).
  - **Pools on each target frame:** `frame.GuideNumbers / GuideHeadlines / GuideDetails / GuideIcons / GuideLinks / GuideSeparators = {Used: number, [i]: region}` (`:21-38`), plus `frame.NumGuideLines` and `frame.NumGuideButtons` (`:202`).
  - **Action style:** `guides.actionStyle` (`Settings/Declarations.lua:47`; Icons=1 default, Links=2, `Settings/Enum.lua:12`). Icons sit at the right of the headline; links are gold text on a line of their own.
  - **Expanded-row block:** `objectives.GuideBlock`, created once per objectives frame, with `CacheKey` and `CachedHeight` (`:211-237`). It shows only when `guides.expandedRow` is on (default false). It re-renders only when the key changes. The key is "id:width:actionStyle:waypointProvider:InCombatLockdown:TomTom loaded:npcNames" (`:228-229`).
- **Default:** pools created on first render
- **Lifetime:** session
- **Writers:** `content.Render`; `content.DisplayUnderObjectives`
- **Readers:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:321`; `Tests/Guide.lua:51-54,459,546`
- **Flags:** none
- **Notes:** The action hovers use `Krowi_Tooltip`, not `GameTooltip`, for taint reasons (`:67-77`).

### GUI-044 KrowiAF_GuidePanel
- **Category:** UI
- **Location:** `Gui/Guide/Panel.lua:1-137`
- **Clients:** Retail, Classic
- **Shape:** A named `TooltipBackdropTemplate` frame, created lazily (`panel.Frame`, `:58-91,103`). It is 320 wide with padding 12 and a title gap of 10 (`:11-13`), has strata `HIGH` and is clamped to the screen. It shows the achievement's name as its title, and the guide content (GUI-043) below it. Fields:
  ```
  panel.Frame.OwnerButton: Button   -- the list row
  panel.Frame.Achievement: achievement object
  panel.Frame.OwnerWindow: frame    -- from addon.Gui.GetOwnerWindow
  panel.Frame.Pinned: true?
  ```
  Hovering the row icon shows it unpinned, when `guides.mouseoverShow` is on (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:175-189`). A click on the icon, or "Open guide" in the menu, pins it, and the same row again closes it (`:116-124`). Only a pinned panel can be dragged (`:43-47`). It closes when the owner window hides, when the row scrolls away or shows another achievement (OnUpdate, `:51-56`), on Escape, and through its close button (`:80-82`). It shares the spot beside the row with the reward preview (`addon.Gui.AnchorSidePanel`, `Gui/SidePanels.lua:42`).
- **Default:** not created until first use
- **Lifetime:** session; the position is not saved
- **Writers:** `panel:ShowUnpinned`, `TogglePin`, `HideIfUnpinned`, `Close`
- **Readers:** `AchievementButtonExtraIconFactory.lua:178-193`; `Options/Layout.lua:478-481`; `Options/Window/Help/ShowMe.lua:251`; `Tests/Guide.lua:51`
- **Flags:** none
- **Notes:** A drag position is lost on the next show, because `AnchorSidePanel` re-anchors the panel (`:109`).

### GUI-045 Guide panel combat events and OnUpdate
- **Category:** EXTERNAL
- **Location:** `Gui/Guide/Panel.lua:22-37,68-71`
- **Clients:** Retail, Classic
- **Shape:** `PLAYER_REGEN_DISABLED` re-renders the shown panel one frame later (`C_Timer.After(0)`). `PLAYER_REGEN_ENABLED` re-renders it at once. Both are registered for the life of the frame (`:70-71`). `OnUpdate` runs while the panel is shown.
- **Default:** none
- **Lifetime:** session, from the panel's first use
- **Writers:** `Create` (`:68-71`)
- **Readers:** `OnEvent` (`:31-37`)
- **Flags:** none
- **Notes:** none

### GUI-046 Guide waypoint actions and providers
- **Category:** RUNTIME
- **Location:** `Gui/Guide/Waypoint.lua:10-110`
- **Clients:** Retail, Classic
- **Shape:** Availability is `{MapPin: boolean, Poi: boolean, TomTom: boolean, Combat: boolean}` (`:17-23`). Actions are `{ {Kind = "MapPin"|"Poi"|"TomTom", Text: string, Enabled: boolean, Func: function?} }` (`:62-105`). The setting `guides.waypointProvider` decides which are offered (`Settings/Declarations.lua:53`; Both=1 default, MapPin=2, TomTom=3, `Settings/Enum.lua:13`). The chosen provider is always offered, disabled with its reason. "Both" offers every provider that can act, and the map pin with its reason when none can (`:88-105`). Map pins and portal POIs are disabled in combat (`:64-74`).
- **Default:** none
- **Lifetime:** per call
- **Writers:** `waypoint.GetActions` / `GetCurrentActions`
- **Readers:** `Gui/Guide/Content.lua:168`; `Gui/Guide/MenuEntry.lua:18`; `Features/EventReminders/Timeline/Timeline.lua:753,766`
- **Flags:** none
- **Notes:** none

### GUI-047 Guide waypoint placement calls (map pin, super-track, TomTom)
- **Category:** EXTERNAL
- **Location:** `Gui/Guide/Waypoint.lua:12-14,28-60`
- **Clients:** Retail, Classic (guarded by API checks)
- **Shape:** Calls made from the player's click:
  - `C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(...))` and `C_SuperTrack.SetSuperTrackedUserWaypoint(true)` (`:28-36`);
  - `C_SuperTrack.SetSuperTrackedMapPin(Enum.SuperTrackingMapPinType.AreaPOI, poiId)` (`:41-46`);
  - `TomTom:AddWaypoint(mapId, x/100, y/100, {title, from = addon title})` (`:58-60`), with TomTom detected through the global `TomTom` (`:12-14`).
- **Default:** none
- **Lifetime:** n/a
- **Writers:** the click handlers
- **Readers:** n/a
- **Flags:** none
- **Notes:** The game's waypoint and super-track state is changed; the addon stores none of it.

### GUI-048 Guide right-click menu entry (addon.Gui.Guide.MenuEntry)
- **Category:** UI
- **Location:** `Gui/Guide/MenuEntry.lua:1-51`
- **Clients:** Retail, Classic
- **Shape:** A section `{Order = 30}` added to the core's menu slot `addon.Slots.AchievementMenu` at load (`:5-7`), after "Go to" and before "Pop Out". It is shown when the achievement has a guide, `guides.rightClickMenu` is on, and either `guides.icon` is on or some step has a waypoint action (`:11-24`). It builds a "Guide" submenu with "Open guide" (only with `guides.icon`) and one button per waypoint action, disabled ones included (`:26-51`). The file-local `actions` carries the actions from `CheckAdd` to `Add` (`:10`).
- **Default:** `actions = nil`
- **Lifetime:** session
- **Writers:** `CheckAdd` (`:15-22`)
- **Readers:** `Add` (`:38`); `Tests/Guide.lua:267`
- **Flags:** none
- **Notes:** none

### GUI-049 Map Verifier range defaults
- **Category:** STATIC
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:8-9`
- **Clients:** Retail, Classic (both Files lists include `MapVerifier\MapVerifier.xml`)
- **Shape:** `RANGE_DEFAULT_START = 1`, `RANGE_DEFAULT_END = 3000`
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetData` (`:79-81`); the range edit boxes (`:970,982`); Apply Range (`:992-993`); Reset Range (`:1224-1227`)
- **Flags:** none
- **Notes:** none

### GUI-050 Map Verifier verdicts (verdictColors, verdictDisplayNames, skipLike, verdictRows)
- **Category:** STATIC
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:11-51`
- **Clients:** Retail, Classic
- **Shape:** `verdictColors` defines the allowed verdict strings and their RGB colours: Zone, StartingZone, City, Continent, Dungeon, Raid, Delve, ClassHall, Battleground, Scenario, TaxiAndAdventure, Error, Skip, Unknown. Short button labels: ClassHall "Class Hall", Battleground "BG", TaxiAndAdventure "Taxi & Adv", StartingZone "Start Zone". `skipLike = {Skip, TaxiAndAdventure, Error, StartingZone}` are the verdicts that expansion mode skips. `verdictRows` is the 3-row button layout (`:47-51`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `UpdateDisplay` (`:229-244`); `FindNext` / `FindPrev` (`:118,149`); `ParseImportCSV` (`:503`); the verdict buttons (`:1137-1155`)
- **Flags:** none
- **Notes:** "Unknown" is display-only: it has no button and is rejected on import (`:503`).

### GUI-051 Map Verifier mapTypeNames
- **Category:** STATIC
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:35-43`
- **Clients:** Retail, Classic
- **Shape:** `{[0]="Cosmic", [1]="World", [2]="Continent", [3]="Zone", [4]="Dungeon", [5]="Micro", [6]="Orphan"}` (the game's `Enum.UIMapType` values, written out)
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `UpdateDisplay` (`:215`)
- **Flags:** none
- **Notes:** none

### GUI-052 Map Verifier expansions (expansionColors, expansionRows)
- **Category:** STATIC
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:53-73`
- **Clients:** Retail, Classic
- **Shape:** The allowed expansion strings and their colours: Vanilla, TBC, WotLK, Cata, MoP, WoD, Legion, BfA, SL, DF, TWW, Midnight, Cross. `expansionRows` is the 3-row button layout.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `UpdateDisplay` (`:262`); `ParseImportCSV` (`:506`); the expansion buttons (`:1176-1192`)
- **Flags:** none
- **Notes:** none

### GUI-053 KrowiAF_MapVerifier
- **Category:** PERSISTED
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-89`; declared in `Krowi_AchievementFilter.toc:7`
- **Clients:** Retail, Classic
- **Shape:** A maintainer's tool state for tagging every UiMap id. It is the in-game side of the canonical file `raw/MapVerifier.csv` (`:372-375`; skill `sync-mapverifier`). Its owner is `addon.SavedVariables.MapVerifier` (`SavedVariables/MapVerifier.lua:7-18`), format version 1, which declares all nine keys as this file's (`SavedVariables/MapVerifier.lua:13-16`); the Map Verifier reads and writes the whole table in place through `Whole()` (`SavedVariables/MapVerifier.lua:22-29`, `Gui/MapVerifier/MapVerifierMixin.lua:78`).
  ```
  KrowiAF_MapVerifier = {
    Version: number?,        -- 1, stamped by migration 4 on a table that existed then (Settings/Conversion.lua:392-394); a table first made later has none
    Cursor: number,          -- map id currently shown; default 1
    RangeStart: number,      -- default 1; >= 1
    RangeEnd: number,        -- default 3000; >= RangeStart
    Maps: { [uiMapId] = verdict: string },          -- GUI-050 names except Unknown; example [84] = "City"
    Links: { [uiMapId] = primaryUiMapId: number },  -- this map is a subzone of the primary; a primary is never itself linked
    Expansions: { [uiMapId] = expansion: string },  -- GUI-052 names; a linked map inherits its primary's when absent
    NameOverrides: { [uiMapId] = name: string },    -- max 255 chars
    ParentOverrides: { [uiMapId] = parentUiMapId: number },  -- must be a valid map
    Comments: { [uiMapId] = text: string }          -- max 255 chars
  }
  ```
- **Default:** the table itself is made by `Whole()` when absent (`SavedVariables/MapVerifier.lua:22-29`); its fields by `GetData()` on first use (`Gui/MapVerifier/MapVerifierMixin.lua:79-87`; see GUI-M01). The load never makes it (no `Create`, `SavedVariables/MapVerifier.lua:7-17`; `SavedVariables/Owner.lua:174-177`).
- **Lifetime:** saved (`KrowiAF_MapVerifier`, account-wide; no per-character split). It exists only once the tool has been opened (or Escape tests run), since `Whole()`, called only by `GetData()`, is the only creator. A saved `Version` above 1 (a newer KAF's file) detaches the owner: `Whole()` then hands out a stand-in for the session and nothing the tool does is saved (`SavedVariables/Owner.lua:162-173`, `SavedVariables/Owner.lua:88-90`).
- **Writers:** `GetData` through `Whole()` (`Gui/MapVerifier/MapVerifierMixin.lua:77-89`); `UpdateDisplay` / `OnShow` move `Cursor` (`:192,1261`); `NavigateTo` (`:328`); `SetVerdict` (`:335`); `SetExpansion` (`:355`); the parent Set/Clear buttons (`:714,725`); Link / Link to Pin, which also moves the primary's own subzones to the new primary (`:766-771,933-938`); Unlink, which also unlinks the subzones (`:792-797`); name override Set/Clear (`:837-839,851`); comment Set/Clear (`:878-880,892`); Clear Verdict (`:1167`); Clear Expansion (`:1204`); Apply Range / Reset Range (`:992-993,1224-1225`); `ImportCSV`, which wipes and replaces all six maps but keeps Cursor and Range (`:636-645`); migration 4 writes `Version = 1` (`Settings/Conversion.lua:392-394`, from `Settings/Migrations.lua:347`)
- **Readers:** `FindNext` / `FindPrev` / `FindLastTaggedPrimary` / `GetReviewedCount` (`:111-175`); `UpdateDisplay` (`:182-325`); `BuildExportCSV` (`:395-429`); `ImportCSV` (`:623-634`); the owner's format check at `ADDON_LOADED` reads `Version` and reports undeclared keys (`Settings/Migrations.lua:424,446`; `SavedVariables/Owner.lua:153-230`). No other shipped code reads it (grep: only `.claude/skills/sync-mapverifier/` and docs).
- **Flags:** none
- **Notes:** The tool is debug-gated: `mapVerifier.Open()` refuses unless `advanced.debugInfo` is on (`:1273-1277`). It opens from `/kafmapverify` (`Globals.lua:136-139`) and from the Debug section of the General options (`Options/General.lua:542-547`). Players can therefore create it only by turning on debug mode. The data feeds the maintainer's offline zone-data work through the CSV, not the shipped addon at run time. `docs/work/2026-11-25-settings-store/spec.md:142` records the decision to keep it outside the migration runner; since migration 4 the runner only stamps its `Version` (`Settings/Conversion.lua:392-394`), and the owner checks that version at every load (`Settings/Migrations.lua:446`).
- **See also:** SV-008

### GUI-054 Map Verifier valid-id cache (validIds, cachedRangeStart, cachedRangeEnd)
- **Category:** RUNTIME
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:93-109`
- **Clients:** Retail, Classic
- **Shape:** `validIds` is an ascending list of ids in `[RangeStart, RangeEnd]` for which `C_Map.GetMapInfo(id)` returns info. `cachedRangeStart` and `cachedRangeEnd` record the range it was built for, and the cache is rebuilt when the range changes or the list is empty (`:98-100`).
- **Default:** `{}`, nil, nil
- **Lifetime:** session; rebuilt on show, Apply Range, Reset Range and export (`:1257,995,1229,397`)
- **Writers:** `BuildValidIdsCache` (`:96-109`); Apply/Reset set `cachedRangeStart = nil` (`:994,1228`)
- **Readers:** `FindNext`, `FindPrev`, `FindLastTaggedPrimary`, `GetReviewedCount`, `UpdateDisplay` (`:246`), `BuildExportCSV` (`:399`)
- **Flags:** none
- **Notes:** The progress shown is "reviewed / valid" over the cached range, where reviewed means it has a verdict or a link (`:166-175,246-269`).

### GUI-055 Map Verifier CSV format (CSV_COLUMNS, export, import)
- **Category:** STATIC
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:377-646`
- **Clients:** Retail, Classic
- **Shape:** Columns `id,name,mapType,parentMapID,verdict,expansion,link,parentOverride,nameOverride,comment` (`:377`).
  - **Export** writes one row for every id that is valid in range or appears in any saved map, sorted. `name`, `mapType` and `parentMapID` come live from `C_Map.GetMapInfo` ("?" when unknown). A linked row's `expansion` falls back to its primary's (`:395-429`). Values are quoted RFC-4180 style when they contain `,` `"` or newlines (`:379-385`).
  - **Import** checks that the header has every column. It rejects ids that are not positive integers or appear twice, unknown verdicts or expansions, a non-numeric `link` or `parentOverride`, a link to itself, a link to an id with no row, and a link to a linked id. It prints at most 20 errors and writes nothing on error (`:463-539,611-622`). Otherwise it builds the tables, keeping a linked row's own expansion only when it differs from its primary's (`:541-566`). It prints the counts of rows added, changed and removed per table, asks for confirmation, then replaces the data (`:568-645`).
- **Default:** n/a
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the Export and Import buttons (`:1233-1251`), through `addon.Gui.TextFrame:Get`
- **Flags:** none
- **Notes:** The comment says the rules match `Sync-MapVerifier.ps1` in the repo (`:462`).

### GUI-056 KrowiAF_MapVerifierFrame
- **Category:** UI
- **Location:** `Gui/MapVerifier/MapVerifier.xml:4-13`, `Gui/MapVerifier/MapVerifierMixin.lua:179-180`, `Gui/MapVerifier/MapVerifierMixin.lua:649-1280` (among the controls: the parent-override edit box and its Set button at `Gui/MapVerifier/MapVerifierMixin.lua:694` and `Gui/MapVerifier/MapVerifierMixin.lua:701`, Import and Export at `Gui/MapVerifier/MapVerifierMixin.lua:1233` and `Gui/MapVerifier/MapVerifierMixin.lua:1243`)
- **Clients:** Retail, Classic
- **Shape:** A named frame from `KrowiAF_MapVerifier_Template` (`ButtonFrameTemplate`, 500x892, toplevel, centred), created on the first `Open()` (`:1278`). The file-local `mapVerifierFrame` holds it (`:180,650`). Its controls, all built in `OnLoad`:
  - 10 info lines;
  - edit box + buttons for: remap parent, link to id (with Unlink and a "suggest last tagged primary" button), name override, comment, "Pin to ID" / "Link to Pin", range, and jump to id;
  - 4 check buttons (GUI-057);
  - Prev, Open World Map and Next;
  - verdict buttons and Clear Verdict;
  - expansion buttons and Clear Expansion;
  - Reset Range, Export and Import.

  The title is "Map Verifier" (through `TitleText` on Classic, `SetTitle` on Retail, `:658-662`). It is registered for Escape (`:652`) and made movable (`:653`).
- **Default:** hidden; centred
- **Lifetime:** session
- **Writers:** `OnLoad`, `OnShow`, `UpdateDisplay`
- **Readers:** `Tests/Escape.lua:266,348`; `.luarc.json:124`
- **Flags:** UNCLEAR (Hypothesis: "Pin to ID" / "Link to Pin", `:899-948`, is a second copy of the Link button's code, `:744-780`, kept for a workflow of pasting an id from a map pin; it writes the same `Links` table)
- **Notes:** Position: `addon.MakeMovable(self, "MapVerifier", nil, "CENTER")` saves a drag only when a setting `window.rememberPosition.mapVerifier` is declared, and none is (`Gui/MovableFrames.lua:47-50`; `Settings/Declarations.lua` has none). So `SetFrameToLastPosition(self, "MapVerifier")` on every show (`:1256`) finds no saved entry and calls `ResetPosition`, which centres it (`:1266-1269`): the frame re-centres on every show. Nothing writes `RememberLastPosition.MapVerifier`, so an entry left by an older version would still be applied. The read makes an empty `RememberLastPosition` table in `KrowiAF_SavedData` when there is none (`savedData.Table`, `Gui/Gui.lua:444`). The frame ignores the `window.movable` setting and is always movable.

### GUI-057 Map Verifier mode check buttons
- **Category:** UI
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:1034-1080`
- **Clients:** Retail, Classic
- **Shape:**
  - `UnreviewedCheck` ("Next skips already-reviewed IDs", default unchecked);
  - `ExpansionModeCheck` ("Expansion mode: only reviewed non-Skip maps", unchecked): navigation visits only maps with a verdict that is not skip-like, and "unreviewed" then means "no expansion";
  - `AutoAdvanceTypeCheck` ("Auto-advance after setting type", checked);
  - `AutoAdvanceExpansionCheck` ("Auto-advance after setting expansion", unchecked).
- **Default:** as listed (`:1038,1050,1062,1074`)
- **Lifetime:** session; not saved, so they reset every reload
- **Writers:** the player
- **Readers:** `SetVerdict` (`:336-339`); `SetExpansion` (`:356-359`); Link and Pin (`:772-773,939-940`); Prev / Next (`:1095,1121-1122`)
- **Flags:** none
- **Notes:** Link and Pin always advance to the next id, whatever the auto-advance boxes say (`:774-779,941-946`).

### GUI-058 StaticPopupDialogs["KrowiAF_ConfirmMapVerifierImport"] and the import confirmation
- **Category:** EXTERNAL
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:589-609`
- **Clients:** Classic writes into Blizzard's global `StaticPopupDialogs` table and calls `StaticPopup_Show` (`:590-601`). Retail uses `StaticPopup_ShowCustomGenericConfirmation{referenceKey = "KrowiAF_ConfirmMapVerifierImport"}` (`:603-607`).
- **Shape:** `{text, button1 = YES, button2 = NO, OnAccept = callback, hideOnEscape = 1, timeout = 0, whileDead = 1, wide = 1}`, rewritten on every import
- **Default:** none
- **Lifetime:** session
- **Writers:** `ConfirmImport`
- **Readers:** Blizzard's StaticPopup code
- **Flags:** none
- **Notes:** The branch is on `addon.Util.IsClassicWithAchievements`, not `IsModern`.

### GUI-059 Map Verifier world map control
- **Category:** EXTERNAL
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:322-324,1104-1114`
- **Clients:** Retail, Classic
- **Shape:** While the world map is shown, every `UpdateDisplay` calls `WorldMapFrame:SetMapID(cursorId)` (`:322-324`). "Open World Map" calls `WorldMapFrame:Show()` and then `SetMapID` (`:1108-1114`).
- **Default:** none
- **Lifetime:** n/a
- **Writers:** n/a
- **Readers:** n/a
- **Flags:** none
- **Notes:** These calls make a Blizzard frame show and refresh from addon code, which the repo's taint rules flag (`.claude/rules/taint.md`). The tool is debug-only.

## Migrations

### GUI-M01 KrowiAF_MapVerifier defaults
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:77-89`
- **Trigger:** if nil then set, on every `GetData()` call
- **What it does:** `addon.SavedVariables.MapVerifier.Whole()` creates `KrowiAF_MapVerifier` as `{}` if nil, without a `Version` (`SavedVariables/MapVerifier.lua:22-29`); `GetData` then sets each missing field: `Cursor=1`, `RangeStart=1`, `RangeEnd=3000`, and `Maps`, `NameOverrides`, `ParentOverrides`, `Links`, `Expansions`, `Comments` as `{}` (`Gui/MapVerifier/MapVerifierMixin.lua:79-87`). It deletes nothing. While the owner is detached (a saved `Version` above 1), the defaults go into the session's stand-in instead.
- **Saved variable(s):** `KrowiAF_MapVerifier`
- **Runs:** every time any Map Verifier function reads the data (on show and on every action), never at login

### GUI-M02 Map Verifier cursor auto-correction
- **Location:** `Gui/MapVerifier/MapVerifierMixin.lua:189-194,1258-1262`
- **Trigger:** the saved `Cursor` is not a valid map id on this client
- **What it does:** sets `Cursor` to the next valid id after `Cursor - 1` within the cached range, and leaves it unchanged when there is none
- **Saved variable(s):** `KrowiAF_MapVerifier.Cursor`
- **Runs:** on every show and every `UpdateDisplay`

### GUI-M03 Calendar default position written
- **Location:** `Gui/AchievementCalendar/Frame/FrameMixin.lua:274-280` (called from `Gui/Gui.lua:445-447`), through `addon.SavedVariables.SavedData.SetPosition` (`SavedVariables/SavedData.lua:225-232`)
- **Trigger:** `KrowiAF_SavedData.RememberLastPosition.Calendar` is nil when the calendar loads; also the Reset button and turning off "Remember frame position" (`Options/Layout.lua:363-367,568-577`)
- **What it does:** `SetPosition("Calendar", ...)` creates `KrowiAF_SavedData.RememberLastPosition` if nil, then overwrites `.Calendar` with `{X = 150, Y = -80}`. Any earlier position, including its `Point`, is lost. On the load path the table already exists: `SetFrameToLastPosition` made it empty on its read (`savedData.Table`, `Gui/Gui.lua:444`) before calling `ResetPosition`.
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at `Blizzard_AchievementUI` load when the key is missing, and on the player's reset actions

## Suggestion candidates

### GUI-C01 Calendar shows achievements this character never earned
- **Current behaviour:** Every completed achievement on the account appears on every character's calendar, dated at the account's first completion when this character has no own date (GUI-013, `SavedVariables/Achievements.lua:166`), and these count toward the month totals.
- **Proposed behaviour:** Show this character's earned dates by default, and mark others' achievements (or add a toggle "Include achievements earned by other characters").
- **Why more intuitive for the player:** A character's calendar then shows that character's history; the current totals overstate it.
- **Impact on existing saved data:** none; the data already holds `EarnedBy[characterId]` and `FirstCompletedOn`.
- **Risk:** Players who use the calendar as an account-wide history lose that unless the toggle exists. Account-wide achievements need a rule for which date they show.

### GUI-C02 Calendar error when an achievement is earned with a day selected
- **Current behaviour:** With the calendar open and a day selected, earning an achievement raises a Lua error one second later, because `SetSelectedDay` is called but does not exist (GUI-011, `FrameMixin.lua:239`).
- **Proposed behaviour:** Keep the selected day selected and refresh its list without an error.
- **Why more intuitive for the player:** No error popup, and the side list shows the new achievement.
- **Impact on existing saved data:** none
- **Risk:** none

### GUI-C03 Other-faction line uses the Required For icon option
- **Current behaviour:** Whether the tooltip's "Other faction" line shows the current-character icon follows `tooltips.showCurrentCharacterIconsRequiredFor` (GUI-028, `Gui/AchievementTooltip/OtherFaction.lua:32`).
- **Proposed behaviour:** Give it its own option, or name the existing option so it covers both sections.
- **Why more intuitive for the player:** Changing a "Required for" option silently changes another section.
- **Impact on existing saved data:** A new option would copy the current value of the Required For option.
- **Risk:** low

### GUI-C04 Most Progress faction label
- **Current behaviour:** In "Most progress", a character of the other faction gets " (`addon.L[<number>]`)" after its name (GUI-032, `MostProgress.lua:121`). This is not the faction name that "Earned by" shows.
- **Proposed behaviour:** Show "(Alliance)" or "(Horde)" as "Earned by" does.
- **Why more intuitive for the player:** The two sections then label characters the same way.
- **Impact on existing saved data:** none
- **Risk:** none

### GUI-C05 Transmog objectives reorder or drop a tooltip line
- **Current behaviour:** When item data loads late, the transmog slot lines end up at the bottom of the tooltip, after "Most progress" and the guide. "Collecting data" stays, and the last line of the tooltip is dropped. Every copied line becomes a two-column line (GUI-030).
- **Proposed behaviour:** Fill the transmog lines in place under "Objectives progress" and remove only the "Collecting data" line.
- **Why more intuitive for the player:** The sections stay in a fixed order, and no line goes missing.
- **Impact on existing saved data:** none
- **Risk:** none

### GUI-C06 "Added in version" shows the game's current version for uncurated achievements
- **Current behaviour:** Achievements without curated version data show the client's current build (for example the patch the player is on) as "Added in version" (GUI-024).
- **Proposed behaviour:** Show "Unknown" or "New, not yet catalogued" instead.
- **Why more intuitive for the player:** The current build can be wrong for an old achievement that is only missing from the data.
- **Impact on existing saved data:** none
- **Risk:** It loses the hint that the achievement is new in this patch, if that was the intent.

### GUI-C07 Map Verifier ships to players
- **Current behaviour:** A developer tool for tagging map ids (GUI-053, GUI-056) ships to every player and opens with debug mode on (`/kafmapverify`, or the options Debug section). It writes its own account-wide saved variable.
- **Proposed behaviour:** Keep it out of the player build (a separate developer addon or a maintainer-only load), or keep it hidden as today.
- **Why more intuitive for the player:** Players who turn on debug mode see a tool that does nothing for them.
- **Impact on existing saved data:** A player's `KrowiAF_MapVerifier` would become orphaned. The maintainer's copy round-trips through `raw/MapVerifier.csv`, so nothing is lost there.
- **Risk:** low; only debug-mode users ever see it.

### GUI-C08 Calendar redraw on reopen with a lock
- **Current behaviour:** With "Lock month" or the lock after clicking an achievement, reopening the calendar shows the old grid without redrawing it (GUI-016). The "today" marker and achievements earned meanwhile while it was closed do not update.
- **Proposed behaviour:** Keep the month, but redraw it on show.
- **Why more intuitive for the player:** The locked month still shows current data.
- **Impact on existing saved data:** none
- **Risk:** none

## Files read
- `Gui/AchievementCalendar/Calendar.lua` full
- `Gui/AchievementCalendar/DayButton/DayButton.xml` full
- `Gui/AchievementCalendar/DayButton/DayButtonMixin.lua` full
- `Gui/AchievementCalendar/Files.xml` full
- `Gui/AchievementCalendar/Frame/Frame.xml` full
- `Gui/AchievementCalendar/Frame/FrameMixin.lua` full
- `Gui/AchievementCalendar/MonthCursor.lua` full
- `Gui/AchievementCalendar/SideFrame/SideFrame.xml` full
- `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua` full
- `Gui/AchievementTooltip/AchievementTooltip.lua` full
- `Gui/AchievementTooltip/AddedInVersion.lua` full
- `Gui/AchievementTooltip/BlizzardDefault.lua` full
- `Gui/AchievementTooltip/DebugInfo.lua` full
- `Gui/AchievementTooltip/Files.xml` full
- `Gui/AchievementTooltip/Guide.lua` full
- `Gui/AchievementTooltip/MostProgress.lua` full
- `Gui/AchievementTooltip/NotObtainable.lua` full
- `Gui/AchievementTooltip/Objectives.lua` full
- `Gui/AchievementTooltip/OtherFaction.lua` full
- `Gui/AchievementTooltip/PartOfAChain.lua` full
- `Gui/AchievementTooltip/RequiredFor.lua` full
- `Gui/AchievementTooltip/Rewards.lua` full
- `Gui/AchievementTooltip/TransmogObjectives.lua` full
- `Gui/Collections/AchievementFrame/AchievementFrame.lua` full (all comments)
- `Gui/Collections/AchievementFrame/AchievementFrame.xml` full
- `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua` full
- `Gui/Collections/Collections.lua` full
- `Gui/Collections/Files.xml` full
- `Gui/Guide/Content.lua` full
- `Gui/Guide/Guide.lua` full
- `Gui/Guide/Guide.xml` full
- `Gui/Guide/MenuEntry.lua` full
- `Gui/Guide/Panel.lua` full
- `Gui/Guide/Waypoint.lua` full
- `Gui/MapVerifier/MapVerifier.xml` full
- `Gui/MapVerifier/MapVerifierMixin.lua` full
- Update to `19ea0037`: the diffs from `71729da4` of `Gui/AchievementCalendar/Frame/FrameMixin.lua`, `Gui/AchievementTooltip/BlizzardDefault.lua`, `Gui/AchievementTooltip/MostProgress.lua`, `Gui/AchievementTooltip/OtherFaction.lua`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua`, `Gui/MapVerifier/MapVerifierMixin.lua`, `Gui/Gui.lua` and `Gui/MovableFrames.lua`; the three tooltip files again in full; for writers and readers `SavedVariables/SavedData.lua`, `SavedVariables/Achievements.lua`, `SavedVariables/MapVerifier.lua` full, `SavedVariables/Owner.lua:60-234`, `Settings/Conversion.lua:40-164,370-426` and `Settings/Migrations.lua:322-361,380-455` skimmed for the owners' load and migration 4

## Notes
- Settings this slice reads, declared in `Settings/Declarations.lua` and inventoried there:
  - calendar: `calendar.firstWeekDay` (`:31`, default -1, replaced at login by the game's `CALENDAR_FIRST_WEEKDAY` in `Options/Layout.lua:15-30`, which may load `Blizzard_Calendar`), `calendar.lockAchievementMonth` (`:32`), `calendar.lockMonth` (`:33`), `calendar.mouseWheelPanScalar` (`:34`);
  - window: `window.calendarButton.offsetX/Y` (`:100-101`), `window.rememberPosition.calendar` (`:108`);
  - guides: `guides.*` (`:47-53`);
  - tooltips: `tooltips.*` (`:70-92`);
  - categories: `categories.indentation` and `categories.mouseWheelPanScalar` (used only by the unloaded Collections code).
- `advanced.experimental.collectionsAchievementWindow` (`Settings/Declarations.lua:26`, account scope, renamed from `Experimental.CollectionsAchievementWindow` in `Settings/Renames.lua:117,196`) has no options row (grep of `Options/`), and its only reader is the unloaded `Gui/Collections/Collections.lua:51`: a dead setting.
- `gui:SetFrameToLastPosition` (`Gui/Gui.lua:439-452`) never checks a frame's "remember position" setting; it applies any stored position. It belongs to the slice that owns `Gui/Gui.lua`.
- `addon.MakeMovable` derives the setting key `window.rememberPosition.<lowerFirst(name)>` from the position key at run time (`Gui/MovableFrames.lua:49`), a string-built settings key.
- The calendar's earn dates are stored at 12:00 of the earn date (`SavedVariables/Achievements.lua:44-53`), and `GetEarnedByCharacterWithinDateRange` falls back to `FirstCompletedOn` (`SavedVariables/Achievements.lua:166`): relevant to the SV slice.
- The `BetterWardrobe` integration (the transmog set link to BetterWardrobe's window) is in `Plugins/BetterWardrobe.lua:3-25` and `Features/RightClickMenu/TransmogSets.lua:10-19`, outside this slice.
- `/kafmapverify` is registered in `Globals.lua:136-139` (`SLASH_KAFMV1`), outside this slice.
- ElvUI skinning hooks the calendar with `hooksecurefunc(KrowiAF_AchievementCalendarFrame, "SetToday", ...)` (`Plugins/ElvUI.lua:540`), so `SetToday` is a public contract for skins (`FrameMixin.lua:327`).
- `KrowiAF_SavedData.CharacterList[guid]` fields read by the tooltip: `Id`, `Name`, `Realm`, `Class`, `Faction` (a numeric enum), `ExcludeFromEarnedByAchievementTooltip`, `ExcludeFromMostProgressAchievementTooltip` (the Exclude flags written by `SavedVariables/SavedData.lua:152-175`, from the Data Manager at `Features/DataManager/Characters.lua:91,99`); `KrowiAF_Achievements.NotCompleted[id][characterId]` = `true` or `{[criteriaIndex] = true|number}` (`SavedVariables/Achievements.lua:87-128`, from `Data/AchievementCache.lua:57,60`).
- Every tooltip, calendar and Collections read of the saved data now goes through the owners in `SavedVariables/` (`SavedData.Get`, `Achievements.Get`, `IsEarnedById`, `GetEarnedByCharacterWithinDateRange`); no file of this slice names `KrowiAF_SavedData`, `KrowiAF_Achievements` or `KrowiAF_MapVerifier` in code any more (one comment, `Gui/AchievementTooltip/MostProgress.lua:20`).
- While migration 4 has not succeeded, the owners read `CharacterList` and the whole of `KrowiAF_Achievements` from session stand-ins (`SavedVariables/Owner.lua:185-209`; `Converts`, `SavedVariables/SavedData.lua:18`, `SavedVariables/Achievements.lua:21`), so the calendar and the Earned by and Most progress tooltips see only what this session wrote: the logged-in character and its own data.