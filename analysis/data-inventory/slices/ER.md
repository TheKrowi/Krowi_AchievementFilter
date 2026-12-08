# Slice ER

## Entries

### ER-001 KrowiAF_EventReminderAlertFrame_Small_OnLoad / KrowiAF_EventReminderAlertFrame_Normal_OnLoad
- **Category:** UI
- **Location:** `Features/EventReminders/AlertFrame/AlertFrame.lua:3-33`
- **Clients:** Retail, Classic (feature files load unconditionally: `Krowi_AchievementFilter.toc:58`, `Features/Files.xml:6`); the texture swap acts on Classic only (`Features/EventReminders/AlertFrame/AlertFrame.lua:4`)
- **Shape:** two global OnLoad functions of the pop-up templates. Small: background `Media/AlertFrameCompact` (coords 0..1), name at LEFT 50, second line at TOP -35 / LEFT 50, glow height 116, shine height 65, icon frame 50x50 at LEFT 5,-1, icon texture 36x36, overlay 50x50 (`Features/EventReminders/AlertFrame/AlertFrame.lua:16-29`). Both: on clients with `IsClassicWithAchievements` the glow, shine and icon overlay use the addon's own `Media/AchievementToast` with fixed tex coords (`Features/EventReminders/AlertFrame/AlertFrame.lua:3-14`).
- **Default:** none (fixed layout values, `Features/EventReminders/AlertFrame/AlertFrame.lua:18-28`)
- **Lifetime:** static
- **Writers:** not found (global functions defined once)
- **Readers:** XML OnLoad of the Normal and Small templates (`Features/EventReminders/AlertFrame/AlertFrame.xml:122`, `Features/EventReminders/AlertFrame/AlertFrame.xml:129`)
- **Flags:** none
- **Notes:** global names written by the addon.

### ER-002 KrowiAF_EventReminderAlertFrame_Template / _Normal_Template / _Small_Template
- **Category:** UI
- **Location:** `Features/EventReminders/AlertFrame/AlertFrame.xml:5-131`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** virtual `ContainedAlertFrame` templates (pop-up look, also inherited by the side buttons). Base: mixin `KrowiAF_EventReminderAlertFrameMixin`, inherits `AlertFrameTemplate`, parent UIParent, hidden, strata DIALOG, anchor BOTTOM (`Features/EventReminders/AlertFrame/AlertFrame.xml:5-8`); animations `animIn` (0.2 s fade in, `Features/EventReminders/AlertFrame/AlertFrame.xml:10-13`) and `waitAndAnimOut` (start delay 4.05 s, 1.5 s fade, hides the frame, `Features/EventReminders/AlertFrame/AlertFrame.xml:14-22`); background texture `Media/AlertFrame` coords top 0 bottom 0.65625 (`Features/EventReminders/AlertFrame/AlertFrame.xml:26-28`); `Name` font string (GameFontHighlight, 1 line, `Features/EventReminders/AlertFrame/AlertFrame.xml:29-35`), `Unlocked` font string (GameFontBlack, 2 lines, the time text, `Features/EventReminders/AlertFrame/AlertFrame.xml:36-42`); `glow` (314x136) and `shine` (67x85) toast textures with their own animations (`Features/EventReminders/AlertFrame/AlertFrame.xml:45-81`); `Icon` frame 116x116 with `Texture` 50x50 and `Overlay` 74x74 (`Features/EventReminders/AlertFrame/AlertFrame.xml:85-109`); scripts OnUpdate, OnEnter (append), OnLeave (append), OnClick (`Features/EventReminders/AlertFrame/AlertFrame.xml:111-116`). Normal size 256x84 (`Features/EventReminders/AlertFrame/AlertFrame.xml:119-124`), Small 256x64 (`Features/EventReminders/AlertFrame/AlertFrame.xml:126-131`).
- **Default:** the template's own values above
- **Lifetime:** static (templates); frames made from them live for the session
- **Writers:** not found
- **Readers:** `eventReminderAlertSystem:Load` picks Normal or Small by `eventReminders.compact` (`Features/EventReminders/AlertSystem.lua:240`); side button templates inherit them (`Features/EventReminders/SideButton/SideButton.xml:4,13,22`)
- **Flags:** none
- **Notes:** the per-alert `duration` passed to `AddAlert` is stored as `frame.duration` (`Features/EventReminders/AlertSystem.lua:75`); how Blizzard's queued system applies it to `waitAndAnimOut` is outside this slice (not found here).

### ER-003 KrowiAF_EventReminderAlertFrameMixin (per pop-up frame state: Event, TimeSinceLastUpdate, duration)
- **Category:** UI
- **Location:** `Features/EventReminders/AlertFrame/AlertFrameMixin.lua:3-86`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** global mixin; each pop-up or side button carries
  ```
  {
    Event: table,               -- the core event object (or a placeholder copy) shown; set by SetEvent
    TimeSinceLastUpdate: number,-- seconds since the time text was redrawn; reset to 0 after each redraw (> 1 s)
    duration: number            -- fade delay given to AddAlert (AlertSystem.lua:75)
  }
  ```
  `SetEvent` sets icon from `event.Icon`, name from `EventDetails.Name`, or `L["Upcoming"] .. ": " .. UpcomingEventDetails.Name`, else `L["Collecting data"]` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:52-64`); `UpdateEventRuntime` writes the second line from `GetRuntimeText` (active) or `L["In"] .. " " .. GetUpcomingText` (upcoming) (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:66-74`), every second via OnUpdate (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:5-11`). Tooltip via `Krowi_Tooltip` only when the name is truncated (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:76-86`). Click: `AlertFrame_OnClick` handles right click (closes), left click opens the event's category (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:39-50`).
- **Default:** `TimeSinceLastUpdate = 0` at `SetEvent` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:63`)
- **Lifetime:** session (frames pooled by Blizzard's alert system or the side-button pool)
- **Writers:** `SetEvent` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:52-64`) via `eventReminderAlertSystem.SetUpAlert` (`Features/EventReminders/AlertSystem.lua:73-76`) and `AddEvent` (`Features/EventReminders/SideButtonSystem.lua:43-47`); `OnUpdate` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:5-11`); side button `Reset` clears `Event` (`Features/EventReminders/SideButton/SideButtonMixin.lua:31`)
- **Readers:** `HandleLeftClick` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:39-42`), `UpdateEventRuntime` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:66-74`), side-button menu (`Features/EventReminders/SideButton/SideButtonMixin.lua:25`), `HideButtonsWithoutEvent` (`Features/EventReminders/SideButtonSystem.lua:49-55`); skins hook `SetUpAlert` (`Plugins/ElvUI/EventReminders.lua:107`, `Plugins/GW2_UI/EventReminders.lua:108`, `Plugins/EllesmereUI/EventReminders.lua:135`)
- **Flags:** none
- **Notes:** the OnUpdate counter accumulates for every shown pop-up and side button. `GetRuntimeText` may refetch a world event's details (writes `event.EventDetails`) when its EndTime is nil (`Features/EventReminders/AlertSystem.lua:410-419`).

### ER-004 addon.EventReminders.ShowCategory (temporary category note)
- **Category:** UI
- **Location:** `Features/EventReminders/AlertFrame/AlertFrameMixin.lua:21-37`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** function; plays `SOUNDKIT.IG_CHARACTER_INFO_TAB`, loads `Blizzard_AchievementUI` if needed, calls `KrowiAF_SelectCategory(category)` (`Api/API.lua:87`), and when the shown category has 0 achievements sets `KrowiAF_AchievementsFrame.Text` to `L["Category shown temporarily"]` with the event name (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:32-36`).
- **Default:** none
- **Lifetime:** static (function); the note text is session UI state on `KrowiAF_AchievementsFrame`
- **Writers:** not found
- **Readers:** pop-up/side-button left click (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:41`), timeline bar or lane click (`Features/EventReminders/Timeline/Timeline.lua:641`)
- **Flags:** none
- **Notes:** the name passed is `EventDetails.Name`, else `UpcomingEventDetails.Name`, else `event.Name` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:40-41`); from the timeline it is the lane title.

### ER-005 blizzardX / blizzardY / blizzardSpacing
- **Category:** STATIC
- **Location:** `Features/EventReminders/AlertSystem.lua:32-33`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** numbers: Blizzard's own `AlertFrame` anchor offset on UIParent (0, 128) and its toast spacing (10).
- **Default:** `0`, `128`, `10` (`Features/EventReminders/AlertSystem.lua:32-33`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GiveBack` (`Features/EventReminders/AlertSystem.lua:133,138`), `IsFollowing` (`Features/EventReminders/AlertSystem.lua:164`), `Restack` (`Features/EventReminders/AlertSystem.lua:188`)
- **Flags:** DUPLICATE (the same numbers are the defaults of `eventReminders.popUps.offsetX` 0, `eventReminders.popUps.offsetY` 128 and `eventReminders.popUps.spacing` 10, `Features/EventReminders/Options.lua:45,46,62`)
- **Notes:** the restack treats "grow Up with spacing 10" as Blizzard's own layout and then leaves the toasts alone (`Features/EventReminders/AlertSystem.lua:188-192`).

### ER-006 placedX / placedY
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:34`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** two numbers: where the addon last put Blizzard's `AlertFrame` under "Every alert"; nil while it is where Blizzard put it.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:34`)
- **Lifetime:** session
- **Writers:** `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:211`), `GiveBack` (`Features/EventReminders/AlertSystem.lua:140`)
- **Readers:** `IsFollowing` (`Features/EventReminders/AlertSystem.lua:164,168`), `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:217`)
- **Flags:** DUPLICATE (copy of `eventReminders.popUps.offsetX`/`offsetY` at the moment they were applied, `Features/EventReminders/Options.lua:45-46`)
- **Notes:** none

### ER-007 restacked
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:35`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean: the game's showing toasts carry anchor points set by the addon, not Blizzard.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:35`)
- **Lifetime:** session
- **Writers:** `GiveBack` (`Features/EventReminders/AlertSystem.lua:134`), `Restack` (`Features/EventReminders/AlertSystem.lua:192`)
- **Readers:** `GiveBack` (`Features/EventReminders/AlertSystem.lua:132`), `Restack` (`Features/EventReminders/AlertSystem.lua:189`)
- **Flags:** none
- **Notes:** none

### ER-008 eventReminderAlertSystem.Triggers (triggers)
- **Category:** STATIC
- **Location:** `Features/EventReminders/AlertSystem.lua:53-62`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** built once at file load: for each channel (`popUps`, `chatMessages`) and moment (`onLogin`, `onReload`, `onEventStart`) two triggers, an active one and an "Upcoming" one, each field the settings key it reads.
  ```
  {
    ["popUps.onLogin"] = {                        -- also onReload, onEventStart; and chatMessages.*
      Show = "eventReminders.popUps.onLogin.show",
      ShowInInstances = "eventReminders.popUps.onLogin.showInInstances",
      ShowOnlyWhenTimeDataIsAvailable = "eventReminders.popUps.onLogin.showOnlyWhenTimeDataIsAvailable"
    },
    ["popUps.onLoginUpcoming"] = {Show = "...onLoginUpcoming.show", ShowInInstances = "...onLoginUpcoming.showInInstances"}
  }
  ```
  `TriggerOn` reads the setting when the field is a string, else uses the field's value as is (tests pass fixed values) (`Features/EventReminders/AlertSystem.lua:45-51`).
- **Default:** as built (`Features/EventReminders/AlertSystem.lua:54-61`)
- **Lifetime:** static
- **Writers:** not found after load in play; the events suite's login stories swap the four event-start triggers and put them back (`Tests/Events.lua:597-600,619-621`, TEST-050)
- **Readers:** `OnEnteringWorld` (`Features/EventReminders/EventReminders.lua:30-33`), `RemindOnRefresh` (`Features/EventReminders/AlertSystem.lua:663,666`), `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531-534`), `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598-599`), the OnPlayerEnteringWorld functions (`Features/EventReminders/AlertSystem.lua:767,772,801,809`)
- **Flags:** none
- **Notes:** none

### ER-009 eventReminderAlertSystem.Holder (the pop-ups' own alert container)
- **Category:** UI
- **Location:** `Features/EventReminders/AlertSystem.lua:232-239`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); made only while `eventReminders.enabled` is on at ADDON_LOADED (`Features/EventReminders/AlertSystem.lua:227-229`)
- **Shape:** unnamed 10x10 frame on UIParent with `AlertContainerMixin` mixed in and `OnLoad` run; on Classic its `OnEvent` is set as script (`Features/EventReminders/AlertSystem.lua:236-238`). Placed BOTTOM of UIParent at (offsetX, offsetY) under "Only event reminders" or while following another addon (`Features/EventReminders/AlertSystem.lua:173-174`, `Features/EventReminders/AlertSystem.lua:220-221`), or hung at the end of Blizzard's toast stack under "Every alert" (`Features/EventReminders/AlertSystem.lua:195-196`). Its alerts are disabled with reason `"KrowiAF_EventTimeline"` while the timeline is open (`Features/EventReminders/AlertSystem.lua:304`), and mirror `AlertFrame:SetAlertsEnabled` (`Features/EventReminders/AlertSystem.lua:245-247`).
- **Default:** position per settings at `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:201-224`)
- **Lifetime:** session; position not persisted beyond the settings
- **Writers:** `Load` (`Features/EventReminders/AlertSystem.lua:232-239`), `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:220-221`), `Restack` (`Features/EventReminders/AlertSystem.lua:195-196`), `IsFollowing` (`Features/EventReminders/AlertSystem.lua:173-174`), `HoldBack` (`Features/EventReminders/AlertSystem.lua:304`)
- **Readers:** `IsFollowing` (`Features/EventReminders/AlertSystem.lua:164`), `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:202`), `HoldBack` (`Features/EventReminders/AlertSystem.lua:301`); `Tests/Features.lua:41`
- **Flags:** none
- **Notes:** none

### ER-010 eventReminderAlertSystem.Template
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:240`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** string, `"KrowiAF_EventReminderAlertFrame_Small_Template"` or `"..._Normal_Template"`.
- **Default:** chosen from `eventReminders.compact` at load (`Features/EventReminders/AlertSystem.lua:240`)
- **Lifetime:** session (set once at `Load`)
- **Writers:** `Load` (`Features/EventReminders/AlertSystem.lua:240`)
- **Readers:** `Load` (`Features/EventReminders/AlertSystem.lua:241`), `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:262`)
- **Flags:** DUPLICATE (derived from `eventReminders.compact`, `Features/EventReminders/Options.lua:37`)
- **Notes:** a change of Compact takes effect only after a reload (row says reload required, `Features/EventReminders/Options.lua:229`).

### ER-011 eventReminderAlertSystem.SubSystem
- **Category:** UI
- **Location:** `Features/EventReminders/AlertSystem.lua:241-242`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** Blizzard queued alert subsystem in the Holder: template ER-010, setup `SetUp`, max shown `eventReminders.popUps.maxAlerts`, max queued 100; its `AdjustAnchors` replaced by the addon's own stacking by grow direction and spacing (`Features/EventReminders/AlertSystem.lua:83-91`).
- **Default:** none until `Load`
- **Lifetime:** session
- **Writers:** `Load` (`Features/EventReminders/AlertSystem.lua:241-242`); `HideAlerts` sets `queuedAlerts = nil` (`Features/EventReminders/AlertSystem.lua:290`)
- **Readers:** `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:259`), `AddAlert` (`Features/EventReminders/AlertSystem.lua:268`), `EnumerateAlerts` (`Features/EventReminders/AlertSystem.lua:278`), `ShowPlaceholders` (`Features/EventReminders/AlertSystem.lua:322`); `Features/EventReminders/Help.lua:15`; `Tests/PopUps.lua:54`
- **Flags:** none
- **Notes:** `maxAlerts` is read only here, at load: a change takes effect after a reload, though its row says nothing about a reload (`Features/EventReminders/Options.lua:492-496`). `AddAlert` returns false when the feature did not start (`Features/EventReminders/AlertSystem.lua:268-270`).

### ER-012 eventReminderAlertSystem.FollowSubSystem
- **Category:** UI
- **Location:** `Features/EventReminders/AlertSystem.lua:257-265`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** a second queued alert subsystem added to Blizzard's `AlertFrame` (same template, max, queue 100), made once, the first time a pop-up is added while following another addon that places the alerts.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:261`)
- **Lifetime:** session
- **Writers:** `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:262`), `HideAlerts` (`Features/EventReminders/AlertSystem.lua:290`)
- **Readers:** `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:264`), `EnumerateAlerts` (`Features/EventReminders/AlertSystem.lua:278`); `Tests/PopUps.lua:48,54`
- **Flags:** none
- **Notes:** this calls `AlertFrame:AddQueuedAlertFrameSubSystem`, which the workspace rules forbid (shared CLAUDE.md, "Never AlertFrame:AddQueuedAlertFrameSubSystem"); it is reached only in follow mode. `EnumerateAlerts` iterates `{self.SubSystem, self.FollowSubSystem}` with `next`, so a nil FollowSubSystem simply ends the list (`Features/EventReminders/AlertSystem.lua:278`).

### ER-013 eventReminderAlertSystem.Following
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:160-176`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean: another addon (ElvUI, GW2_UI, EllesmereUI's mover, Dominos Roll) moved `AlertFrame` away from both Blizzard's spot and the addon's; once true it stays true for the session.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:161`)
- **Lifetime:** session (sticky)
- **Writers:** `IsFollowing` (`Features/EventReminders/AlertSystem.lua:167`)
- **Readers:** `IsFollowing` (`Features/EventReminders/AlertSystem.lua:161`), so `Restack` (`Features/EventReminders/AlertSystem.lua:184`), `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:203,212`), `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:258`); the options' location rows grey out and show a note (`Features/EventReminders/Options.lua:153-155,438-473`)
- **Flags:** none
- **Notes:** detection compares `AlertFrame:GetPoint(1)`; when any point value is secret it counts as "not at" the spot, i.e. following (`Features/EventReminders/AlertSystem.lua:145-156`). Once following, the Holder is placed at the options' offsets (`Features/EventReminders/AlertSystem.lua:173-174`).

### ER-014 eventReminderAlertSystem.AppliesTo
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:207`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number, `addon.EventReminders.Enum.PopUpsAppliesTo` (1 Every alert, 2 Only event reminders).
- **Default:** nil until `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:207`)
- **Lifetime:** session
- **Writers:** `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:207`)
- **Readers:** `Restack` (`Features/EventReminders/AlertSystem.lua:184`), `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:208`)
- **Flags:** DUPLICATE (copy of setting `eventReminders.popUps.appliesTo`, `Features/EventReminders/Options.lua:41`)
- **Notes:** not refreshed while following (`ApplyLocation` returns before `Features/EventReminders/AlertSystem.lua:207` when `IsFollowing`).

### ER-015 AlertFrame hooks and AlertFrame placement
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/AlertSystem.lua:209-210`, `Features/EventReminders/AlertSystem.lua:243-252`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); `SetBaseAnchorFrame`/`ResetBaseAnchorFrame` only where they exist (Retail) (`Features/EventReminders/AlertSystem.lua:249`)
- **Shape:** `hooksecurefunc(AlertFrame, "SetAlertsEnabled")` mirrors into the Holder (`Features/EventReminders/AlertSystem.lua:245-247`); `hooksecurefunc(AlertFrame, "UpdateAnchors", Restack)` (`Features/EventReminders/AlertSystem.lua:248`); `hooksecurefunc(AlertFrame, "SetBaseAnchorFrame"/"ResetBaseAnchorFrame", Restack)` (`Features/EventReminders/AlertSystem.lua:250-251`). Under "Every alert" the addon calls `AlertFrame:ClearAllPoints()` and `SetPoint("BOTTOM", UIParent, "BOTTOM", offsetX, offsetY)` (`Features/EventReminders/AlertSystem.lua:209-210`), and `GiveBack` puts it back at (0, 128) (`Features/EventReminders/AlertSystem.lua:137-138`); `WalkAlertFrame` re-anchors Blizzard's showing toasts (`Features/EventReminders/AlertSystem.lua:99-126`). Also reads `AlertFrame.alertFrameSubSystems`, `baseAnchorFrame`, each subsystem's `alertFramePool`/`anchorFrame` (`Features/EventReminders/AlertSystem.lua:100-117`).
- **Default:** none
- **Lifetime:** session (hooks cannot be undone)
- **Writers:** `Load` (`Features/EventReminders/AlertSystem.lua:243-252`)
- **Readers:** Blizzard's alert code calls the hooks
- **Flags:** none
- **Notes:** none

### ER-016 placeholderTypes
- **Category:** STATIC
- **Location:** `Features/EventReminders/AlertSystem.lua:315-319`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ {Type = "Calendar", On = "eventReminders.calendarEvents"}, {Type = "Widget", On = "eventReminders.widgetEvents"}, {Type = "World", On = "eventReminders.worldEvents"} }`
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `ShowPlaceholders` (`Features/EventReminders/AlertSystem.lua:327-342`)
- **Flags:** none
- **Notes:** placeholders are `setmetatable({EventDetails = {Name = ..., EndTime = now + 7200}}, {__index = event})` copies of every enabled event with a category, shown only while the subsystem can show more (`Features/EventReminders/AlertSystem.lua:326-340`). Show Samples shows them for 60 s (`Features/EventReminders/Options.lua:188-190`), the help scenes for the fade delay (`Features/EventReminders/Help.lua:18`).

### ER-017 eventReminderAlertSystem.LocalizeDateNames (gameLocale, firstThreeCharacters)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:346-360`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean, true when `GetLocale()` (enGB mapped to enUS) is not enUS; then `%A %a %B %b` in the date format are replaced by `addon.MonthNames` / `addon.WeekdayNames` (`Globals.lua:345,360`), abbreviated to the first three UTF-8 characters by pattern `firstThreeCharacters` (`Features/EventReminders/AlertSystem.lua:357-360,363-388`).
- **Default:** `GetLocale() ~= "enUS"` at load (`Features/EventReminders/AlertSystem.lua:353`)
- **Lifetime:** session
- **Writers:** load (`Features/EventReminders/AlertSystem.lua:353`); `Tests/Events.lua:506,524`
- **Readers:** `LocalizeDateFormat` (`Features/EventReminders/AlertSystem.lua:365`)
- **Flags:** none
- **Notes:** `date(format, time)` uses the player's local clock while times are realm-clock epoch seconds (`Features/EventReminders/AlertSystem.lua:392`).

### ER-018 shown.ActiveEventPopUpsShown (eventReminderAlertSystem.Shown.ActiveEventPopUpsShown)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:7-13`, `Features/EventReminders/AlertSystem.lua:475-493`, `Features/EventReminders/AlertSystem.lua:762`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** which active events already got a pop-up this session, and until when the record holds. One of the four lists in the file-local `shown` table (`Features/EventReminders/AlertSystem.lua:7-12`), which is also exposed as `eventReminderAlertSystem.Shown` for the events suite (`Features/EventReminders/AlertSystem.lua:13`).
  ```
  {
    [eventId: number] = number   -- example: [7104] = 1733580000; the event's EndTime (server epoch) or 9999999999 (placeholderEpoch) when it had no end time
  }
  ```
- **Default:** `{}` at file load (`Features/EventReminders/AlertSystem.lua:8`); emptied in place with `wipe` at every login and reload, after `eventReminders.onLoginDelay` (`Features/EventReminders/AlertSystem.lua:762`)
- **Lifetime:** session (memory only since 19ea0037; until then saved in `KrowiAF_SavedData`, account)
- **Writers:** `ShowActiveEventsOnPlayerEnteringWorld` (wipe `Features/EventReminders/AlertSystem.lua:762`, pre-mark every active event when the trigger's Show is off `Features/EventReminders/AlertSystem.lua:767-771`), `ShowActiveEventPopUp` (`Features/EventReminders/AlertSystem.lua:481,486,489`), `ForgetEndedReminders` (`Features/EventReminders/AlertSystem.lua:652` via `ForgetEnded` `Features/EventReminders/AlertSystem.lua:641-647`); the events suite removes its test events (`Tests/Events.lua:541,564-567`), and its login stories empty all four lists and put them back (`Tests/Events.lua:585-592,610-615`, TEST-050)
- **Readers:** `ShowActiveEventPopUp` (`Features/EventReminders/AlertSystem.lua:479-487`), `ForgetEnded` (`Features/EventReminders/AlertSystem.lua:642`); `Tests/Events.lua:541`
- **Flags:** none
- **Notes:** nothing of it survives a reload or logout, but the login/reload pass emptied it anyway before showing (`Features/EventReminders/AlertSystem.lua:762`), so the login and reload reminders are the same as when it was saved. The refresh reminds from this list only once the active login pass ran this session (ER-166): `RemindOnRefresh` (`Features/EventReminders/AlertSystem.lua:661-669`), called by the refresh (`Features/EventReminders/AlertSystem.lua:708`), checks the mark the pass sets before it shows anything (`Features/EventReminders/AlertSystem.lua:760`). The "When an event starts" ticker is started also by the side buttons, when their anchor window (achievement window or world map) is shown (`Features/EventReminders/SideButtonSystem.lua:113` -> `Features/EventReminders/AlertSystem.lua:726-731`); a refresh it runs within `onLoginDelay` (default 5 s, up to 600 s, `Features/EventReminders/Options.lua:39`) reminds nothing, and the side buttons still update (ER-025). From 19ea0037 to cab85000 such a refresh, with `refreshInterval` (default 60 s, min 1 s, `Features/EventReminders/Options.lua:63`) shorter than the delay, found the list empty and showed an event-start pop-up for every running event, which the login pass then showed again (#522, `docs/work/2026-12-08-event-reminder-lists`); before 19ea0037 it read last session's saved records (suppressing those), or raised an index error on an account that never had the table. A record is dropped when its EndTime passes (`Features/EventReminders/AlertSystem.lua:641-647`); a pop-up the queue refused is unmarked (`Features/EventReminders/AlertSystem.lua:488-490`). The old saved key is deleted by migration 4 (`Settings/Conversion.lua:337-338,383-386`).

### ER-019 shown.ActiveEventChatMessagesShown (eventReminderAlertSystem.Shown.ActiveEventChatMessagesShown)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:9`, `Features/EventReminders/AlertSystem.lua:502-527`, `Features/EventReminders/AlertSystem.lua:763`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** same as ER-018, for chat lines: `{ [eventId] = endTime or 9999999999 }`.
- **Default:** `{}` at file load (`Features/EventReminders/AlertSystem.lua:9`); wiped at every login and reload (`Features/EventReminders/AlertSystem.lua:763`)
- **Lifetime:** session (memory only since 19ea0037; until then saved in `KrowiAF_SavedData`, account)
- **Writers:** `ShowActiveEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:763,772-776`), `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:508,519`), `ForgetEndedReminders` (`Features/EventReminders/AlertSystem.lua:653`); the events suite removes its test events (`Tests/Events.lua:541,564-567`)
- **Readers:** `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:506-507`), `ForgetEnded` (`Features/EventReminders/AlertSystem.lua:642`); `Tests/Events.lua:541`
- **Flags:** none
- **Notes:** an event whose end already passed gets no line and no record (`Features/EventReminders/AlertSystem.lua:514-518`). A refresh before the active login pass prints nothing, as for ER-018 (ER-166); from 19ea0037 to cab85000 it printed an event-start line (`chatMessages.onEventStart.show` is off by default, `Features/EventReminders/Options.lua:22`) that the login pass then printed again. Chat line: `"    -", name or L["Collecting data"], "(" .. time left .. ")"` under a header `Title - L["Active events"]:` printed once per pass (`Features/EventReminders/AlertSystem.lua:520-525`).

### ER-020 placeholderEpoch
- **Category:** STATIC
- **Location:** `Features/EventReminders/AlertSystem.lua:474`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number 9999999999: the record value of a reminded event with no known end time.
- **Default:** `9999999999` (`Features/EventReminders/AlertSystem.lua:474`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `ShowActiveEventPopUp` (`Features/EventReminders/AlertSystem.lua:480-486`), `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:507-513`), `ShowActiveEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:769,774`)
- **Flags:** none
- **Notes:** a record holding it is replaced with the real EndTime once the event reports one (`Features/EventReminders/AlertSystem.lua:480-481,507-508`); until then `ForgetEnded` never drops it.

### ER-021 eventReminderAlertSystem.Print
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:497-499`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** function field forwarding to `print` (the chat frame); a seam the events suite swaps to count lines.
- **Default:** `function(...) print(...) end` (`Features/EventReminders/AlertSystem.lua:497-499`)
- **Lifetime:** session
- **Writers:** load (`Features/EventReminders/AlertSystem.lua:497`); the events suite (Tests/Events.lua)
- **Readers:** `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:522,525`), `ShowUpcomingCalendarEventChatMessage` (`Features/EventReminders/AlertSystem.lua:579,588`)
- **Flags:** none
- **Notes:** none

### ER-022 printOnceActiveEvents / printOnceUpcomingCalendarEvents
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:501`, `Features/EventReminders/AlertSystem.lua:570`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** booleans: the chat header was printed in this pass.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:501,570`)
- **Lifetime:** session; reset per pass (`Features/EventReminders/AlertSystem.lua:541,546,610`)
- **Writers:** `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:523`), `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:541,546`), `ShowUpcomingCalendarEventChatMessage` (`Features/EventReminders/AlertSystem.lua:580`), `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:610`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:521`, `Features/EventReminders/AlertSystem.lua:578`
- **Flags:** none
- **Notes:** the upcoming header is printed before checking that the event has an occurrence (`Features/EventReminders/AlertSystem.lua:578-585`), so a header can show with no line under it. The upcoming line's `"(In "` is a hard-coded English word (`Features/EventReminders/AlertSystem.lua:588`), while the pop-up uses `L["In"]` (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:71`).

### ER-023 shown.UpcomingCalendarEventPopUpsShown (eventReminderAlertSystem.Shown.UpcomingCalendarEventPopUpsShown)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:10`, `Features/EventReminders/AlertSystem.lua:551-568`, `Features/EventReminders/AlertSystem.lua:796`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [eventId: number] = number }`: the holiday's next StartTime (server epoch) once its upcoming pop-up was shown or suppressed this session.
- **Default:** `{}` at file load (`Features/EventReminders/AlertSystem.lua:10`); wiped at every login and reload while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on (`Features/EventReminders/AlertSystem.lua:786-796`)
- **Lifetime:** session (memory only since 19ea0037; until then saved in `KrowiAF_SavedData`, account)
- **Writers:** `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:796,801-808`), `ShowUpcomingCalendarEventPopUp` (`Features/EventReminders/AlertSystem.lua:562,565`); the events suite's login stories, as for ER-018
- **Readers:** `ShowUpcomingCalendarEventPopUp` (`Features/EventReminders/AlertSystem.lua:555,563`)
- **Flags:** none
- **Notes:** never pruned by `ForgetEndedReminders` (`Features/EventReminders/AlertSystem.lua:651-654` covers only the two active lists). The record is written even when the start is beyond Days Ahead (`Features/EventReminders/AlertSystem.lua:562-563`). `eventReminders.upcomingCalendarEvents.enabled` is read live by the refresh (`Features/EventReminders/AlertSystem.lua:593`, `Features/EventReminders/AlertSystem.lua:702`) though its row says reload required (`Features/EventReminders/Options.lua:224`). The upcoming login pass marks itself run while `eventReminders.enabled` is on, also with Upcoming Holidays off, and only then returns without wiping or filling this list (`Features/EventReminders/AlertSystem.lua:786-794`; ER-166). Turned on mid-session after a login with it off, the next refresh finds the list empty and reminds every upcoming holiday within Days Ahead once (`popUps.onEventStartUpcoming.show` on by default, `Features/EventReminders/Options.lua:50`), as Krowi chose on 2026-12-08 (`docs/work/2026-12-08-event-reminder-lists`, Decision 1). Before 19ea0037 it read the unwiped saved table instead, so holidays reminded last session stayed quiet, or it raised an index error on an account that never had one. Across a reload nothing is lost that the login pass did not already empty (`Features/EventReminders/AlertSystem.lua:796`). A refresh before the upcoming login pass, within `onLoginUpcomingDelay` (`Features/EventReminders/Options.lua:40`), reminds no holiday (ER-166); from 19ea0037 to cab85000 it reminded each, and the login pass then reminded them again. The old saved key is deleted by migration 4 (`Settings/Conversion.lua:337-338,383-386`).

### ER-024 shown.UpcomingCalendarEventChatMessagesShown (eventReminderAlertSystem.Shown.UpcomingCalendarEventChatMessagesShown)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:11`, `Features/EventReminders/AlertSystem.lua:571-590`, `Features/EventReminders/AlertSystem.lua:797`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [eventId: number] = startTime: number }`, as ER-023 for chat lines.
- **Default:** `{}` at file load (`Features/EventReminders/AlertSystem.lua:11`); wiped at every login/reload while both switches are on (`Features/EventReminders/AlertSystem.lua:786,797`)
- **Lifetime:** session (memory only since 19ea0037; until then saved in `KrowiAF_SavedData`, account)
- **Writers:** `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:797,809-816`), `ShowUpcomingCalendarEventChatMessage` (`Features/EventReminders/AlertSystem.lua:586`)
- **Readers:** `ShowUpcomingCalendarEventChatMessage` (`Features/EventReminders/AlertSystem.lua:575,587`)
- **Flags:** none
- **Notes:** never pruned. Same mid-session case and login gate as ER-023 (`Features/EventReminders/AlertSystem.lua:575`): turned on mid-session, each holiday's line is printed once (`chatMessages.onEventStartUpcoming.show` on by default, `Features/EventReminders/Options.lua:25`). Line text: `"    -", occurrence.Name, "(In <time>)"` (`Features/EventReminders/AlertSystem.lua:588`).

### ER-025 refreshCallbacks
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:615`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [key: string] = function(currentTime, activeEvents, upcomingCalendarEvents) }`; only key in use: `"SideButtonSystem"`.
- **Default:** `{}` (`Features/EventReminders/AlertSystem.lua:615`)
- **Lifetime:** session
- **Writers:** `RegisterOnRefresh` (`Features/EventReminders/AlertSystem.lua:733-740`), `UnregisterOnRefresh` (`Features/EventReminders/AlertSystem.lua:742-752`); callers `Features/EventReminders/SideButtonSystem.lua:113,120,145,148`
- **Readers:** `Refresh` (`Features/EventReminders/AlertSystem.lua:697,710-715`)
- **Flags:** none
- **Notes:** with a callback present the refresh re-reads active events and upcoming holidays; without one, `ShowActiveEvents` still refreshes (`GetActiveEvents(true)`, `Features/EventReminders/AlertSystem.lua:540`) but the upcoming list is the session cache (ER-034).

### ER-026 refreshTicker / lastRefreshInterval
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:617-618`, `Features/EventReminders/AlertSystem.lua:672-683`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** a `C_Timer.NewTicker(interval, Refresh)` and the interval it was made with; `Refresh` runs the "When an event starts" reminders and the ended-record clean-up through `RemindOnRefresh` (`Features/EventReminders/AlertSystem.lua:708` -> `Features/EventReminders/AlertSystem.lua:661-669`), then the callbacks.
- **Default:** nil (`Features/EventReminders/AlertSystem.lua:617-618`)
- **Lifetime:** session; remade when `eventReminders.refreshInterval` changes (checked at each tick, `Features/EventReminders/AlertSystem.lua:695,674`)
- **Writers:** `EnsureRefreshTicker` (`Features/EventReminders/AlertSystem.lua:678-682`), `CancelRefreshTicker` (`Features/EventReminders/AlertSystem.lua:633-639`)
- **Readers:** `EnsureRefreshTicker` (`Features/EventReminders/AlertSystem.lua:674`), `CancelRefreshTicker` (`Features/EventReminders/AlertSystem.lua:634`)
- **Flags:** none
- **Notes:** runs while `refreshStartReasons.Alerts` or `.Callbacks` is true (`Features/EventReminders/AlertSystem.lua:685-691`); interval floor 1 s (`Features/EventReminders/AlertSystem.lua:625-631`).

### ER-027 refreshStartReasons
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:620-623`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ Alerts = boolean, Callbacks = boolean }`
- **Default:** both false (`Features/EventReminders/AlertSystem.lua:620-623`)
- **Lifetime:** session
- **Writers:** `StartRefresh` (`Features/EventReminders/AlertSystem.lua:718-724`), `UnregisterOnRefresh` (`Features/EventReminders/AlertSystem.lua:749`)
- **Readers:** `UpdateRefreshTickerState` (`Features/EventReminders/AlertSystem.lua:686`)
- **Flags:** none
- **Notes:** `Alerts` is set only when one of the two login/reload passes returns true: the active pass (`Features/EventReminders/AlertSystem.lua:778-782`) or the upcoming pass (`Features/EventReminders/AlertSystem.lua:818-822`). `ShowActiveEvents` returns nil when neither the login pop-up nor the login chat trigger may show (both Show off, or in an instance without In instances, `Features/EventReminders/AlertSystem.lua:531-538`); `ShowUpcomingCalendarEvents` returns nil when upcoming holidays are off or neither upcoming trigger may show (`Features/EventReminders/AlertSystem.lua:593-603`), and true otherwise even with no holiday listed. When both passes return nil (for example a login inside an instance with the defaults, where every "In instances" is off, `Features/EventReminders/Options.lua:23-61`), no "When an event starts" reminder comes that session unless the side buttons start the ticker. `Alerts` is never set back to false.

### ER-028 timers / computed (widget event timers)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/CustomWidgetEventTimers.lua:4`, `Features/EventReminders/Data/CustomWidgetEventTimers.lua:26`, `Features/EventReminders/Data/CustomWidgetEventTimers.lua:52-55`
- **Clients:** Retail, Classic (loads; the only id, 4731, exists only in Retail data, `DataAddons/Retail/10_Dragonflight/EventData.lua:72`)
- **Shape:** `timers = { [4731] = function(now) -> secondsLeft? }` (Community Feast: seconds left while cooking); `computed = { [4731] = true }` (times computed, no widget read).
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetSecondsLeft` (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:10-15`) from `GetWidgetEventDetails` (`Features/EventReminders/Data/EventData.lua:100`); `IsComputed` (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:48-50`) from `Tests/EventSources.lua:100`, `Tests/Memory.lua:223`
- **Flags:** DUPLICATE (id 4731 also hard-coded as a timeline lane, `Features/EventReminders/Timeline/Timeline.lua:210`, and as a data row, `DataAddons/Retail/10_Dragonflight/EventData.lua:72`)
- **Notes:** reads `GetCurrentRegion()` (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:53`).

### ER-029 feastInterval / feastLength / feastOffsets
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/CustomWidgetEventTimers.lua:24-25`
- **Clients:** Retail, Classic (loads; used only for Retail's 4731)
- **Shape:** interval 5400 s, cooking length 900 s, offset from UTC midnight per region: `{[1] = 0 (US), [2] = 1800 (KR), [3] = 3600 (EU), [4] = 1800 (TW), [5] = 1800 (CN)}`.
- **Default:** as written (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:24-25`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `FeastTimes` (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:29-36`), `FeastSchedule` (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:40-45`) used by the timeline (`Features/EventReminders/Timeline/Timeline.lua:181`)
- **Flags:** none
- **Notes:** a region not listed gets no times (`Features/EventReminders/Data/CustomWidgetEventTimers.lua:31-33`).

### ER-030 minutesAbbr / secondsAbbr / dMinutes / dSeconds
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/CustomWorldEventTimers.lua:6-9`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** Lua patterns built at load from Blizzard's global strings `MINUTES_ABBR`, `SECONDS_ABBR`, `D_MINUTES`, `D_SECONDS` (`%d` replaced by `(%d+)`), to parse a widget's "time left" text.
- **Default:** built at load (`Features/EventReminders/Data/CustomWorldEventTimers.lua:6-9`)
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `minutesAbbr`/`secondsAbbr` by the world timers (`Features/EventReminders/Data/CustomWorldEventTimers.lua:36,45,54,63,72,88`); `dMinutes`/`dSeconds` not found
- **Flags:** UNCLEAR (Hypothesis: `dMinutes`/`dSeconds` are leftovers of a longer text format and are dead code)
- **Notes:** the parsed text is a widget from `C_UIWidgetManager`; no secret-value probe on it (not found).

### ER-031 timers (world event widget timers)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/CustomWorldEventTimers.lua:4`, `Features/EventReminders/Data/CustomWorldEventTimers.lua:30-93`
- **Clients:** Retail, Classic (loads; the ids are Retail POIs)
- **Shape:** `{ [areaPoiId] = function() -> secondsLeft? }`, each reading `C_UIWidgetManager.GetTextWithStateWidgetVisualizationInfo(widgetId).text`: POIs 7459 and 7460 -> widget 4814; 7461 and 7462 -> 4826; 7553, 7554, 7555, 7556, 7602, 7603, 7604, 7605 -> 4993; 7943, 8076, 8077, 8078, 8079 -> 6264. Any other id uses `C_AreaPoiInfo.GetAreaPOISecondsLeft(id)` (`Features/EventReminders/Data/CustomWorldEventTimers.lua:11-16`).
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetSecondsLeft` / `HasCustomTimer` (`Features/EventReminders/Data/CustomWorldEventTimers.lua:11-21`) from `GetWorldEventDetails` (`Features/EventReminders/Data/EventData.lua:164-187`)
- **Flags:** none
- **Notes:** a missing widget text means "not active" (nil). Minutes and seconds missing from the text count as 0, so a text with neither gives 0, which reads as "active with no time data" (`Features/EventReminders/Data/CustomWorldEventTimers.lua:23-28`, `Features/EventReminders/Data/EventData.lua:193-196`).

### ER-032 CalendarFrame Show/Hide hooks
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventData.lua:17-24`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `hooksecurefunc(CalendarFrame, "Show")` sets `stopCalendarEventsRefresh = true`; `hooksecurefunc(CalendarFrame, "Hide")` clears it.
- **Default:** none
- **Lifetime:** session; installed when `Blizzard_Calendar` is or becomes loaded (`Features/EventReminders/EventReminders.lua:51-53,73-77`)
- **Writers:** `LoadBlizzard_Calendar` (`Features/EventReminders/Data/EventData.lua:17-24`)
- **Readers:** Blizzard's calendar calls them
- **Flags:** none
- **Notes:** installed only while the feature started; `LoadBlizzard_Calendar` has no guard against a second call, but it is reached once (ADDON_LOADED is unregistered after it, `Features/EventReminders/EventReminders.lua:52`).

### ER-033 stopCalendarEventsRefresh
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventData.lua:16`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean: Blizzard's calendar window is shown.
- **Default:** nil (`Features/EventReminders/Data/EventData.lua:16`)
- **Lifetime:** session
- **Writers:** CalendarFrame hooks (`Features/EventReminders/Data/EventData.lua:19,22`)
- **Readers:** `GetUpcomingCalendarEvents` (`Features/EventReminders/Data/EventData.lua:28`), `GetActiveCalendarEvents` (`Features/EventReminders/Data/EventData.lua:52`), `GetActiveEvents` (`Features/EventReminders/Data/EventData.lua:214`)
- **Flags:** none
- **Notes:** while the calendar is open, `GetActiveEvents` returns the last list unchanged, with no world or widget refresh either (`Features/EventReminders/Data/EventData.lua:213-216`).

### ER-034 upcomingCalendarEvents
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventData.lua:26-47`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** array of core calendar event objects whose next occurrence starts after now and within `eventReminders.upcomingCalendarEvents.days` days, and whose toggle in `eventReminders.calendarEvents` is on; each gets `UpcomingEventDetails` (ER-037).
- **Default:** `{}` (`Features/EventReminders/Data/EventData.lua:26`)
- **Lifetime:** session; built on the first call that finds it empty and never rebuilt or wiped after it holds one event (`Features/EventReminders/Data/EventData.lua:28-30`)
- **Writers:** `GetUpcomingCalendarEvents` (`Features/EventReminders/Data/EventData.lua:41`)
- **Readers:** `GetUpcomingCalendarEvents` callers: `Features/EventReminders/AlertSystem.lua:605,703,802,810`, `Features/EventReminders/SideButtonSystem.lua:88`
- **Flags:** none
- **Notes:** once filled, a holiday that has since started stays "upcoming" (side button and pop-up count down to a past start, `Features/EventReminders/AlertSystem.lua:451`), a newly enabled or newly near holiday never appears, and a holiday whose toggle was turned off stays listed, for the rest of the session. While empty it is rebuilt on every call.

### ER-035 activeEvents
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventData.lua:49`, `Features/EventReminders/Data/EventData.lua:213-230`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** array of core event objects (calendar, widget, world) that are on now and whose toggle is on; each carries `EventDetails` (ER-036).
- **Default:** nil until first call, then a table reused (`Features/EventReminders/Data/EventData.lua:222-223`)
- **Lifetime:** session; rebuilt by `GetActiveEvents(true)` (`Features/EventReminders/Data/EventData.lua:218-227`)
- **Writers:** `GetActiveEvents` (`Features/EventReminders/Data/EventData.lua:222-227`), `GetActiveCalendarEvents` (`Features/EventReminders/Data/EventData.lua:68`), `GetActiveWidgetEvents` (`Features/EventReminders/Data/EventData.lua:121`), `GetActiveWorldEvents` (`Features/EventReminders/Data/EventData.lua:208`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:540,701,768,773`, `Features/EventReminders/SideButtonSystem.lua:83`
- **Flags:** none
- **Notes:** `GetActiveEvents()` without `refresh` returns the cached list (used by the side buttons' own refresh, `Features/EventReminders/SideButtonSystem.lua:83`, and so by Stop tracking and option toggles), so a just-untracked event stays until the next ticker refresh.

### ER-036 event.EventDetails / event._EventDetails
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventData.lua:11-14`, `Features/EventReminders/Data/EventData.lua:60-68`, `Features/EventReminders/Data/EventData.lua:76-202`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** fields the feature writes onto the core event objects (`Objects/Event.lua:16-28`).
  ```
  event._EventDetails = {   -- one reused table per world/widget event
    StartTime: number?,     -- server epoch; scheduler and fixed-schedule events only
    EndTime: number?,       -- server epoch; nil when the source gives no time (seconds left 0)
    Name: string            -- scheduler: the game's POI name, else event.Name
  }
  event.EventDetails = event._EventDetails   -- world/widget event while active, else nil
                     | occurrence            -- calendar event: the core cache's {StartTime, EndTime, Name} (Data/EventData.lua:55-57)
  ```
- **Default:** nil
- **Lifetime:** session; rewritten on each `GetActiveEvents(true)` and on each `GetRuntimeText` without end time (`Features/EventReminders/AlertSystem.lua:412`)
- **Writers:** `GetOrCreateEventDetails` (`Features/EventReminders/Data/EventData.lua:11-14`), `GetActiveCalendarEvents` (`Features/EventReminders/Data/EventData.lua:60,67`), `GetFixedScheduleEventDetails` (`Features/EventReminders/Data/EventData.lua:79-86`), `GetWidgetEventDetails` (`Features/EventReminders/Data/EventData.lua:92,102,111-113`), `GetSchedulerEventDetails` (`Features/EventReminders/Data/EventData.lua:140-146`), `GetWorldEventDetails` (`Features/EventReminders/Data/EventData.lua:153,174,181,189,198-200`), `GetActiveWidgetEvents` (`Features/EventReminders/Data/EventData.lua:119`), `GetActiveWorldEvents` (`Features/EventReminders/Data/EventData.lua:206`); `Features/EventReminders/AlertSystem.lua:412`
- **Readers:** the pop-up mixin (`Features/EventReminders/AlertFrame/AlertFrameMixin.lua:40,55-56,68`), `GetRuntimeText` (`Features/EventReminders/AlertSystem.lua:410-441`), the shown-records (`Features/EventReminders/AlertSystem.lua:481-486,508-513,769,774`), chat line (`Features/EventReminders/AlertSystem.lua:525`), side-button menu title (`Features/EventReminders/Menu/EventReminderMenu.lua:9`)
- **Flags:** DUPLICATE (start/end copied from the scheduler cache ER-050 or computed from the fixed schedules; calendar details are the core cache's own occurrence object, `Data/EventData.lua:55-57`)
- **Notes:** a world event whose POI is not on its map returns nil without clearing `EventDetails` (`Features/EventReminders/Data/EventData.lua:169-171,184-186`), but the caller then overwrites it with that nil (`Features/EventReminders/Data/EventData.lua:206`). A negative seconds-left clears it (`Features/EventReminders/Data/EventData.lua:188-191`).

### ER-037 event.UpcomingEventDetails
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventData.lua:36-41`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** on calendar event objects: the core calendar cache's occurrence `{StartTime, EndTime, Name}` (`Data/EventData.lua:55-57`) when the holiday starts within Days Ahead, else nil.
- **Default:** nil
- **Lifetime:** session; written only while ER-034 is being built
- **Writers:** `GetUpcomingCalendarEvents` (`Features/EventReminders/Data/EventData.lua:36,40`)
- **Readers:** `Features/EventReminders/AlertFrame/AlertFrameMixin.lua:40,57-58,70-71`, `Features/EventReminders/AlertSystem.lua:451,458,466`
- **Flags:** DUPLICATE (a reference to the core cache's occurrence, `Data/EventData.lua:55-57`)
- **Notes:** the side-button menu titles an upcoming holiday `L["Unknown"]`, since it reads only `EventDetails` (`Features/EventReminders/Menu/EventReminderMenu.lua:9`).

### ER-038 Active-event reads from POIs and widgets
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventData.lua:131-133`, `Features/EventReminders/Data/EventData.lua:151-202`
- **Clients:** Retail, Classic (code loads on both; the world and widget rows are Retail data)
- **Shape:** API reads per refresh: `C_AreaPoiInfo.GetAreaPOIInfo(event.MapId, event.Id)` (POI on its map, `Features/EventReminders/Data/EventData.lua:132`); `C_AreaPoiInfo.GetAreaPOISecondsLeft(id)` or the widget timers (`Features/EventReminders/Data/CustomWorldEventTimers.lua:11-16`); `GetServerTime()` (`Features/EventReminders/Data/EventData.lua:32,56,96,157`). Results are kept only in `EventDetails` (ER-036).
- **Default:** none
- **Lifetime:** read on each refresh
- **Writers:** not found
- **Readers:** `GetWorldEventDetails` (`Features/EventReminders/Data/EventData.lua:151-202`)
- **Flags:** none
- **Notes:** no secret-value probe on these reads (not found). Events with `Source` Scheduler or FixedSchedule make no POI read (`Features/EventReminders/Data/EventData.lua:158-162`).

### ER-039 runEvery / keep / tolerance / regionNames / shownPerFamily
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/EventObserver.lua:16-18`, `Features/EventReminders/Data/EventObserver.lua:250-251`
- **Clients:** Retail, Classic (loads); acts on Retail only (`Features/EventReminders/Data/EventObserver.lua:240`)
- **Shape:** `runEvery = 300` s; `keep = 64` observations per family and region; `tolerance = 120` s; `regionNames = {[1] = "the US", [2] = "Korea and Taiwan", [3] = "Europe", [4] = "Taiwan", [5] = "China"}` (English, debug log only); `shownPerFamily = 12` lines in the log.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Start` (`Features/EventReminders/Data/EventObserver.lua:243`), `Observe` (`Features/EventReminders/Data/EventObserver.lua:171,183`), `Agrees` (`Features/EventReminders/Data/EventObserver.lua:108`), `Confirm` (`Features/EventReminders/Data/EventObserver.lua:141-143,152`), `LearnedStatus` (`Features/EventReminders/Data/EventObserver.lua:262`), `FormatLog` (`Features/EventReminders/Data/EventObserver.lua:270-271,289`)
- **Flags:** none
- **Notes:** none

### ER-040 game (watcher's source seam)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventObserver.lua:22-30`
- **Clients:** Retail, Classic (loads); used on Retail only
- **Shape:** API list: `GetCurrentRegion()`, `GetServerTime()`, `C_AreaPoiInfo.GetAreaPOISecondsLeft(areaPoiId)`, `C_AreaPoiInfo.GetAreaPOIInfo(mapId, areaPoiId)`, `addon.Diagnostics.DebugEnabled()`, `addon.Diagnostics.Debug(message, true)` (chat output in debug mode).
- **Default:** `source = game` (`Features/EventReminders/Data/EventObserver.lua:30`)
- **Lifetime:** static; swapped by `UseSourceForTest` (`Features/EventReminders/Data/EventObserver.lua:313-323`)
- **Writers:** `UseSourceForTest` (`Features/EventReminders/Data/EventObserver.lua:318,320`)
- **Readers:** `Observe` (`Features/EventReminders/Data/EventObserver.lua:165,179`), `RunOnce` (`Features/EventReminders/Data/EventObserver.lua:209-216`), `Confirm` (`Features/EventReminders/Data/EventObserver.lua:148,154-159`), `GetLog` (`Features/EventReminders/Data/EventObserver.lua:301`)
- **Flags:** none
- **Notes:** the POI name is stored in the saved observations for events without a row (ER-041). No secret-value probe (not found).

### ER-041 KrowiAF_SavedData.EventObservations
- **Category:** PERSISTED
- **Location:** `Features/EventReminders/Data/EventObserver.lua:5`, `Features/EventReminders/Data/EventObserver.lua:31-41`, `Features/EventReminders/Data/EventObserver.lua:75-84`, `Features/EventReminders/Data/EventObserver.lua:138-201`
- **Clients:** Retail only in practice (written only by the watcher, started only when `IsMainline`, `Features/EventReminders/Data/EventObserver.lua:240`)
- **Shape:** per region, per watched schedule family: the POI starts seen and the start learned from them.
  ```
  {
    [region: number] = {                      -- GetCurrentRegion(): 1 US, 2 KR, 3 EU, 4 TW, 5 CN
      [familyKey: string] = {                 -- key in KrowiAF.EventSchedules, example "SiegeOnDragonbaneKeep"
        Seen = {                              -- oldest first, at most 64 (keep)
          { Start: number,                    -- server epoch of the cycle start: now + secondsLeft - window end, or now - window start when the POI reports no time
            Id: number,                       -- area POI id seen
            Name: string? }                   -- the game's POI name, only for ids with no event row
        },
        Anchor: number?,                      -- confirmed cycle start (epoch), set once two starts agree
        RotationAnchor: number?,              -- for a Rotation family: the start of a Rotation[1] cycle
        Definition: string?                   -- the family's definition string when learned (EventSchedules.GetDefinition)
      }
    }
  }
  ```
- **Default:** created as `{}` on first use through the owner's `Table` (`Features/EventReminders/Data/EventObserver.lua:38`, `SavedVariables/Owner.lua:107-122`, which also makes `KrowiAF_SavedData` itself when absent); entries `{Seen = {}}` on first observation (`Features/EventReminders/Data/EventObserver.lua:79-82`)
- **Lifetime:** saved (`KrowiAF_SavedData`, account; split by region inside); the key is declared to the owner at file load with this file as its only writer (`Features/EventReminders/Data/EventObserver.lua:5`, `SavedVariables/Owner.lua:71-75`), also while the feature is switched off
- **Writers:** `Store` via `addon.SavedVariables.SavedData.Table("EventObservations")` (`Features/EventReminders/Data/EventObserver.lua:38`), `Entry` (`Features/EventReminders/Data/EventObserver.lua:77-82`), `Observe` (`Features/EventReminders/Data/EventObserver.lua:183-186`, `tinsert`/`tremove`), `Confirm` (`Features/EventReminders/Data/EventObserver.lua:147`)
- **Readers:** `GetLearned`, through the cached `store` or else `addon.SavedVariables.SavedData.Get("EventObservations")`, which creates nothing (`Features/EventReminders/Data/EventObserver.lua:229-236`, `SavedVariables/Owner.lua:97-103`), used by fixed schedules (`Features/EventReminders/Data/EventSchedules.lua:22,99,110`); `Observe` duplicate check (`Features/EventReminders/Data/EventObserver.lua:172-176`); `FormatLog`/`GetLog` (`Features/EventReminders/Data/EventObserver.lua:269-302`); `Tests/EventSources.lua:113`
- **Flags:** none
- **Notes:** watched-only families (no `Fixed`) are saved too and read only for the debug log and duplicate checks. Observations of a POI without time (ByInfo, debug mode only) are kept for order but never confirm a start (`Features/EventReminders/Data/EventObserver.lua:191-193`). A learned anchor is used only when its `Definition` equals the family's current one (`Features/EventReminders/Data/EventObserver.lua:233`). Debug mode prints every new finding to chat (`Features/EventReminders/Data/EventObserver.lua:154-159,187-190`). `Tests/EventSources.lua:113` reads it through the owner's `Get`. When the saved file is from a newer KAF format, the owner works on a stand-in for the session (`SavedVariables/Owner.lua:162-172`): the watcher's observations and learned starts of that session are not saved. While `KrowiAF_SavedData` waits for its conversion only `CharacterList` and `NextCharacterId` go on a stand-in (`SavedVariables/SavedData.lua:18`, `SavedVariables/Owner.lua:200`), so this key stays live.

### ER-042 present
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventObserver.lua:32`
- **Clients:** Retail (acts only when the watcher runs)
- **Shape:** `{ [areaPoiId: number] = true }` while that POI is up.
- **Default:** `{}` (`Features/EventReminders/Data/EventObserver.lua:32`)
- **Lifetime:** session
- **Writers:** `RunOnce` (`Features/EventReminders/Data/EventObserver.lua:219,222`), `UseSourceForTest` (`Features/EventReminders/Data/EventObserver.lua:318,320`)
- **Readers:** `RunOnce` (`Features/EventReminders/Data/EventObserver.lua:218,221`)
- **Flags:** none
- **Notes:** none

### ER-043 watched (watcher's list)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventObserver.lua:33`, `Features/EventReminders/Data/EventObserver.lua:43-73`
- **Clients:** Retail (acts only when the watcher runs)
- **Shape:** array of `{Family = familyTable, Id = areaPoiId, From = number, To = number, MapId = number?}` for every id of a family marked `Observe` (its `Rotation` or `Variants` with the family `Window`, and its `Windows`), each id once; MapId from the family or the event row.
- **Default:** nil; built once the special categories are loaded (`Features/EventReminders/Data/EventObserver.lua:47-49`)
- **Lifetime:** session (built once)
- **Writers:** `Watched` (`Features/EventReminders/Data/EventObserver.lua:50-71`)
- **Readers:** `RunOnce` (`Features/EventReminders/Data/EventObserver.lua:205-224`)
- **Flags:** none
- **Notes:** none

### ER-044 ticker (watcher)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventObserver.lua:34`, `Features/EventReminders/Data/EventObserver.lua:239-245`
- **Clients:** Retail only (`Features/EventReminders/Data/EventObserver.lua:240`)
- **Shape:** `C_Timer.NewTicker(300, RunOnce)`, plus one run at start.
- **Default:** nil (`Features/EventReminders/Data/EventObserver.lua:34`)
- **Lifetime:** session; started once after the login reminders (`Features/EventReminders/EventReminders.lua:38`), never cancelled
- **Writers:** `Start` (`Features/EventReminders/Data/EventObserver.lua:243`)
- **Readers:** `Start` (`Features/EventReminders/Data/EventObserver.lua:240`)
- **Flags:** none
- **Notes:** each run does nothing while `eventReminders.enabled` is off (`Features/EventReminders/Data/EventObserver.lua:206`).

### ER-045 eventObserver.DataManagerTab
- **Category:** UI
- **Location:** `Features/EventReminders/Data/EventObserver.lua:306`
- **Clients:** listed on Retail in debug mode only (`Features/DataManager/Options.lua:181`)
- **Shape:** `{Order = 10, Name = L["Event Reminders"], GetText = eventObserver.GetLog}`: a row in the Data Manager options section that opens the watcher's log (English text of `FormatLog`) read-only in the core's text window.
- **Default:** as written
- **Lifetime:** static; added to `addon.Slots.DataManagerTabs` at feature start (`Features/EventReminders/EventReminders.lua:64`)
- **Writers:** not found
- **Readers:** `Features/DataManager/Options.lua:183-185`
- **Flags:** none
- **Notes:** none

### ER-046 watcher test seams (store override, gamePresent)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventObserver.lua:312-328`
- **Clients:** Retail, Classic (loads)
- **Shape:** `store` may point to a test model instead of the saved `EventObservations` (ER-041); `gamePresent` keeps the game's `present` aside.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `UseSourceForTest` (`Features/EventReminders/Data/EventObserver.lua:313-323`)
- **Readers:** `UseSourceForTest`, `GetObservationsForTest` (`Features/EventReminders/Data/EventObserver.lua:325-328`; `Tests/Schedules.lua:378`)
- **Flags:** none
- **Notes:** test-only.

### ER-047 lowWater / requestEvery
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:13-14`
- **Clients:** Retail, Classic (loads; acts only where `C_EventScheduler` exists)
- **Shape:** `lowWater = 21600` s (ask for more when less is kept ahead); `requestEvery = 300` s (at most one request per 300 s).
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `IsShort` (`Features/EventReminders/Data/EventScheduler.lua:131-134`), `IsPending` (`Features/EventReminders/Data/EventScheduler.lua:136-138`), `Refill` (`Features/EventReminders/Data/EventScheduler.lua:168`)
- **Flags:** none
- **Notes:** none

### ER-048 game (scheduler's source seam)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:18-32`
- **Clients:** Retail, Classic (loads); `Available` false where `C_EventScheduler` is nil (`Features/EventReminders/Data/EventScheduler.lua:19`)
- **Shape:** API list: `C_EventScheduler.HasData()`, `C_EventScheduler.GetScheduledEvents()` (array of `{areaPoiID, eventKey, startTime, endTime, ...}`, `Features/EventReminders/Data/EventScheduler.lua:102-117`), `C_EventScheduler.RequestEvents()`, `InCombatLockdown()`, `WorldMapFrame:IsShown()`, `GetServerTime()`, `C_AreaPoiInfo.GetAreaPOIInfo(nil, id).name`, `addon.Diagnostics.Debug`.
- **Default:** `source = game` (`Features/EventReminders/Data/EventScheduler.lua:32`)
- **Lifetime:** static; swapped by `UseSourceForTest` (`Features/EventReminders/Data/EventScheduler.lua:376-388`)
- **Writers:** `UseSourceForTest` (`Features/EventReminders/Data/EventScheduler.lua:380`)
- **Readers:** `CanAsk` (`Features/EventReminders/Data/EventScheduler.lua:124`), `Read` (`Features/EventReminders/Data/EventScheduler.lua:155`), `Refill` (`Features/EventReminders/Data/EventScheduler.lua:172,176`), `EnsureData` (`Features/EventReminders/Data/EventScheduler.lua:195-203`), `OnSchedulerUpdate` (`Features/EventReminders/Data/EventScheduler.lua:208-216`), `GetName` (`Features/EventReminders/Data/EventScheduler.lua:278`), `KeepOthers` (`Features/EventReminders/Data/EventScheduler.lua:320-328`)
- **Flags:** none
- **Notes:** every call runs under `pcall` (`CallScheduler`, `Features/EventReminders/Data/EventScheduler.lua:143-152`); never asked in combat or with the world map shown (`Features/EventReminders/Data/EventScheduler.lua:124`). No secret-value probe (not found).

### ER-049 watched (scheduler's set)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:34`, `Features/EventReminders/Data/EventScheduler.lua:57-72`
- **Clients:** Retail in practice (world events with `Source == Scheduler`)
- **Shape:** `{ [areaPoiId: number] = true }` for each world event row whose `Source` is `KrowiAF.Enum.EventSource.Scheduler`.
- **Default:** nil; built once the special categories are loaded (`Features/EventReminders/Data/EventScheduler.lua:61-63`)
- **Lifetime:** session (built once)
- **Writers:** `Watched` (`Features/EventReminders/Data/EventScheduler.lua:64-70`)
- **Readers:** `Fill` (`Features/EventReminders/Data/EventScheduler.lua:87-105`), `Read` (`Features/EventReminders/Data/EventScheduler.lua:160`), `IsWanted` (`Features/EventReminders/Data/EventScheduler.lua:184`), `EnsureData` (`Features/EventReminders/Data/EventScheduler.lua:194-195`), `GetOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:248`), `KeepOthers` (`Features/EventReminders/Data/EventScheduler.lua:320`), `ReadForTest` (`Features/EventReminders/Data/EventScheduler.lua:398`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:356`)
- **Flags:** none
- **Notes:** none

### ER-050 starts / ends / cursors
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:35`
- **Clients:** Retail in practice
- **Shape:** `starts[areaPoiId] = {startTime...}` sorted ascending, `ends[areaPoiId] = {endTime...}` parallel, `cursors[areaPoiId] = index` of the first occurrence not ended at the last lookup. About three days of occurrences after a read.
- **Default:** `{}` each; per id `{}`, `{}`, `1` when watched is built (`Features/EventReminders/Data/EventScheduler.lua:68`)
- **Lifetime:** session; replaced on each read (`Fill`, `Features/EventReminders/Data/EventScheduler.lua:92-96`)
- **Writers:** `Watched` (`Features/EventReminders/Data/EventScheduler.lua:68`), `Fill` (`Features/EventReminders/Data/EventScheduler.lua:93-95,107`), `Insert` (`Features/EventReminders/Data/EventScheduler.lua:75-82`), `GetOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:268`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:357-359`)
- **Readers:** `GetOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:246-271`), `IsShort` (`Features/EventReminders/Data/EventScheduler.lua:132`), `ForEachOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:288`), `CountOccurrences` (`Features/EventReminders/Data/EventScheduler.lua:342`; `Tests/Events.lua:210`)
- **Flags:** none
- **Notes:** duplicates under one `eventKey` are skipped (`Features/EventReminders/Data/EventScheduler.lua:104`, ER-052). The cursor restarts at 1 when now moves back (`Features/EventReminders/Data/EventScheduler.lua:262-264`).

### ER-051 names (scheduler POI names)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:35`, `Features/EventReminders/Data/EventScheduler.lua:275-282`
- **Clients:** Retail, Classic (loads); names exist for Retail POIs
- **Shape:** `{ [areaPoiId] = string }`, the game's POI name, read until the game knows it.
- **Default:** `{}` (`Features/EventReminders/Data/EventScheduler.lua:35`)
- **Lifetime:** session
- **Writers:** `GetName` (`Features/EventReminders/Data/EventScheduler.lua:279`), `UseSourceForTest` wipes (`Features/EventReminders/Data/EventScheduler.lua:386`)
- **Readers:** `GetName` (`Features/EventReminders/Data/EventScheduler.lua:276`) used by `GetSchedulerEventDetails` (`Features/EventReminders/Data/EventData.lua:146`), option toggle labels (`Features/EventReminders/EventOptions.lua:131-135`), the timeline (`Features/EventReminders/Timeline/Timeline.lua:171,322,1369`)
- **Flags:** none
- **Notes:** a nil name is stored as nil, so it is read again next time.

### ER-052 seenKeys
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:36`
- **Clients:** Retail in practice
- **Shape:** `{ [eventKey] = true }` for occurrences kept in the current read.
- **Default:** `{}` (`Features/EventReminders/Data/EventScheduler.lua:36`)
- **Lifetime:** session; wiped at each `Fill` and `Reset` (`Features/EventReminders/Data/EventScheduler.lua:91,355`)
- **Writers:** `Fill` (`Features/EventReminders/Data/EventScheduler.lua:106,110`)
- **Readers:** `Fill` (`Features/EventReminders/Data/EventScheduler.lua:104`)
- **Flags:** none
- **Notes:** none

### ER-053 unlisted
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:37`
- **Clients:** Retail in practice
- **Shape:** `{ [areaPoiId] = true }` when the last read left that event short of `lowWater`, so its lookups do not ask again.
- **Default:** `{}` (`Features/EventReminders/Data/EventScheduler.lua:37`)
- **Lifetime:** session
- **Writers:** `Read` (`Features/EventReminders/Data/EventScheduler.lua:161`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:365`)
- **Readers:** `GetOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:258`)
- **Flags:** none
- **Notes:** none

### ER-054 pendingSince / lastAttempt
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:38-39`
- **Clients:** Retail in practice
- **Shape:** server epoch numbers: when the addon asked for data (answer read on EVENT_SCHEDULER_UPDATE for 300 s), and the last read attempt.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Refill` (`Features/EventReminders/Data/EventScheduler.lua:171,175`), `OnSchedulerUpdate` (`Features/EventReminders/Data/EventScheduler.lua:219`), `KeepOthers` (`Features/EventReminders/Data/EventScheduler.lua:325`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:366`)
- **Readers:** `IsPending` (`Features/EventReminders/Data/EventScheduler.lua:137`), `Refill` (`Features/EventReminders/Data/EventScheduler.lua:168`)
- **Flags:** none
- **Notes:** none

### ER-055 inSchedulerCall / stopped
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:40-41`
- **Clients:** Retail in practice
- **Shape:** booleans: an addon call into `C_EventScheduler` is running; EVENT_SCHEDULER_UPDATE fired inside such a call, so the scheduler is not read again this session.
- **Default:** nil
- **Lifetime:** session (`stopped` sticky; kept across `Reset`, `Features/EventReminders/Data/EventScheduler.lua:353`)
- **Writers:** `CallScheduler` (`Features/EventReminders/Data/EventScheduler.lua:144,146`), `OnEvent` (`Features/EventReminders/Data/EventScheduler.lua:228`), `UseSourceForTest` (`Features/EventReminders/Data/EventScheduler.lua:378-385`)
- **Readers:** `OnEvent` (`Features/EventReminders/Data/EventScheduler.lua:225`), `CanAsk` (`Features/EventReminders/Data/EventScheduler.lua:124`), `EnsureData` (`Features/EventReminders/Data/EventScheduler.lua:195`), `KeepOthers` (`Features/EventReminders/Data/EventScheduler.lua:320`)
- **Flags:** none
- **Notes:** when `stopped` is set a debug message is printed (`Features/EventReminders/Data/EventScheduler.lua:229`).

### ER-056 others / keepOthers
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:43-44`
- **Clients:** Retail in practice
- **Shape:** `others = { [areaPoiId] = {Starts = {...}, Ends = {...}} }`: scheduled events KAF has no row for, kept only after the timeline asked (`keepOthers = true`).
- **Default:** `{}`, nil
- **Lifetime:** session; `keepOthers` stays true once set
- **Writers:** `Fill` (`Features/EventReminders/Data/EventScheduler.lua:97-100,109-116`), `KeepOthers` (`Features/EventReminders/Data/EventScheduler.lua:319`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:361-364`), `UseSourceForTest` (`Features/EventReminders/Data/EventScheduler.lua:378-385`)
- **Readers:** `ForEachOccurrence` (`Features/EventReminders/Data/EventScheduler.lua:289-290`), `AnyOtherKept` (`Features/EventReminders/Data/EventScheduler.lua:307-314`), `ForEachOther` (`Features/EventReminders/Data/EventScheduler.lua:333-339`; `Features/EventReminders/Timeline/Timeline.lua:1368`)
- **Flags:** none
- **Notes:** none

### ER-057 listener (scheduler events frame)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:48-55`, `Features/EventReminders/Data/EventScheduler.lua:223-241`
- **Clients:** Retail in practice
- **Shape:** unnamed frame made on first need. Events: `EVENT_SCHEDULER_UPDATE` (registered `Features/EventReminders/Data/EventScheduler.lua:198`, `Features/EventReminders/Data/EventScheduler.lua:323`), `PLAYER_REGEN_ENABLED` (registered `Features/EventReminders/Data/EventScheduler.lua:128`, unregistered `Features/EventReminders/Data/EventScheduler.lua:234`, `Features/EventReminders/Data/EventScheduler.lua:368`). Handler `OnEvent` (`Features/EventReminders/Data/EventScheduler.lua:223-241`).
- **Default:** nil until `Listener()` (`Features/EventReminders/Data/EventScheduler.lua:49-55`)
- **Lifetime:** session
- **Writers:** `Listener` (`Features/EventReminders/Data/EventScheduler.lua:50-52`)
- **Readers:** `EnsureData`, `KeepOthers`, `WaitForCombat`, `Reset`
- **Flags:** none
- **Notes:** EVENT_SCHEDULER_UPDATE is never unregistered once registered. Only the answer to the addon's own request is read (`Features/EventReminders/Data/EventScheduler.lua:207-211`).

### ER-058 scheduler test seams (testing, source swap, gameStopped, gameKeepOthers)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventScheduler.lua:42`, `Features/EventReminders/Data/EventScheduler.lua:345-402`
- **Clients:** Retail, Classic (loads)
- **Shape:** `testing` (a fixture is in the cache, nothing refills it), and the game's `stopped`/`keepOthers` kept aside while a model runs.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `LoadForTest` (`Features/EventReminders/Data/EventScheduler.lua:349`), `Reset` (`Features/EventReminders/Data/EventScheduler.lua:366`), `UseSourceForTest` (`Features/EventReminders/Data/EventScheduler.lua:378`)
- **Readers:** `CanAsk` (`Features/EventReminders/Data/EventScheduler.lua:124`); `Tests/Events.lua:250,432`, `Tests/Memory.lua:269`, `Tests/Timeline.lua:664`
- **Flags:** none
- **Notes:** test-only.

### ER-059 week / halfWeek
- **Category:** STATIC
- **Location:** `Features/EventReminders/Data/EventSchedules.lua:15`
- **Clients:** Retail, Classic (loads)
- **Shape:** 604800 and 302400 seconds.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetInterval` (`Features/EventReminders/Data/EventSchedules.lua:49-56`), `CycleStart` (`Features/EventReminders/Data/EventSchedules.lua:97`)
- **Flags:** DUPLICATE (`week` also defined in `Features/EventReminders/Timeline/Timeline.lua:15`)
- **Notes:** none

### ER-060 game (fixed schedules' source seam)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Data/EventSchedules.lua:19-26`
- **Clients:** Retail, Classic (loads)
- **Shape:** API list: `GetCurrentRegion()`, `C_DateAndTime.GetSecondsUntilWeeklyReset()`, `EventObserver.GetLearned(key, region)`, `C_QuestLog.IsQuestFlaggedCompleted(questId)`, `GetServerTime()`.
- **Default:** `source = game` (`Features/EventReminders/Data/EventSchedules.lua:26`)
- **Lifetime:** static; swapped by `UseSourceForTest` (`Features/EventReminders/Data/EventSchedules.lua:178-180`)
- **Writers:** `UseSourceForTest`
- **Readers:** `CycleStart` (`Features/EventReminders/Data/EventSchedules.lua:93,99`), `RotationAnchor` (`Features/EventReminders/Data/EventSchedules.lua:110`), `GetWindow` (`Features/EventReminders/Data/EventSchedules.lua:135-138`), `ForEachWindow` (`Features/EventReminders/Data/EventSchedules.lua:159-163`)
- **Flags:** none
- **Notes:** `Requires` (a quest id on a family) hides a family's windows for a character who has not done that quest (`Features/EventReminders/Data/EventSchedules.lua:135,159`).

### ER-061 byEvent
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventSchedules.lua:28-47`
- **Clients:** Retail, Classic (loads; `KrowiAF.EventSchedules` has Retail data only)
- **Shape:** index of fixed-schedule events.
  ```
  {
    [eventId: number] = { Family: table, From: number, To: number, Turn: number? }  -- Turn: position in family.Rotation
  }
  ```
  Built from families with `Fixed` in `KrowiAF.EventSchedules` (`Api/EventDataApi.lua:19`; data such as `DataAddons/Retail/10_Dragonflight/EventSchedules.lua:9-17`). Family fields read: `Fixed`, `Rotation`, `Window`, `Windows`, `Interval`, `Reset` ("Weekly"/"HalfWeekly"), `Anchor`, `Anchors`, `RotationAnchors`, `Requires`.
- **Default:** nil; built on first use (`Features/EventReminders/Data/EventSchedules.lua:30-46`)
- **Lifetime:** session (built once)
- **Writers:** `Index` (`Features/EventReminders/Data/EventSchedules.lua:34-45`)
- **Readers:** `GetWindow` (`Features/EventReminders/Data/EventSchedules.lua:134`), `ForEachWindow` (`Features/EventReminders/Data/EventSchedules.lua:158`)
- **Flags:** none
- **Notes:** a window is chosen in the current or next cycle (`Features/EventReminders/Data/EventSchedules.lua:143-151`); a reset-tied family's cycle is derived from the seconds until the weekly reset (`Features/EventReminders/Data/EventSchedules.lua:92-97`), others from the learned start (ER-041) or the shipped anchor (`Features/EventReminders/Data/EventSchedules.lua:99-100`).

### ER-062 family.Key / family.Definition (written onto KrowiAF.EventSchedules)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Data/EventSchedules.lua:36`, `Features/EventReminders/Data/EventSchedules.lua:60-81`
- **Clients:** Retail, Classic (loads)
- **Shape:** fields added at runtime to the static family tables: `Key` = the family's key in `KrowiAF.EventSchedules`; `Definition` = string `"<interval>,<rotation ids...>,<from>:<to>,<id>=<from>:<to>..."`.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Index` (`Features/EventReminders/Data/EventSchedules.lua:36`), `GetDefinition` (`Features/EventReminders/Data/EventSchedules.lua:79`), `Watched` (`Features/EventReminders/Data/EventObserver.lua:62`), `FormatLog` (`Features/EventReminders/Data/EventObserver.lua:275`)
- **Readers:** `CycleStart`/`RotationAnchor` (`Features/EventReminders/Data/EventSchedules.lua:99,110`), `Entry`/`Confirm`/`GetLearned`/`LearnedStatus` (`Features/EventReminders/Data/EventObserver.lua:166,145,233,257`)
- **Flags:** DUPLICATE (`Key` repeats the table key of `KrowiAF.EventSchedules`, written in three places; `Definition` is also saved per learned entry, ER-041)
- **Notes:** none

### ER-063 Per-event toggle rows (Reminder events section)
- **Category:** UI
- **Location:** `Features/EventReminders/EventOptions.lua:9-119`
- **Clients:** Retail, Classic (built from each client's own `KrowiAF.EventData`; the sections for "Other calendar events" and the world-event expansions are marked `Retail = true`, `Features/EventReminders/Options.lua:842-862`)
- **Shape:** option rows injected into the options table at `<feature path>.args.Settings.args.<Calendar|World>Events.args[.EXPANSION_NAME<n>.args].<group>.args`: per event one toggle keyed by its first id (`tostring(eventIds[1])`, name = the event's short name, or for a scheduler event a function returning the game's POI name), plus per group `Blank1`, `Blank2` (only without expansion), `SelectAll`, `DeselectAll` (orders 1000-1003). Widget events are listed under World Events (`Features/EventReminders/EventOptions.lua:151-153`). Group key = display name with punctuation, control and space characters replaced by `_` (`Features/EventReminders/EventOptions.lua:30-32`).
- **Default:** built in the registry's late options step (`Features/EventReminders/Options.lua:895`)
- **Lifetime:** session (rebuilt every session)
- **Writers:** `InjectOptionsTable` (`Features/EventReminders/EventOptions.lua:36-69`), `RegisterDynamicDeSelectAllEventOptions` (`Features/EventReminders/EventOptions.lua:89-119`)
- **Readers:** the options window; `SetEvents` walks `addon.Options.OptionsTable.args` by path (`Features/EventReminders/EventOptions.lua:77-87`)
- **Flags:** none
- **Notes:** a toggle's checked state is read from the first id only, while setting it writes every id of the event (`Features/EventReminders/EventOptions.lua:61-65`). Each set refreshes the side buttons (`Features/EventReminders/EventOptions.lua:66`). Select All / Deselect All call every row's `set` in that group.

### ER-064 KrowiAF.InjectEventDataDynamicOptions / KrowiAF.RegisterEventDataOptions
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/EventOptions.lua:121-127`, `Features/EventReminders/EventOptions.lua:137-160`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** public functions on the global `KrowiAF` table (kept for plugins). `InjectEventDataDynamicOptions` walks `KrowiAF.EventData[expansion][i]` (positional rows whose first element is `KrowiAF.AddEventData`, inserted by `DataAddons/Loaders/EventData.lua:6`) and calls `RegisterEventDataOptions(eventIds, eventType, categoryId, icon, eventName, eventGroup, groupOrder, expansionId, hideByDefault, mapId, source)`, which registers the per-event defaults (ER-127..129) and the rows (ER-063). A table `eventName` uses its second part (`Features/EventReminders/EventOptions.lua:141-143`).
- **Default:** none
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the registry's `Late` step (`Features/EventReminders/Options.lua:895`)
- **Flags:** none
- **Notes:** the data rows' 12th value (`place`) is not passed on (`Features/EventReminders/EventOptions.lua:137`).

### ER-065 eventReminders.Enum
- **Category:** STATIC
- **Location:** `Features/EventReminders/EventReminders.lua:16-22`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** the numbers the feature's dropdowns save, by name.
  ```
  {
    SideButtonsAnchor = { AchievementWindow = 1, WorldMap = 2 },
    TimeDisplayLine1 = { EndTime = 1, TimeLeft = 2 },
    TimeDisplayLine2 = { None = 1, EndTime = 2, TimeLeft = 3 },
    PopUpsAppliesTo = { EveryAlert = 1, EventReminders = 2 },
    PopUpsGrowDirection = { Up = 1, Down = 2 }
  }
  ```
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Features/EventReminders/AlertSystem.lua:29-31,66`, `Features/EventReminders/Options.lua:14,41-106`, `Features/EventReminders/SideButtonSystem.lua:12`, `Features/EventReminders/Help.lua:24`
- **Flags:** none
- **Notes:** saved values; a number must never change meaning (`.claude/rules/settings.md`).

### ER-066 eventReminders.Listener (login and calendar listener)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/EventReminders.lua:48-55`, `Features/EventReminders/EventReminders.lua:69-77`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); made only when the feature starts
- **Shape:** unnamed frame; events `PLAYER_ENTERING_WORLD` (`Features/EventReminders/EventReminders.lua:72`; acts only when isLogin or isReload, `Features/EventReminders/EventReminders.lua:27-29`) and `ADDON_LOADED` for `Blizzard_Calendar` (`Features/EventReminders/EventReminders.lua:76`, unregistered after it, `Features/EventReminders/EventReminders.lua:52`), unless the calendar is already loaded (`Features/EventReminders/EventReminders.lua:73-74`).
- **Default:** none
- **Lifetime:** session
- **Writers:** `Start` (`Features/EventReminders/EventReminders.lua:69-77`)
- **Readers:** the game; `Tests/Features.lua:41`
- **Flags:** none
- **Notes:** zoning into an instance fires PLAYER_ENTERING_WORLD without either flag and shows nothing (`Features/EventReminders/EventReminders.lua:24-29`).

### ER-067 Login / reload reminder timers
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/EventReminders.lua:34-45`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** two `C_Timer.After(0, ...)` then `C_Timer.After(delay, ...)` chains per login or reload: active events after `eventReminders.onLoginDelay` (ensures scheduler data, shows active reminders, starts the watcher), upcoming holidays after `eventReminders.onLoginUpcomingDelay`.
- **Default:** delays 5 and 6 s (`Features/EventReminders/Options.lua:39-40`)
- **Lifetime:** session (one-shot timers)
- **Writers:** `OnEnteringWorld` (`Features/EventReminders/EventReminders.lua:34-45`)
- **Readers:** not found (one-shot)
- **Flags:** none
- **Notes:** the moment ("onLogin" or "onReload") picks which trigger settings apply (`Features/EventReminders/EventReminders.lua:31-33`).

### ER-068 Minimap icon Shift click (IconClicks slot entry)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/EventReminders.lua:68`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); added only when the feature starts
- **Shape:** `{Modifier = "Shift", Label = L["Icon Shift Left click"], Run = Timeline.Open}` added to `addon.Slots.IconClicks` (`Slots.lua:151-155`): Shift + left click on the minimap icon / addon compartment opens the event timeline, and the icon tooltip names it (`Icon.lua:8-17`).
- **Default:** as written
- **Lifetime:** session
- **Writers:** `Start` (`Features/EventReminders/EventReminders.lua:68`)
- **Readers:** `Icon.lua:8,15`
- **Flags:** none
- **Notes:** none

### ER-069 eventReminders.enabled (feature switch)
- **Category:** SETTING
- **Location:** `Features/EventReminders/EventReminders.lua:93`, declared at `Features.lua:89`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Event reminders" on top of the Event reminders section, reload required (`Features.lua:166-172`).
- **Default:** `true` (`Features.lua:89`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["eventReminders.enabled"]`, options profile per character via `Options.ProfileOf`; saved only when it differs from the default, `Settings/Store.lua:185-198,540-553`)
- **Writers:** the switch row (`Features.lua:172`), `features.SetSwitch` (`Features.lua:462`)
- **Readers:** registry start (`Features.lua:75`); `Features/EventReminders/AlertSystem.lua:227,727,757,786`; `Features/EventReminders/Data/EventScheduler.lua:181`; `Features/EventReminders/Data/EventObserver.lua:206,240`; `Features/EventReminders/SideButtonSystem.lua:128`
- **Flags:** none
- **Notes:** off at load: nothing of the feature starts (no frames, listeners, tickers). Turned off within the session: the watcher, scheduler, refresh ticker start and side buttons check it again at their next call. Old key `EventReminders.Enabled` renamed by `Settings/Renames.lua:86`.
- **See also:** ROOT-048

### ER-070 Help pages "events" and "eventlist"
- **Category:** STATIC
- **Location:** `Features/EventReminders/Help.lua:30-55`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** two help pages registered with `addon.Features.AddHelp`: `events` (title `L["Event Reminders"]`; picture "Reminders", intro text by the side-button anchor setting, terms for click, right click, time, timeline) and `eventlist` (title `L["Help Eventlist Title"]`, intro). Each has a Show me scene that shows placeholder pop-ups for the fade delay (`Features/EventReminders/Help.lua:13-20`; world events first for `eventlist`).
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the options window's help (Features registry)
- **Flags:** none
- **Notes:** the intro reads `eventReminders.sideButtonsAnchor` each draw (`Features/EventReminders/Help.lua:23-28`).

### ER-071 addon.Gui.EventReminderMenu (side buttons' right-click menu)
- **Category:** UI
- **Location:** `Features/EventReminders/Menu/EventReminderMenu.lua:2-28`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); Blizzard-style menu on modern clients (`modern = IsModern`, `Features/EventReminders/Menu/EventReminderMenu.lua:6`)
- **Shape:** `{ Sections = { section... } }` in load order: Stop tracking (ER-073), Open Event Timeline (ER-072). Menu title = `event.EventDetails.Name` or `L["Unknown"]` (`Features/EventReminders/Menu/EventReminderMenu.lua:9`). `menuBuilder` made at file load.
- **Default:** `Sections = {}` (`Features/EventReminders/Menu/EventReminderMenu.lua:3`)
- **Lifetime:** static after load
- **Writers:** `tinsert` by `Features/EventReminders/Menu/StopTracking.lua:3`, `Features/EventReminders/Menu/OpenTimeline.lua:3`
- **Readers:** `CreateMenu` (`Features/EventReminders/Menu/EventReminderMenu.lua:11-15`); `Open` from the side button right click (`Features/EventReminders/SideButton/SideButtonMixin.lua:25`)
- **Flags:** none
- **Notes:** `GetLastSection` (`Features/EventReminders/Menu/EventReminderMenu.lua:25-28`) has no caller (not found). `Open` ignores its anchor parameters (`Features/EventReminders/Menu/EventReminderMenu.lua:18-23`).

### ER-072 Open Event Timeline (menu section)
- **Category:** UI
- **Location:** `Features/EventReminders/Menu/OpenTimeline.lua:2-14`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** section `{CheckAdd = always true, Add = button L["Open Event Timeline"] -> Timeline.Open}`.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** ER-071
- **Flags:** none
- **Notes:** a pop-up has no menu; its right click closes it (`Features/EventReminders/Menu/OpenTimeline.lua:5-6`).

### ER-073 Stop tracking (menu section)
- **Category:** UI
- **Location:** `Features/EventReminders/Menu/StopTracking.lua:2-34`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** section with one button `L["Stop tracking"]` that sets the event's id and its linked ids to false in `eventReminders.<calendar|widget|world>Events` (key built from the `KrowiAF.Enum.EventType` name, `Features/EventReminders/Menu/StopTracking.lua:9-16,23-24`) and refreshes the side buttons.
- **Default:** as written
- **Lifetime:** static
- **Writers:** writes the per-event maps (`Features/EventReminders/Menu/StopTracking.lua:25-29`)
- **Readers:** ER-071
- **Flags:** none
- **Notes:** the refresh uses the cached active list (ER-035), so the button stays until the next ticker refresh.

### ER-074 eventReminders.chatMessages.onEventStart.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:22`; row `Features/EventReminders/Options.lua:565-569`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for active events, "When an event starts".
- **Default:** `false` (`Features/EventReminders/Options.lua:22`)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>][key]`, per options profile; only when not default, `Settings/Store.lua:185-198,540-553`)
- **Writers:** options row via `addon.Settings.Row` (`Settings/Store.lua:150`) at `Features/EventReminders/Options.lua:565`
- **Readers:** `Triggers["chatMessages.onEventStart"].Show` (`Features/EventReminders/AlertSystem.lua:57`) read by `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:532`) from `RemindOnRefresh` once the active login pass ran (`Features/EventReminders/AlertSystem.lua:662-663`, ER-166), which `Refresh` calls (`Features/EventReminders/AlertSystem.lua:708`); row disables (`Features/EventReminders/Options.lua:574,580`)
- **Flags:** none
- **Notes:** reminders "when an event starts" run only while the refresh ticker runs (ER-027).

### ER-075 eventReminders.chatMessages.onEventStart.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:23`; row `Features/EventReminders/Options.lua:570-575`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances"; greyed while Show is off.
- **Default:** `false` (`Features/EventReminders/Options.lua:23`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile, `Settings/Store.lua:185-198`)
- **Writers:** options row (`Features/EventReminders/Options.lua:570`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:532`) via `Triggers` (`Features/EventReminders/AlertSystem.lua:57`)
- **Flags:** none
- **Notes:** "in an instance" means `select(3, GetInstanceInfo()) ~= 0` (difficulty id) (`Features/EventReminders/AlertSystem.lua:530`).

### ER-076 eventReminders.chatMessages.onEventStart.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:24`; row `Features/EventReminders/Options.lua:576-581`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available" (column "Only with a time").
- **Default:** `true` (`Features/EventReminders/Options.lua:24`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:576`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:534`) -> `ShowActiveEventChatMessage` (`Features/EventReminders/AlertSystem.lua:512`)
- **Flags:** none
- **Notes:** an event without `EventDetails.EndTime` gets no line and no record, so it is tried again at the next refresh (`Features/EventReminders/AlertSystem.lua:512`).

### ER-077 eventReminders.chatMessages.onEventStartUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:25`; row `Features/EventReminders/Options.lua:628-632`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for upcoming calendar events, "When an event starts".
- **Default:** `true` (`Features/EventReminders/Options.lua:25`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:628`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:599`) from `RemindOnRefresh` once the upcoming login pass ran (`Features/EventReminders/AlertSystem.lua:665-666`, ER-166), which `Refresh` calls (`Features/EventReminders/AlertSystem.lua:708`); row disables (`Features/EventReminders/Options.lua:637`)
- **Flags:** none
- **Notes:** because ER-034 is cached for the session, this trigger can only show holidays that were already in the list.

### ER-078 eventReminders.chatMessages.onEventStartUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:26`; row `Features/EventReminders/Options.lua:633-638`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:26`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:633`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:599`)
- **Flags:** none
- **Notes:** none

### ER-079 eventReminders.chatMessages.onLogin.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:27`; row `Features/EventReminders/Options.lua:519-523`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for active events, "On login".
- **Default:** `false` (`Features/EventReminders/Options.lua:27`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:519`)
- **Readers:** `ShowActiveEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:772`), `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:532`), via `Features/EventReminders/EventReminders.lua:32`
- **Flags:** none
- **Notes:** when off, every event active at login is recorded as already reminded in chat (`Features/EventReminders/AlertSystem.lua:772-776`), so "When an event starts" will not print it later.

### ER-080 eventReminders.chatMessages.onLogin.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:28`; row `Features/EventReminders/Options.lua:524-529`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:28`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:524`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:532`)
- **Flags:** none
- **Notes:** none

### ER-081 eventReminders.chatMessages.onLogin.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:29`; row `Features/EventReminders/Options.lua:530-535`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available".
- **Default:** `true` (`Features/EventReminders/Options.lua:29`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:530`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:534`)
- **Flags:** none
- **Notes:** none

### ER-082 eventReminders.chatMessages.onLoginUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:30`; row `Features/EventReminders/Options.lua:594-598`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for upcoming calendar events, "On login".
- **Default:** `true` (`Features/EventReminders/Options.lua:30`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:594`)
- **Readers:** `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:809`), `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:599`), via `Features/EventReminders/EventReminders.lua:33`
- **Flags:** none
- **Notes:** when off, every upcoming holiday is recorded as reminded (`Features/EventReminders/AlertSystem.lua:809-816`).

### ER-083 eventReminders.chatMessages.onLoginUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:31`; row `Features/EventReminders/Options.lua:599-604`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:31`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:599`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:599`)
- **Flags:** none
- **Notes:** none

### ER-084 eventReminders.chatMessages.onReload.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:32`; row `Features/EventReminders/Options.lua:542-546`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for active events, "On reload".
- **Default:** `false` (`Features/EventReminders/Options.lua:32`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:542`)
- **Readers:** as ER-079 for a reload (`Features/EventReminders/EventReminders.lua:31-32`, `Features/EventReminders/AlertSystem.lua:772,532`)
- **Flags:** none
- **Notes:** none

### ER-085 eventReminders.chatMessages.onReload.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:33`; row `Features/EventReminders/Options.lua:547-552`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:33`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:547`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:532`)
- **Flags:** none
- **Notes:** none

### ER-086 eventReminders.chatMessages.onReload.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:34`; row `Features/EventReminders/Options.lua:553-558`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available".
- **Default:** `true` (`Features/EventReminders/Options.lua:34`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:553`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:534`)
- **Flags:** none
- **Notes:** none

### ER-087 eventReminders.chatMessages.onReloadUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:35`; row `Features/EventReminders/Options.lua:611-615`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Chat messages for upcoming calendar events, "On reload".
- **Default:** `true` (`Features/EventReminders/Options.lua:35`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:611`)
- **Readers:** as ER-082 for a reload (`Features/EventReminders/AlertSystem.lua:809,599`)
- **Flags:** none
- **Notes:** none

### ER-088 eventReminders.chatMessages.onReloadUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:36`; row `Features/EventReminders/Options.lua:616-621`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:36`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:616`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:599`)
- **Flags:** none
- **Notes:** none

### ER-089 eventReminders.compact
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:37`; row `Features/EventReminders/Options.lua:226-230`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Compact Reminders" (reload required): small pop-up and side-button templates, and only the first time line.
- **Default:** `false` (`Features/EventReminders/Options.lua:37`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:226`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:240,436,463`; `Features/EventReminders/SideButtonSystem.lua:22`; Second Line row disabled (`Features/EventReminders/Options.lua:259`)
- **Flags:** none
- **Notes:** the template is chosen once (pop-ups at load, side buttons when each is first made); the line-2 suppression applies at once.

### ER-090 eventReminders.dateTimeFormat.startTimeAndEndTime
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:38`; rows `Features/EventReminders/Options.lua:666-679`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** string, a Lua `date()` format, set by a Presets dropdown or a free Custom input; used for "End Time" lines.
- **Default:** `"%d/%m/%Y %R"` (`Features/EventReminders/Options.lua:38`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `StartTimeAndEndTimeCustomSet` (`Features/EventReminders/Options.lua:205-209`) from both rows (`Features/EventReminders/Options.lua:671-673,678`)
- **Readers:** `LocalizeDateFormat` (`Features/EventReminders/AlertSystem.lua:364`); `StartTimeAndEndTimePresetsGet` (`Features/EventReminders/Options.lua:196-203`)
- **Flags:** none
- **Notes:** an invalid custom format is passed to `date()` unchecked (`Features/EventReminders/AlertSystem.lua:392`). The format is applied to the player's local clock.

### ER-091 eventReminders.onLoginDelay
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:39`; row `Features/EventReminders/Options.lua:267-271`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Delay for Active Events", seconds, 1-600 step 1.
- **Default:** `5` (`Features/EventReminders/Options.lua:39`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:267`)
- **Readers:** `OnEnteringWorld` (`Features/EventReminders/EventReminders.lua:35`)
- **Flags:** none
- **Notes:** also delays the scheduler's first read and the watcher's start (`Features/EventReminders/EventReminders.lua:36-38`).

### ER-092 eventReminders.onLoginUpcomingDelay
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:40`; row `Features/EventReminders/Options.lua:272-276`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Delay for Upcoming Holidays", seconds, 1-600 step 1.
- **Default:** `6` (`Features/EventReminders/Options.lua:40`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:272`)
- **Readers:** `OnEnteringWorld` (`Features/EventReminders/EventReminders.lua:42`)
- **Flags:** none
- **Notes:** none

### ER-093 eventReminders.popUps.appliesTo
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:41`; row `Features/EventReminders/Options.lua:432-439`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** dropdown "Position Applies To": `PopUpsAppliesTo` 1 Every alert (the game's toasts move too and the pop-ups continue their stack), 2 Only event reminders.
- **Default:** `1` EveryAlert (`Features/EventReminders/Options.lua:41`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `PopUpsAppliesToSet` (`Features/EventReminders/Options.lua:157-161`)
- **Readers:** `ApplyLocation` (`Features/EventReminders/AlertSystem.lua:207`)
- **Flags:** none
- **Notes:** greyed while following another addon (`Features/EventReminders/Options.lua:438`).

### ER-094 eventReminders.popUps.fadeDelay
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:42`; row `Features/EventReminders/Options.lua:497-501`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Fade After", seconds, 1-120.
- **Default:** `10` (`Features/EventReminders/Options.lua:42`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:497`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:488,564`; `Features/EventReminders/Help.lua:18`
- **Flags:** none
- **Notes:** none

### ER-095 eventReminders.popUps.growDirection
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:43`; row `Features/EventReminders/Options.lua:440-447`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** dropdown "Grow Direction": `PopUpsGrowDirection` 1 Up, 2 Down.
- **Default:** `1` Up (`Features/EventReminders/Options.lua:43`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `PopUpsGrowDirectionSet` (`Features/EventReminders/Options.lua:163-167`)
- **Readers:** `GrowPoints` (`Features/EventReminders/AlertSystem.lua:66`)
- **Flags:** none
- **Notes:** under Every alert it also restacks the game's own toasts (`Features/EventReminders/AlertSystem.lua:182-197`).

### ER-096 eventReminders.popUps.maxAlerts
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:44`; row `Features/EventReminders/Options.lua:492-496`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Pop-Ups at Once", 1-100.
- **Default:** `5` (`Features/EventReminders/Options.lua:44`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:492`)
- **Readers:** `Load` (`Features/EventReminders/AlertSystem.lua:241`), `GetActiveSubSystem` (`Features/EventReminders/AlertSystem.lua:262`)
- **Flags:** none
- **Notes:** read only when the subsystem is made: a change needs a reload, which its description does not say (`Features/EventReminders/Options.lua:495`).

### ER-097 eventReminders.popUps.offsetX
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:45`; row `Features/EventReminders/Options.lua:455-461`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Horizontal Position", -2000..2000 from the screen's bottom centre.
- **Default:** `0` (`Features/EventReminders/Options.lua:45`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `PopUpsOffsetXSet` (`Features/EventReminders/Options.lua:175-179`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:174,206`
- **Flags:** none
- **Notes:** greyed while following another addon.

### ER-098 eventReminders.popUps.offsetY
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:46`; row `Features/EventReminders/Options.lua:462-468`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Vertical Position", 0..2000 from the screen's bottom.
- **Default:** `128` (`Features/EventReminders/Options.lua:46`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `PopUpsOffsetYSet` (`Features/EventReminders/Options.lua:181-185`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:174,206`
- **Flags:** none
- **Notes:** none

### ER-099 eventReminders.popUps.onEventStart.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:47`; row `Features/EventReminders/Options.lua:350-354`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for active events, "When an event starts".
- **Default:** `true` (`Features/EventReminders/Options.lua:47`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:350`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531`) from `RemindOnRefresh` once the active login pass ran (`Features/EventReminders/AlertSystem.lua:662-663`, ER-166), which `Refresh` calls (`Features/EventReminders/AlertSystem.lua:708`); row disables (`Features/EventReminders/Options.lua:359,365`)
- **Flags:** none
- **Notes:** depends on the refresh ticker having started (ER-027).

### ER-100 eventReminders.popUps.onEventStart.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:48`; row `Features/EventReminders/Options.lua:355-360`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:48`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:355`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531`)
- **Flags:** none
- **Notes:** none

### ER-101 eventReminders.popUps.onEventStart.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:49`; row `Features/EventReminders/Options.lua:361-366`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available".
- **Default:** `true` (`Features/EventReminders/Options.lua:49`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:361`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:533`) -> `ShowActiveEventPopUp` (`Features/EventReminders/AlertSystem.lua:485`)
- **Flags:** none
- **Notes:** none

### ER-102 eventReminders.popUps.onEventStartUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:50`; row `Features/EventReminders/Options.lua:413-417`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for upcoming calendar events, "When an event starts".
- **Default:** `true` (`Features/EventReminders/Options.lua:50`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:413`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598`) from `RemindOnRefresh` once the upcoming login pass ran (`Features/EventReminders/AlertSystem.lua:665-666`, ER-166), which `Refresh` calls (`Features/EventReminders/AlertSystem.lua:708`)
- **Flags:** none
- **Notes:** none

### ER-103 eventReminders.popUps.onEventStartUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:51`; row `Features/EventReminders/Options.lua:418-423`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:51`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:418`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598`)
- **Flags:** none
- **Notes:** none

### ER-104 eventReminders.popUps.onLogin.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:52`; row `Features/EventReminders/Options.lua:304-308`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for active events, "On login".
- **Default:** `true` (`Features/EventReminders/Options.lua:52`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:304`)
- **Readers:** `ShowActiveEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:767`), `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531`), via `Features/EventReminders/EventReminders.lua:32`
- **Flags:** none
- **Notes:** when off, all events active at login are recorded as already shown (`Features/EventReminders/AlertSystem.lua:767-771`). With this and the chat counterpart both unable to show, and the upcoming login pass unable to show either, the start-of-event ticker does not start (ER-027).

### ER-105 eventReminders.popUps.onLogin.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:53`; row `Features/EventReminders/Options.lua:309-314`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:53`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:309`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531`)
- **Flags:** none
- **Notes:** none

### ER-106 eventReminders.popUps.onLogin.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:54`; row `Features/EventReminders/Options.lua:315-320`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available".
- **Default:** `true` (`Features/EventReminders/Options.lua:54`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:315`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:533`)
- **Flags:** none
- **Notes:** none

### ER-107 eventReminders.popUps.onLoginUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:55`; row `Features/EventReminders/Options.lua:379-383`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for upcoming calendar events, "On login".
- **Default:** `true` (`Features/EventReminders/Options.lua:55`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:379`)
- **Readers:** `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` (`Features/EventReminders/AlertSystem.lua:801`), `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598`), via `Features/EventReminders/EventReminders.lua:33`
- **Flags:** none
- **Notes:** none

### ER-108 eventReminders.popUps.onLoginUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:56`; row `Features/EventReminders/Options.lua:384-389`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:56`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:384`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598`)
- **Flags:** none
- **Notes:** none

### ER-109 eventReminders.popUps.onReload.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:57`; row `Features/EventReminders/Options.lua:327-331`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for active events, "On reload".
- **Default:** `true` (`Features/EventReminders/Options.lua:57`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:327`)
- **Readers:** as ER-104 for a reload (`Features/EventReminders/AlertSystem.lua:767,531`)
- **Flags:** none
- **Notes:** none

### ER-110 eventReminders.popUps.onReload.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:58`; row `Features/EventReminders/Options.lua:332-337`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:58`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:332`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:531`)
- **Flags:** none
- **Notes:** none

### ER-111 eventReminders.popUps.onReload.showOnlyWhenTimeDataIsAvailable
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:59`; row `Features/EventReminders/Options.lua:338-343`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Only when time data is available".
- **Default:** `true` (`Features/EventReminders/Options.lua:59`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:338`)
- **Readers:** `ShowActiveEvents` (`Features/EventReminders/AlertSystem.lua:533`)
- **Flags:** none
- **Notes:** none

### ER-112 eventReminders.popUps.onReloadUpcoming.show
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:60`; row `Features/EventReminders/Options.lua:396-400`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Show", Pop ups for upcoming calendar events, "On reload".
- **Default:** `true` (`Features/EventReminders/Options.lua:60`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:396`)
- **Readers:** as ER-107 for a reload (`Features/EventReminders/AlertSystem.lua:801,598`)
- **Flags:** none
- **Notes:** none

### ER-113 eventReminders.popUps.onReloadUpcoming.showInInstances
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:61`; row `Features/EventReminders/Options.lua:401-406`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "In instances".
- **Default:** `false` (`Features/EventReminders/Options.lua:61`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:401`)
- **Readers:** `ShowUpcomingCalendarEvents` (`Features/EventReminders/AlertSystem.lua:598`)
- **Flags:** none
- **Notes:** none

### ER-114 eventReminders.popUps.spacing
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:62`; row `Features/EventReminders/Options.lua:448-454`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Spacing", 0-100 pixels between pop-ups (and the game's toasts under Every alert).
- **Default:** `10` (`Features/EventReminders/Options.lua:62`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `PopUpsSpacingSet` (`Features/EventReminders/Options.lua:169-173`)
- **Readers:** `GrowPoints` (`Features/EventReminders/AlertSystem.lua:67,69`)
- **Flags:** none
- **Notes:** none

### ER-115 eventReminders.refreshInterval
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:63`; row `Features/EventReminders/Options.lua:277-281`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Refresh Every", seconds, 1-3600.
- **Default:** `60` (`Features/EventReminders/Options.lua:63`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:277`)
- **Readers:** `GetRefreshInterval` (`Features/EventReminders/AlertSystem.lua:626`)
- **Flags:** none
- **Notes:** a change applies at the next tick of the old interval (`Features/EventReminders/AlertSystem.lua:695`).

### ER-116 eventReminders.sideButtonsAnchor
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:64`; row `Features/EventReminders/Options.lua:232-238`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** dropdown "Side Buttons Beside": `SideButtonsAnchor` 1 Achievement Window (`AchievementFrame`), 2 World Map (`WorldMapFrame`).
- **Default:** `1` AchievementWindow (`Features/EventReminders/Options.lua:64`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `SideButtonsAnchorSet` (`Features/EventReminders/Options.lua:141-145`), which reattaches at once (`Features/EventReminders/SideButtonSystem.lua:142-151`)
- **Readers:** `GetAnchor` (`Features/EventReminders/SideButtonSystem.lua:13,15`), `Features/EventReminders/Help.lua:24`
- **Flags:** none
- **Notes:** after a profile switch the buttons move only after a reload (`Features/EventReminders/SideButtonSystem.lua:5-7`).

### ER-117 eventReminders.timeDisplay.line1
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:65`; row `Features/EventReminders/Options.lua:246-252`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** dropdown "First Line": `TimeDisplayLine1` 1 End Time, 2 Time Left. For an upcoming holiday, End Time shows the start (preceded by "In").
- **Default:** `1` EndTime (`Features/EventReminders/Options.lua:65`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `TimeDisplayLine1Set` (`Features/EventReminders/Options.lua:129-133`)
- **Readers:** `GetRuntimeText` (`Features/EventReminders/AlertSystem.lua:421,430,432`), `GetUpcomingText` (`Features/EventReminders/AlertSystem.lua:450,457,459`)
- **Flags:** none
- **Notes:** an upcoming holiday with "End Time" reads "In <start date>" (`Features/EventReminders/AlertSystem.lua:455-458`, `Features/EventReminders/AlertFrame/AlertFrameMixin.lua:71`).

### ER-118 eventReminders.timeDisplay.line2
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:66`; row `Features/EventReminders/Options.lua:253-260`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** dropdown "Second Line": `TimeDisplayLine2` 1 None, 2 End Time, 3 Time Left; greyed while Compact is on.
- **Default:** `3` TimeLeft (`Features/EventReminders/Options.lua:66`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `TimeDisplayLine2Set` (`Features/EventReminders/Options.lua:135-139`)
- **Readers:** `GetRuntimeText` (`Features/EventReminders/AlertSystem.lua:421,436-441`), `GetUpcomingText` (`Features/EventReminders/AlertSystem.lua:450,463-468`)
- **Flags:** none
- **Notes:** for an upcoming holiday, line 2 End Time shows its end (`Features/EventReminders/AlertSystem.lua:465-466`).

### ER-119 eventReminders.upcomingCalendarEvents.days
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:67`; row `Features/EventReminders/Options.lua:282-286`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number slider "Days Ahead", 1-60 (reload required).
- **Default:** `14` (`Features/EventReminders/Options.lua:67`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:282`)
- **Readers:** `Features/EventReminders/Data/EventData.lua:33`; `Features/EventReminders/AlertSystem.lua:563,587`; `Features/EventReminders/Timeline/Timeline.lua:1458`
- **Flags:** none
- **Notes:** the timeline's holiday lanes use it live; the reminders' list only when built (ER-034).

### ER-120 eventReminders.upcomingCalendarEvents.enabled
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:68`; row `Features/EventReminders/Options.lua:221-225`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean toggle "Upcoming Holidays" (reload required).
- **Default:** `true` (`Features/EventReminders/Options.lua:68`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** options row (`Features/EventReminders/Options.lua:221`)
- **Readers:** `Features/EventReminders/AlertSystem.lua:593,702,786`; `Features/EventReminders/SideButtonSystem.lua:87`
- **Flags:** none
- **Notes:** none

### ER-121 eventReminders.timeline.offsetX
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:70`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number: horizontal offset of the timeline window's top centre from the screen's top centre, -4000..4000; set by dragging the window, no slider row.
- **Default:** `0` (`timeline.Defaults.X`, `Features/EventReminders/Timeline/Timeline.lua:24,26`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `SaveFrame` (`Features/EventReminders/Timeline/Timeline.lua:1680`), `ResetPosition` (`Features/EventReminders/Timeline/Timeline.lua:1879`)
- **Readers:** `PlaceFrame` (`Features/EventReminders/Timeline/Timeline.lua:1670`)
- **Flags:** none
- **Notes:** the "Reset Position" button resets it (`Features/EventReminders/Options.lua:744-749`). The window's `SetUserPlaced(false)` keeps the game's layout cache out (`Features/EventReminders/Timeline/Timeline.lua:1689`).

### ER-122 eventReminders.timeline.offsetY
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:71`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number: vertical offset of the window's top from the screen's top, -4000..0.
- **Default:** `-41` (`Features/EventReminders/Timeline/Timeline.lua:24,26`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `SaveFrame` (`Features/EventReminders/Timeline/Timeline.lua:1681`), `ResetPosition` (`Features/EventReminders/Timeline/Timeline.lua:1880`)
- **Readers:** `PlaceFrame` (`Features/EventReminders/Timeline/Timeline.lua:1670`)
- **Flags:** none
- **Notes:** none

### ER-123 eventReminders.timeline.width
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:72`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number: window width, 820..2400, set with the resize grip.
- **Default:** `1618` (`Features/EventReminders/Timeline/Timeline.lua:23,26`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `SaveFrame` (`Features/EventReminders/Timeline/Timeline.lua:1682`), `ResetSize` (`Features/EventReminders/Timeline/Timeline.lua:1887`)
- **Readers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1696`), `ResetSize` (`Features/EventReminders/Timeline/Timeline.lua:1891`), `ApplySettingsForTest` (`Features/EventReminders/Timeline/Timeline.lua:1943`)
- **Flags:** none
- **Notes:** none

### ER-124 eventReminders.timeline.height
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:73`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number: the height the player last dragged the window to, 100..4000; the shown height stays within what the lanes allow.
- **Default:** `883` (`Features/EventReminders/Timeline/Timeline.lua:23,26`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** `SaveFrame` (`Features/EventReminders/Timeline/Timeline.lua:1683`), `ResetSize` (`Features/EventReminders/Timeline/Timeline.lua:1888`)
- **Readers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1695`), `ResetSize` (`Features/EventReminders/Timeline/Timeline.lua:1890`), `SetHeightForTest` (`Features/EventReminders/Timeline/Timeline.lua:1934`)
- **Flags:** none
- **Notes:** saved from `preferredHeight` (ER-159), not the frame's current height.

### ER-125 eventReminders.timeline.showUntracked
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:74`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean, the timeline's "Show untracked" top button (no options row).
- **Default:** `false` (`Features/EventReminders/Options.lua:74`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** the button (`Features/EventReminders/Timeline/Timeline.lua:1739-1741`)
- **Readers:** window OnShow (`Features/EventReminders/Timeline/Timeline.lua:1816`), `ApplySettingsForTest` (`Features/EventReminders/Timeline/Timeline.lua:1944`)
- **Flags:** none
- **Notes:** none

### ER-126 eventReminders.timeline.hideCompleted
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:75`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean, the timeline's "Hide completed" top button: lanes whose achievements are all earned are left out.
- **Default:** `false` (`Features/EventReminders/Options.lua:75`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** the button (`Features/EventReminders/Timeline/Timeline.lua:1744-1746`)
- **Readers:** window OnShow (`Features/EventReminders/Timeline/Timeline.lua:1817`), `ApplySettingsForTest` (`Features/EventReminders/Timeline/Timeline.lua:1945`)
- **Flags:** none
- **Notes:** none

### ER-127 eventReminders.calendarEvents
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:76`; entry defaults `Features/EventReminders/EventOptions.lua:16-24`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** map, depth 1: which calendar events (holidays) are tracked.
  ```
  { [eventId: number] = boolean }   -- saved only when it differs from the entry default
  ```
- **Default:** per entry `not hideByDefault` from the event data row (`Features/EventReminders/EventOptions.lua:16-24`); an id never registered reads nil (falsy)
- **Lifetime:** saved (`KrowiAF_Settings`, `Options.Profiles[<profile>]["eventReminders.calendarEvents"]`, options profile; `Settings/Store.lua:243-274`)
- **Writers:** option toggles (`Features/EventReminders/EventOptions.lua:62-65`), Select/Deselect All (`Features/EventReminders/EventOptions.lua:77-87`), Stop tracking (`Features/EventReminders/Menu/StopTracking.lua:25-29`), timeline tracking (`Features/EventReminders/Timeline/Timeline.lua:245-249`)
- **Readers:** `Features/EventReminders/Data/EventData.lua:37,61`; `Features/EventReminders/AlertSystem.lua:334`; `Features/EventReminders/EventOptions.lua:61`; `Features/EventReminders/Timeline/Timeline.lua:238`
- **Flags:** none
- **Notes:** an event's linked ids are written together by the option row and Stop tracking. Old `EventReminders.CalendarEvents` renamed by `Settings/Renames.lua:204`.

### ER-128 eventReminders.worldEvents
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:77`; entry defaults `Features/EventReminders/EventOptions.lua:16-24`
- **Clients:** Retail, Classic (data rows are Retail; the section is Retail-only, `Features/EventReminders/Options.lua:845-862`)
- **Shape:** map, depth 1: `{ [areaPoiId: number] = boolean }`.
- **Default:** per entry `not hideByDefault` (`Features/EventReminders/EventOptions.lua:22`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile, `Settings/Store.lua:243-274`)
- **Writers:** as ER-127 (`Features/EventReminders/EventOptions.lua:62-65`, `Features/EventReminders/Menu/StopTracking.lua:25-29`, `Features/EventReminders/Timeline/Timeline.lua:247`)
- **Readers:** `Features/EventReminders/Data/EventData.lua:152`; `Features/EventReminders/Data/EventScheduler.lua:185` (no scheduler read when none of its events is on); `Features/EventReminders/AlertSystem.lua:334`; `Features/EventReminders/Timeline/Timeline.lua:238`
- **Flags:** none
- **Notes:** old `EventReminders.WorldEvents` renamed by `Settings/Renames.lua:205`; Legion assault zone toggles merged into 5175 by `Settings/Migrations.lua:51-66`.

### ER-129 eventReminders.widgetEvents
- **Category:** SETTING
- **Location:** `Features/EventReminders/Options.lua:78`; entry defaults `Features/EventReminders/EventOptions.lua:16-24`
- **Clients:** Retail, Classic (data rows are Retail)
- **Shape:** map, depth 1: `{ [eventId: number] = boolean }` for widget-type events (shown under World Events).
- **Default:** per entry `not hideByDefault`
- **Lifetime:** saved (`KrowiAF_Settings`, options profile)
- **Writers:** as ER-127
- **Readers:** `Features/EventReminders/Data/EventData.lua:91`; `Features/EventReminders/AlertSystem.lua:334`; `Features/EventReminders/Timeline/Timeline.lua:238`
- **Flags:** none
- **Notes:** old `EventReminders.WidgetEvents` renamed by `Settings/Renames.lua:206`.

### ER-130 Dropdown choice tables (timeDisplaysLine1, timeDisplaysLine2, sideButtonsAnchor, growDirection, appliesTo)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Options.lua:82-106`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [enum number] = localized label }` per dropdown: line 1 {End Time, Time Left}; line 2 {None, End Time, Time Left}; side buttons {Achievement Window, World Map}; grow {Up, Down}; applies to {Every alert, Only event reminders}.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the rows (`Features/EventReminders/Options.lua:235-236,249-250,256-257,435-436,443-444`)
- **Flags:** none
- **Notes:** none

### ER-131 startTimeAndEndTimeDateTimeFormats / startTimeAndEndTimeDateTimeValues (date format presets)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Options.lua:108-127`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** two parallel arrays: formats `{"%d/%m/%Y %R", L["%d/%m/%Y %I:%M %p"], L["%m/%d/%Y %R"], L["%m/%d/%Y %I:%M %p"], L["%Y/%m/%d %R"], L["%Y/%m/%d %I:%M %p"], L["%c"], L["%m/%d/%Y %R"]}` and labels = each format rendered with `date(format, GetServerTime())` at file load, the last labelled "Custom".
- **Default:** built at load (`Features/EventReminders/Options.lua:119-127`)
- **Lifetime:** static (labels show the moment the file loaded)
- **Writers:** `AddFormat` (`Features/EventReminders/Options.lua:110-113`), `Features/EventReminders/Options.lua:126-127`
- **Readers:** Presets row (`Features/EventReminders/Options.lua:669-673`), `StartTimeAndEndTimePresetsGet` (`Features/EventReminders/Options.lua:196-203`)
- **Flags:** none
- **Notes:** choosing "Custom" writes `L["%m/%d/%Y %R"]`, the same as the third preset (`Features/EventReminders/Options.lua:127`); a format matching no preset shows the first matching index or "Custom" (`Features/EventReminders/Options.lua:196-203`). "Custom" is an English literal (`Features/EventReminders/Options.lua:126`).

### ER-132 Options sections and GoToEvents (Beside)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Options.lua:774-865`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); entries marked `Retail = true` show on Retail only (`Features/EventReminders/Options.lua:842-862`)
- **Shape:** two options-window sections in the "world" nav group: `events` ("Event reminders", order 30) with groups Reminders, Event Timeline, Time display, two grids of pop-up triggers, Pop up position, Pop up behaviour, two grids of chat triggers, Timing, Date and time format; `eventlist` ("Reminder events", order 40, ChangedIn "104.0") with a Go to button to the switch, Holidays, Other calendar events, and World Events per expansion (Midnight `EXPANSION_NAME11` down to Legion `EXPANSION_NAME6`). `GoToEvents` is an execute row opening section `events` (`Features/EventReminders/Options.lua:774-784`).
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the registry (`Features/EventReminders/Options.lua:891-898`)
- **Flags:** none
- **Notes:** none

### ER-133 Event timeline key binding (KrowiAF_TOGGLE_EVENT_TIMELINE)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Options.lua:870-904`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** binding command `KrowiAF_TOGGLE_EVENT_TIMELINE` (`Bindings.xml:23-24`), registered with `addon.Features.AddBinding` to run `Timeline.Toggle` (`Features/EventReminders/Options.lua:900-904`); three rows in the core Keybindings "Custom" group (label, key 1, key 2), greyed with the switch, reading `GetBindingKey` and writing through `addon.Options.SetKeyBinding` (`Features/EventReminders/Options.lua:872-889`).
- **Default:** no key
- **Lifetime:** the keys are saved by the game's binding system (not by the addon)
- **Writers:** `addon.Options.SetKeyBinding` (`Features/EventReminders/Options.lua:877`)
- **Readers:** `GetBindingKey` (`Features/EventReminders/Options.lua:876`)
- **Flags:** none
- **Notes:** `SetBinding`/`SaveBindings` taint the binding displays for the session (`.claude/rules/taint.md`); that cost is in the core's `SetKeyBinding`, outside this slice.

### ER-134 KrowiAF_EventReminderSideButton_Template / _Normal_Template / _Small_Template
- **Category:** UI
- **Location:** `Features/EventReminders/SideButton/SideButton.xml:4-29`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** virtual Button templates with mixin `KrowiAF_EventReminderSideButtonMixin`, inheriting the pop-up templates (ER-002) of the same size; scripts OnShow, OnEnter, OnLeave, OnClick.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetNewSideButton` (`Features/EventReminders/SideButtonSystem.lua:22-23`)
- **Flags:** none
- **Notes:** the base `_Template` variant is never used by the code (only Normal and Small, `Features/EventReminders/SideButtonSystem.lua:22`).

### ER-135 KrowiAF_EventReminderSideButtonMixin
- **Category:** UI
- **Location:** `Features/EventReminders/SideButton/SideButtonMixin.lua:3-32`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** global mixin: OnShow redraws the time text; OnEnter plays the shine and shows the tooltip; left click opens the event's category, right click opens ER-071; `Reset` re-parents the button to the current anchor and clears `Event`.
- **Default:** none
- **Lifetime:** static
- **Writers:** not found
- **Readers:** ER-134 templates
- **Flags:** none
- **Notes:** the side buttons also run the pop-up mixin's 1-second OnUpdate (ER-003).

### ER-136 eventReminderSideButtonSystem.AttachedAnchor / .Loaded
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/SideButtonSystem.lua:8-18`, `Features/EventReminders/SideButtonSystem.lua:126-135`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `AttachedAnchor`: the frame the buttons hang on (`AchievementFrame` or `WorldMapFrame`), kept until the anchor setting changes or a reload; `Loaded`: boolean, false while reminders are off or the anchor frame does not exist yet.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Attach` (`Features/EventReminders/SideButtonSystem.lua:127-130`) from `Load` (`Features/EventReminders/SideButtonSystem.lua:137-139`, at feature start `Features/EventReminders/EventReminders.lua:63` and after the achievement UI loads `Features/EventReminders/EventReminders.lua:84-86`) and `Reload` (`Features/EventReminders/SideButtonSystem.lua:146`)
- **Readers:** `GetAnchor` (`Features/EventReminders/SideButtonSystem.lua:9-10`), `AfterAchievementUI` (`Features/EventReminders/EventReminders.lua:84`)
- **Flags:** DUPLICATE (`AttachedAnchor` is the frame named by `eventReminders.sideButtonsAnchor` at attach time, `Features/EventReminders/Options.lua:64`)
- **Notes:** a profile switch changes the setting but not `AttachedAnchor`, so the buttons stay where they were until a reload (`Features/EventReminders/SideButtonSystem.lua:5-7`).

### ER-137 sideButtons (side button pool)
- **Category:** UI
- **Location:** `Features/EventReminders/SideButtonSystem.lua:20-35`, `Features/EventReminders/SideButtonSystem.lua:63-95`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [index] = Button }`, global names `KrowiAF_AchievementFrameSideButton<index>` (also when on the world map), made on demand with the Normal or Small template by Compact, parented to the anchor. Shown buttons stack downward from the anchor's TOPRIGHT, each TOPLEFT on the previous one's BOTTOMLEFT (`Features/EventReminders/SideButtonSystem.lua:63-74`); active events first, then upcoming holidays when enabled (`Features/EventReminders/SideButtonSystem.lua:83-92`); buttons without an event are hidden (`Features/EventReminders/SideButtonSystem.lua:49-55`).
- **Default:** `{}` (`Features/EventReminders/SideButtonSystem.lua:20`)
- **Lifetime:** session (frames never released)
- **Writers:** `GetSideButton` (`Features/EventReminders/SideButtonSystem.lua:28-35`), `AddEvent` (`Features/EventReminders/SideButtonSystem.lua:43-47`), `ResetButtons` (`Features/EventReminders/SideButtonSystem.lua:37-41`), `HideButtons` (`Features/EventReminders/SideButtonSystem.lua:57-61`), `SetPoints` (`Features/EventReminders/SideButtonSystem.lua:63-74`)
- **Readers:** `Refresh` (`Features/EventReminders/SideButtonSystem.lua:76-95`); skins hook `Refresh` (`Plugins/ElvUI/EventReminders.lua:109`, `Plugins/GW2_UI/EventReminders.lua:112`, `Plugins/EllesmereUI/EventReminders.lua:136`)
- **Flags:** none
- **Notes:** `Refresh` does nothing while the anchor is hidden (`Features/EventReminders/SideButtonSystem.lua:77-80`). Placement is not persisted. A button made after a Compact change uses the new template, older ones keep theirs.

### ER-138 hookedAnchors and the anchor Show/Hide hooks
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/SideButtonSystem.lua:101-122`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `hookedAnchors = { [frame] = true }`; per anchor frame once per session `hooksecurefunc(anchor, "Show")` (registers the "SideButtonSystem" refresh callback and refreshes) and `hooksecurefunc(anchor, "Hide")` (unregisters it). Hooks act only while that frame is the current anchor.
- **Default:** `{}` (`Features/EventReminders/SideButtonSystem.lua:103`)
- **Lifetime:** session (hooks cannot be removed)
- **Writers:** `HookAnchor` (`Features/EventReminders/SideButtonSystem.lua:104-122`)
- **Readers:** `HookAnchor` (`Features/EventReminders/SideButtonSystem.lua:105`)
- **Flags:** none
- **Notes:** with the world map as anchor, opening the map starts the refresh ticker (ER-026) through the callback.

### ER-139 ring / roundMask / traceInset / iconInset
- **Category:** STATIC
- **Location:** `Features/EventReminders/Timeline/Button.lua:29-31`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** texture paths `Interface/Calendar/UI-Calendar-Button`, `Interface\CharacterFrame\TempPortraitAlphaMask`; insets 6 and 7 pixels.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `RoundTexture`, `RingTexture`, `LoadButton` (`Features/EventReminders/Timeline/Button.lua:34-82`)
- **Flags:** none
- **Notes:** none

### ER-140 timeline.Button (achievement window header button)
- **Category:** UI
- **Location:** `Features/EventReminders/Timeline/Button.lua:54-83`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); made after `Blizzard_AchievementUI` loads (`Features/EventReminders/EventReminders.lua:87`)
- **Shape:** unnamed 40x40 Button on `AchievementFrame.Header`: right of KAF's calendar button (Retail/modern), or right of KAF's search box on Classic (`Features/EventReminders/Timeline/Button.lua:61-66`); gold ring normal/pushed textures, dark round trace, pocket-watch icon (`INV_Misc_PocketWatch_01`), minimap zoom highlight; click toggles the timeline; tooltip title and description. Fields `Trace`, `Icon`, `IconMask` set on it for the skins.
- **Default:** none until `LoadButton`
- **Lifetime:** session (made once; needs `KrowiAF_AchievementFrameCalendarButton`, `Features/EventReminders/Timeline/Button.lua:55-58`)
- **Writers:** `LoadButton` (`Features/EventReminders/Timeline/Button.lua:82`)
- **Readers:** skins (`Plugins/ElvUI/EventReminders.lua:84`, `Plugins/GW2_UI/EventReminders.lua:84`, `Plugins/EllesmereUI/EventReminders.lua:112`)
- **Flags:** none
- **Notes:** none

### ER-141 Timeline time and layout constants
- **Category:** STATIC
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:15-27`, `Features/EventReminders/Timeline/Timeline.lua:345`, `Features/EventReminders/Timeline/Timeline.lua:413`, `Features/EventReminders/Timeline/Timeline.lua:527`, `Features/EventReminders/Timeline/Timeline.lua:532`, `Features/EventReminders/Timeline/Timeline.lua:622`, `Features/EventReminders/Timeline/Timeline.lua:625`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `hour 3600, day 86400, week 604800`; `span = day` shown, `lead = hour` of it before now, `maxOffset = 6 days` of wheel scroll; `headerHeight 22, labelWidth 320, axisHeight 24`; lane heights default 36, min 36, max 52, compact 24; frame default 1618x883, width 820..2400, place (0, -41); `chrome = 126`; `markIcon` (tracked map-pin atlas on modern, checkbox tick on Classic); `listMax = 6` names in a tooltip; `startMargin = 300` s and `confirmAfter = 30` s for the surge early-end check; `tones` = six brightness factors; `holidayKey = "Holidays"`.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** throughout `Features/EventReminders/Timeline/Timeline.lua`
- **Flags:** DUPLICATE (`week` also in `Features/EventReminders/Data/EventSchedules.lua:15`)
- **Notes:** none

### ER-142 timeline.Defaults
- **Category:** STATIC
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:26`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{Width = 1618, Height = 883, MinWidth = 820, MaxWidth = 2400, X = 0, Y = -41}`
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** the timeline settings' defaults and limits (`Features/EventReminders/Options.lua:15,70-73`)
- **Flags:** none
- **Notes:** loads before `Features/EventReminders/Options.lua` (`Features/EventReminders/Files.xml:14,18`).

### ER-143 kinds / legendOrder
- **Category:** STATIC
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:29-34`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); Classic's legend shows Holiday only (`Features/EventReminders/Timeline/Timeline.lua:1639`)
- **Shape:** bar styles by kind: `Active` (fixed schedule, gold), `Scheduler` (Blizzard scheduler, orange), `Holiday` (green), each `{Color, Text, Height = 18, Legend = L[...]}`; `legendOrder = {"Holiday", "Active", "Scheduler"}`.
- **Default:** as written
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `DrawPart` (`Features/EventReminders/Timeline/Timeline.lua:916`), `BarOnEnter` (`Features/EventReminders/Timeline/Timeline.lua:865`), `MakeLegend` (`Features/EventReminders/Timeline/Timeline.lua:1639-1649`)
- **Flags:** none
- **Notes:** none

### ER-144 game (timeline's source seam)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:38-97`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** API list: `GetServerTime()`, `GetCurrentRegion()`, `IsShiftKeyDown()`, `C_Map.GetBestMapForUnit("player")` and `C_Map.GetMapInfo` parents (OnMap), `C_VignetteInfo.GetVignettes`, `GetVignetteInfo`, `GetVignettePosition` (BossUp), `C_Map.GetMapInfo(mapId).name` (MapName).
- **Default:** `source = game` (`Features/EventReminders/Timeline/Timeline.lua:97`)
- **Lifetime:** static; swapped by `UseSourceForTest` (`Features/EventReminders/Timeline/Timeline.lua:1916-1918`)
- **Writers:** `UseSourceForTest`
- **Readers:** `Feast` (`Features/EventReminders/Timeline/Timeline.lua:181`), `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:557,565`), `PinPoint`/`ClickPoint` (`Features/EventReminders/Timeline/Timeline.lua:724,736`), `OnMouseClick` (`Features/EventReminders/Timeline/Timeline.lua:782`), `BarOnEnter` (`Features/EventReminders/Timeline/Timeline.lua:850,859-860`), `Render`/`Draw`/`OnEvent` (`Features/EventReminders/Timeline/Timeline.lua:1500,1603,1629`)
- **Flags:** none
- **Notes:** secret-value handling: a secret map id counts as "not this map" (`Features/EventReminders/Timeline/Timeline.lua:46-48`); an inaccessible vignette list, a secret guid, an inaccessible info table or a secret vignette id counts as "boss up" (`Features/EventReminders/Timeline/Timeline.lua:64-79`); a secret position counts as not listed (`Features/EventReminders/Timeline/Timeline.lua:87`).

### ER-145 RetailLanes (lane definitions)
- **Category:** STATIC
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:204-215`
- **Clients:** Retail only (`Features/EventReminders/Timeline/Timeline.lua:1794-1796`)
- **Shape:** array of lane seeds, newest expansion first:
  ```
  { Expansion = 11, NameId = 8936, IconId = 8936, SchedulerAnchor = true, Collect = FromScheduler({8936, 8937, 8938, 8939, 8940}) }  -- Curse Surges
  { Expansion = 9, NameId = 5592, ... FromSchedule({{5592, "Active"}}) }   -- 10.2.5
  { Expansion = 9, NameId = 5323, ... }   -- 10.2
  { Expansion = 9, NameId = 4987, ... }   -- 10.1.5
  { Expansion = 9, NameId = 4731, Collect = Feast }   -- Community Feast
  { Expansion = 9, NameId = 7104, ... }   -- Siege on Dragonbane Keep
  { Expansion = 7, NameId = 5964, FromSchedule({{5964,"Active",2},{5973,...},{5896,...},{5969,...},{5966,...},{5970,...}}) }  -- BfA rotation, label = name part 2
  { Expansion = 6, NameId = 5175, FromSchedule({{5175, "Active"}}) }   -- Legion assaults
  ```
- **Default:** as written
- **Lifetime:** static (a fresh copy is made at window creation)
- **Writers:** not found
- **Readers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1795`)
- **Flags:** DUPLICATE (the ids repeat the event data rows and schedules, e.g. `DataAddons/Retail/12_Midnight/EventData.lua:37`, `DataAddons/Retail/10_Dragonflight/EventData.lua:72,105,117`, `DataAddons/Retail/08_BattleForAzeroth/EventSchedules.lua:11`, `DataAddons/Retail/07_Legion/EventData.lua:10`)
- **Notes:** families only watched (Theater Troupe, Dreamsurges, ...) get no lane (`Features/EventReminders/Timeline/Timeline.lua:197-203`).

### ER-146 lanes
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:217`, `Features/EventReminders/Timeline/Timeline.lua:286-317`, `Features/EventReminders/Timeline/Timeline.lua:1144-1199`
- **Clients:** Retail, Classic (Classic: holiday lanes only, `Features/EventReminders/Timeline/Timeline.lua:1794-1796`)
- **Shape:** ordered array (top to bottom) of lane tables:
  ```
  {
    Expansion: number | "Holidays", NameId: number?, IconId: number?, IconAtlas: string?, Name: string?,
    SchedulerAnchor: true?, Collect: function(from, to, add) -> known, note,
    Holiday: event?, Occurrence: {StartTime, EndTime, Name}?, Stamp: number?, Ahead: number?,   -- holiday lanes
    Ids: {areaPoiId...}?, Has: {[areaPoiId] = true}?,                                            -- scheduler lanes
    Present: boolean?,             -- false: not on offer now (holiday not near, scheduler event no longer listed)
    Entries = { {Events = {event...}, On = boolean} },   -- one tracking toggle per event (+ linked ids)
    EntryOf = {[eventId] = entry}, EventOf = {[eventId] = event},
    Categories = {category...}, Bosses: boolean?,        -- Bosses: a Curse Surge lane, checked for early end
    Tracked, Shown, Completed: boolean, Earned, Total, TrackedAchievements: number,
    Lead: event?, Title: string, Row: frame, Top: number, Bars: number, Tones: {[label] = factor, Count = n}
  }
  ```
- **Default:** `{}`; `RetailLanes()` on Retail at first open (`Features/EventReminders/Timeline/Timeline.lua:1794-1796`)
- **Lifetime:** session; holiday and scheduler lanes added as they come and never removed (only hidden via `Present = false`)
- **Writers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1795`), `MakeEntries` (`Features/EventReminders/Timeline/Timeline.lua:286-317`), `MakeLane` (`Features/EventReminders/Timeline/Timeline.lua:1144-1199`), `UpdateTracking` (`Features/EventReminders/Timeline/Timeline.lua:479-503`), `CountLane` (`Features/EventReminders/Timeline/Timeline.lua:405-410`), `SyncSchedulerLanes` (`Features/EventReminders/Timeline/Timeline.lua:1362-1400`), `SyncHolidayLanes` (`Features/EventReminders/Timeline/Timeline.lua:1452-1487`), `Layout` (`Features/EventReminders/Timeline/Timeline.lua:1342`), `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1516-1517`), `DropLanesForTest` (`Features/EventReminders/Timeline/Timeline.lua:1954-1966`)
- **Readers:** most of `Features/EventReminders/Timeline/Timeline.lua`; `ReadForTest` (`Features/EventReminders/Timeline/Timeline.lua:1926`)
- **Flags:** none
- **Notes:** a lane's entries are every world/widget event whose name before the first colon equals the lane's lead event's (`Features/EventReminders/Timeline/Timeline.lua:295-313`). A holiday lane's next line looks ahead "Days Ahead" days, others a week (`Features/EventReminders/Timeline/Timeline.lua:1089`).

### ER-147 playerFaction / seen / trackedAchievements
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:339-341`, `Features/EventReminders/Timeline/Timeline.lua:355-362`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `playerFaction` = `KrowiAF.Enum.Faction[UnitFactionGroup("player")]`; `seen = {[achievementId] = true}` per walk; `trackedAchievements = {[achievementId] = true}` from `GetTrackedAchievements()` (Classic) or `C_ContentTracking.GetTrackedIDs(Enum.ContentTrackingType.Achievement)`.
- **Default:** nil, `{}`, `{}`
- **Lifetime:** session; re-read on every `Render` (`Features/EventReminders/Timeline/Timeline.lua:482-483`)
- **Writers:** `UpdateTracking` (`Features/EventReminders/Timeline/Timeline.lua:482`), `ReadTrackedAchievements` (`Features/EventReminders/Timeline/Timeline.lua:356-361`), `WalkAll` (`Features/EventReminders/Timeline/Timeline.lua:389`), `Walk` (`Features/EventReminders/Timeline/Timeline.lua:371`)
- **Readers:** `Walk` (`Features/EventReminders/Timeline/Timeline.lua:370-372`), `CountVisit` (`Features/EventReminders/Timeline/Timeline.lua:400`), `ListVisit` (`Features/EventReminders/Timeline/Timeline.lua:419`)
- **Flags:** none
- **Notes:** achievements counted per lane: its events' categories and subcategories, own faction, via `GetAchievementInfo` completed or not "Past" obtainable (`Features/EventReminders/Timeline/Timeline.lua:365-386`).

### ER-148 showUntracked / hideCompleted (timeline locals)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:468-469`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** booleans mirroring the two timeline settings.
- **Default:** `false` (`Features/EventReminders/Timeline/Timeline.lua:468-469`); read from the settings at every open (`Features/EventReminders/Timeline/Timeline.lua:1816-1817`)
- **Lifetime:** session
- **Writers:** OnShow (`Features/EventReminders/Timeline/Timeline.lua:1816-1817`), the buttons (`Features/EventReminders/Timeline/Timeline.lua:1739,1744`), `ApplySettingsForTest` (`Features/EventReminders/Timeline/Timeline.lua:1944-1945`)
- **Readers:** `ShowingUntracked` (`Features/EventReminders/Timeline/Timeline.lua:473-475`), `UpdateTracking` (`Features/EventReminders/Timeline/Timeline.lua:497`), `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1552-1558`)
- **Flags:** DUPLICATE (of settings `eventReminders.timeline.showUntracked` and `.hideCompleted`, `Features/EventReminders/Options.lua:74-75`)
- **Notes:** none

### ER-149 editMode
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:470`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** boolean: the Edit button is on: untracked events shown dimmed, and a click on a bar, lane or expansion header tracks/untracks instead of opening.
- **Default:** `false` (`Features/EventReminders/Timeline/Timeline.lua:470`); turned off at every open (`Features/EventReminders/Timeline/Timeline.lua:1818-1823`)
- **Lifetime:** session
- **Writers:** Edit button (`Features/EventReminders/Timeline/Timeline.lua:1732`), OnShow (`Features/EventReminders/Timeline/Timeline.lua:1819`)
- **Readers:** `ShowingUntracked` (`Features/EventReminders/Timeline/Timeline.lua:474`), `OnMouseClick` (`Features/EventReminders/Timeline/Timeline.lua:781`), `AddHints` (`Features/EventReminders/Timeline/Timeline.lua:800`), `PlaceHit` (`Features/EventReminders/Timeline/Timeline.lua:1117`), `HitOnEnter` (`Features/EventReminders/Timeline/Timeline.lua:1127`), header handlers (`Features/EventReminders/Timeline/Timeline.lua:1226,1232`), `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1557-1564`), `ReadForTest` (`Features/EventReminders/Timeline/Timeline.lua:1927`)
- **Flags:** none
- **Notes:** none

### ER-150 endedAt
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:533`
- **Clients:** Retail (only lanes with `Place.BossVignettes`, the Curse Surges)
- **Shape:** `{ [eventId] = { [occurrenceStart] = epoch when the boss was first seen gone } }`: surges the window judged over before their scheduled end.
- **Default:** `{}` (`Features/EventReminders/Timeline/Timeline.lua:533`)
- **Lifetime:** session; never wiped outside the test (`Features/EventReminders/Timeline/Timeline.lua:1911`)
- **Writers:** `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:573,586-587`)
- **Readers:** `Over` (`Features/EventReminders/Timeline/Timeline.lua:539-548`) used by `Add`, `NoteNext`, `ClickPoint`
- **Flags:** none
- **Notes:** an end is taken back when the boss is seen again (`Features/EventReminders/Timeline/Timeline.lua:572-575`). The bar is drawn bright to the cut and faded after it, tooltip "ended early at" (`Features/EventReminders/Timeline/Timeline.lua:972-976,852-853`).

### ER-151 missingSince
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:534`
- **Clients:** Retail (Curse Surge lanes)
- **Shape:** `{ [eventId] = { [occurrenceStart] = epoch of a first miss not yet confirmed } }`
- **Default:** `{}` (`Features/EventReminders/Timeline/Timeline.lua:534`)
- **Lifetime:** session; never wiped outside the test (`Features/EventReminders/Timeline/Timeline.lua:1912`)
- **Writers:** `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:568,584,590-591`)
- **Readers:** `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:563-564`)
- **Flags:** none
- **Notes:** a miss is confirmed at once when the boss was seen alive this surge or other vignettes are listed on the island, else after a second check 30 s later (`Features/EventReminders/Timeline/Timeline.lua:582`, `Features/EventReminders/Timeline/Timeline.lua:1596-1600`).

### ER-152 seenUp
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:535`
- **Clients:** Retail (Curse Surge lanes)
- **Shape:** `{ [eventId] = { [occurrenceStart] = true } }`: the window saw the surge's boss alive.
- **Default:** `{}` (`Features/EventReminders/Timeline/Timeline.lua:535`)
- **Lifetime:** session; wiped on window hide (`Features/EventReminders/Timeline/Timeline.lua:1850`) and at PLAYER_ENTERING_WORLD while shown (`Features/EventReminders/Timeline/Timeline.lua:1625-1627`); cleared per occurrence when off the island (`Features/EventReminders/Timeline/Timeline.lua:557-561`)
- **Writers:** `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:559,570-571`), `OnEvent` (`Features/EventReminders/Timeline/Timeline.lua:1626`), OnHide (`Features/EventReminders/Timeline/Timeline.lua:1850`)
- **Readers:** `CheckOccurrence` (`Features/EventReminders/Timeline/Timeline.lua:581`)
- **Flags:** none
- **Notes:** none

### ER-153 KrowiAF_EventTimeline (timeline window)
- **Category:** UI
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1693-1855`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** global frame `KrowiAF_EventTimeline` (ButtonFrameTemplate) on UIParent, strata HIGH, toplevel, clamped, movable by drag, resizable with a `PanelResizeButtonTemplate` grip (`HookScript("OnMouseUp", SaveFrame)`, `Features/EventReminders/Timeline/Timeline.lua:1792`); title "Event Timeline", pocket-watch portrait; top bar Edit / Show untracked / Hide completed / Now buttons and the weekly reset text (`C_DateAndTime.GetSecondsUntilWeeklyReset`, `Features/EventReminders/Timeline/Timeline.lua:1047-1054`); body with hour axis, lanes area, grid, now line and label, past shade, empty text, legend and hint. Escape closes it (`addon.Gui:RegisterFrameForClosing`, `Features/EventReminders/Timeline/Timeline.lua:1854`); the close button is a plain Hide (`Features/EventReminders/Timeline/Timeline.lua:1853`).
- **Default:** size and place from the settings (`Features/EventReminders/Timeline/Timeline.lua:1695-1698`); hidden (`Features/EventReminders/Timeline/Timeline.lua:1709`)
- **Lifetime:** session (made at first open, never destroyed); place and size saved through ER-121..124
- **Writers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1693-1855`), `PlaceFrame` (`Features/EventReminders/Timeline/Timeline.lua:1668-1671`), `Layout` (`Features/EventReminders/Timeline/Timeline.lua:1308-1355`), `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1499-1587`)
- **Readers:** `timeline.Toggle`/`Open`/`IsShown` (`Features/EventReminders/Timeline/Timeline.lua:1857-1875`); `ReadForTest` (`Features/EventReminders/Timeline/Timeline.lua:1922-1929`)
- **Flags:** none
- **Notes:** OnShow holds back the pop-ups (`Features/EventReminders/Timeline/Timeline.lua:1824`), asks the scheduler for data and to keep unlisted events (Retail, `Features/EventReminders/Timeline/Timeline.lua:1825-1828`), renders and starts a 30 s ticker (`Features/EventReminders/Timeline/Timeline.lua:1829-1830`). OnHide stops them and lets the pop-ups through (`Features/EventReminders/Timeline/Timeline.lua:1837-1852`). A left click on a bar hides the window and opens the category (`Features/EventReminders/Timeline/Timeline.lua:635-642`); Shift+left click pins the event's place through the guide's waypoint actions (`Features/EventReminders/Timeline/Timeline.lua:748-758`); right click opens a tracking menu (`Features/EventReminders/Timeline/Timeline.lua:685-710`).

### ER-154 bars / lines / labels (and barCount, lineCount, labelCount)
- **Category:** UI
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:615-616`, `Features/EventReminders/Timeline/Timeline.lua:881-1001`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** frame pools: bars (Frame with Fill, Edge, Text; fields `LaneName, Label, Start, End, Kind, Lane, EventId, On, Faded, Over, OverAt`, `Features/EventReminders/Timeline/Timeline.lua:959-961`), hour lines (textures), axis labels (font strings); counts of those in use this draw.
- **Default:** `{}` and `0`
- **Lifetime:** session; reused every draw, never released
- **Writers:** `NextBar` (`Features/EventReminders/Timeline/Timeline.lua:881-908`), `DrawPart` (`Features/EventReminders/Timeline/Timeline.lua:911-964`), `NextLine`/`NextLabel` (`Features/EventReminders/Timeline/Timeline.lua:982-1001`), `DrawGrid` (`Features/EventReminders/Timeline/Timeline.lua:1005-1045`), `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1507-1510`)
- **Readers:** `Draw`, `DrawGrid`, bar scripts (`Features/EventReminders/Timeline/Timeline.lua:833-879`), `ReadForTest` (`Features/EventReminders/Timeline/Timeline.lua:1926`)
- **Flags:** none
- **Notes:** none

### ER-155 headers
- **Category:** UI
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1223-1282`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [expansion: number | "Holidays"] = Frame }`: a dark band with `_G["EXPANSION_NAME" .. n]` or `L["Holidays"]`; in edit mode a click toggles all its lanes.
- **Default:** `{}` (`Features/EventReminders/Timeline/Timeline.lua:1223`)
- **Lifetime:** session
- **Writers:** `Header` (`Features/EventReminders/Timeline/Timeline.lua:1247-1282`), `Layout` (`Features/EventReminders/Timeline/Timeline.lua:1323-1341`)
- **Readers:** `Layout`, `ReadForTest` (`Features/EventReminders/Timeline/Timeline.lua:1926`)
- **Flags:** none
- **Notes:** none

### ER-156 offset (timeline scroll)
- **Category:** UI
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:617`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number of seconds the view is moved ahead by the mouse wheel, 0..6 days in steps of an hour.
- **Default:** `0` (`Features/EventReminders/Timeline/Timeline.lua:617`)
- **Lifetime:** session (kept across close and reopen; not saved)
- **Writers:** `Wheel` (`Features/EventReminders/Timeline/Timeline.lua:628-631`), Now button (`Features/EventReminders/Timeline/Timeline.lua:1749`)
- **Readers:** `Draw` (`Features/EventReminders/Timeline/Timeline.lua:1504,1585`)
- **Flags:** none
- **Notes:** none

### ER-157 ticker / confirmTimer (timeline)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:618-619`, `Features/EventReminders/Timeline/Timeline.lua:1591-1600`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `C_Timer.NewTicker(30, Render)` while the window is shown; `C_Timer.NewTimer(31, ConfirmDue)` for a surge boss's second check.
- **Default:** nil
- **Lifetime:** session; only while the window is shown (cancelled in OnHide, `Features/EventReminders/Timeline/Timeline.lua:1838-1845`)
- **Writers:** OnShow (`Features/EventReminders/Timeline/Timeline.lua:1830`), `ScheduleConfirm` (`Features/EventReminders/Timeline/Timeline.lua:1598`), `ConfirmDue` (`Features/EventReminders/Timeline/Timeline.lua:1592`), OnHide (`Features/EventReminders/Timeline/Timeline.lua:1840,1844`)
- **Readers:** OnHide, `ScheduleConfirm` (`Features/EventReminders/Timeline/Timeline.lua:1597`)
- **Flags:** none
- **Notes:** none

### ER-158 menuBuilder (timeline)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:624`, `Features/EventReminders/Timeline/Timeline.lua:689`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `addon.MenuBuilder` (modern = IsModern), made at the first right click; the menu lists a checkbox per lane entry (or one "Track"), then Track All / Track None.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `OpenMenu` (`Features/EventReminders/Timeline/Timeline.lua:689`)
- **Readers:** `OpenMenu` (`Features/EventReminders/Timeline/Timeline.lua:690-708`)
- **Flags:** none
- **Notes:** none

### ER-159 preferredHeight
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:626`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** number: the height the player last dragged the window to; the shown height is it clamped to what the shown lanes allow.
- **Default:** `883`, then the setting at window creation (`Features/EventReminders/Timeline/Timeline.lua:626,1695`)
- **Lifetime:** session
- **Writers:** `Make` (`Features/EventReminders/Timeline/Timeline.lua:1695`), OnSizeChanged while dragging (`Features/EventReminders/Timeline/Timeline.lua:1780-1782`), `ResetSize` (`Features/EventReminders/Timeline/Timeline.lua:1890`), `SetHeightForTest` (`Features/EventReminders/Timeline/Timeline.lua:1934`)
- **Readers:** `Layout` (`Features/EventReminders/Timeline/Timeline.lua:1314`), `SaveFrame` (`Features/EventReminders/Timeline/Timeline.lua:1683`)
- **Flags:** DUPLICATE (of setting `eventReminders.timeline.height`, `Features/EventReminders/Options.lua:73`)
- **Notes:** none

### ER-160 schedulerLanes / schedulerLaneCount
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1359-1400`
- **Clients:** Retail (Blizzard's scheduler)
- **Shape:** `{ [group: string] = lane }` for scheduled events KAF has no row for, grouped by the game's name before the first colon; lanes get `Expansion = 11`, the POI's atlas as icon, and are inserted after the Curse Surges lane; count of such lanes.
- **Default:** `{}`, `0`
- **Lifetime:** session (lanes never removed; `Present` false while not listed)
- **Writers:** `SyncSchedulerLanes` (`Features/EventReminders/Timeline/Timeline.lua:1362-1400`), `DropLanesForTest` (`Features/EventReminders/Timeline/Timeline.lua:1962-1964`)
- **Readers:** `SyncSchedulerLanes`, `DropLanesForTest` (`Features/EventReminders/Timeline/Timeline.lua:1957`)
- **Flags:** none
- **Notes:** these lanes have no tracking toggle and are always shown when present (`Features/EventReminders/Timeline/Timeline.lua:222-224`).

### ER-161 holidayLanes
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1406-1487`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ [lowest id among the holiday and its linked ids] = lane }`; a lane per holiday on now or starting within Days Ahead, sorted by start, under the Holidays header on top.
- **Default:** `{}` (`Features/EventReminders/Timeline/Timeline.lua:1406`)
- **Lifetime:** session; not updated while Blizzard's calendar is shown (`Features/EventReminders/Timeline/Timeline.lua:1453-1457`)
- **Writers:** `SyncHolidayLanes` (`Features/EventReminders/Timeline/Timeline.lua:1452-1487`), `DropLanesForTest` (`Features/EventReminders/Timeline/Timeline.lua:1963`)
- **Readers:** `SyncHolidayLanes`
- **Flags:** none
- **Notes:** reads the core calendar cache directly (`addon.EventData.GetNextEventOccurance`, `Features/EventReminders/Timeline/Timeline.lua:1421-1432`), not the reminders' cached list ER-034.

### ER-162 Timeline frame events (VIGNETTES_UPDATED, PLAYER_ENTERING_WORLD)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1624-1635`, `Features/EventReminders/Timeline/Timeline.lua:1831-1836`, `Features/EventReminders/Timeline/Timeline.lua:1846-1849`
- **Clients:** Retail only (registered `Features/EventReminders/Timeline/Timeline.lua:1831`, unregistered `Features/EventReminders/Timeline/Timeline.lua:1846`)
- **Shape:** the window frame registers `VIGNETTES_UPDATED` (re-checks surge bosses, renders only on a change) and `PLAYER_ENTERING_WORLD` (wipes `seenUp`) while shown.
- **Default:** none
- **Lifetime:** while the window is shown
- **Writers:** OnShow (`Features/EventReminders/Timeline/Timeline.lua:1832-1833`), OnHide (`Features/EventReminders/Timeline/Timeline.lua:1847-1848`)
- **Readers:** `OnEvent` (`Features/EventReminders/Timeline/Timeline.lua:1624-1635`)
- **Flags:** none
- **Notes:** OnHide unregisters both only on Retail, as OnShow registers them (`Features/EventReminders/Timeline/Timeline.lua:1846`); before 19ea0037 it unregistered them on every client, and on Mists, which has no `VIGNETTES_UPDATED`, closing the window raised an error.

### ER-163 /kaftimeline (SLASH_KAFTIMELINE1, SlashCmdList.KAFTIMELINE)
- **Category:** EXTERNAL
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1900-1903`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`); registered at feature start (`Features/EventReminders/EventReminders.lua:67`)
- **Shape:** slash command `/kaftimeline` toggling the timeline window.
- **Default:** none
- **Lifetime:** session
- **Writers:** `timeline.Load` (`Features/EventReminders/Timeline/Timeline.lua:1901-1902`)
- **Readers:** the game's slash handler
- **Flags:** none
- **Notes:** writes two globals.

### ER-164 Timeline per-draw scratch state
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:22`, `Features/EventReminders/Timeline/Timeline.lua:395`, `Features/EventReminders/Timeline/Timeline.lua:414`, `Features/EventReminders/Timeline/Timeline.lua:426`, `Features/EventReminders/Timeline/Timeline.lua:471`, `Features/EventReminders/Timeline/Timeline.lua:536`, `Features/EventReminders/Timeline/Timeline.lua:550`, `Features/EventReminders/Timeline/Timeline.lua:620-621`, `Features/EventReminders/Timeline/Timeline.lua:825`, `Features/EventReminders/Timeline/Timeline.lua:1058`, `Features/EventReminders/Timeline/Timeline.lua:1492`, `Features/EventReminders/Timeline/Timeline.lua:1654`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `laneHeight` (row height from the window height), `earnedCount/totalCount/trackedCount`, `listNames/listTracked` (tooltip names), `oneCategory`, `anyOnOffer`, `checkChanged/checkPending/checkNow/checking`, `current/viewStart/trackWidth/renderNow`, `pixel` (UI units per physical pixel), `nextStart/nextEnd/nextLabel`, `untrackedCount` (shown on the Show untracked button), `relayoutPending`.
- **Default:** as declared at the lines above
- **Lifetime:** session; recomputed per render, draw or tooltip
- **Writers:** `UpdateTracking`, `CountLane`, `AddAchievementLines`, `CheckEnded`, `Draw`, `Render`, `Layout`, `ShowNext`, OnSizeChanged (`Features/EventReminders/Timeline/Timeline.lua:1779-1787`)
- **Readers:** the same functions
- **Flags:** none
- **Notes:** none

### ER-165 Timeline test seams
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/Timeline/Timeline.lua:1905-1966`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** functions for `Tests/Timeline.lua`: `ClearEndedForTest`, `UseSourceForTest`, `ReadForTest` (snapshot of frame, lanes, bars, headers, buttons, edit mode, Render, FrameHeight), `SetHeightForTest`, `ApplySettingsForTest`, `DropLanesForTest`.
- **Default:** none
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `Tests/Timeline.lua:196,403,407,471,637-638,825-831,875,978-979,1243`
- **Flags:** none
- **Notes:** test-only.

### ER-166 loginPassRan (eventReminderAlertSystem.LoginPassRan)
- **Category:** RUNTIME
- **Location:** `Features/EventReminders/AlertSystem.lua:15-18`, `Features/EventReminders/AlertSystem.lua:661-669`
- **Clients:** Retail, Classic (`Krowi_AchievementFilter.toc:58`)
- **Shape:** `{ Active = boolean, Upcoming = boolean }`: whether the active and the upcoming login/reload pass ran this session; also exposed as `eventReminderAlertSystem.LoginPassRan` for the events suite (`Features/EventReminders/AlertSystem.lua:18`).
- **Default:** both false at file load (`Features/EventReminders/AlertSystem.lua:17`)
- **Lifetime:** session (memory only; new at cab85000)
- **Writers:** `ShowActiveEventsOnPlayerEnteringWorld` sets `Active` once `eventReminders.enabled` is on, before it shows anything (`Features/EventReminders/AlertSystem.lua:757-760`); `ShowUpcomingCalendarEventsOnPlayerEnteringWorld` sets `Upcoming` the same way, also with Upcoming Holidays off (`Features/EventReminders/AlertSystem.lua:786-791`); the events suite's login stories set both false and put them back (`Tests/Events.lua:593-596,616-618`, TEST-050). Never set back to false in play.
- **Readers:** `RemindOnRefresh` (`Features/EventReminders/AlertSystem.lua:662,665`), which `Refresh` calls (`Features/EventReminders/AlertSystem.lua:708`)
- **Flags:** none
- **Notes:** keeps a refresh from reminding before that kind's login pass. The side buttons start the refresh as soon as their anchor window shows (ER-018), and from 19ea0037 to cab85000 a refresh within `onLoginDelay` or `onLoginUpcomingDelay` reminded every running event or holiday, which the login pass then reminded again (#522, `docs/work/2026-12-08-event-reminder-lists`). `ForgetEndedReminders` runs on every refresh regardless (`Features/EventReminders/AlertSystem.lua:668`). A pass that runs with `eventReminders.enabled` off returns before marking itself (`Features/EventReminders/AlertSystem.lua:757-759`, `Features/EventReminders/AlertSystem.lua:786-788`).

## Migrations

### ER-M01 EventObservations created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:38`
- **Trigger:** if-nil-then-set
- **What it does:** `store = addon.SavedVariables.SavedData.Table("EventObservations")` on first use by the watcher or its debug log (`GetLog` calls `Store()`, `Features/EventReminders/Data/EventObserver.lua:300-302`): the owner makes `EventObservations = {}` when absent, and `KrowiAF_SavedData = {}` when that is absent too (`SavedVariables/Owner.lua:107-122`).
- **Saved variable(s):** `KrowiAF_SavedData`
- **Runs:** at the first `Store()` call each session (watcher run or Data Manager log)

### ER-M02 Region and family entries created if missing
- **Location:** `Features/EventReminders/Data/EventObserver.lua:75-84`
- **Trigger:** if-nil-then-set
- **What it does:** creates `EventObservations[region] = {}` and `[region][familyKey] = {Seen = {}}` when an observation needs them.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new POI observation

### ER-M03 Observations trimmed to 64
- **Location:** `Features/EventReminders/Data/EventObserver.lua:183-186`
- **Trigger:** cleanup
- **What it does:** when a family/region already holds 64 observations, the oldest (`Seen[1]`) is removed before the new one is appended.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** on each new observation

### ER-M04 Learned start ignored under a changed schedule
- **Location:** `Features/EventReminders/Data/EventObserver.lua:233`, `Features/EventReminders/Data/EventObserver.lua:141-147`, `Features/EventReminders/Data/EventObserver.lua:257`
- **Trigger:** version check (the family's definition string)
- **What it does:** a saved `Anchor`/`RotationAnchor` counts only when its `Definition` equals the family's current one; otherwise it is ignored (the shipped anchor is used) and overwritten, with the new `Definition`, at the next confirmation. Nothing is deleted.
- **Saved variable(s):** `KrowiAF_SavedData.EventObservations`
- **Runs:** every lookup / every confirmation

### ER-M05 Active reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:760-776`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** marks the active login pass as run (ER-166), then empties the in-memory lists `shown.ActiveEventPopUpsShown` and `shown.ActiveEventChatMessagesShown` in place (`wipe`); then, for a channel whose trigger Show is off, records every currently active event as shown (EndTime or 9999999999).
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every login and reload, after `onLoginDelay`, while `eventReminders.enabled` is on

### ER-M06 Upcoming reminder records reset at login and reload
- **Location:** `Features/EventReminders/AlertSystem.lua:786-816`
- **Trigger:** cleanup (unconditional reset)
- **What it does:** empties the in-memory lists `shown.UpcomingCalendarEventPopUpsShown` and `shown.UpcomingCalendarEventChatMessagesShown` in place (`wipe`); for a channel whose Show is off, records each upcoming holiday's StartTime.
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every login and reload, after `onLoginUpcomingDelay`, while both `eventReminders.enabled` and `eventReminders.upcomingCalendarEvents.enabled` are on; the pass marks itself run (ER-166) while `eventReminders.enabled` alone is on (`Features/EventReminders/AlertSystem.lua:791`)

### ER-M07 Ended reminder records dropped
- **Location:** `Features/EventReminders/AlertSystem.lua:641-654`, `Features/EventReminders/AlertSystem.lua:708`
- **Trigger:** cleanup
- **What it does:** deletes every record in `shown.ActiveEventPopUpsShown` and `shown.ActiveEventChatMessagesShown` whose value (end time) is before now. The upcoming lists are not cleaned.
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** every refresh tick

### ER-M08 Placeholder end time replaced by the real one
- **Location:** `Features/EventReminders/AlertSystem.lua:480-481`, `Features/EventReminders/AlertSystem.lua:507-508`
- **Trigger:** "fix" of old data
- **What it does:** a record holding 9999999999 (no end time known when reminded) is replaced with the event's EndTime once it has one (or stays 9999999999).
- **Saved variable(s):** none since 19ea0037 (session lists, `Features/EventReminders/AlertSystem.lua:7-12`; until then `KrowiAF_SavedData`)
- **Runs:** each pass over active events

### ER-M09 Per-event toggle defaults registered
- **Location:** `Features/EventReminders/EventOptions.lua:16-24`
- **Trigger:** if-nil-then-set (registered entry default)
- **What it does:** for every event id of the data, registers the default `not hideByDefault` for its map key; a profile with no saved entry reads that default. Nothing is written to the saved table.
- **Saved variable(s):** `KrowiAF_Settings` (read side only)
- **Runs:** every load, in the options build

## Suggestion candidates

### ER-C01 "When an event starts" reminders independent of the login reminders
- **Current behaviour:** the refresh ticker that shows start-of-event reminders is started only when the active or the upcoming login/reload pass could show something (ER-027, `Features/EventReminders/AlertSystem.lua:778-782`, `Features/EventReminders/AlertSystem.lua:818-822`). After logging in inside an instance with the defaults (every "In instances" off), or with every login/reload pop-up and chat trigger off (or upcoming holidays off and the active login triggers off), no start-of-event reminder comes for the whole session unless the side buttons' anchor window is opened.
- **Proposed behaviour:** start the event-start check whenever any "When an event starts" trigger is on, regardless of the login triggers and of where the player logged in.
- **Why more intuitive for the player:** the three moments are separate rows in the options; turning one off should not silently disable another.
- **Impact on existing saved data:** none.
- **Risk:** players who turned off the login and reload reminders to get no reminders at all, or who log in inside instances, would start seeing event-start pop-ups (default on, ER-099) later in the session; they would need to turn those off too.

### ER-C02 Refresh the upcoming holidays during the session
- **Current behaviour:** the upcoming-holiday list is built once and kept for the session (ER-034, `Features/EventReminders/Data/EventData.lua:28-30`): a holiday that starts keeps counting down to a past start, a holiday entering the Days Ahead window, or newly ticked, never shows until a reload, and an unticked one stays.
- **Proposed behaviour:** rebuild the list at each refresh (or when the day changes and when a toggle changes); move a started holiday to the active list.
- **Why more intuitive for the player:** side buttons and pop-ups always match the calendar and the toggles.
- **Impact on existing saved data:** none.
- **Risk:** low; a player might see an "upcoming" pop-up for a holiday entering the window mid-session that today waits for the next login.

### ER-C03 Keep "already reminded" records in memory only
- **Current behaviour:** four tables in `KrowiAF_SavedData` record reminded events (ER-018, ER-019, ER-023, ER-024) but are reset at every login and reload, so the saved copy serves nothing; with a long login delay a refresh can read last session's copy or a missing table.
- **Proposed behaviour:** hold these records for the session only.
- **Why more intuitive for the player:** no visible change; removes a possible error after a first install with a long "Delay for Active Events".
- **Impact on existing saved data:** the four keys can be dropped from `KrowiAF_SavedData`.
- **Risk:** none known.
- **Now in the legacy addon:** the four lists live in memory only (`Features/EventReminders/AlertSystem.lua:7-13`), emptied with `wipe` at login and reload (`Features/EventReminders/AlertSystem.lua:762-763,796-797`); migration 4 deletes the old keys from the saved file (`Settings/Conversion.lua:337-338,383-386`) and the owner lists them as retired (`SavedVariables/SavedData.lua:43-49`). The index error is gone; since cab85000 a refresh before a kind's login pass reminds nothing of that kind (ER-166; ER-018, ER-023).

### ER-C04 Say when a setting needs a reload, or apply it live
- **Current behaviour:** "Pop-Ups at Once" is read only when the pop-up system is made (ER-096), but its description gives no reload note, unlike Compact and Days Ahead (`Features/EventReminders/Options.lua:229,285,495`).
- **Proposed behaviour:** apply the maximum live, or mark the row "reload required".
- **Why more intuitive for the player:** a slider that seems to do nothing is confusing.
- **Impact on existing saved data:** none.
- **Risk:** none.

### ER-C05 Side-button menu: immediate Stop tracking and a title for holidays
- **Current behaviour:** Stop tracking refreshes the buttons from the cached active list, so the button stays until the next refresh (ER-073, ER-035); the menu of an upcoming-holiday button is titled "Unknown" (ER-037, `Features/EventReminders/Menu/EventReminderMenu.lua:9`).
- **Proposed behaviour:** remove the button at once; title the menu with the holiday's name.
- **Why more intuitive for the player:** the click visibly does what it says; the menu names what it acts on.
- **Impact on existing saved data:** none.
- **Risk:** none.

### ER-C06 Translated, complete upcoming chat lines
- **Current behaviour:** the upcoming-holiday chat line writes a hard-coded English "(In ...)" and the header can print with no line under it (ER-022, `Features/EventReminders/AlertSystem.lua:578-588`).
- **Proposed behaviour:** use the translated word, and print the header only before a first line.
- **Why more intuitive for the player:** consistent language; no empty header.
- **Impact on existing saved data:** none.
- **Risk:** none.

### ER-C07 Linked event toggle shows its true state
- **Current behaviour:** an event toggle with several ids shows the first id's state but writes all ids (ER-063, `Features/EventReminders/EventOptions.lua:61-65`); ids changed elsewhere (timeline per-entry, older data) can disagree with the box.
- **Proposed behaviour:** show checked when any (or all) ids are on, matching the timeline's rule (`Features/EventReminders/Timeline/Timeline.lua:236-243`, any).
- **Why more intuitive for the player:** the options and the timeline agree on what is tracked.
- **Impact on existing saved data:** none.
- **Risk:** none.

## Files read
- `Features/EventReminders/AlertFrame/AlertFrame.lua` full
- `Features/EventReminders/AlertFrame/AlertFrame.xml` full
- `Features/EventReminders/AlertFrame/AlertFrameMixin.lua` full
- `Features/EventReminders/AlertSystem.lua` full
- `Features/EventReminders/Data/CustomWidgetEventTimers.lua` full
- `Features/EventReminders/Data/CustomWorldEventTimers.lua` full
- `Features/EventReminders/Data/EventData.lua` full
- `Features/EventReminders/Data/EventObserver.lua` full
- `Features/EventReminders/Data/EventScheduler.lua` full
- `Features/EventReminders/Data/EventSchedules.lua` full
- `Features/EventReminders/EventOptions.lua` full
- `Features/EventReminders/EventReminders.lua` full
- `Features/EventReminders/Files.xml` full
- `Features/EventReminders/Help.lua` full
- `Features/EventReminders/Menu/EventReminderMenu.lua` full
- `Features/EventReminders/Menu/Files.xml` full
- `Features/EventReminders/Menu/OpenTimeline.lua` full
- `Features/EventReminders/Menu/StopTracking.lua` full
- `Features/EventReminders/Options.lua` full
- `Features/EventReminders/SideButton/SideButton.xml` full
- `Features/EventReminders/SideButton/SideButtonMixin.lua` full
- `Features/EventReminders/SideButtonSystem.lua` full
- `Features/EventReminders/Timeline/Button.lua` full
- `Features/EventReminders/Timeline/Timeline.lua` full
- `Features/Files.xml` full
- `Krowi_AchievementFilter.toc` full (outside the slice: load order and clients)
- `Objects/Event.lua` full (outside the slice: the event object's fields)
- `Api/EventDataApi.lua` full (outside the slice: event enums and `KrowiAF.EventSchedules`)
- `DataAddons/Retail/10_Dragonflight/EventSchedules.lua` full (outside the slice: the schedule family schema)
- `Settings/Store.lua` skimmed: outside the slice; lines 1-30, 128-287 and 530-561 read for the saved path and map semantics
- `Data/EventData.lua` skimmed: outside the slice; lines 120-152 and a grep for the calendar occurrence shape
- `Settings/Migrations.lua` skimmed: outside the slice; lines 40-80 for the Event reminders migrations, 320-389 for migration 4
- `SavedVariables/SavedData.lua` full (outside the slice: the owner of `KrowiAF_SavedData`, its declared and retired keys)
- `SavedVariables/Owner.lua` skimmed: outside the slice; lines 60-245 for `DeclareKey`, `Get`, `Table`, `Set`, `Load` and the stand-in
- `Settings/Conversion.lua` skimmed: outside the slice; lines 320-390 for the keys migration 4 deletes
- `Tests/Events.lua` skimmed: outside the slice; lines 515-558 for the suite's use of `eventReminderAlertSystem.Shown`
- Update to 19ea0037: `git diff 71729da4 19ea0037` of the three changed files (`Features/EventReminders/AlertSystem.lua`, `Features/EventReminders/Data/EventObserver.lua`, `Features/EventReminders/Timeline/Timeline.lua`), then the changed regions of each file read again
- Update to cab85000 (#522): `git diff 19ea0037 cab85000` of `Features/EventReminders/AlertSystem.lua` and `Tests/Events.lua`; the login passes, `RemindOnRefresh` and the new login stories read again; citations into unchanged lines moved by script
- Greps over the shipped tree, `Tests/` included, for writers and readers.

## Notes
- The three load-order files hold no data objects (`Features/Files.xml:3-7`, `Features/EventReminders/Files.xml:3-19`, `Features/EventReminders/Menu/Files.xml:3-5`).
- The feature makes no `C_Calendar` call of its own: it reads the calendar only through the core cache (`addon.EventData.GetNextEventOccurance`, `Data/EventData.lua:144-152`). Aura API reads: not found.
- Settings renames from the old AceDB `EventReminders.*` keys to `eventReminders.*`: `Settings/Renames.lua:69-116`, maps `Settings/Renames.lua:204-206` (settings-store slice).
- Legion assault toggles merged into 5175: `Settings/Migrations.lua:51-66`; `KrowiAF_SavedData.AlertSystem` (pre-#188 grow direction copy) deleted at `Settings/Migrations.lua:77`; `ActiveEvents` in the dead SavedData keys list at `Settings/Migrations.lua:69-70`.
- `Options/Options.lua:21` still declares AceDB defaults `profile.EventReminders = {}`; check whether anything reads it (options slice).
- The core calendar cache (`Data/EventData.lua:37-57,112`) holds the only calendar secret-value probe; the feature reads its occurrences unprobed (`Features/EventReminders/Data/EventData.lua:38,62`, `Features/EventReminders/AlertSystem.lua:558,582`).
- `KrowiAF.EventSchedules` families (`Api/EventDataApi.lua:19`, `DataAddons/Retail/*/EventSchedules.lua`) get runtime fields `Key` and `Definition` written by this slice (ER-062): the data slice should not treat them as data fields.
- Event objects (`Objects/Event.lua:16-28`) get runtime fields `EventDetails`, `_EventDetails`, `UpcomingEventDetails` from this slice (ER-036, ER-037).
- `Features/EventReminders/AlertSystem.lua:262` uses `AlertFrame:AddQueuedAlertFrameSubSystem` in follow mode, against the workspace rule (shared CLAUDE.md, alert toasts).
- Migration 4 deletes this slice's former saved keys `ActiveEventPopUpsShown`, `ActiveEventChatMessagesShown`, `UpcomingCalendarEventPopUpsShown`, `UpcomingCalendarEventChatMessagesShown` from `KrowiAF_SavedData` (`Settings/Conversion.lua:337-338,383-386`, step `Settings/Migrations.lua:364`); the owner keeps them in its `Retired` list and logs any still saved (`SavedVariables/SavedData.lua:43-49`, `SavedVariables/Owner.lua:213-226`) (settings-store / saved-data slices).
- `EventObservations` is now declared by the feature through `addon.SavedVariables.SavedData.DeclareKey` (`Features/EventReminders/Data/EventObserver.lua:5`); the core owner's key list does not name it (`SavedVariables/SavedData.lua:23-36`).
- Skin plugins hook `SetUpAlert`, `SideButtonSystem.Refresh` and `Timeline.LoadButton` (`Plugins/ElvUI/EventReminders.lua:107-116`, `Plugins/GW2_UI/EventReminders.lua:108-118`, `Plugins/EllesmereUI/EventReminders.lua:135-137`) (plugins slice).