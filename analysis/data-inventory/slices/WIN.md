# Slice WIN

## Entries

### WIN-001 KrowiAF_AchievementButton_Template (+ _Small, _Normal, _Light)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButton.xml:12-332`, `Gui/WindowFrames/AchievementButton/AchievementButton.lua:3-86`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:7`, `Gui/WindowFrames/FilesClassic.xml:7`, `Gui/WindowFrames/AchievementButton/Files.xml:5`)
- **Shape:** The achievement row. An `EventButton` (TooltipBorderBackdropTemplate, left and right clicks) with Background (parchment), six Tsunami border textures, HeaderBackground, Glow, RewardBackground, Header (name), Reward, FactionIcon (alpha 0.2, hidden), DateCompleted (hidden), Check, PlusMinus, Description, HiddenDescription, a Highlight frame (8 textures), Icon (Texture, Border), Shield (Icon, Points) and the Tracked check button (WIN-006). Three concrete variants:
  ```
  Small  (Gui/WindowFrames/AchievementButton/AchievementButton.xml:311-316): 434x42, CollapsedHeight 48, MaxDescriptionLinesCollapsed 1, Compact true,
         tsunamis hidden, ObjectivesLeftAnchor = PlusMinus, compact positions (Gui/WindowFrames/AchievementButton/AchievementButton.lua:19-57)
  Normal (Gui/WindowFrames/AchievementButton/AchievementButton.xml:318-323): 434x142, CollapsedHeight ACHIEVEMENTBUTTON_COLLAPSEDHEIGHT,
         MaxDescriptionLinesCollapsed 3, ObjectivesLeftAnchor = Icon.Border (Gui/WindowFrames/AchievementButton/AchievementButton.lua:59-67)
  Light  (Gui/WindowFrames/AchievementButton/AchievementButton.xml:325-332): inherits Small; OnShow/OnHide/OnEvent scripts removed, HeaderLeftAnchor = Icon,
         a post-hook on its own SetAchievement shows Description and hides Reward, RewardBackground, PlusMinus
         (Gui/WindowFrames/AchievementButton/AchievementButton.lua:69-86)
  ```
  Common OnLoad (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:3-17`): with `achievements.centerHeader` off the Header is left-justified between PlusMinus (or HeaderLeftAnchor) and DateCompleted; `MaxDescriptionLinesCollapsed = min(max(1, floor(30 / (fontHeight - 0.001))), variant value)`; Description height 10 per line; `MinExpandedHeight = ACHIEVEMENTBUTTON_COLLAPSEDHEIGHT`; starts collapsed. Small and Normal call `addon.Slots.RowParts.Load` (features add parts to the row, `Gui/WindowFrames/AchievementButton/AchievementButton.lua:54`, `Gui/WindowFrames/AchievementButton/AchievementButton.lua:64`).
- **Default:** sizes and anchors as in the XML above
- **Lifetime:** session; rows are made by the scroll views (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:6-12`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:7-13`) and the popout (`Features/PopOut/AchievementPopout.xml:31`)
- **Writers:** `KrowiAF_AchievementButton_OnLoad` (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:3-17`), `KrowiAF_AchievementButton_Small_OnLoad` (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:19-57`), `KrowiAF_AchievementButton_Normal_OnLoad` (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:59-67`), `KrowiAF_AchievementButton_Light_OnLoad` (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:69-86`)
- **Readers:** `CreateScrollView` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:6`), `CreateScrollView` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:7`), `Features/PopOut/AchievementPopout.xml:31`
- **Flags:** none
- **Notes:** Small or Normal is chosen by `achievements.compact` when the list is created (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:6`), so the option needs a reload (`Options/Layout.lua:908-911`); `achievements.centerHeader` is read only at OnLoad (reload, `Options/Layout.lua:913-916`). The Light variant's post-hook is on the addon's own frame, not Blizzard's.

### WIN-002 AchievementPointsFontHighlight, AchievementPointsFontHighlightSmall
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButton.xml:5-10`
- **Clients:** Retail, Classic (`Gui/WindowFrames/AchievementButton/Files.xml:5`)
- **Shape:** two global font objects, white (1,1,1), centred, inheriting Blizzard's `AchievementPointsFont` / `AchievementPointsFontSmall`.
- **Default:** as defined
- **Lifetime:** static
- **Writers:** not found (XML only)
- **Readers:** `SetShield` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:341-343`), for non-compact rows only
- **Flags:** none
- **Notes:** global names in the game's font namespace, not prefixed with the addon's name.

### WIN-003 KrowiAF_AchievementButtonExtraIcon_Template and row.ExtraIcons
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIcon.xml:4-16`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:5-60`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconMixin.lua:1-30`
- **Clients:** Retail, Classic (`Gui/WindowFrames/AchievementButton/Files.xml:2-3`)
- **Shape:** a pool of 15x15 icon frames per row:
  ```
  row.ExtraIcons = {
    [n] = Frame {                -- named globally "ExtraIcon" .. n
      Texture,
      Used: true?,               -- taken for the current achievement
      Text: string?,             -- tooltip text when Lines is nil
      Lines: { string, string }?,-- tooltip lines
      Color: { R, G, B }?,       -- tooltip text colour
      AchievementId: number?,    -- guide icon only
      Data: any?,                -- a feature provider's data (Slots.lua RowIcons)
      OnEnterCallback, OnLeaveCallback, OnClickCallback: function?
    }
  }
  ```
  Placement: icon 1 below PlusMinus (TOP, 0, -5); compact rows put the next to the right, normal rows below (0, -1) (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:30-36`).
- **Default:** nil until the first icon is needed (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:12-14`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:25`)
- **Lifetime:** session; every icon reset and hidden at each `SetAchievementData` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:220-221`)
- **Writers:** `factory.Get` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:11-22`), `factory.GetNew` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:24-40`), `factory.ResetExtraIcons` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:42-60`), the `SetExtraIcon*` functions (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:62-218`), `addon.Slots.RowIcons.Set` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:231`)
- **Readers:** `OnEnter`, `OnLeave`, `OnMouseUp` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconMixin.lua:3-30`)
- **Flags:** none
- **Notes:** `CreateFrame("Frame", "ExtraIcon" .. extraIconId, ...)` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:27`) gives every row's n-th icon the same global name, so the global `ExtraIcon<n>` is overwritten by each new row. A click only acts on the left button (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconMixin.lua:26-30`).

### WIN-004 Row extra icon kinds (order and rules)
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:62-232`
- **Clients:** Retail, Classic (Classic uses the `flightpath` atlas instead of `poi-traveldirections-arrow` and `Waypoint-MapPin-Untracked`: `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:73-75`, `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:207-209`)
- **Shape:** the icons in the order `factory.SetExtraIcons` adds them (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:220-232`):
  ```
  1 Warband       if achievements.showWarbandIcon and achievement.IsAccountWide; texture interface/warbands/uiwarbandsicons
                  (0, 0.367, 0, 0.45); L["Warband Achievement"]                                      (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:159-172)
  2 Remix         if a TemporaryObtainable record starts with Function "Event" and Value 1514 or 1640 (last such record);
                  atlas timerunning-glues-icon; lines and colour from TemporaryObtainable:GetNotObtainableText (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:107-136)
  3 Event clock   only when no Remix icon; if achievements.showTemporarilyObtainableIcon and TemporaryObtainable; last
                  record; atlas auctionhouse-icon-clock tinted with the text colour                    (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:138-157, Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:223-225)
  4 Shown temp.   if achievement.AlwaysVisible; L["Achievement shown temporarily"]                    (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:62-77)
  5 Watched       if achievement.IsWatched; atlas groupfinder-eye-frame; L["Achievement is watched"]   (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:79-91)
  6 Excluded      if achievement.IsExcluded; atlas XMarksTheSpot; L["Achievement is excluded"]         (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:93-105)
  7 Guide         if achievement.Guide and guides.icon; lines L["Guide"], L["Guide Icon Click"]; hover shows the
                  guide panel unpinned when guides.mouseoverShow and nothing is pinned, click toggles the pin (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:174-218)
  8 Features      addon.Slots.RowIcons.Set, by each feature's Order                                    (Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:231)
  ```
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `factory.SetExtraIcons` from `SetAchievementData` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:539`)
- **Flags:** UNCLEAR (Hypothesis: 1514 and 1640 are the event ids of the two Timerunning/Remix events; no comment or name in the code says so)
- **Notes:** the Warband icon reads `achievement.IsAccountWide`, the row's display cache (WIN-009), written earlier in the same `SetAchievementData` call (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:528`).

### WIN-005 Saturation styles (row header and border looks)
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:6-65`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  newSaturationStyles (only when achievements.temporarilyObtainableHeaderColors):
    NotObtainable         state "Past"    borders Media/NotObtainableAchievementBorders        border ACHIEVEMENT_RED_BORDER_COLOR
    TempObtainable        state "Current" borders Media/TempObtainableAchievementBorders        border green (0, 0.67, 0)
    TempObtainableFuture  state "Future"  borders Media/TempObtainableFutureAchievementBorders  border ACHIEVEMENT_RED_BORDER_COLOR
  saturationStyles:
    account   when achievements.warbandHeaderColor and the achievement is account-wide; header texture
              Interface/AchievementFrame/AccountLevel-AchievementHeader, coords Saturated {0,1,0,0.375} /
              Desaturated {0,1,0.40625,0.78125}; border ACHIEVEMENT_BLUE_BORDER_COLOR
    default   saturationStyle:New()
  ```
  Media folder `Interface/AddOns/Krowi_AchievementFilter/Media/` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:6`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetSaturationStyle` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:52-65`), `GetSaturatedStyle` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:329-335`), `SetTsunamis` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:373-389`), `Saturate` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:391-412`), `Desaturate` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:414-434`)
- **Flags:** none
- **Notes:** `SetTsunamis` asks `GetSaturationStyle(state)` without the account-wide flag (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:380`), so the border textures never use the account style. A completed row is saturated, a not completed one desaturated, and with Earned By "Character / Account" an achievement completed by another character is drawn half saturated (`SaturatePartial`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:436-446`).

### WIN-006 Tracked check button (row.Tracked, KrowiAF_AchievementButtonTrackedMixin)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButton.xml:281-307`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:67-90`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:184-201`
- **Clients:** Retail, Classic
- **Shape:** a 15x15 check button at TOPLEFT (12, -66) (compact rows (9, -46), `Gui/WindowFrames/AchievementButton/AchievementButton.lua:47`), label TRACK_ACHIEVEMENT, click area 100 px wider to the right; tooltip TRACK/UNTRACK_ACHIEVEMENT_TOOLTIP. Shown on a non-compact row while tracked, and on the selected (expanded) row when the achievement is not completed or not earned by this character (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:573-575`); hidden on collapse when not checked or compact (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:612-614`).
- **Default:** hidden, unchecked
- **Lifetime:** session; the check mirrors the game's tracking
- **Writers:** `OnShow` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:69-73`), `SetAsTracked` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:184-201`), `OnClick` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:84-90`)
- **Readers:** `Collapse` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:612`), `OnEnter` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:75-78`)
- **Flags:** none
- **Notes:** a tracked row also shows the Check texture next to the header and narrows the header to its text width + 4 (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:197-200`).

### WIN-007 Row click and modifier-click actions
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:107-180`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:262-264`
- **Clients:** Retail, Classic
- **Shape:** `achievementButton.ProcessModifiers(self, ignoreModifiers)` with any modifier down, in this order:
  ```
  keys.modifiers.pasteToChat     -> ChatFrameUtil.InsertLink(GetAchievementLink(id)), else Social_InsertLink when SocialPostFrame shows
  keys.modifiers.toggleTracking  -> row:ToggleTracking()
  keys.modifiers.toggleWatchList -> addon.WatchAchievement / addon.ClearWatchAchievement
  keys.modifiers.toggleExcluded  -> addon.ExcludeAchievement / addon.IncludeAchievement
  otherwise                      -> addon.Slots.RowModifiers.Handle(self) (features)
  ```
  Left click without a modifier toggles the row's selection and scrolls it into view (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:154-161`); right click opens `addon.Slots.AchievementMenu.Open` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:163-169`). A Light row's left click selects the achievement in the main list (`KrowiAF_SelectAchievementFromID`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:171-180`).
- **Default:** modifier defaults in `Settings/Declarations.lua:54-57`
- **Lifetime:** static (handlers)
- **Writers:** not found
- **Readers:** `KrowiAF_AchievementButtonMixin:OnClick` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:262-264`), `KrowiAF_AchievementButtonLightMixin:OnClick` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:171-180`), `Features/PopOut/AchievementPopoutMixin.lua:94`
- **Flags:** none
- **Notes:** any modifier down consumes the click even when no action matched (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:149-151`), so e.g. Ctrl-click with no Ctrl action never selects the row.

### WIN-008 Achievement row per-instance state
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:184-674`, `Gui/WindowFrames/AchievementButton/AchievementButton.lua:3-86`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  row = {
    Achievement: achievement?,        -- the shown achievement
    Completed: true?,                 -- earned under Earned By (SetCompletionState)
    collapsed: true?,
    saturatedStyle: string?,          -- the style key while saturated
    accountWide: true?,
    numLines: number,                 -- description lines
    NewHeight: number,
    CachedWidthOnSizeChanged: number?,
    ForceDisplayObjectives: true?,    -- set for one re-display after a resize
    FontHeight, MaxDescriptionLinesCollapsed, MinExpandedHeight, CollapsedHeight: number,
    Compact: true?, ObjectivesLeftAnchor, HeaderLeftAnchor: region?,
    Objectives: frame?                -- popout rows only; main rows use KrowiAF_AchievementsObjectives
  }
  ```
- **Default:** set by the OnLoad functions (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:3-86`)
- **Lifetime:** session; rows are recycled by the scroll view
- **Writers:** `SetAchievementData` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:521-540`), `SetAchievement` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:542-555`), `SetCompletionState` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:448-476`), `Saturate` / `Desaturate` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:395`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:418`), `Collapse` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:599-621`), `Expand` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:623-635`), `OnSizeChanged` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:266-281`), `OnEvent` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:223`), `ForceUpdate` clears `Achievement` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:283-286`)
- **Readers:** `Update` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:557-597`), `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:284-327`), `UpdatePlusMinusTexture` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:349-371`), `ShowTooltip` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:637-642`)
- **Flags:** none
- **Notes:** completed display (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:449-476`) reads `filters.EarnedBy`: `(EarnedBy == 'Account' and completed) or wasEarnedByMe` or (`'CharacterAccount'` and completed and earned by me) is saturated; `'CharacterAccount'` completed by another character is half saturated; else desaturated. DateCompleted hidden when `achievements.hideDateCompleted`. Reward text: compact rows hide the description while a reward shows (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:478-500`). Faction icon: alpha `achievements.factionIconAlpha`, shown only for Alliance with `achievements.showAllianceFactionIcon` or Horde with `achievements.showHordeFactionIcon` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:502-519`). Progressive achievements show the summed points (`AchievementButton_GetProgressivePoints`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:337-347`). PlusMinus tex coords differ on Wrath (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:362-370`). A selected row whose width changes re-fires the selection after a 0.01 s delay (`addon.Util.DelayFunction("KrowiAF_AchievementButton_OnSizeChanged", ...)`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:271-279`). Light rows are never expanded: their view passes `notSelectable` true (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:12`).

### WIN-009 Achievement display cache fields (achievement.IsTracked, IsCompleted, IsAccountWide)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:185-187`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:452`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:464`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:473`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:528`
- **Clients:** Retail, Classic
- **Shape:** fields written onto the shared achievement objects (`addon.Data.Achievements[id]`, owned by another slice):
  ```
  achievement.IsTracked: true?      -- IsTrackedAchievement(id) when the row was drawn
  achievement.IsCompleted: true?    -- completed under the Earned By filter when the row was drawn
  achievement.IsAccountWide: true?  -- bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT)
  ```
- **Default:** nil until a row shows the achievement
- **Lifetime:** session; rewritten each time a row draws the achievement
- **Writers:** `SetAsTracked` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:184-188`), `SetCompletionState` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:452`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:464`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:473`), `SetAchievementData` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:528`), `Data/AchievementCache.lua:272` (clears IsTracked), `Tests/Earned.lua:613`
- **Readers:** `ToggleTracking` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:650`), `SetExtraIconWarband` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:160`), `Gui/AchievementTooltip/BlizzardDefault.lua:65-66`, `Gui/AchievementTooltip/MostProgress.lua:9`, `Gui/AchievementTooltip/Objectives.lua:14`, `Gui/AchievementTooltip/TransmogObjectives.lua:37`
- **Flags:** DUPLICATE (of the game's `IsTrackedAchievement` and `GetAchievementInfo` completed/flags, read live at `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:549` and `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:553`)
- **Notes:** values are stale or nil for an achievement no row has drawn yet (the comment at `Gui/Guide/Guide.lua:167` calls IsCompleted "the list's display cache, unset until a row is drawn"), yet the tooltips read them. ToggleTracking trusts `IsTracked` rather than asking the game.

### WIN-010 Achievement row events
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:206-245`
- **Clients:** Retail (all three events), Classic (no `CONTENT_TRACKING_UPDATE`: `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:234-236`)
- **Shape:** registered on show, unregistered on hide, per row:
  ```
  ACHIEVEMENT_EARNED                (Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:232, Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:240)  arg == row's id -> row redrawn (Achievement cleared, Update)
  TRACKED_ACHIEVEMENT_LIST_CHANGED  (Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:233, Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:241)  arg == row's id -> SetAsTracked(IsTrackedAchievement(id))
  CONTENT_TRACKING_UPDATE           (Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:235, Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:243)  type Achievement and id == row's id -> same
  ```
  `achievementButton.TrackingEventAchievementId` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:206-213`) maps either tracking event to an achievement id.
- **Default:** none
- **Lifetime:** while each row is shown
- **Writers:** `OnShow` / `OnHide` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:231-245`)
- **Readers:** `OnEvent` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:215-229`), `Features/PopOut/AchievementPopoutMixin.lua:108`
- **Flags:** none
- **Notes:** Light rows remove their OnShow/OnHide/OnEvent scripts (`Gui/WindowFrames/AchievementButton/AchievementButton.lua:79-81`), so the Summary and calendar rows do not listen.

### WIN-011 cachedWidthDisplayObjectives
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:283`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:300`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:310`
- **Clients:** Retail, Classic
- **Shape:** number?; the objectives frame width at the last criteria layout. With `objectives.Id == id` and the same width the layout is skipped.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:310`)
- **Readers:** `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:300`)
- **Flags:** none
- **Notes:** one file-local for every objectives frame (the main `KrowiAF_AchievementsObjectives` and each popout's `Objectives`, `Features/PopOut/AchievementPopout.xml:37`), so a layout in one updates the width the other compares against. Not written for progressive achievements (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:302-305`).

### WIN-012 Track toggle calls (ToggleTracking)
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:644-674`
- **Clients:** Retail, Classic
- **Shape:** untrack: `RemoveTrackedAchievement(id)`, `WatchFrame_Update()`; track: `addon.Gui.TrackingSlots.MakeRoom(id)` (WIN-013), then `AddTrackedAchievement(id)`, `WatchFrame_Update()`, `ContentTrackingUtil.DisplayTrackingError(err)` when the game returns an error. Returns true only when tracked.
- **Default:** none
- **Lifetime:** per click
- **Writers:** not found
- **Readers:** Tracked `OnClick` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:86`), `ProcessModifiers` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:130`)
- **Flags:** none
- **Notes:** the comment says `WatchFrame_Update` does nothing on Retail (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:647`; defined in `Gui/BlizzardOverrides.lua`).

### WIN-013 TrackingSlots game source (game, source)
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementButton/TrackingSlots.lua:12-88`
- **Clients:** Retail, Classic (`GetTrackedAchievements` when it exists, else `C_ContentTracking.GetTrackedIDs`: `Gui/WindowFrames/AchievementButton/TrackingSlots.lua:13-19`)
- **Shape:**
  ```
  game = {
    GetTrackedIds      -- {GetTrackedAchievements()} or C_ContentTracking.GetTrackedIDs(Enum.ContentTrackingType.Achievement)
    GetNumTracked      -- GetNumTrackedAchievements()
    GetMaxTracked      -- MAX_TRACKED_ACHIEVEMENTS
    GetAchievementInfo, GetAchievementLink
    GetEarnedByFilter  -- addon.Settings.GetObject("filters").EarnedBy
    Untrack            -- RemoveTrackedAchievement
    ShowError          -- UIErrorsFrame:AddMessage(text, 1.0, 0.1, 0.1, 1.0)
    Print              -- print
  }
  source = game | a test model
  ```
  `MakeRoom(id)`: refuses with "completed" (ERR_ACHIEVEMENT_WATCH_COMPLETED) when the achievement counts as earned under Earned By; at the cap it untracks every "done" tracked achievement (`IsDone`: unknown id, earned by this character, or completed guild or account-wide) and prints each in chat with `L["Stopped tracking completed achievement"]`, then refuses with "full" (ACHIEVEMENT_WATCH_TOO_MANY) if still at the cap (`Gui/WindowFrames/AchievementButton/TrackingSlots.lua:35-76`).
- **Default:** `source = game` (`Gui/WindowFrames/AchievementButton/TrackingSlots.lua:29`)
- **Lifetime:** static; `source` swapped only by tests
- **Writers:** `trackingSlots.UseSourceForTest` (`Gui/WindowFrames/AchievementButton/TrackingSlots.lua:86-88`)
- **Readers:** `ToggleTracking` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:657`), `trackingSlots.GetTrackedIds` (`Gui/WindowFrames/AchievementButton/TrackingSlots.lua:81-83`) read by `Features/PopOut/Help.lua:15`, `Tests/Tracking.lua:117`, `Tests/Tracking.lua:180`, `Tests/Tracking.lua:283`, `Tests/Tracking.lua:439`
- **Flags:** none
- **Notes:** the "completed" check uses the same Earned By rule as the row (WIN-008), so with "Character only" another character's completion does not block tracking.

### WIN-014 Classic header shims (AchievementFrameHeaderLeftDDLInset, AchievementFrame.Header fields)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:6-24`
- **Clients:** Classic only (`addon.Util.IsClassicWithAchievements`, `Gui/WindowFrames/AchievementFrameHeader.lua:7`)
- **Shape:** a hidden 128x32 texture `Interface/AchievementFrame/UI-Achievement-RightDDLInset` at TOPLEFT (112, -56) of `AchievementFrameHeader`, stored in the global `AchievementFrameHeaderLeftDDLInset`; fields added to Blizzard's frame: `AchievementFrame.Header` (= AchievementFrameHeader) and `.Header.RightDDLInset`, `.PointBorder`, `.Points`, `.Title`, `.LeftDDLInset`, so Classic matches Retail's names.
- **Default:** texture hidden
- **Lifetime:** session (window load)
- **Writers:** `LoadIfIsClassicWithAchievements` (`Gui/WindowFrames/AchievementFrameHeader.lua:6-24`) from `header:Load` (`Gui/WindowFrames/AchievementFrameHeader.lua:153-157`, `Gui/Gui.lua:99`)
- **Readers:** `Gui/WindowFrames/Search/Search.lua:9`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:56-57`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:69-70`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:56-64`, `Gui/BlizzardOverrides.lua:226`, `Gui/BlizzardOverrides.lua:230`, `Plugins/ElvUI.lua:423`
- **Flags:** none
- **Notes:** a global write allowlisted in `.claude/tools/Check-Repo.globals:33`; adding fields to a Blizzard frame is what the repo's taint rules forbid for new code (`.claude/rules/taint.md`).

### WIN-015 KrowiAF_AchievementFrameHeaderButton (points tooltip)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:67-137`
- **Clients:** Retail, Classic
- **Shape:** a Button over `AchievementFrame.Header.PointBorder` (insets 11,-10 / -10,8). Hover tooltip (Krowi_Tooltip, ANCHOR_TOPLEFT): title `L["Achievement points earned by"]`, then per character in `KrowiAF_SavedData.CharacterList` (PERSISTED, other slice: Name, Realm, Class, Faction, Points, ExcludeFromHeaderTooltip; read through its owner, `addon.SavedVariables.SavedData.Get("CharacterList")`, `Gui/WindowFrames/AchievementFrameHeader.lua:4,37`): the name, " - <realm>" when `tooltips.points.alwaysShowRealm` or another realm, a faction atlas (Alliance, Horde, or a question mark for neutral) when `tooltips.points.showFaction`, and the points (BreakUpLargeNumbers, -1 when nil) in class colour, sorted by WIN-016, limited to `tooltips.points.maxNumCharacters`.
- **Default:** none
- **Lifetime:** session (window load)
- **Writers:** `CreateTooltip` (`Gui/WindowFrames/AchievementFrameHeader.lua:129-137`)
- **Readers:** `Features/DataManager/DataManager.lua:15`, `Plugins/ElvUI.lua:426-427`, `Plugins/GW2_UI/GW2_UI.lua:912-914`, `Tests/Pictures.lua:574`
- **Flags:** none
- **Notes:** `LimitNumCharacters` (`Gui/WindowFrames/AchievementFrameHeader.lua:67-95`): with `tooltips.points.keepCurrentCharacter` off it takes the first `maxNumCharacters` sorted characters and ignores `ExcludeFromHeaderTooltip` (`Gui/WindowFrames/AchievementFrameHeader.lua:71-76`); with it on, excluded characters are skipped, one slot is kept for the current character, and a maximum of 0 still lists the current character (`Gui/WindowFrames/AchievementFrameHeader.lua:81-90`). If the current character itself is excluded, the list holds one fewer than the maximum.

### WIN-016 sortFuncs (points tooltip comparison chain)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:26-65`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  sortFuncs = { [PointsSortBy.Points|Name|Realm|Faction|Class: 1..5] = CompareFunc{ type, field, Reverse: boolean, Fallback: CompareFunc? } }
  ```
- **Default:** CompareFunc objects on "Points" (number), "Name", "Realm" (string), "Faction" (number), "Class" (string)
- **Lifetime:** session; Reverse and Fallback rewritten at every hover (`Gui/WindowFrames/AchievementFrameHeader.lua:49-59`)
- **Writers:** `GetSortedCharacters` (`Gui/WindowFrames/AchievementFrameHeader.lua:35-65`)
- **Readers:** `GetSortedCharacters` (`Gui/WindowFrames/AchievementFrameHeader.lua:61-63`)
- **Flags:** none
- **Notes:** the first priority is the main key, each next one breaks ties, the last gets the default fallback.

### WIN-017 Header placement (header:AnchorHeader)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:139-151`
- **Clients:** Retail, Classic
- **Shape:** `window.centerHeader` on: Header BOTTOM to AchievementFrame TOP (0, -38); off: Header BOTTOMLEFT to AchievementFrame TOPLEFT (26, -38). Without `AchievementFrame.HeaderDetails`, Blizzard's `AchievementFrameFilterDropdown` is moved to the Header's BOTTOMLEFT (123, 17).
- **Default:** centred (`Settings/Declarations.lua:103`)
- **Lifetime:** re-applied on window load and on the option's change; the position itself is not saved
- **Writers:** `header:Load` (`Gui/WindowFrames/AchievementFrameHeader.lua:153-157`), `CenterHeaderSet` (`Options/Layout.lua:400-403`)
- **Readers:** not found
- **Flags:** none
- **Notes:** moves Blizzard frames from addon code.

### WIN-018 headerSortPriorities
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:159-165`
- **Clients:** Retail, Classic
- **Shape:** `{ [1] = L["Points"], [2] = L["Name"], [3] = L["Realm"], [4] = L["Faction"], [5] = L["Class"] }` keyed by `addon.Enum.PointsSortBy` (`Settings/Enum.lua:16`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `header:InjectDynamicOptions` (`Gui/WindowFrames/AchievementFrameHeader.lua:188-194`)
- **Flags:** none
- **Notes:** none

### WIN-019 Points tooltip sort priority (options Priority1..Priority5)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:167-197`
- **Clients:** Retail, Classic
- **Shape:** five dropdowns injected at `Layout.args.Header.args.Tooltip.args.SortPriority.args.Priority<i>` (one per entry of WIN-018). Setting key `tooltips.points.sortPriority`, an object (list of 5 PointsSortBy numbers):
  ```
  { [1..5] = PointsSortBy }   -- each value once
  ```
  Picking value v for slot i swaps it with the slot that held v, and swaps the two slots' reverse flags too (`SetPriority`, `Gui/WindowFrames/AchievementFrameHeader.lua:168-183`).
- **Default:** `{ Points, Name, Realm, Faction, Class }` (`Settings/Declarations.lua:123-124`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile, key `tooltips.points.sortPriority`, as a diff from the default)
- **Writers:** `SetPriority` (`Gui/WindowFrames/AchievementFrameHeader.lua:168-183`)
- **Readers:** `GetSortedCharacters` (`Gui/WindowFrames/AchievementFrameHeader.lua:49-59`), the dropdown's `get` (`Gui/WindowFrames/AchievementFrameHeader.lua:195`)
- **Flags:** none
- **Notes:** injected at `ADDON_LOADED` (`Krowi_AchievementFilter.lua:33`). The live table is changed in place, so no settings change event fires (`Settings/Store.lua:348-349`).
- **See also:** SET-158

### WIN-020 Points tooltip reverse sort per slot (options Reverse1..Reverse5)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:202-208`
- **Clients:** Retail, Classic
- **Shape:** five toggles "Reverse Sort" next to the priority dropdowns; key `tooltips.points.sortReverse`, an object `{ [1..5] = boolean }` indexed by slot, not by sort key.
- **Default:** `{ true, false, false, false, false }` (`Settings/Declarations.lua:125`)
- **Lifetime:** saved (`KrowiAF_Settings`, options profile, key `tooltips.points.sortReverse`, diff)
- **Writers:** the toggle's `set` (`Gui/WindowFrames/AchievementFrameHeader.lua:207`), `SetPriority` (`Gui/WindowFrames/AchievementFrameHeader.lua:180-182`)
- **Readers:** `GetSortedCharacters` (`Gui/WindowFrames/AchievementFrameHeader.lua:50-53`), the toggle's `get` (`Gui/WindowFrames/AchievementFrameHeader.lua:206`)
- **Flags:** none
- **Notes:** default slot 1 (Points) reversed: most points first.
- **See also:** SET-159

### WIN-021 Header points text hook (processHook, Points:SetText)
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementFrameHeader.lua:216-244`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc(AchievementFrame.Header.Points, "SetText", ...)`; also re-anchors Points (TOP of PointBorder, -10, -13) and sets PointBorder width 175. On each SetText: guild view shows `GetTotalAchievementPoints(true)`; else by `window.pointsFormat` (`Settings/Enum.lua:10`): Account (1) leaves Blizzard's text; CharacterAndAccount (2) "<character points> / <account points>"; Character (3) the character's points from `KrowiAF_SavedData.CharacterList[UnitGUID("player")].Points`, read through `savedData.Get("CharacterList")` (`Gui/WindowFrames/AchievementFrameHeader.lua:234`; the record exists from `PLAYER_LOGIN` on, `Krowi_AchievementFilter.lua:79`, keeping its last saved `Points`, or -1 for a new character, `SavedVariables/SavedData.lua:105`, until the login walk counts them again from zero, `Data/AchievementCache.lua:85,241-242`). `processHook` (boolean, default true) stops the hook re-entering its own SetText.
- **Default:** `window.pointsFormat` = CharacterAndAccount (`Settings/Declarations.lua:106`)
- **Lifetime:** installed once at Blizzard_AchievementUI load (`Krowi_AchievementFilter.lua:66`)
- **Writers:** `header:HookSetPointsText` (`Gui/WindowFrames/AchievementFrameHeader.lua:217-244`)
- **Readers:** not found
- **Flags:** none
- **Notes:** the Account branch is empty (`Gui/WindowFrames/AchievementFrameHeader.lua:236`). `gui:RefreshViewAfterPlayerLogin` calls `Points:SetText()` with no text to trigger the hook (`Gui/Gui.lua:464`).

### WIN-022 KrowiAF_AchievementFrameTab_Template (AchievementFrameTab<N> buttons)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButton.xml:4-8`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:47-91`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:1-40`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:5`, `Gui/WindowFrames/FilesClassic.xml:5`)
- **Shape:** one tab button per `addon.TabsOrder` entry: the five KAF tabs Achievements, Expansions, Events, PvP, Specials on both clients (`DataAddons/Shared/TabData.lua:8-49`) plus plugin tabs, made at Blizzard_AchievementUI load (`Gui/Gui.lua:123-130`). Id = `AchievementFrame.numTabs + 1` (after Blizzard's tabs), global name `AchievementFrameTab<id>` (Blizzard's naming). Fields:
  ```
  FramesToShow: { KrowiAF_AchievementFrameFilterButton, KrowiAF_SearchBoxFrame, KrowiAF_CategoriesFrame, [browsing history frame] }
  Categories, Filters                   -- see WIN-025
  WaterMark: texture path               -- Media/kaf_achievements|expansions|events|pvp|special (Gui/Gui.lua:115-122),
                                        -- default UI-Achievement-AchievementWatermark (Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:59)
  Index: tab name
  SelectedCategory, SelectedAchievement, Extend   -- see WIN-024
  ```
  The selected tab's text sits at (0, -5), the others at (0, -3) (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:109-115`); Wrath re-anchors Blizzard's tabs 1 and 2 texts (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:117-120`). `ShowSubFrames` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:10-29`) hides all sub frames, shows FramesToShow, then the Summary (summary category) or the list (scrolled to and selecting SelectedAchievement), and sets `AchievementFrameWaterMark`.
- **Default:** as listed
- **Lifetime:** session (window load)
- **Writers:** `achievementFrameTabButtonFactory:GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:47-91`)
- **Readers:** `KrowiAF_RegisterTabButton` (`Gui/Gui.lua:129`, `Api/API.lua:156-162`), `achievementFrameTabButtonFactory:GetTabs` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:123-125`) read by `Plugins/EllesmereUI.lua:126`, `Plugins/GW2_UI/GW2_UI.lua:112`; `KrowiAF_AchievementFrameTabMixin:Select` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:31-35`, `Gui/Gui.lua:165`)
- **Flags:** none
- **Notes:** which tabs show and their order come from `tabs.show` / `tabs.order` (`Gui/Gui.lua:241-273`, other slice). A click plays `IG_CHARACTER_INFO_TAB` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:5-8`).

### WIN-023 addon.Gui.SelectedTab
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:97-115`
- **Clients:** Retail, Classic
- **Shape:** the KAF tab button (WIN-022) that is selected, or nil while one of Blizzard's tabs is.
- **Default:** nil
- **Lifetime:** session; not persisted
- **Writers:** `achievementFrameTabButtonFactory:AchievementFrame_UpdateTabs` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:106`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:113`) from the hooks of WIN-028; `Tests/Menu.lua:379-381`, `Tests/SpecialCategories.lua:693`
- **Readers:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:14`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:42`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:129`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:189`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:248`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:273`; `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:58`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:114`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:206`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:242`; `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:76`; `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:309`; `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:74`; `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:192`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:256`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:267`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:561`; `Filters.lua:324-356`; `Gui/Gui.lua:78`, `Gui/Gui.lua:179`, `Gui/Gui.lua:201`; `Options/Layout.lua:370`, `Options/Layout.lua:376`
- **Flags:** none
- **Notes:** selecting a KAF tab enlarges the window (`gui:SetAchievementFrameWidth` / `SetAchievementFrameHeight`, `Gui/Gui.lua:139-153`, using `window.categoriesFrameWidthOffset`, `window.achievementsFrameWidthOffset`, `window.achievementFrameHeightOffset`); a Blizzard tab resets it (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:100-107`).

### WIN-024 Per-tab selection (tab.SelectedCategory, SelectedAchievement, Extend, CategoryScrollPercentage)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:23-26`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:53-57`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:54-66`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:57-65`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  tab.SelectedCategory: category?          -- the selected category of that tab
  tab.SelectedAchievement: achievement?    -- the selected (expanded) row of that tab
  tab.Extend: number?                      -- expanded height minus collapsed height of the selected row (scroll extent)
  tab.CategoryScrollPercentage: number?    -- read, never written
  ```
- **Default:** SelectedCategory = first category of the tab when the categories exist at window load (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:55-57`), else set to the first on the tab's first click (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:23-26`); SelectedAchievement nil (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:53`)
- **Lifetime:** session; not persisted (each tab keeps its own while the game runs)
- **Writers:** SelectedCategory: `Base_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:25`), `KrowiAF_CategoriesFrameMixin:Update` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:137`), `ExpandToCategory` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:226`), `SelectCategory` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:257`), `gui:RefreshViewAfterPlayerLogin` (`Gui/Gui.lua:466`); SelectedAchievement: `ScrollBoxSelectionChanged` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:55-57`), `ClearFullSelection` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:248`), `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:263`); Extend: `ScrollBoxSelectionChanged` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:66`); also `Tests/Plugins.lua:229-230`, `Tests/Plugins.lua:364-365`
- **Readers:** `ShowSubFrames` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:14-26`), `CreateScrollView` extent (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:14-19`), `AchievementsFrameMixin:Update` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:194`), `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:259-295`), `CategoriesFrameMixin:Update` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:136`), `SelectCategory` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:247-266`), `RestoreScrollPosition` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:62-63`), `CategoryButtonMixin:SetCategory` (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:81`), browsing history (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:71`), `Filters.lua:341`
- **Flags:** UNCLEAR (`CategoryScrollPercentage` is read at `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:62-63` but no writer was found in the shipped tree; Hypothesis: left over from a removed remember-the-category-scroll feature, so `RestoreScrollPosition` never acts)
- **Notes:** `ForceUpdate` clears a tab's SelectedAchievement when the filters now reject it (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:258-266`) and reads `tabButton.SelectedCategory.IgnoreFilters` without a nil check. When the tab's selected category is no longer displayed, the first displayed category is selected (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:136-139`).

### WIN-025 Tab button copies (tab.Filters, tab.Categories)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:54-58`
- **Clients:** Retail, Classic
- **Shape:** `button.Filters` = the tab's filter table (`addon.Tabs[t].Filters`) and `button.Categories` = `addon.Tabs[t].Categories`, both as they were when the window loaded (`Gui/Gui.lua:128`).
- **Default:** as passed at window load; Categories nil when the categories were not built yet
- **Lifetime:** session; never reassigned
- **Writers:** `achievementFrameTabButtonFactory:GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:54`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:58`)
- **Readers:** Filters: `Filters:GetFilters` (`Filters.lua:355-356`), `CategoriesFrameMixin:Update` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:119-121`), `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:262`), `SetSelected` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:74`); Categories: `GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:55-56`), `ResetView` (`Gui/Gui.lua:180`)
- **Flags:** DUPLICATE (of `addon.Tabs[t].Filters`, `Filters.lua:137`, `Filters.lua:149`, and `addon.Tabs[t].Categories`, `Api/CategoryDataApi.lua:7`)
- **Notes:** no other writer of `button.Filters` found. On a filter profile switch `Filters:RefreshFilters` reassigns only `addon.Tabs[t].Filters` (`Filters.lua:134-141`), and the store builds a new live object for the new profile, or after a copy or reset of the current one (`Settings/Store.lua:333-358`, `Settings/Store.lua:453-479`, `Settings/Store.lua:502-510`). From then on the list and the category counts filter with the old table while the filter menu's Tabs submenus edit the new one. `AchievementFrameTabButtonMixin:GetCategories` avoids the stale `Categories` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:37-40`), but `ResetView` reads `gui.SelectedTab.Categories[1]` (`Gui/Gui.lua:180`).

### WIN-026 ourTabs
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:5`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:61`
- **Clients:** Retail, Classic
- **Shape:** `{ [tabId: number] = tab button }`, keyed from the first id after Blizzard's tabs (not a sequence).
- **Default:** `{}`
- **Lifetime:** session
- **Writers:** `GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:61`)
- **Readers:** `Base_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:18`), `AchievementFrame_UpdateTabs` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:99`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:109`), `GetTabs` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:123-125`)
- **Flags:** none
- **Notes:** none

### WIN-027 Tab click mode (onClick, hooksInstalled)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:6-7`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:17-45`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:65-70`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:93-95`
- **Clients:** Retail, Classic
- **Shape:** `onClick`: `Base_OnClick` or `Comparison_OnClick`; `hooksInstalled`: true once the hooks of WIN-028 are in. `Base_OnClick(tabId)`: picks the first category if none; Wrath: `PanelTemplates_Tab_OnClick(_G["AchievementFrameTab" .. tabId], AchievementFrame)`; other clients: leaves the guild view (`AchievementFrameBaseTab_OnClick(1)`) and calls `AchievementFrame_UpdateTabs(tabId)`; then `tab:ShowSubFrames()`. After Blizzard's comparison view opened, the next KAF tab click runs `Comparison_OnClick`: restores Blizzard's tab handler (WIN-029) and goes back to `Base_OnClick`.
- **Default:** `onClick = Base_OnClick` once the first tab is made (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:67`)
- **Lifetime:** session
- **Writers:** `GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:66-67`), the comparison hook (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:68-70`), `Comparison_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:43`)
- **Readers:** `Call_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:93-95`) from `KrowiAF_AchievementFrameTabMixin:OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:6`)
- **Flags:** none
- **Notes:** KAF has no comparison support (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:41`).

### WIN-028 Blizzard tab hooks
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:68-87`
- **Clients:** Wrath: `PanelTemplates_SetTab`; Retail, Cata, Mists: `AchievementFrame_UpdateTabs` and `AchievementFrameBaseTab_OnClick` (`addon.Util.IsWrathClassic`, `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:71`)
- **Shape:**
  ```
  hooksecurefunc("AchievementFrame_DisplayComparison")  (Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:68-70)  -> onClick = Comparison_OnClick
  hooksecurefunc("PanelTemplates_SetTab")               (Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:72-77)  Wrath; only when frame == AchievementFrame -> AchievementFrame_UpdateTabs
  hooksecurefunc("AchievementFrame_UpdateTabs")         (Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:79-81)  -> factory:AchievementFrame_UpdateTabs(clickedTabId)
  hooksecurefunc("AchievementFrameBaseTab_OnClick")     (Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:82-86)  tab 3 (Statistics) -> AchievementFrame_RefreshView() when it exists
  ```
- **Default:** none
- **Lifetime:** installed once, at the first tab's creation
- **Writers:** `GetNew` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:65-88`)
- **Readers:** not found
- **Flags:** none
- **Notes:** `factory:AchievementFrame_UpdateTabs` is public "for skinning" (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:97`).

### WIN-029 Global AchievementFrameTab_OnClick reset
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:42`
- **Clients:** Retail, Classic
- **Shape:** writes the global `AchievementFrameTab_OnClick = AchievementFrameBaseTab_OnClick`, as Blizzard does when leaving the comparison view.
- **Default:** none
- **Lifetime:** per comparison-mode tab click
- **Writers:** `Comparison_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:40-45`); also `Gui/Gui.lua:198`
- **Readers:** Blizzard's tab buttons (not in this tree)
- **Flags:** none
- **Notes:** allowlisted global write (`.claude/tools/Check-Repo.globals:19`).

### WIN-030 KrowiAF_AchievementsFrame (achievements list)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:5-14`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml:5-54`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:5-38`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:82-93`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:107-119`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:179-218`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:228-244`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:8`, `Gui/WindowFrames/FilesClassic.xml:8`)
- **Shape:** a Frame on AchievementFrame: TOPLEFT to `KrowiAF_CategoriesFrame` TOPRIGHT (y = -(HeaderDetails height - 2) when `AchievementFrame.HeaderDetails` exists, else 0), BOTTOM (0, 20), RIGHT (-20, 0). Children: ScrollBox (WowScrollBoxList), ScrollBar (WowTrimScrollBar, hidden when not needed), gold Border, Background texture, Artwork (black, alpha 0.75), Text (centre message, width 490, 189 px from the top). The message is one of `L["Categories failed to load"]`, `L["Categories not loaded"]`, `L["No category selected"]` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:107-119`) or `L["This category has no achievements"]` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:208-211`). Rows: WIN-001 Small or Normal by `achievements.compact`; each row's height is the dummy row's CollapsedHeight plus `tab.Extend` for the selected row; padding (0, 0, 5, 5, 0); scroll speed `achievements.mouseWheelPanScalar` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:83-84`, live: `Options/Layout.lua:445`). `ScrollToNearest` scrolls just enough to show a row (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:228-244`).
- **Default:** hidden (`Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml:5`)
- **Lifetime:** session; scroll position not persisted (kept only within an update by `retainScrollPosition`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:179-185`)
- **Writers:** `achievementsFrame:Load` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:5-14`, from `Gui/Gui.lua:102`), `KrowiAF_AchievementsFrameMixin:Update` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:188-218`), `ShowNoCategoryText` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:107-119`)
- **Readers:** `addon.Gui.SubFrames` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:12`, `Gui/Gui.lua:60-69`), `Api/API.lua:5-15`, `Plugins/ElvUI.lua:340`, `Plugins/ElvUI.lua:386`
- **Flags:** none
- **Notes:** a dummy row (`self.DummyFrame`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:7`) exists only to read CollapsedHeight.

### WIN-031 Achievement list selection (SelectionBehavior, ScrollBoxSelectionChanged)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:40-80`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:246-250`
- **Clients:** Retail, Classic
- **Shape:** `KrowiAF_AchievementsFrame.SelectionBehavior`: ScrollUtil selection, Deselectable and Intrusive (one row at a time; clicking it again deselects). On a change: the tab's SelectedAchievement is set or cleared (WIN-024), the row is redrawn and expanded, `SetFocusedAchievement(id)` (Blizzard global) is called, `tab.Extend` stored; with `window.trackBrowsingHistory` on, after 0.1 s (`addon.Util.DelayFunction("KrowiAF_AddToBrowsingHistory", ...)`) `addon.BrowsingHistory:Add(SelectedCategory, SelectedAchievement)` and `addon.Gui.BrowsingHistory:Update()`.
- **Default:** nothing selected
- **Lifetime:** session; not persisted
- **Writers:** `AddSelectionBehavior` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:77-80`), row `Select` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:159`), `ClearFullSelection` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:246-250`), `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:293`), `ShowSubFrames` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:24`), `Api/API.lua:14`, row `OnSizeChanged` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:275`), `Tests/Pictures.lua:332`
- **Readers:** `CreateScrollView` extent (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:16`), row `Update` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:569`)
- **Flags:** none
- **Notes:** a selection change event whose achievement has `selected == nil` is ignored (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:50-52`, comment: fixes partial selections when switching tabs). `ClearFullSelection` also hides the objectives (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:247`).

### WIN-032 Achievement list refresh triggers (AchievementFrame_ForceUpdate hook, ACHIEVEMENT_EARNED)
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:90-100`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:123`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:148`
- **Clients:** Retail, Classic
- **Shape:** `hooksecurefunc("AchievementFrame_ForceUpdate", ...)` → `self:ForceUpdate()` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:90-92`); `ACHIEVEMENT_EARNED` registered while the list shows (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:123`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:148`) → `ForceUpdate` after 1 s (`addon.Util.DelayFunction("KrowiAF_AchievementsFrame_OnEvent", 1, ...)`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:95-100`).
- **Default:** none
- **Lifetime:** hook installed at OnLoad; event while shown
- **Writers:** `OnLoad`, `OnShow`, `OnHide` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:82-93`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:122-149`)
- **Readers:** not found
- **Flags:** none
- **Notes:** none

### WIN-033 cachedCategory, cachedAchievements (filtered list cache)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:102`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:151-177`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:200-205`
- **Clients:** Retail, Classic
- **Shape:** `cachedCategory`: the category the list was built for; `cachedAchievements`: `{ achievement, ... }`, the category's `Achievements` then `MergedAchievements` kept where `addon.Filters.Validate(addon.Filters:GetFilters(), a, category.IgnoreFilters) > 0`, sorted by `addon.Filters:Sort` with each row's index in the unsorted list as the default order (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:151-177`).
- **Default:** nil
- **Lifetime:** rebuilt when the selected category changes or has `HasFlexibleData` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:200-205`); cleared by `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:254-255`) and `ShowNoCategoryText` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:115`)
- **Writers:** `KrowiAF_AchievementsFrameMixin:Update` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:200-205`), `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:252-256`), `ShowNoCategoryText` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:115`)
- **Readers:** `Update` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:205-212`)
- **Flags:** none
- **Notes:** the filters come from `GetFilters()` with no category, i.e. the selected tab's or special category's (`Filters.lua:321-360`).

### WIN-034 updateOnNextShow (and addon.AchievementEarnedUpdateAchievementsFrameOnNextShow)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:121-127`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:268-277`
- **Clients:** Retail, Classic
- **Shape:** `updateOnNextShow`: true?; set by every `ForceUpdate`, cleared when it reached a shown list with a selected tab. `addon.AchievementEarnedUpdateAchievementsFrameOnNextShow` (true?, set at `Data/AchievementCache.lua:269`) is consumed and cleared here.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `ForceUpdate` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:268`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:277`), `OnShow` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:126`), `Data/AchievementCache.lua:269`, `Tests/Earned.lua:487`, `Tests/Earned.lua:611`
- **Readers:** `OnShow` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:124`)
- **Flags:** none
- **Notes:** on show, a Current Zone category always forces a rebuild (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:142-144`).
- **See also:** DATA-011

### WIN-035 highlightedButton
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:187`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:214-226`
- **Clients:** Retail, Classic
- **Shape:** the row under the mouse, or nil.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `SetHighlightedButton` / `ClearHighlightedButton` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:220-226`) from row `OnEnter` / `OnLeave` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:248`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:254`)
- **Readers:** `Update` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:215-217`): re-shows that row's tooltip after a redraw
- **Flags:** none
- **Notes:** none

### WIN-036 KrowiAF_AchievementsFrameLight_Template (light achievement lists)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLight.xml:4-33`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:6-37`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:45-82`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:9`, `Gui/WindowFrames/FilesClassic.xml:9`)
- **Shape:** ScrollBox + ScrollBar + gold Border + EmptyText (NO_COMPLETED_ACHIEVEMENTS, 30 px from the top). Rows: WIN-001 Light, fixed height = the Light row's CollapsedHeight (48). `Update(achievementIds, refresh, autoNumAchievements)` shows the ids (all of them, or as many as fit the height when `autoNumAchievements`), shows EmptyText and hides the border when there are none, and returns the empty space below the rows (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:73-82`). Instances: `KrowiAF_SummaryFrame.AchievementsFrame` (`Gui/WindowFrames/SummaryFrame/SummaryFrame.xml:87-92`) and the calendar side frame (`Gui/AchievementCalendar/SideFrame/SideFrame.xml:19`).
- **Default:** shown
- **Lifetime:** session
- **Writers:** `OnLoad` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:34-37`), `Update` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:73-82`)
- **Readers:** `UpdateAchievements` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:353`), `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:46`
- **Flags:** none
- **Notes:** with `autoNumAchievements` the count is `floor(height / 48)` and ids beyond the list give nil rows (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:59-61`).

### WIN-037 refreshAchievements, alwaysHideBorder (light list file-locals)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:5`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:39-55`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:78`
- **Clients:** Retail, Classic
- **Shape:** `refreshAchievements`: boolean?, the last `Update` call's refresh flag, read when a row is initialised (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:12`); `alwaysHideBorder`: true? once any light list called `AlwaysHideBorder`.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Update` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:78`), `AlwaysHideBorder` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:40-43`) from `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:31`
- **Readers:** the element initializer (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:11-13`), `HideEmptyText` (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:50-55`)
- **Flags:** none
- **Notes:** both are file-locals shared by every light list. `AlwaysHideBorder` hides only the calling list's border (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:40-43`), but the shared flag stops `HideEmptyText` from showing any list's border again (`Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:50-55`): once the calendar side frame called it, the Summary's latest-achievements list loses its border for the session the first time it is empty (`ShowEmptyText`, `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua:45-48`). The refresh flag of whichever list updated last applies to rows the other list initialises while scrolling.

### WIN-038 KrowiAF_AchievementsObjectives (objectives of the selected row)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua:5-8`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.xml:142-149`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:284-327`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:6`, `Gui/WindowFrames/FilesClassic.xml:6`)
- **Shape:** one frame (125x20) made with no parent at window load, moved into the selected row on display: parent = row, TOP under HiddenDescription (0, -8), LEFT to the row's ObjectivesLeftAnchor, RIGHT to the Shield. Shows criteria (text, progress bars, meta achievements) or, for a completed achievement in a chain, the chain as mini icons (`DisplayProgressiveAchievement`). Its height plus the description, reward (+4) and guide block (`addon.Gui.Guide.Content.DisplayUnderObjectives`) make the expanded row height, at least `MinExpandedHeight` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:298-326`).
- **Default:** hidden until a row is selected
- **Lifetime:** session
- **Writers:** `achievementsObjectives:Load` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua:5-8`, from `Gui/Gui.lua:100`), `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:284-327`), row `Update` hides it (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:562-566`), `ClearFullSelection` (`Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua:247`)
- **Readers:** `Plugins/ElvUI.lua:200`, `Plugins/EllesmereUI.lua:812`, `Plugins/GW2_UI/GW2_UI.lua:577-653`
- **Flags:** none
- **Notes:** popouts make their own instance of the template (`Features/PopOut/AchievementPopout.xml:37`).

### WIN-039 Objectives frame state (Id, Mode, IsDisplaying, LastHeight, Completed, FontHeight, RefreshOnNextShow, pools)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:25-139`, `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:286-325`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  objectives = {
    Id: number?,                -- achievement last laid out; nil forces a layout
    Mode: Modes.Criteria|Progressive|NoCriteria,  -- Modes = { Criteria = 1, Progressive = 2, NoCriteria = 3 } (Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:25-31)
    IsDisplaying: true?,        -- re-entrancy guard
    LastHeight: number?,
    Completed: true?, FontHeight: number,         -- copied from the row
    RefreshOnNextShow: true?,
    criteriaTable, progressBarTable, miniTable, metaCriteriaTable: { [index] = frame }   -- per instance (Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:39)
  }
  ```
- **Default:** empty pools at OnLoad (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:37-43`)
- **Lifetime:** session
- **Writers:** `OnLoad` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:37-43`), `OnEvent` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:45-61`), `OnShow` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:63-72`), `Get*` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:97-139`), `DisplayProgressiveAchievement` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:189`), `DisplayCriteria` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:409`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:453`), `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:291-325`)
- **Readers:** `DisplayObjectives` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:286-300`), row `Update` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:564`)
- **Flags:** none
- **Notes:** none

### WIN-040 Objectives CRITERIA_UPDATE
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:40`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:45-72`
- **Clients:** Retail, Classic
- **Shape:** `CRITERIA_UPDATE` registered at OnLoad and never unregistered. Clears `Id`; when the frame is visible in a row, re-displays at once (`DisplayObjectives(true)`), else sets `RefreshOnNextShow`.
- **Default:** none
- **Lifetime:** session
- **Writers:** `OnLoad` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:40`)
- **Readers:** `OnEvent` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:45-61`)
- **Flags:** none
- **Notes:** each instance (main and every popout) listens.

### WIN-041 Criteria templates (KrowiAF_TextCriteria_Template, KrowiAF_MiniAchievement_Template, KrowiAF_MetaCriteria_Template)
- **Category:** UI
- **Location:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.xml:5-140`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:1-23`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:97-139`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:141-454`
- **Clients:** Retail, Classic (progress bars use Blizzard's `AchievementProgressBarTemplate`; Classic aliases `frame.Text = frame.text`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:113-115`)
- **Shape:** TextCriteria 350x15 (Check, Label, Dash); MiniAchievement 42x42 (Icon, Border, Shield, Points); MetaCriteria 155x30 (Icon, Border, Check, Label); progress bars 16 high. Globally named `<objectives name>TextCriteria<i>`, `ProgressBar<i>`, `MiniAchievement<i>`, `Meta<i>`. Mini and meta buttons: hover shows the achievement tooltip, left click selects that achievement (`KrowiAF_SelectAchievementFromID`), right click opens `addon.Slots.AchievementMenu` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:5-23`). Colours: done in a completed achievement black text, done green, not done grey (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:202-220`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:256-271`).
- **Default:** none until needed
- **Lifetime:** session; pooled
- **Writers:** `GetTextCriteria`, `GetProgressBar`, `GetMiniAchievement`, `GetMeta` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:97-139`, public for skinning), `AddMeta`, `AddProgressBar`, `AddTextCriteria` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:192-294`)
- **Readers:** `DisplayCriteria` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:402-454`), `DisplayProgressiveAchievement` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:142-190`), `Plugins/ElvUI.lua:208-211`, `Plugins/EllesmereUI.lua:402`, `Plugins/GW2_UI/GW2_UI.lua:632-640`
- **Flags:** none
- **Notes:** `frame.Name = frame.Label` for Blizzard's localiser (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:102`, "Fixes #56").

### WIN-042 Objectives layout constants and file-locals
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:33-36`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:141`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:223`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:296-400`
- **Clients:** Retail, Classic
- **Shape:** `metaRowHeight = 28` (Retail's value on every client; Mists' own global is 14, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:34-36`), `rowOffset = 8`, `columnOffset = 4` (chain icons), `progressBarOffset = 10`, `defaultMetaWidth` (width of meta button 1, set at each OnLoad, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:42`), `achievements` (scratch list of the chain, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:141`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:147-156`). Text criteria columns (`SetTextPoints`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:310-359`): as many columns as the widest criterion allows; with `achievements.objectives.forceTwoColumns` and at least `achievements.objectives.forceTwoColumnsThreshold` criteria, one column becomes two, and `achievements.objectives.criteriaBehaviour` decides long texts: Truncate (half width), Flexible (a long one takes two cells), Overflow (nothing). Meta criteria columns: at least 2, fewer while a label is truncated (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:361-400`).
- **Default:** as listed; settings defaults `Settings/Declarations.lua:16-18`
- **Lifetime:** static (`defaultMetaWidth` and `achievements` session file-locals)
- **Writers:** `OnLoad` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:42`), `DisplayProgressiveAchievement` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:147-156`)
- **Readers:** `SetMetaPoints` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:377-400`), `DisplayProgressiveAchievement` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:158-188`), `AddProgressBar` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:224-242`)
- **Flags:** none
- **Notes:** `defaultMetaWidth` and `achievements` are shared by every objectives instance (main and popouts).

### WIN-043 KrowiAF_CategoriesFrame (categories tree)
- **Category:** UI
- **Location:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua:5-12`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.xml:5-28`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:5-44`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:67-80`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:105-111`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:11`, `Gui/WindowFrames/FilesClassic.xml:11`)
- **Shape:** TOPLEFT to Blizzard's `AchievementFrameCategories`, BOTTOM (0, 20), RIGHT to `AchievementFrameCategories` RIGHT + `window.categoriesFrameWidthOffset`; `AchievementFrameCategoriesBG` width = this frame's width - 4 while shown, 195 when hidden. While shown, Blizzard's `AchievementFrameCategories` is hidden and `AchievementFrameWaterMark` shows the tab's watermark. ScrollBox rows: WIN-047, indent `2 + (Level - 1) * categories.indentation` px; scroll speed `categories.mouseWheelPanScalar` (live: `Options/Layout.lua:444`).
- **Default:** hidden; width offset 50 (`Settings/Declarations.lua:102`)
- **Lifetime:** session; scroll position not persisted (see WIN-024 CategoryScrollPercentage)
- **Writers:** `categoriesFrame:Load` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua:5-12`, from `Gui/Gui.lua:101`), `SetRightPoint` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:33-36`, also from `Gui/Gui.lua:141`), `OnShow` / `OnHide` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:67-80`)
- **Readers:** `Api/API.lua:73-84`, `Plugins/GW2_UI/GW2_UI.lua:848-849`
- **Flags:** none
- **Notes:** resizes and hides Blizzard frames from addon code.

### WIN-044 Categories ACHIEVEMENT_EARNED
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:46-55`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:68`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:77`
- **Clients:** Retail, Classic
- **Shape:** registered while the tree shows; redraws the tree 1 s later (`addon.Util.DelayFunction("KrowiAF_CategoriesFrame_OnEvent", 1, ...)`), which recounts what `addon.MarkEarnedInWindow` marked.
- **Default:** none
- **Lifetime:** while shown
- **Writers:** `OnShow`, `OnHide`
- **Readers:** `OnEvent`, `OnAchievementEarned` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:46-55`)
- **Flags:** none
- **Notes:** none

### WIN-045 Category tree expansion (category.NotHidden, category.NotCollapsed)
- **Category:** UI
- **Location:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:143-227`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:241-267`
- **Clients:** Retail, Classic
- **Shape:** fields on the shared category objects (owned by `Objects/Category.lua`): `NotHidden` (shown in the tree; top levels true, children start with their tab's name or nil: `Objects/Category.lua:14`, `Objects/Category.lua:37`, `Objects/Category.lua:46`, `Objects/Category.lua:240`) and `NotCollapsed` (expanded, shows "- " instead of "+ "). Behaviour: clicking a category expands it as an accordion: siblings collapse, its children show, everything deeper hides (`ExpandCategory`, `OpenCloseCategory`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:143-169`); clicking the selected, expanded category collapses it (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:253-255`); selecting from elsewhere expands exactly the path to the category (`ExpandToCategory`, `ExpandPath`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:171-183`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:205-227`).
- **Default:** only top-level categories shown, none expanded
- **Lifetime:** session; not persisted
- **Writers:** `OpenCloseCategory`, `ExpandCategory`, `ExpandPath`, `HideCategory`, `CollapseCategory`, `ExpandToCategory` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:143-227`)
- **Readers:** `GetDisplayCategories` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:83`), `SetLabel` (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:46`), `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:42`, `Plugins/GW2_UI/GW2_UI.lua:191`, `Tests/Earned.lua:281`
- **Flags:** none
- **Notes:** `ExpandToCategory` also selects the (merged) category in the tab (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:226`). A category can be shown without NotHidden when `AlwaysVisible` or `HasFlexibleData` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:83`).

### WIN-046 Displayed categories and their counts (KrowiAF_CategoriesFrameMixin:Update)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:82-141`
- **Clients:** Retail, Classic
- **Shape:** a list rebuilt at every update: each visible category (NotHidden, AlwaysVisible or HasFlexibleData) whose achievement count is above 0 or AlwaysVisible, in tree order. Counts (`NumOfAch` etc. on the category) are refreshed for top-level categories when missing, when `getAchNums` is passed, when the tab's filters wait for a recount (`addon.Filters.TakeRecount`) or when the category is `CountsDirty`, which is then cleared (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:84-91`).
- **Default:** empty
- **Lifetime:** rebuilt on every `Update` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:113-141`)
- **Writers:** `KrowiAF_CategoriesFrameMixin:Update` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:113-141`); `category.CountsDirty = nil` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:91`)
- **Readers:** the ScrollBox data provider (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:140`)
- **Flags:** none
- **Notes:** every update also calls `addon.Data.GetCurrentZoneAchievements()` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:131`). With no categories (not loaded or failed) the tree is emptied (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:126-129`).

### WIN-047 KrowiAF_CategoryButton_Template (category rows)
- **Category:** UI
- **Location:** `Gui/WindowFrames/CategoryButton/CategoryButton.xml:4-69`, `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:1-86`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:10`, `Gui/WindowFrames/FilesClassic.xml:10`)
- **Shape:** 158x24 button, three-part background and highlight, Label. Top-level rows GameFontNormal on a white background, deeper rows GameFontHighlight on grey (0.6) (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:27-40`); "+ " / "- " before the name when it has children and `ShowCollapseIcon` or is the summary (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:42-53`); highlight locked on the tab's selected category (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:81-85`). Fields: `Category`, `Text`, `NumOfAch`, `NumOfCompAch`, `NumOfNotObtAch`, `NumOfFutureAch`, `showTooltipFunc` (`addon.Gui.ShowStatusBarTooltip`, none for the summary). Hover: progress tooltip plus `category.Tooltip`, plus the category id when debugging is on (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:5-17`); click selects the category (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:23-25`).
- **Default:** none
- **Lifetime:** session; recycled by the scroll view
- **Writers:** `SetCategory` (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:65-86`)
- **Readers:** `OnEnter` (`Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua:5-17`), `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:7`
- **Flags:** none
- **Notes:** none

### WIN-048 KrowiAF_AchievementFrameFilterButton
- **Category:** UI
- **Location:** `Gui/WindowFrames/FilterButton/FilterButton.lua:5-25`, `Gui/WindowFrames/FilterButton/FilterButtonModern.xml:7-23`, `Gui/WindowFrames/FilterButton/FilterButtonClassic.xml:7-25`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:8-66`
- **Clients:** Retail: `DropdownButton` from `KrowiAF_AchievementFrameFilterButton_Modern_Template` (WowStyle1FilterDropdownTemplate, 112x18; `Gui/WindowFrames/FilesModern.xml:4`); Classic: `DropDownToggleButton` from `KrowiAF_AchievementFrameFilterButton_Template` (UIMenuButtonStretchTemplate, 116x22, text FILTER, arrow icon; `Gui/WindowFrames/FilesClassic.xml:4`)
- **Shape:** Retail: RIGHT of `AchievementFrame.HeaderDetails` (-8, 0) when it exists, else BOTTOMLEFT of the Header (118, 28); Classic: BOTTOMLEFT of the Header (116, 26), menu opened at offset (96, 15) with a click sound. Frame level = parent + 7. On show it shows `Header.LeftDDLInset` (Classic); on hide it hides it on Cata, or when Blizzard's filter dropdown is hidden (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:52-65`).
- **Default:** hidden (`Gui/WindowFrames/FilterButton/FilterButtonModern.xml:7`, `Gui/WindowFrames/FilterButton/FilterButtonClassic.xml:7`)
- **Lifetime:** session (window load)
- **Writers:** `filterButton:Load` (`Gui/WindowFrames/FilterButton/FilterButton.lua:21-25`, from `Gui/Gui.lua:104`)
- **Readers:** `Gui/Gui.lua:124`, `Gui/BlizzardOverrides.lua:230`, `Options/Window/Help/ShowMe.lua:215`, `Gui/WindowFrames/Search/Search.lua:13`, `Plugins/ElvUI.lua:330-340`, `Plugins/EllesmereUI.lua:569-572`, `Plugins/GW2_UI/GW2_UI.lua:801-816`
- **Flags:** none
- **Notes:** loading the button first runs `addon.Filters:ResetFilters()` (`Gui/WindowFrames/FilterButton/FilterButton.lua:22`; see WIN-M01).

### WIN-049 Filter menu (menuBuilder "KAF_FILTERS" and its structure)
- **Category:** UI
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:16-39`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:157-256`
- **Clients:** Retail (Blizzard menu through `SetupMenuForModern`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:37-39`), Classic (Krowi_Menu drop-down, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:48`)
- **Shape:** `self.menuBuilder` (Krowi_Menu builder, uniqueTag "KAF_FILTERS", callbacks GetCheckBoxStateText / OnCheckboxSelect / OnRadioSelect, translations `addon.Util.L`). Menu, top to bottom (`CreateMenu`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:216-256`):
  ```
  Categories (title)
    Merge Small Categories                               -> filters.MergeSmallCategories (WIN-051)
  Achievements (title)
    <achievement filters on the root filters>            (CreateAchievementFilters, Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:157-206; WIN-052..WIN-068)
    Earned By >  Account | <Character> / Account | Character only   (WIN-069)
  Tabs (title)
    <tab text> >  <achievement filters on filters.Tabs[t]>  one per addon.TabsOrder
  Special Categories (title)
    Current Zone >, Selected Zone >, Tracking Achievements >  <achievement filters on filters.CurrentZone | SelectedZone | TrackingAchievements>
  Options                                                -> addon.Options.Open(); prefixed |T132049:0|t when addon.Options.Window.AnyNew()
  Show placeholders                                      only with advanced.placeholdersFilter (WIN-070)
  ```
  The achievement filters block: Completed, Not Completed, Past/Current/Future Obtainable, Has Reward >, Version >, Faction >, Realm First!, <category 81 title> (Feats of Strength), <category 95 title> (PvP), Collapse Chain, Tracking (only with `categories.trackingAchievements.doLoad`), Excluded, Always Show Completed, divider, Sort By >.
- **Default:** none
- **Lifetime:** built each time the menu opens
- **Writers:** `OnLoad` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:8-40`)
- **Readers:** `OnMouseDown` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:42-50`), `OpenOptions` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:209-214`)
- **Flags:** none
- **Notes:** on the root filters, a checkbox's text gets " (*)" when the tabs disagree on it (`CheckBoxStateIsIndeterminate`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:98-112`), and "Sort By" when the tabs' sort criteria differ (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:189-192`). Editing a checkbox of the root filters (`SetSelected`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:69-86`) writes the same value into every tab's filters (`filters.Tabs[t]` via `addon.Tabs[t].Filters`) and marks them for a recount; it does not touch CurrentZone, SelectedZone or TrackingAchievements.

### WIN-050 Filter redraw debounce (KAF_FilterRefresh)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:88-94`
- **Clients:** Retail, Classic
- **Shape:** `addon.Util.DelayFunction("KAF_FilterRefresh", 0.05, ...)`: after a checkbox change, the categories tree (`Update(true)`), the list (`ForceUpdate`) and the Summary (`Update`) redraw once.
- **Default:** none
- **Lifetime:** a 0.05 s timer per change, restarted by the next
- **Writers:** `UpdateAchievementFrame` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:88-94`) from `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:116`), `OnRadioSelect` for Earned By (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:129`), `SetFactionFilters` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:141`), `rewardTypes.SetRewardsFilters` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:72`), `OnMinorSelect` / `OnMajorSelect` / `OnAllVersionsSelect` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:102`, `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:110`, `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:169`)
- **Readers:** not found
- **Flags:** none
- **Notes:** a Sort By radio redraws only the list, at once (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:132`).

### WIN-051 Filter: Merge Small Categories
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:219`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `filters.MergeSmallCategories: boolean`, root of the filter object only.
- **Default:** true (`Filters.lua:44`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:117`), `KrowiAF_SelectAchievement` (`Api/API.lua:36`); other readers outside this slice not listed
- **Flags:** none
- **Notes:** called with no checkTabs, so it is not copied to tabs (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:71-73`).
- **See also:** ROOT-090

### WIN-052 Filter: Completed
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:159`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Completion.Completed: boolean` in each filter scope:
  ```
  filters                       -- root ("all tabs"), copied into every Tabs[t] on change
  filters.Tabs[tabName]         -- one per tab
  filters.CurrentZone, filters.SelectedZone, filters.TrackingAchievements
  ```
- **Default:** true in every scope (`Filters.lua:7-11`, `Filters.lua:60-82`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` / `SetSelected` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:69-86`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 1 (`Filters.lua:174`)
- **Flags:** none
- **Notes:** the same five scopes apply to WIN-053 to WIN-068.
- **See also:** ROOT-069

### WIN-053 Filter: Not Completed
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:160`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Completion.NotCompleted: boolean`, all five scopes (WIN-052).
- **Default:** true (`Filters.lua:9`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 2 (`Filters.lua:176`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-070

### WIN-054 Filter: Past Obtainable
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:161`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Obtainability.PastObtainable: boolean`, all five scopes.
- **Default:** true (`Filters.lua:13`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 4 (`Filters.lua:186-192`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-072

### WIN-055 Filter: Current Obtainable
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:162`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Obtainability.CurrentObtainable: boolean`, all five scopes.
- **Default:** true (`Filters.lua:14`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 3 (`Filters.lua:178-184`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-073

### WIN-056 Filter: Future Obtainable
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:163`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Obtainability.FutureObtainable: boolean`, all five scopes.
- **Default:** true (`Filters.lua:15`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 5 (`Filters.lua:194-200`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-074

### WIN-057 Filter: Has Reward (Yes / No)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:41-44`, `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:75-94`
- **Clients:** Retail, Classic
- **Shape:** two checkboxes at the top of the "Has Reward" submenu; `HasReward = { Yes: boolean, No: boolean }`, all five scopes. "Select All" / "Deselect All" at the bottom of the submenu set Yes, No and every RewardType (`rewardTypes.SetRewardsFilters`, `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:66-73`).
- **Default:** `{ Yes = true, No = true }` (`Filters.lua:22-25`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`), `rewardTypes.SetRewardsFilters` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:66-73`)
- **Readers:** `addon.Filters.Validate` rules 6-7 (`Filters.lua:202-224`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-078, ROOT-079

### WIN-058 Filter: reward types (RewardType[n])
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:16-64`, `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:75-94`
- **Clients:** Retail, Classic
- **Shape:** checkboxes in "Has Reward", one per `KrowiAF.Enum.RewardType` number: `RewardType = { [rewardType: number] = boolean }`, all five scopes. Order: Yes, No, divider, every reward type except the special cases sorted by label (label = `addon.L[<enum name>]`, or the enum name when untranslated), Other, divider, RemixBronze, RemixInfiniteKnowledge, TaleboundSilver (label = the game's currency name, read at each build), divider, NotCategorized, divider, Select All / Deselect All.
- **Default:** true for every reward type (`Filters.lua:54-58`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`), `rewardTypes.SetRewardsFilters` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:69-71`)
- **Readers:** `addon.Filters.Validate` rule 6 (`Filters.lua:211-221`)
- **Flags:** none
- **Notes:** an achievement with a reward but no reward type passes only when `RewardType[NotCategorized]` is on (`Filters.lua:221`).
- **See also:** ROOT-080

### WIN-059 Filter: Version (BuildVersion[id])
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:71-202`
- **Clients:** Retail, Classic (each client's own patch list)
- **Shape:** "Version" submenu; `BuildVersion = { [buildVersionId: number] = boolean }`, all five scopes. With more than one major version: one checkbox per major ("<major>.x.x"), each with minor groups ("<major>.<minor>.x") of patch checkboxes ("<major>.<minor>.<patch>"); with one major the minors are listed directly; a minor with one patch is a single patch checkbox. A group checkbox is checked when all its patches are; clicking it sets all its patches to the opposite of that. Only patches some achievement was added in (`BuildVersion.InUse`) are listed. Select All / Deselect All at the bottom.
- **Default:** true for every registered patch (`Filters.lua:86`, `Api/BuildVersionDataApi.lua:23-29`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`), `OnPatchSelect` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:93-97`), `OnAllVersionsSelect` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:156-170`)
- **Readers:** `IsPatchChecked` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:71-73`), `addon.Filters.Validate` rule 18 (`Filters.lua:281-286`)
- **Flags:** none
- **Notes:** "Select All" acts only on the listed (in use) patches (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:162-168`).
- **See also:** ROOT-089

### WIN-060 Filter: Faction (Neutral / Alliance / Horde)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:137-142`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:169-175`
- **Clients:** Retail, Classic
- **Shape:** "Faction" submenu with three checkboxes and Select All / Deselect All; `Faction = { Neutral: boolean, Alliance: boolean, Horde: boolean }`, all five scopes.
- **Default:** `{ Neutral = true, Alliance = false, Horde = false }` (`Filters.lua:17-21`); with `filtering.resetFactionFilters` (default true, `Settings/Declarations.lua:46`) every scope is reset to Neutral on and the player's own faction on at each window load (WIN-M01)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`), `SetFactionFilters` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:137-142`), `Filters:ResetFilters` (`Filters.lua:99-110`)
- **Readers:** `addon.Filters.Validate` rules 8-10 (`Filters.lua:226-245`)
- **Flags:** none
- **Notes:** a category's `IgnoreFilters.FactionFilter` skips these rules (`Filters.lua:227`).
- **See also:** ROOT-075, ROOT-076, ROOT-077

### WIN-061 Filter: Realm First!
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:177`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Special.RealmFirst: boolean`, all five scopes.
- **Default:** false (`Filters.lua:28`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 14 (`Filters.lua:273`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-081

### WIN-062 Filter: Feats of Strength
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:178`
- **Clients:** Retail, Classic
- **Shape:** checkbox labelled with the game's category 81 title; `Special.FeatsOfStrength: boolean`, all five scopes.
- **Default:** true (`Filters.lua:29`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 15 (`Filters.lua:275`)
- **Flags:** none
- **Notes:** rule 15 treats any 0-point achievement that is not Realm First or tracking as a Feat of Strength.
- **See also:** ROOT-082

### WIN-063 Filter: PvP
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:179`
- **Clients:** Retail, Classic
- **Shape:** checkbox labelled with the game's category 95 title; `Special.PvP: boolean`, all five scopes.
- **Default:** true (`Filters.lua:30`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 17 (`Filters.lua:279`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-083

### WIN-064 Filter: Collapse Chain
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:180`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `CollapseSeries: boolean`, all five scopes. On: of a chain only the next achievement to earn shows.
- **Default:** true (`Filters.lua:32`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 11 (`Filters.lua:247-262`), `filters.GetHighestAchievementWhenCollapseSeries` (`Filters.lua:362-382`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-084

### WIN-065 Filter: Tracking
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:181-183`
- **Clients:** Retail, Classic
- **Shape:** checkbox, only when `categories.trackingAchievements.doLoad` is on; `Tracking: boolean` (show the tracking achievements), all five scopes.
- **Default:** false; true in `TrackingAchievements` (`Filters.lua:34`, `Filters.lua:72`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 16 (`Filters.lua:277`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-086

### WIN-066 Filter: Excluded
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:184`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Excluded: boolean` (show excluded achievements), all five scopes.
- **Default:** false (`Filters.lua:33`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 12 (`Filters.lua:264`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-085

### WIN-067 Filter: Always Show Completed
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:185`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `Completion.AlwaysShowCompleted: boolean`, all five scopes. On: an earned achievement shows whatever the other filters say.
- **Default:** false (`Filters.lua:10`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` (`Filters.lua:304-306`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-071

### WIN-068 Filter: Sort By (Criteria, Reverse Sort)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:189-201`
- **Clients:** Retail, Classic
- **Shape:** "Sort By" submenu: radios writing `SortBy.Criteria` = 'Default' | 'Name' | 'Completion' | 'ID' | 'Points', and a checkbox `SortBy.ReverseSort: boolean`; all five scopes.
- **Default:** `{ Criteria = addon.L["Default"], ReverseSort = false }` (`Filters.lua:35-38`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnRadioSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:123-133`), `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `filters:Sort` (`Filters.lua:473-502`), `SortByValueIsIndeterminate` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:144-155`)
- **Flags:** none
- **Notes:** the default is the translated text of "Default" while the radio writes the English string 'Default' (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194`). Outside English clients no radio shows as picked until the player picks one; the list still sorts in default order because `filters:Sort` treats any unknown value as Default (`Filters.lua:487`). A radio pick from the root writes every tab's Criteria without marking the tabs for a recount (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:82-84` needs refresh, which a radio does not pass); a pick in the submenu of a tab other than the selected one marks that tab's table (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:74-76`).
- **See also:** ROOT-087, ROOT-088

### WIN-069 Filter: Earned By
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:120-133`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:225-229`
- **Clients:** Retail, Classic
- **Shape:** "Earned By" submenu, three radios; `filters.EarnedBy` = 'Account' | 'CharacterAccount' | 'CharacterOnly', root only. Labels: `L["Account"]`, "<game category 92 name> / <Account>", `L["Character only"]` (`Filters.lua:152-154`).
- **Default:** 'Account' (`Filters.lua:45`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnRadioSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:123-133`)
- **Readers:** `SetCompletionState` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:449`), `trackingSlots` `GetEarnedByFilter` (`Gui/WindowFrames/AchievementButton/TrackingSlots.lua:24`), `filters.IsEarned` (`Filters.lua:161-166`)
- **Flags:** none
- **Notes:** a change marks every tab for a recount and redraws tree, list and Summary (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:125-130`).
- **See also:** ROOT-091

### WIN-070 Filter: Show placeholders
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:252-255`
- **Clients:** Retail, Classic
- **Shape:** checkbox, only with `advanced.placeholdersFilter` on; `filters.ShowPlaceholders: boolean`, root only.
- **Default:** false (`Filters.lua:46`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `filters`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:114-117`)
- **Readers:** `addon.Filters.Validate` rule 13 (`Filters.lua:266-271`), `GetSearchResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:230`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-092

### WIN-071 rewardTypeSpecialCases
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:6-12`
- **Clients:** Retail, Classic
- **Shape:** `{ [RewardType.Other | RemixBronze | RemixInfiniteKnowledge | TaleboundSilver | NotCategorized] = true }`: reward types left out of the sorted list and placed at fixed positions.
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `BuildRewardTypeMenuItems` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:20`)
- **Flags:** none
- **Notes:** none

### WIN-072 cachedRewardItems
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:14`, `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:36-64`
- **Clients:** Retail, Classic
- **Shape:** `{ { label: string|function, keys: { "HasReward"|"RewardType", key } } | { divider = true } | { selectAll = true }, ... }`
- **Default:** nil; built at the first menu open
- **Lifetime:** session (built once)
- **Writers:** `rewardTypes.BuildRewardItems` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:36-64`)
- **Readers:** `rewardTypes.CreateRewardMenu` (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:78-91`)
- **Flags:** none
- **Notes:** the TaleboundSilver label is a function, called at each menu build (`Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:55`, `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua:88`).

### WIN-073 versionNodes (Version submenu tree)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:5-69`
- **Clients:** Retail, Classic
- **Shape:**
  ```
  versionNodes = {
    majors = { { label = "%s.x.x", minors = { { label = "%s.%s.x", patches = { { id: number, label = "%s.%s.%s" } } } } } },
    hasMultipleMajors: boolean,
    complete: boolean       -- built after the achievement cache finished
  }
  ```
  Label formats `majorLabelFormat`, `minorLabelFormat`, `patchLabelFormat` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:6-8`).
- **Default:** nil
- **Lifetime:** rebuilt at each menu open until `addon.LoadState.IsCacheBuilt()` was true at a build (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:62-69`)
- **Writers:** `BuildNodes` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:18-60`), `GetNodes` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:62-69`)
- **Readers:** `buildVersions.CreateBuildVersionFilter` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:180-202`), `OnAllVersionsSelect` (`Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua:156-170`)
- **Flags:** none
- **Notes:** reads `addon.Data.BuildVersionsGrouped` and `addon.Data.BuildVersions[id].InUse` (other slice).

### WIN-074 KrowiAF_SearchBoxFrame (search box)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/Search.lua:5-23`, `Gui/WindowFrames/Search/BoxFrame/BoxFrame.xml:5-17`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:45-84`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:334-340`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:3`, `Gui/WindowFrames/FilesClassic.xml:3`)
- **Shape:** an EditBox (SearchBoxTemplate, magnifying-glass icon hidden), max 40 letters, frame level parent + 7, children OptionsMenuButton (WIN-079), PreviewContainer (WIN-085) and, parented to AchievementFrame, ResultsFrame (WIN-090). Placement: Classic 107x30 at the Header's RightDDLInset TOPLEFT (12, 2); with `AchievementFrame.HeaderDetails` 200x30 left of the filter button (-7, 0); otherwise over Blizzard's `AchievementFrame.SearchBox` (both corners). While shown it hides Blizzard's search box and HeaderDetails' Back button (Retail) or shows the RightDDLInset (Classic); on hide it restores them. The text (the query) is not persisted: it is cleared when the box hides while AchievementFrame is closed (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:78-80`), on right click when `searchBox.clearOnRightClick` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:334-340`), and by the window's reset view (`Gui/Gui.lua:184-186`).
- **Default:** hidden, empty
- **Lifetime:** session
- **Writers:** `search:Load` (`Gui/WindowFrames/Search/Search.lua:5-23`, from `Gui/Gui.lua:106`), `OnLoad` / `OnShow` / `OnHide` / `OnMouseDown` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:45-84`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:334-340`)
- **Readers:** `Gui/Gui.lua:124`, `Gui/Gui.lua:184-186`, `Gui/BlizzardOverrides.lua:207`, `Gui/BlizzardOverrides.lua:226`, `Options/Layout.lua:442`, `Options/Window/Help/ShowMe.lua:231-233`, `Features/EventReminders/Timeline/Button.lua:61`, `Plugins/ElvUI.lua:345-418`, `Plugins/EllesmereUI.lua:577-816`, `Plugins/GW2_UI/GW2_UI.lua:803-878`, `Tests/Pictures.lua:379`, `Tests/Pictures.lua:495-501`, `Tests/Pictures.lua:892-894`
- **Flags:** none
- **Notes:** Enter clicks the highlighted preview row or "show all" row, only when the text has `searchBox.minimumCharactersToSearch` letters or starts with "#" (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:86-102`).

### WIN-075 Search results and rules (KrowiAF_SearchBoxFrame.Results)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:104-248`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:291-314`
- **Clients:** Retail, Classic
- **Shape:** `{ achievement, ... }` for the current text. Rules (`GetSearchResults`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:223-245`), case-insensitive:
  ```
  "#<digits>"  achievement ids containing the digits; DoesNotExist placeholders only with
               advanced.placeholdersFilter and filters.ShowPlaceholders; unsorted (Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:147-160)
  "@<text>"    criteria text only (WIN-076); sorted by name (Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:234-235)
  other        ids (SearchIds), names (SearchNames), descriptions (SearchDescriptions), reward texts (SearchRewards),
               then criteria when SearchCriteria; each achievement once; sorted by the game's name, equal names by id
  always       excluded achievements dropped when searchBox.excludeExcluded; tracking achievements dropped when
               categories.trackingAchievements.doLoad is off; with searchBox.onlySearchFiltered (id/name/description/reward
               matches only) the achievement must pass its tab's filters (merged category when MergeSmallCategories)
  ```
- **Default:** nil
- **Lifetime:** rebuilt on every text change with at least `searchBox.minimumCharactersToSearch` letters (default 3) or a leading "#" (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:291-300`), and on focus when the search toggles changed (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:302-314`)
- **Writers:** `OnTextChanged` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:295`), `Focus` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:308`)
- **Readers:** `ShowSearchPreviewResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:250-289`), `OnKeyDown` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:325-332`), `KrowiAF_SearchPreviewContainerShowFullSearchResultsButtonMixin:OnClick` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:30`); `GetSearchResults` is exported as `KrowiAF_SearchBoxFrameMixin.GetResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:248`) for `Tests/Filters.lua:302`
- **Flags:** none
- **Notes:** `Focus` checks the minimum length without the "#" exception that `OnEnterPressed` and `OnTextChanged` have (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:306` vs `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:87`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:294`). `OnKeyDown` reads `#self.Results`, which is nil before the first search (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:328-330`). `SearchAchievementIds` and the criteria cache build do not skip a nil achievement, which `SearchAchievements` does (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:139-142` vs `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:150-151`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:202-203`). The "only search filtered" check does not apply to "#" or criteria matches (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:115-127` is inside `SearchAchievement` only).

### WIN-076 criteriaCache
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:195-221`
- **Clients:** Retail, Classic
- **Shape:** `{ { Achievement = achievement, CriteriaString = string }, ... }`, one entry per criterion of every achievement (`addon.GetAchievementCriteriaInfo`, "" when a custom criterion has no text).
- **Default:** nil; built at the first criteria search
- **Lifetime:** session; built once, never rebuilt
- **Writers:** `SearchCriteria` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:198-209`)
- **Readers:** `SearchCriteria` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:212-219`)
- **Flags:** none
- **Notes:** the cache is never rebuilt during the session, whatever changes in the criteria texts the game returns.

### WIN-077 achievement.Name (search name cache)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:129`
- **Clients:** Retail, Classic
- **Shape:** string; the game's achievement name written onto the shared achievement object when a name/id/description/reward search matched it.
- **Default:** nil
- **Lifetime:** session; never cleared
- **Writers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:129`)
- **Readers:** `SortByName` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:176-192`)
- **Flags:** DUPLICATE (of `GetAchievementInfo(id)` name, asked again at `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:181`)
- **Notes:** achievement objects are owned by another slice.

### WIN-078 addon.SearchOptions.Changed
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:14`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:307`
- **Clients:** Retail, Classic
- **Shape:** true?; "the search toggles changed, search again on focus".
- **Default:** nil (`SearchOptions.lua:3` makes the table without it)
- **Lifetime:** session; once true it stays true
- **Writers:** the search menu's `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:14`), `Filters:RefreshFilters` (`Filters.lua:140`)
- **Readers:** `Focus` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:307`)
- **Flags:** none
- **Notes:** never reset, so after the first toggle every focus re-runs the search.
- **See also:** ROOT-105

### WIN-079 KrowiAF_SearchOptionsMenuButton (search options menu)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButton.xml:4-20`, `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:1-43`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:5-10`
- **Clients:** Retail (Blizzard menu), Classic (Krowi_Menu, with a click sound: `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:35-37`)
- **Shape:** an 18x22 DropDownToggleButton with the `common-search-magnifyingglass` atlas, at the search box's LEFT (-6, 0), frame level box + 7. Its menu (file-local `menuBuilder`, uniqueTag "KAF_SEARCH_OPTIONS"): title "Search options", then the five toggles WIN-080 to WIN-084. A toggle sets `addon.SearchOptions.Changed` and on Classic re-focuses the search box (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButton.xml:12-18`).
- **Default:** hidden; shown with the search box (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:65`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:83`)
- **Lifetime:** session
- **Writers:** `LoadOptionsMenuButton` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:5-10`), `OnLoad` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:7-21`)
- **Readers:** `OnMouseDown` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:34-43`), `Plugins/ElvUI.lua:345-355`, `Plugins/EllesmereUI.lua:581`, `Plugins/GW2_UI/GW2_UI.lua:827-843`
- **Flags:** none
- **Notes:** the module-level `menuBuilder` is replaced if a second button were ever made (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:5`, `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:8`).

### WIN-080 Search option: Search Ids (#)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:27`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `search.SearchIds: boolean` (object `search`, filter profile system, `SearchOptions.lua:17`).
- **Default:** false (`SearchOptions.lua:8`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `search`)
- **Writers:** the menu's `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-18`)
- **Readers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:109`)
- **Flags:** none
- **Notes:** "#" queries search ids whatever this says (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:232-233`).
- **See also:** ROOT-100

### WIN-081 Search option: Search Names
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:28`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `search.SearchNames: boolean`.
- **Default:** true (`SearchOptions.lua:9`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `search`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-18`)
- **Readers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:110`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-101

### WIN-082 Search option: Search Descriptions
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:29`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `search.SearchDescriptions: boolean`.
- **Default:** true (`SearchOptions.lua:10`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `search`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-18`)
- **Readers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:111`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-102

### WIN-083 Search option: Search Criteria (@)
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:30`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `search.SearchCriteria: boolean`.
- **Default:** false (`SearchOptions.lua:11`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `search`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-18`)
- **Readers:** `GetSearchResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:238-240`)
- **Flags:** none
- **Notes:** "@" queries search criteria whatever this says (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:234-235`).
- **See also:** ROOT-103

### WIN-084 Search option: Search Rewards
- **Category:** SETTING
- **Location:** `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:31`
- **Clients:** Retail, Classic
- **Shape:** checkbox; `search.SearchRewards: boolean`.
- **Default:** false (`SearchOptions.lua:12`)
- **Lifetime:** saved (`KrowiAF_Settings`, filter profile, `search`)
- **Writers:** `OnCheckboxSelect` (`Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua:12-18`)
- **Readers:** `SearchAchievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:112`)
- **Flags:** none
- **Notes:** none
- **See also:** ROOT-104

### WIN-085 KrowiAF_SearchPreviewContainer (search preview)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/PreviewContainer/PreviewContainer.xml:4-89`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:48-57`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:12-36`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:250-289`
- **Clients:** Retail, Classic
- **Shape:** a frame under the search box (TOPLEFT to its BOTTOMLEFT, -4, 3) with a border; `Buttons`: `searchBox.numberOfSearchPreviews` preview rows (WIN-086), stacked, named `KrowiAF_SearchPreview<i>`, made once at load; `ShowFullSearchResultsButton` (WIN-088) under the last shown row. Shows the first `min(#Buttons, numberOfSearchPreviews)` results with icon and name; when there are more results than rows, the "show all" row reads `ENCOUNTER_JOURNAL_SHOW_SEARCH_RESULTS` with the count. Each new result set highlights row 1. The box's `HasStickyFocus` keeps focus while the mouse is over the container (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:33-35`).
- **Default:** hidden
- **Lifetime:** session; hidden on focus loss, on a pick, and with the box
- **Writers:** `LoadPreviewContainer` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:12-36`), `ShowSearchPreviewResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:250-289`), `OnShow` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:50-53`)
- **Readers:** `GetNumButtons` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:55-57`), `Plugins/ElvUI.lua:384-391`, `Plugins/EllesmereUI.lua:612`, `Plugins/GW2_UI/GW2_UI.lua:860-869`, `Tests/Pictures.lua:498-501`
- **Flags:** none
- **Notes:** the rows are made once with the setting's value at load (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:19`), so a higher value needs a reload (the option says so, `Options/Layout.lua:777`) while a lower one applies at once through `GetNumButtons`. The option's maximum follows the window height (`Options/Options.lua:101-103`). A hidden row clears `AchievementID`, not `Achievement` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:270`), so a hidden row keeps its last achievement.

### WIN-086 KrowiAF_SearchPreviewButton_Template (preview rows)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/PreviewButton/PreviewButton.xml:4-49`, `Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:1-32`
- **Clients:** Retail, Classic
- **Shape:** 206x27 row: SelectedTexture (search-highlight), icon frame and Icon, Name (GameFontNormalSmall, gold). Fields `Achievement` (the result), `IsSelected`. Hover highlights it; click selects the achievement in the main list (`KrowiAF_SelectAchievement`), hides the preview and clears the box's focus.
- **Default:** none
- **Lifetime:** session
- **Writers:** `ShowSearchPreviewResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:262-267`), `Highlight` (`Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:19-32`)
- **Readers:** `OnClick` (`Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:11-17`), `OnEnterPressed` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:95-100`), `Plugins/ElvUI.lua:388`, `Plugins/GW2_UI/GW2_UI.lua:865`
- **Flags:** none
- **Notes:** frame level parent + 10 on show (`Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:3-5`).

### WIN-087 Preview keyboard selection (IsSelected)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:19-32`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:59-107`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:325-332`
- **Clients:** Retail, Classic
- **Shape:** `IsSelected: true?` on exactly one of the preview rows or the "show all" row. Up and Down move it and wrap around through the "show all" row when it shows.
- **Default:** row 1 after each new result set (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:254-256`)
- **Lifetime:** session
- **Writers:** `Highlight` (`Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua:19-32`), `SelectNext` / `SelectPrevious` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:59-107`)
- **Readers:** `OnEnterPressed` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:91-101`), `SelectNext` / `SelectPrevious`
- **Flags:** none
- **Notes:** none

### WIN-088 ShowFullSearchResultsButton ("show all results")
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/PreviewContainer/PreviewContainer.xml:55-84`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:3-46`
- **Clients:** Retail, Classic
- **Shape:** a 275x24 row in the preview container. Click: with `searchBox.showAllResultsInCategory` (default true) the results go into the Search Results special category (WIN-089) and that category is selected, or nothing happens but `L["Still loading try again"]` while the special categories are not built; otherwise the results frame (WIN-090) shows them (hidden when there are none). Then a sound, focus cleared, preview hidden.
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `ShowSearchPreviewResults` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:274-281`), `Highlight`
- **Readers:** `OnEnterPressed` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:91-93`), `Plugins/ElvUI.lua:391`, `Plugins/GW2_UI/GW2_UI.lua:869`
- **Flags:** none
- **Notes:** none

### WIN-089 Search Results special category contents
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:5-18`
- **Clients:** Retail, Classic
- **Shape:** on each `addon.SpecialCategories.SearchResults[i]` (one per tab, owned by another slice): `Achievements` = the result list when `categories.shownOnTab["SearchResults"][i]` is on, else nil; `Name` = `L["Search Results"] .. " (" .. query .. ")"`; `CountsDirty = true`. The first shown one is selected (`KrowiAF_SelectCategory`).
- **Default:** set by the owning slice
- **Lifetime:** session; replaced at each "show all"
- **Writers:** `ShowSearchResultsAsCategory` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:5-18`)
- **Readers:** the categories tree and list (WIN-046, WIN-033)
- **Flags:** none
- **Notes:** when Search Results is shown on no tab, the click fills nothing visible and selects nothing.

### WIN-090 KrowiAF_SearchResultsFrame (full results frame)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/ResultsFrame/ResultsFrame.xml:4-118`, `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:1-71`, `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:38-43`
- **Clients:** Retail, Classic
- **Shape:** a 600 px wide frame on AchievementFrame, TOP (0, -112) and BOTTOM (0, 7), framed like a window with a close button, title `ENCOUNTER_JOURNAL_SEARCH_RESULTS` (query, count), a ScrollBox of result rows (WIN-092, 49 px each; scroll speed `searchBox.mouseWheelPanScalar`, live `Options/Layout.lua:442`). On each update the top moves down so the frame is no taller than the rows (`Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:66-69`). Opening and closing play the spellbook sounds; frame level parent + 10.
- **Default:** hidden
- **Lifetime:** session; hidden by the box's focus, a result click, the close button, or the box hiding
- **Writers:** `LoadResultsFrame` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:38-43`), `Update` (`Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:59-71`)
- **Readers:** `ShowSearchResultsAsFrame` (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:20-27`), `Plugins/ElvUI.lua:404-410`, `Plugins/EllesmereUI.lua:636`
- **Flags:** none
- **Notes:** none

### WIN-091 savedQuery, savedResults
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:58-71`
- **Clients:** Retail, Classic
- **Shape:** the last query string and result list given to the results frame.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `Update` (`Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:62-63`)
- **Readers:** `Update` (`Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:64`, `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:70`)
- **Flags:** none
- **Notes:** meant to let `Update()` redraw without arguments, but `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua:68` reads `#results` (the argument), which would fail on a call without one; the only caller passes both (`Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua:21`).

### WIN-092 KrowiAF_SearchResultsButton_Template (full result rows)
- **Category:** UI
- **Location:** `Gui/WindowFrames/Search/ResultsButton/ResultsButton.xml:4-54`, `Gui/WindowFrames/Search/ResultsButton/ResultsButtonMixin.lua:1-29`
- **Clients:** Retail, Classic
- **Shape:** 575x49 row: icon, Name, Path (the category path "A > B > C"), ResultType (ACHIEVEMENTFRAME_FILTER_COMPLETED / _INCOMPLETE by the game's account completion). Click hides the results frame and selects the achievement in the main list.
- **Default:** none
- **Lifetime:** session; recycled by the scroll view
- **Writers:** `SetAchievement` (`Gui/WindowFrames/Search/ResultsButton/ResultsButtonMixin.lua:12-29`)
- **Readers:** `OnClick` (`Gui/WindowFrames/Search/ResultsButton/ResultsButtonMixin.lua:5-10`)
- **Flags:** none
- **Notes:** ResultType ignores the Earned By filter.

### WIN-093 KrowiAF_SummaryFrame (summary page)
- **Category:** UI
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrame.lua:5-14`, `Gui/WindowFrames/SummaryFrame/SummaryFrame.xml:5-100`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:90-108`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:298-370`
- **Clients:** Retail, Classic (`Gui/WindowFrames/FilesModern.xml:12`, `Gui/WindowFrames/FilesClassic.xml:12`)
- **Shape:** placed as the list (WIN-030). Top: "LATEST_UNLOCKED_ACHIEVEMENTS" header and below it a light list (WIN-036) of the character's last completed achievements (`addon.SavedVariables.Achievements.GetLastCompleted(UnitGUID("player"))`, an in-memory list by GUID owned by another slice, `SavedVariables/Achievements.lua:223-272`; no longer saved), `summary.numAchievements` of them (default 25), or as many as fit with `summary.autoNumAchievements`. Bottom: "ACHIEVEMENT_CATEGORY_PROGRESS" header with the progress bars (WIN-094), pinned to the frame's bottom; the list takes the space between, and with auto count the bar section moves up by the list's leftover space (`AlignCategoriesHeader`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:298-305`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:356-363`). Shown instead of the list when the summary category is selected.
- **Default:** hidden
- **Lifetime:** session
- **Writers:** `summaryFrame:Load` (`Gui/WindowFrames/SummaryFrame/SummaryFrame.lua:5-14`, from `Gui/Gui.lua:103`), `Update` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:356-363`)
- **Readers:** `ShowSubFrames` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua:14-16`), `ShowSubFrame` (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:229-233`), `Options/Layout.lua:382`, `Tests/Progress.lua:364`
- **Flags:** none
- **Notes:** the last-completed list is rebuilt in memory when needed (WIN-100), at least once per session. Light rows here are not expandable; a click selects the achievement in its tab. Scroll speed of the list: `summary.mouseWheelPanScalar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:92-93`, live `Options/Layout.lua:443`).

### WIN-094 Summary progress bars (TotalStatusBar, statusBars)
- **Category:** UI
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:51-88`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:110-296`
- **Clients:** Retail, Classic
- **Shape:** `TotalStatusBar`: "Achievements Earned", sum of the bars below; `statusBars = { [index] = bar }` (file-local pool, named `<bar name>Button` for the click button): one bar per top-level category of the selected tab that is not the summary, has no flexible data and has achievements, laid out in `floor(TotalStatusBar width / 250)` columns, 34 px per row. Each bar shows "<earned> (+<future>) (+<gone>) / <total>" (`addon.Gui.GetProgressBarParts`), hover border and the category progress tooltip, click selects the category.
- **Default:** none until the first update
- **Lifetime:** session; bars hidden and re-filled at each update
- **Writers:** `LoadTotalStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:78-88`), `GetStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:217-225`), `GetAndAlignStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:227-242`), `AddStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:265-286`), `UpdateTotalStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:288-296`), `ResetStatusBars` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:249-253`)
- **Readers:** `Plugins/GW2_UI/GW2_UI.lua:781` (replaces `GetAndAlignStatusBar`)
- **Flags:** none
- **Notes:** a bar whose category lacks counts triggers a count (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:269-271`).

### WIN-095 Summary walk state (categoryIndex, categories, lastShown)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:244-263`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:307-337`
- **Clients:** Retail, Classic
- **Shape:** `categoryIndex: number`, `categories`: the selected tab's top-level categories, `lastShown`: the lowest bar drawn.
- **Default:** nil
- **Lifetime:** rebuilt at each `UpdateCategories`
- **Writers:** `StartFromFirstCategory` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:245-247`), `GetNextCategory` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:256-263`), `UpdateCategories` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:318`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:326`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:332`)
- **Readers:** `GetNextCategory`, `AlignCategoriesHeader` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:336`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:361`)
- **Flags:** none
- **Notes:** on `ACHIEVEMENT_EARNED` the Summary first redraws the categories tree (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:314-316`).

### WIN-096 buildAtLeastOnce
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-348`
- **Clients:** Retail, Classic
- **Shape:** true? once the last-completed list was rebuilt this session.
- **Default:** nil
- **Lifetime:** session
- **Writers:** `BuildLastCompleted` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:347`)
- **Readers:** `BuildLastCompleted` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:343`)
- **Flags:** none
- **Notes:** none

### WIN-097 updateAchievementsOnNextShow
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:350-370`
- **Clients:** Retail, Classic
- **Shape:** true?; passed to the light list as its refresh flag (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:353`).
- **Default:** nil
- **Lifetime:** session; once true it stays true
- **Writers:** `UpdateAchievementsOnNextShow` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:365-370`) from `Gui/Gui.lua:460`, `Gui/Gui.lua:468`, `Options/Layout.lua:467`, `Options/Layout.lua:517`, `Features/RewardPreview/Options.lua:14`, `Tests/Pictures.lua:863`
- **Readers:** `UpdateAchievements` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:353`)
- **Flags:** none
- **Notes:** never cleared, so after its first set every Summary row is redrawn in full each time (refresh flag of WIN-037).

### WIN-098 Summary ACHIEVEMENT_EARNED (and addon.AchievementEarnedUpdateSummaryFrameOnNextShow)
- **Category:** EXTERNAL
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:96-108`
- **Clients:** Retail, Classic
- **Shape:** `ACHIEVEMENT_EARNED` registered while shown → `Update(event)` after 1 s (`addon.Util.DelayFunction("KrowiAF_SummaryFrame_OnEvent", ...)`); on show, `addon.AchievementEarnedUpdateSummaryFrameOnNextShow` (set at `Data/AchievementCache.lua:268`) makes the update act as an earn, then is cleared.
- **Default:** none
- **Lifetime:** while shown
- **Writers:** `OnShow` / `OnHide` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:100-108`), `Data/AchievementCache.lua:268`, `Tests/Earned.lua:487`, `Tests/Earned.lua:611`
- **Readers:** `OnEvent` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:96-98`), `OnShow` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:102`)
- **Flags:** none
- **Notes:** none
- **See also:** DATA-011

### WIN-099 Summary bar look (textures and colours)
- **Category:** STATIC
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:5-61`, `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:110-195`
- **Clients:** Retail, Classic
- **Shape:** bars from `addon.ProgressBarLib:GetNew` with borders from `UI-Achievement-Header` (tex coords listed at `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:8-42`), fill `UI-Character-Skills-Bar`, height 49, offsets 5; colours green (earned), orange (1, 0.5, 0: can be earned later), red (gone for good) (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:56`); hover border from `UI-Achievement-StatusBar-Highlight` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:116-195`).
- **Default:** as listed
- **Lifetime:** static
- **Writers:** not found
- **Readers:** `GetNewStatusBar` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:51-61`), `AddButton` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:110-214`)
- **Flags:** none
- **Notes:** none

### WIN-100 Summary latest-list rebuild rule (BuildLastCompleted)
- **Category:** RUNTIME
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-354`
- **Clients:** Retail, Classic
- **Shape:** before each Summary list update, `BuildLastCompleted(event)` asks the in-memory list `addon.SavedVariables.Achievements.GetLastCompleted(UnitGUID("player"))` (`{achievementId}` or nil before the first refresh of the session, `SavedVariables/Achievements.lua:225,269-272`) and calls `RefreshLastCompleted(UnitGUID("player"))` unless all of these hold: the list is a table, its length equals `summary.numAchievements` (or 25 when that reads nil, WIN-M02), the event is not `ACHIEVEMENT_EARNED`, and it was built once this session (WIN-096) (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:340-348`). `UpdateAchievements` then hands the list to the light list (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:351-354`). The refresh starts from the game's `GetLatestCompletedAchievements` cut to the setting, adds this session's newly earned ids (`RegisterNewAchievementEarned`, from `Data/AchievementCache.lua:293`) until the list reaches the setting, then up to the setting's number of the character's own earned ids by date, with no cap on the total (`SavedVariables/Achievements.lua:227-267`).
- **Default:** nil (no list) at every load
- **Lifetime:** session; the list lives in a file-local table of the owner, by GUID, and is never saved
- **Writers:** `RefreshLastCompleted` (`SavedVariables/Achievements.lua:262-267`), called only from `BuildLastCompleted` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:346`)
- **Readers:** `BuildLastCompleted` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:342-343`), `UpdateAchievements` (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:353`)
- **Flags:** none
- **Notes:** the rebuilt list's length can differ from the setting (the session's new ids can push it one past the setting, and the character's own earned ids are added without a cap), and then the length test fails on every update, so the list is rebuilt every time the Summary updates. Until format 2 the same list was saved per GUID in `KrowiAF_Achievements.LastCompleted` (WIN-M03, removed). The owner's `InitLastCompleted` reads `summary.numAchievements` without the fallback of 25 (`SavedVariables/Achievements.lua:229`).

## Migrations

### WIN-M01 Faction filters reset at window load
- **Location:** `Gui/WindowFrames/FilterButton/FilterButton.lua:22` (calls `Filters.lua:99-110`, defined in another slice)
- **Trigger:** `filtering.resetFactionFilters` on (default true, `Settings/Declarations.lua:46`) when Blizzard's achievement window loads
- **What it does:** in the `filters` object, the root `Faction` and the `Faction` of `CurrentZone`, `SelectedZone`, `TrackingAchievements` and every `Tabs[t]` become `{ Neutral = true, Alliance = <player is Alliance>, Horde = <player is Horde> }`, overwriting what the player set; nothing deleted
- **Saved variable(s):** `KrowiAF_Settings` (filter profile, `filters`)
- **Runs:** every session, at the first load of Blizzard_AchievementUI (`Gui/Gui.lua:104`)

### WIN-M02 Summary count fallback
- **Location:** `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:341`
- **Trigger:** if-nil-then-default on read: `addon.Settings.Get("summary.numAchievements") or 25`
- **What it does:** uses 25 when the setting reads nil; writes nothing
- **Saved variable(s):** none
- **Runs:** every Summary update

### WIN-M03 Last completed list rebuild
- **Removed:** at 19ea0037; the list is no longer saved: `RefreshLastCompleted` keeps it in memory by GUID (`SavedVariables/Achievements.lua:223-272`), migration 4 deletes the old saved `KrowiAF_Achievements.LastCompleted` (`Settings/Conversion.lua:380`; retired key, `SavedVariables/Achievements.lua:34`), and the Summary's rebuild rule is now a runtime entry, WIN-100 (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:339-348`)

## Suggestion candidates

### WIN-C01 Remember where the player was
- **Current behaviour:** the selected tab, each tab's selected category and achievement, the expanded category branches and the scroll positions live only for the session (WIN-023, WIN-024, WIN-045, WIN-030, WIN-043); the categories' scroll restore reads a value nothing writes (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:57-65`).
- **Proposed behaviour:** keep them per character across reloads and logins, unless `window.resetViewOnOpen` is on.
- **Why more intuitive for the player:** reopening the window after a reload shows the same place instead of the first category.
- **Impact on existing saved data:** new saved data only; nothing to convert.
- **Risk:** players used to a fresh start after a reload would need the reset option; a saved achievement or category that no longer exists must fall back cleanly.

### WIN-C02 The list follows a filter profile switch at once
- **Current behaviour:** tab buttons keep the filter tables of the profile active when the window loaded (WIN-025), so after switching, copying or resetting a filter profile the list keeps filtering with the old values while the filter menu shows the new ones. The buttons are made only at the first load of Blizzard's achievement window (`Gui/Gui.lua:128`, `Krowi_AchievementFilter.lua:71`), so this lasts until a reload; the profile buttons call the store directly (`Options/Profiles.lua:24-27`).
- **Proposed behaviour:** the list, counts and menu always use the active profile's filters.
- **Why more intuitive for the player:** what the menu shows is what the list does.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### WIN-C03 Sort By default shown as picked in every language
- **Current behaviour:** the default `SortBy.Criteria` is the translated word for "Default" while the radios save 'Default' (WIN-068); outside English no Sort By choice shows as picked until the player picks one.
- **Proposed behaviour:** store a language-neutral value (a number by name, per the repo's dropdown rule) and show "Default" as picked.
- **Why more intuitive for the player:** the menu shows the current sort.
- **Impact on existing saved data:** saved Criteria strings ('Default', 'Name', 'Completion', 'ID', 'Points', and translated defaults) need converting.
- **Risk:** a missed translated value would reset that player's sort to Default.

### WIN-C04 "Exclude from points tooltip" always honoured
- **Current behaviour:** with "keep current character" off, the points tooltip ignores the per-character exclusion (WIN-015, `Gui/WindowFrames/AchievementFrameHeader.lua:71-76`).
- **Proposed behaviour:** excluded characters never show, whatever the other option.
- **Why more intuitive for the player:** the exclusion does what it says.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### WIN-C05 Make "all tabs" filter changes explicit
- **Current behaviour:** a checkbox in the top-level achievement filters silently overwrites the same filter on every tab (not on the special categories); the only hint of tabs differing is " (*)" after the label (WIN-049, WIN-052).
- **Proposed behaviour:** say in the menu that the top block applies to all tabs (and whether it includes Current Zone, Selected Zone and Tracking), or offer per-tab and all-tabs as clearly separate choices.
- **Why more intuitive for the player:** a player who tuned one tab is not surprised when a top-level click undoes it.
- **Impact on existing saved data:** none if only labels change; a model change may need the per-tab tables kept as they are.
- **Risk:** players who use the one-click "set every tab" would need it to stay one click.

### WIN-C06 Summary latest-achievements border
- **Current behaviour:** once the calendar's side list asked to hide its border, the Summary's latest-achievements list does not get its border back after it was once empty (WIN-037).
- **Proposed behaviour:** each list keeps its own border choice.
- **Why more intuitive for the player:** the Summary looks the same whether or not the calendar was opened.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### WIN-C07 Number of search previews without reload
- **Current behaviour:** preview rows are made once at load; raising "number of search previews" needs a reload, lowering it does not (WIN-085).
- **Proposed behaviour:** both directions apply at once.
- **Why more intuitive for the player:** no reload for a cosmetic count.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### WIN-C08 Criteria search with current texts
- **Current behaviour:** the criteria search reads a cache built at the first criteria search of the session and never refreshed (WIN-076).
- **Proposed behaviour:** refresh the cache when criteria data changes (or per search session).
- **Why more intuitive for the player:** a criterion that loaded late can still be found without a reload.
- **Impact on existing saved data:** none.
- **Risk:** a slower first criteria search after each refresh.

### WIN-C09 A modifier click with no action still selects
- **Current behaviour:** holding any modifier makes a left click on a row do nothing when no modifier action is bound to it (WIN-007).
- **Proposed behaviour:** fall back to selecting the row.
- **Why more intuitive for the player:** a stray Ctrl or Alt does not make the list feel unresponsive.
- **Impact on existing saved data:** none.
- **Risk:** a feature that expects to receive every modified click (Slots RowModifiers) must still get it first.

## Files read
- `Gui/WindowFrames/AchievementButton/AchievementButton.lua` full
- `Gui/WindowFrames/AchievementButton/AchievementButton.xml` full
- `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIcon.xml` full
- `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua` full
- `Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconMixin.lua` full
- `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua` full
- `Gui/WindowFrames/AchievementButton/Files.xml` full
- `Gui/WindowFrames/AchievementButton/TrackingSlots.lua` full
- `Gui/WindowFrames/AchievementFrameHeader.lua` full
- `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButton.xml` full
- `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua` full
- `Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonMixin.lua` full
- `Gui/WindowFrames/AchievementFrameTabButtonFactory/Files.xml` full
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua` full
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml` full
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua` full
- `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLight.xml` full
- `Gui/WindowFrames/AchievementsFrameLight/AchievementsFrameLightMixin.lua` full
- `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua` full
- `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.xml` full
- `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua` full
- `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua` full
- `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.xml` full
- `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua` full
- `Gui/WindowFrames/CategoryButton/CategoryButton.xml` full
- `Gui/WindowFrames/CategoryButton/CategoryButtonMixin.lua` full
- `Gui/WindowFrames/FilesClassic.xml` full
- `Gui/WindowFrames/FilesModern.xml` full
- `Gui/WindowFrames/FilterButton/FilterButton.lua` full
- `Gui/WindowFrames/FilterButton/FilterButtonBuildVersions.lua` full
- `Gui/WindowFrames/FilterButton/FilterButtonClassic.xml` full
- `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua` full
- `Gui/WindowFrames/FilterButton/FilterButtonModern.xml` full
- `Gui/WindowFrames/FilterButton/FilterButtonRewardTypes.lua` full
- `Gui/WindowFrames/Search/BoxFrame/BoxFrame.xml` full
- `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua` full
- `Gui/WindowFrames/Search/Files.xml` full
- `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButton.xml` full
- `Gui/WindowFrames/Search/OptionsMenuButton/OptionsMenuButtonMixin.lua` full
- `Gui/WindowFrames/Search/PreviewButton/PreviewButton.xml` full
- `Gui/WindowFrames/Search/PreviewButton/PreviewButtonMixin.lua` full
- `Gui/WindowFrames/Search/PreviewContainer/PreviewContainer.xml` full
- `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua` full
- `Gui/WindowFrames/Search/ResultsButton/ResultsButton.xml` full
- `Gui/WindowFrames/Search/ResultsButton/ResultsButtonMixin.lua` full
- `Gui/WindowFrames/Search/ResultsFrame/ResultsFrame.xml` full
- `Gui/WindowFrames/Search/ResultsFrame/ResultsFrameMixin.lua` full
- `Gui/WindowFrames/Search/Search.lua` full
- `Gui/WindowFrames/SummaryFrame/SummaryFrame.lua` full
- `Gui/WindowFrames/SummaryFrame/SummaryFrame.xml` full
- `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua` full
- `Settings/Declarations.lua` full: setting defaults (outside the slice)
- `Filters.lua` full: filter defaults and rules (outside the slice)
- `SearchOptions.lua` full: search toggle defaults (outside the slice)
- `Settings/Store.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Settings/Enum.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Gui/Gui.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Api/API.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Api/TabDataApi.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Api/BuildVersionDataApi.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `DataAddons/Shared/TabData.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Krowi_AchievementFilter.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Options/Layout.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Options/Profiles.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Data/SavedData/AchievementData.lua` skimmed at `71729da4` (deleted at `19ea0037`; its code is in `SavedVariables/Achievements.lua`)
- Update to `19ea0037`: the diffs from `71729da4` of `Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua`, `Gui/WindowFrames/AchievementFrameHeader.lua` and `Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua`, and those three files again; `SavedVariables/Achievements.lua` and `SavedVariables/SavedData.lua` full; `Krowi_AchievementFilter.lua:14-75` with its diff and `Settings/Conversion.lua:370-404` skimmed: outside the slice, for the writers, readers and defaults cited
- `Libs/Krowi_Util/Krowi_Util.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited
- `Libs/Krowi_Menu/Krowi_MenuBuilder.lua` skimmed: outside the slice, read only for the writers, readers and defaults cited

## Notes
- Conventions of this file: "Retail, Classic" = Retail plus Wrath, Cata and Mists (`Libs/Krowi_Util/Krowi_Util.lua:20-28`); every slice file loads on both through `Gui/WindowFrames/FilesModern.xml` and `Gui/WindowFrames/FilesClassic.xml` (same files except line 4); `HeaderDetails` branches are runtime layout branches. Options settings live at `KrowiAF_Settings.Options.Profiles[<profile>][<key>]`, the `filters` and `search` objects at `KrowiAF_Settings.Filters.Profiles[<profile>]` (`Settings/Store.lua:540-553`), objects written as a diff at logout (`Settings/Store.lua:361-366`, `Settings/Store.lua:556-559`).
- Filters slice: `SortBy.Criteria` defaults to `addon.L["Default"]` (`Filters.lua:36`) while the menu writes 'Default' (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194`).
- Filters slice: `Filters:RefreshFilters` updates `addon.Tabs[t].Filters` only (`Filters.lua:134-141`); the tab buttons' copies stay on the old tables (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:58`).
- Gui slice: `ResetView` indexes `gui.SelectedTab.Categories[1]` (`Gui/Gui.lua:180`), the copy that is nil when the window loaded before the categories (WIN-025).
- Objects slice: achievement objects get display-cache fields from the rows (`IsTracked`, `IsCompleted`, `IsAccountWide`, WIN-009) and from search (`Name`, WIN-077); category objects get `NotHidden`, `NotCollapsed`, `CountsDirty` writes here (WIN-045, WIN-046, WIN-089).
- Data slice: `addon.AchievementEarnedUpdateSummaryFrameOnNextShow` / `...AchievementsFrameOnNextShow` are set at `Data/AchievementCache.lua:268-269` and consumed here (WIN-034, WIN-098).
- Saved data slice: the Summary's latest list is no longer saved; it lives in memory in `SavedVariables/Achievements.lua:223-272` and is rebuilt from the Summary (WIN-100), and migration 4 deletes the old `KrowiAF_Achievements.LastCompleted` (`Settings/Conversion.lua:380`). `KrowiAF_SavedData.CharacterList[*].ExcludeFromHeaderTooltip` is written through `SavedVariables/SavedData.lua:152-175` from the Data Manager (`Features/DataManager/Characters.lua:14`, `Features/DataManager/Characters.lua:91`, `Features/DataManager/Characters.lua:99`) and read by the points tooltip (`Gui/WindowFrames/AchievementFrameHeader.lua:44,82`).
- While migration 4 has not succeeded, `CharacterList` is read from a session stand-in (`SavedVariables/Owner.lua:185-209`, `SavedVariables/SavedData.lua:18`), so the points tooltip (WIN-015) lists only the logged-in character.
- WIN-100 describes the Summary's rule for rebuilding its latest list; the list's own table is defined in `SavedVariables/Achievements.lua:225`, which the slice owning that file may inventory as well.
- The commented-out "show other faction warband as completed" block that sat at the top of `SetCompletionState` is gone at `19ea0037` (`Gui/WindowFrames/AchievementButton/AchievementButtonMixin.lua:448-449`); no entry rested on it.
- Calendar slice: `Gui/AchievementCalendar/SideFrame/SideFrameMixin.lua:31` (`AlwaysHideBorder`) sets a flag shared with the Summary's list, whose border then does not come back after the list was once empty (WIN-037).
- Side buttons: no file of this slice defines one; the window's side buttons are the Event Reminders feature's (`Features/EventReminders/SideButtonSystem.lua`, `Features/EventReminders/SideButton/SideButtonMixin.lua`).
- Collections slice: `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:7`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:42`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua:118-133` repeat the tab and category code of this slice (category rows, `NotHidden`, tab selection fields).
- After window load the module tables `addon.Gui.Search`, `FilterButton`, `AchievementsFrame`, `CategoriesFrame`, `SummaryFrame`, `AchievementsObjectives` are set to nil (`Gui/WindowFrames/Search/Search.lua:22`, `Gui/WindowFrames/FilterButton/FilterButton.lua:24`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.lua:13`, `Gui/WindowFrames/CategoriesFrame/CategoriesFrame.lua:11`, `Gui/WindowFrames/SummaryFrame/SummaryFrame.lua:13`, `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua:7`).
- Global names made here besides the `KrowiAF_` frames: `AchievementFrameTab<N>` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:49`), `ExtraIcon<n>` (`Gui/WindowFrames/AchievementButton/AchievementButtonExtraIconFactory.lua:27`), the fonts `AchievementPointsFontHighlight` / `AchievementPointsFontHighlightSmall` (`Gui/WindowFrames/AchievementButton/AchievementButton.xml:5-10`), `AchievementFrameHeaderLeftDDLInset` (`Gui/WindowFrames/AchievementFrameHeader.lua:16`); global write `AchievementFrameTab_OnClick` (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:42`).
- Options set by changing a live settings object (sort priority, sort reverse, filter menu) fire no settings change event (`Settings/Store.lua:348-349`).