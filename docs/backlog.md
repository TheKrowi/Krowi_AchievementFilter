# Backlog

Follow-ups that are not a work item yet. When one is taken up, it gets its own work folder under `docs/work/` (`docs/sdlc-playbook.md`) and leaves this list.

## From the window's own state (2026-12-27, docs/work/2026-12-27-window-same-rules)

- **`bench-playtime.lua` stops with "no character of the list has entries"** on a saved file of today and on one of 25 December. It looks up who earned what by GUID in `CharacterList`; the likely cause is that the records now go by the registry's character id. Until it is repaired no play-time comparison can be made offline.

## From the looks on the change signal (2026-12-26, docs/work/2026-12-26-change-signal-looks)

- **The `pictures` step `tooltip-earned-by` fails on Mists**, on main `32d5b707` as well: "the tooltip has no Earned By part" (27 December, twice). Not looked into; the step before it takes whichever achievement the scene opens there.
- **A row that was out of use can come back with its old look.** Read in the code, not seen in the game: open a category with six or more achievements, go to one with two, switch the Warband icon, a faction icon or the header colors, and go back: the lower rows keep the old look until another achievement uses them. `ForceUpdate` (`AchievementsFrameMixin.lua`) clears only the rows in use, and Blizzard's pool gives a row back for the same achievement, which `SetAchievement` then skips. A resetter on the scroll view that clears `Achievement` mends it, but draws rows anew more often: time it.
- **The calendar's day list keeps an old look.** The calendar (`SideFrameMixin.lua`) passes nothing for `refreshAchievements` to `AchievementsFrameLightMixin.lua`, so its rows are not drawn anew. Pass `true` from the calendar. (That it also turned off the Summary's fresh rows is fixed: each list keeps its own since step 1 of docs/work/2026-12-27-window-same-rules.)

## From the filters on the change signal (2026-12-26, docs/work/2026-12-26-change-signal-filters)

- **The search box can show old results after a filter click.** With only the filtered achievements searched, type a query, leave the box, change a filter and click back into the box: it shows the results of before (`BoxFrameMixin.lua`, `Focus`). `addon.SearchOptions.Changed` is set by the search options and a profile switch, not by a filter, and nothing ever clears it, so after the first of those every click searches again. `addon.Filters:Set` is the place to set it.

## From the skin check after the feature splits (2026-12-25, Retail with ElvUI, GW2_UI 13.1.1 and EllesmereUI)

The calendar, browsing history and event timeline buttons were looked at and clicked with each skin on, with everything on, the calendar off and the history off. The splits broke nothing; these flaws were there before.

- **With GW2_UI on, the back and forward arrows are off the screen.** `Plugins/GW2_UI/BrowsingHistory.lua` anchors them to `AchievementFrame.Header.breadCrumb`, which is nil: GW2_UI 13.1.1 makes a header frame of its own, the global `AchievementFrameHeader`, and puts `breadCrumb` there. With no frame to anchor to, the arrows land right of the screen's edge, without an error. The line was the same before the split (`Plugins/GW2_UI/GW2_UI.lua:877` at `93713046`). Likely fix: anchor to `AchievementFrameHeader.breadCrumb`, and to the achievement window's own header when that is missing; check with a look in the game.
- **The guide panel and the calendar's day window are not fully dressed by the skins.** The guide panel keeps the addon's own look with all three skins; with EllesmereUI the day window beside the calendar keeps its metal border. Both work and read well.

## From the 108.1 release runs (2026-12-24)

- **With GW2_UI on, new event reminder pop-ups still appear while the event timeline is open.** The timeline-hold step of the `popups` suite fails with GW2_UI enabled on Retail, with and without [PR 542](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/542), so it is older than that change. With GW2_UI off the step passes.

## From the obtainability report (2026-12-12, docs/work/2026-12-12-obtainability-report)

- **Which other achievements get `:Unconfirmed()`** (D4 B of the brief, "we analyze B later", Krowi): the wider list the 2026-12-11 audit could not confirm, beyond the seven marked now; the 34 promotions not yet looked at get a record or the marker in their own data work.
- **Krowi_Options' select built in combat** (`Krowi_Libraries/Krowi_Options/RowFrames.lua`, `build.Select`): Retail's `DropdownWithSteppersMixin:OnLoad` marks its arrows for gamepad navigation through a secure helper that refuses in combat and prints "Interface action failed because of an AddOn" (krowi:taint-reviewer, 2026-12-14). The report window waits for combat to end; the library's own fix belongs in its repository.

## From the cold-start test (2026-12-12, docs/work/2026-12-12-cold-start-gaps)

- **`Check-Repo.ps1` runs the kit's `secret-list` rule.** It pipes its own listing into the kit's `blizzard-api.lua` without the secret list, so the rule runs here only through the edit hook and the kit's `Check-BlizzardApi.ps1`. Passing `tools/secret-list.txt` as the tracker's sixth argument wires it in, but its changed-file promotion turns the warning into an error at the Stop hook: decide that first. KAF has 0 hits today.
- **What the rerun builder still guessed** (`docs/work/2026-12-12-cold-start-gaps/plan.md`, Results): whether a test that needs a seam in addon code may land in the test commit (`.claude/rules/tests.md` says only the fix follows); that Lua 5.1 allows 200 locals per chunk and `Features/EventReminders/Timeline/Timeline.lua` is at 184; whether a `SynchronousEvent` handler can re-enter itself through its own reads. Each wants a line in the rule of its area.
- **Older work folders' review findings never became lessons.** The folders before the `work-items` cutoff (`WorkItems.ps1`, `$LessonRulesFrom`) carry their findings in their Results and in code comments; a pass through them would move each lesson into a rule, a scenario or this list.

## From the unused texts (2026-12-09, docs/work/2026-12-09-locale-unused-texts)

- **16 text pairs differ only in case**, and both halves are read: `World Map`/`World map`, `Event Reminders`/`Event reminders`, `Reward Preview`/`Reward preview`, `Tab`/`tab` and 12 more (`Localization/enUS.lua`). The Title Case one is mostly a setting name, the other sits in a sentence. Merging a pair means checking every place it shows, in every language.
- **Texts whose English is a Blizzard global string** could use the global instead, as `Localization/Shared.lua` does for about 100, if it means the same in every language (`WowAddons.md`, Working with Krowi). Not counted yet: needs the GlobalStrings table from the game database.

## From the load-time benchmark (2026-12-07, the spike `spike/2026-12-07-data-load-bench`, never pushed)

Measured on Retail with `C_AddOnProfiler` on 2026-12-07. On a reload's loading screen KAF's files take 166-182 ms and its saved file 107-116 ms; after login KAF's work takes 416-494 ms of CPU at 8.4 ms a frame. The spike's largest saving, compact progress records (`NotCompleted`), went into docs/work/2026-12-07-saved-data-owners. Krowi put the others here on 2026-12-09, the first one to be looked at before the rest:
- **Load only English and the player's language** in the libraries too (Krowi_Util, Krowi_Options, Krowi_PopupDialog): each still loads its 11 locale files through AceLocale on every client. KAF's own did it in docs/work/2026-12-09-locale-one-file; each library would follow in its own repo, once KAF's has shipped.
- **Tests out of the player build**: `Tests/` takes about 18 ms of the loading screen. S-063 of the legacy audit (`analysis/data-inventory/REBUILD_SUGGESTIONS.md` on `analysis/2026-12-08-data-inventory`) proposes the same for players' sake.
- **Data files stripped at packaging**: comments and indentation out of the data files give identical bytecode and save 6-14 % of their size, about 3-5 ms. Plain table constructors instead of the builder chains gain about 1 ms more.
- **A frame budget that follows the frame time**: the login's work runs at a fixed 8.4 ms a frame while the game's frames last 25-230 ms, so the data is ready 0.8-1.5 s after the first big frame (11.3 s after `PLAYER_LOGIN` with Krowi's 395 addons).
- **The end-of-load step split**: it runs in one frame of 75-175 ms, the only step outside the budget.

## From the event reminder lists fix (2026-12-08, docs/work/2026-12-08-event-reminder-lists)

- **"When an event starts" reminders wait on the side buttons when every login reminder is off.** Read in the code, not checked in game: with the login pop-ups and chat lines both off (and the upcoming ones too), each login pass pre-marks the events and returns before `StartRefresh(self, "Alerts")` (`Features/EventReminders/AlertSystem.lua`, `ShowActiveEventsOnPlayerEnteringWorld` and `ShowUpcomingCalendarEventsOnPlayerEnteringWorld`), so the refresh runs only while a side button's window has started it. Predates #520.
- **The Upcoming Holidays row says a reload is needed** (`Features/EventReminders/Options.lua`), but turned on mid-session it reminds each holiday within Days Ahead at the next refresh, which Krowi chose to keep on 2026-12-08 (Decision 1 of the work item). The note could go; a text change in every locale.
- **An upcoming holiday beyond Days Ahead stays quiet for the session**: its record is written even when no reminder shows (`ShowUpcomingCalendarEventPopUp` and `ShowUpcomingCalendarEventChatMessage`), so it is not reminded once it comes within Days Ahead in the same session. Predates #520.
- **The in-game `events` run leaves the refresh ticker running** for a player with every login reminder off: the `active-refresh-before-login` story runs the real login pass, which starts it (`Tests/Events.lua`, `TellLoginStory`). Only after a `/kaftest` run, which needs debug mode.

## From the SavedData owner (2026-12-07, docs/work/2026-12-07-saveddata-owner)

- **The retired keys leave players' files**: done in stage 3 of docs/work/2026-12-07-saved-data-owners, whose migration 4 deletes `Characters`, `BrowsingHistory`, the four reminder lists and the Pop Out's two logs (`Settings/Conversion.lua`, `DroppedKeys`).
- **`TabKeys` keeps the tab names in the language they were first registered in** (`Api/TabDataApi.lua`, `GetIndexOrInsertTab`: only a new tab is added), so the tab priority dropdown may show old names after the game's language changes. Seen while mapping the keys, not checked in game.

## From the shared saved-data files in Krowi_Util (2026-12-31)

Krowi_Util holds a shared version of the settings store, the owners and the migration runner (its docs/work/2026-12-31-saved-data, merged, not released). Its review found four weak spots that KAF's own copy has too. Each was shown with a small script on KAF's files on 2026-12-31, and none reaches a player with today's code, so nothing was changed. **Taking over the shared files fixes all four**; until then, look here before a change that touches the condition named.

- **A table an owner makes without `Create` and `Converts` gets no `Version`** (`SavedVariables/Owner.lua`, `Table` and `Set`): only `KrowiAF_DebugTable` and `KrowiAF_MapVerifier`, both still at format 1. `KrowiAF_SavedData` and `KrowiAF_Achievements` are stamped on a first install. *Before raising the format of either of the two:* give its spec `Unversioned = 1`.
- **`Defaults` also runs on the live keys that wait for their conversion** (`Owner.lua`, `Load`): a file without a `CharacterList` gets an empty one. A list that is there is left as it is, and migration 4 gives the same result for an empty list as for none. *Before a new `Defaults` or `Converts` key:* a default there must not write the old shape.
- **A migration step that replaces `sv.Settings` and then raises loses `Version`** (`Settings/Migrations.lua`, `RunStep`), so every migration would run again. Steps 2 to 5 change the table in place. *Before a new step:* change `sv.Settings` in place, never replace it.
- **A profile switched, copied, deleted or reset inside `WithDefaults` changes the real saved table** (`Settings/Store.lua`). Only an option's `get` runs there, and only the four profile buttons call these (`Options/Profiles.lua`). *Before a new caller:* never from a `get`.

## From the filters suite's in-game runs (2026-12-06, docs/work/2026-12-05-filters-suite)

- **Each suite in a frame of its own in `/kaftest run`**: the runner starts each suite from the previous one's end in the same script, so a long chain can be cut by "script ran too long". On 2026-12-06 that cut `special`'s teardown on `main` and `timeline`'s put-back, which left five event reminder toggles changed in Krowi's saved file (put back by hand). A `C_Timer.After(0)` between suites in `Tests/Tests.lua`, with a check that the summary and `KrowiGameInput`'s done marker still come once at the end.

## From the event timeline (2026-12-05, docs/work/2026-12-05-event-timeline)

- **Folding an expansion's lanes to its header** in the timeline window: offered during the spike, not taken (Krowi, 2026-12-05).

## From the deep dive (2026-12-04, signed off 2026-12-06, every work item done)

The deep dive of `main` at e40aceb0 ([KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe)) recorded its findings as rows 35 to 57 of `docs/codebase-analysis.md`; its work items added rows 58 to 61. Krowi signed it off on 2026-12-06, and all six of its work items are done (Krowi, 2026-12-06); the table's rows carry each finding's status.

1. **Ask before wiping data** (row 35): Krowi_Options [2.2](https://github.com/TheKrowi/Krowi_Options/releases/tag/2.2) ([TheKrowi/Krowi_Options#19](https://github.com/TheKrowi/Krowi_Options/pull/19)), then [docs/work/2026-12-05-ask-before-wiping](work/2026-12-05-ask-before-wiping/) ([#465](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/465)) and Ignore in [docs/work/2026-12-05-data-manager](work/2026-12-05-data-manager/).
2. **A `filters` suite, then the filter and search bugs** (rows 36, 37, 38, 50, 56's filter part): [docs/work/2026-12-05-filters-suite](work/2026-12-05-filters-suite/) ([#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468)).
3. **The small window bugs**: row 39 in the Data Manager split, row 40 in [docs/work/2026-12-05-required-for](work/2026-12-05-required-for/) ([#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467)), and the profile switch in [docs/work/2026-12-05-profile-switch](work/2026-12-05-profile-switch/) ([#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469)).
4. **Error isolation** (rows 41, 42, 43): [docs/work/2026-12-06-error-isolation](work/2026-12-06-error-isolation/) ([#476](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/476)).
5. **Three client fixes** (rows 46, 47, 48, with 58): [docs/work/2026-12-06-client-fixes](work/2026-12-06-client-fixes/) ([#477](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/477)); the translation sweep that followed is [docs/work/2026-12-06-translation-sweep](work/2026-12-06-translation-sweep/).
6. **The Transmog Sets taint** (row 44): [docs/work/2026-12-06-transmog-sets-taint](work/2026-12-06-transmog-sets-taint/) ([#485](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/485)).

Also done on the way: the special categories read before the data load (scope B, below) in [docs/work/2026-12-06-early-categories](work/2026-12-06-early-categories/) ([#478](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/478)).

Some in-game runs go with the next release gate (Krowi, 2026-12-06); each work folder's `plan.md` says which. Not taken up: the lint rules for the taint patterns (row 56) and the Classic data that copies Retail (row 54). The other rows wait for the rebuild ([rebuild plan](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P)) or stay as they are.

## Outside this repo: the setup review's findings for the user settings and the kit (found 2026-11-27, docs/work/2026-11-27-setup-review)

Krowi keeps these on the backlog (2026-11-28, docs/work/2026-11-28-setup-review-followups). Each belongs to `~/.claude` or `Krowi_ClaudeKit`, not to this repo.
- **The merge rule in three forms** [verified 2026-11-27]: `PowerShell(gh pr merge:*)` in the user settings (the legacy `:*` form), `gh pr merge *` in the workspace `CLAUDE.md`, and a third form in `settings.local.json`.
- **`MultiEdit` in the kit's hook matcher** [unverified]: the review's docs check could not say whether the tool still exists.
- **`WowAddons.md` is 34 KB** [verified]: the workspace `CLAUDE.md` loads in every session of every Krowi repo; with this repo's file it is about 12k tokens before any work starts, the largest fixed context cost. Trimming it is a kit work item (its own rule: rules and pointers only, detail in skills and tool help).

## The worldmap suite sets a CVar (found 2026-11-28, docs/work/2026-11-28-setup-review-followups)

`Tests/WorldMap.lua:204, 245, 256` set and restore `miniWorldMap` with `SetCVar`, which runs every `CVAR_UPDATE` handler tainted; the workspace rule is that an in-game test routine never sets a CVar. Older than the rule; found by the code review of that work item. A fix has the player's own click change the map size: a real click served by the kit's `Send-GameInput.ps1 -WaitForDone` through `KrowiGameInput`, never `Button:Click()` from Lua, whose handler would set the CVar from tainted code again. Or the scenario drops its mini-map half.

## Leaving Ace (2026-11-25, docs/work/2026-11-25-unused-ace)

Krowi split the move off Ace3 into work items, unused libraries first, then AceGUI, then AceConfig with AceDBOptions (2026-11-25; done: docs/work/2026-11-25-unused-ace, docs/work/2026-11-25-leave-acegui, docs/work/2026-11-25-leave-aceconfig). AceDB went with the settings store (docs/work/2026-11-25-settings-store); AceLocale comes with Krowi_Util. The libraries and the AceConfig *format* of the option tables are separate: the options window reads the tables itself (`Options/Window/Source.lua`), so a library can go with every saved key in place, and only rewriting the tables can move one. The first, single-item draft of this (commit b588b39d, `docs/work/2026-11-25-leave-ace/`) holds the inventory and a saved-settings safety net for the later items.
- **The native format** (optional, its own decision): option definitions in a format of KAF's own instead of AceConfig tables, behind that safety net. Open: where it lives (KAF, or Krowi_Options as the spike's `lib.Option`), the feature registry's `AddOptions`, fixed key-binding ids, `KrowiAF_GetOptions`, and ElvUI's "Skin Ace3" row (`Plugins/ElvUI.lua:680`).
- **The settings re-layout, with AceDB replaced**: done in docs/work/2026-11-25-settings-store, which also retired `Data/DataIntegrityManager.lua` into one migration runner (`Settings/Migrations.lua`) and dropped the saved data no code reads. Its follow-ups:
  - Krowi_Util's `Icon:Load` takes its minimap table and switch as arguments, so KAF stops handing it a stand-in `addon.Options.db` for the one call (`Krowi_AchievementFilter.lua`); best together with the settings store moving into Krowi_Util for the other addons.
  - The option rows' limits (`min`, `max`, `step`, `values`) into the declarations, if Krowi wants them there (docs/work/2026-11-25-settings-store, plan step 7).

## From leaving AceGUI (2026-11-25, docs/work/2026-11-25-leave-acegui)

Two weaknesses of the Data Manager's character import, older than this work (its code review). The import moved unchanged into `addon.Gui.DataManager.ImportCharacter` (`Gui/DataManager/DataManager.lua`), and since docs/work/2026-12-05-data-manager is `addon.DataManager.ImportCharacter` (`Features/DataManager/Transfer.lua`).
- **Done** in docs/work/2026-12-04-data-manager-import: the import now checks an export's shape before it writes anything (`IsCharacterExport`, now in `Features/DataManager/Transfer.lua`), refuses the logged-in character and asks before replacing one in the list. The first two items below are kept as the record of what was asked.
- **A string that decodes but is no character export throws a Lua error** and can leave the saved data half written. `ImportCharacter` checks only that decoding, decompressing and deserializing worked, then reads `data.Guid`, `data.Completed` and `data.NotCompleted`. The guard: return false unless `data` is a table with a string `Guid`, a table `Character` and tables `Completed` and `NotCompleted`.
- **An import replaces a character that is already in the list without asking.** It overwrites `CharacterList[guid]`, and `SetNotEarnedBy` resets that character's progress before writing the export's (`Data/SavedData/AchievementData.lua:71-84`), so an older export of an existing character, the logged-in one included, rolls its progress back. The guard: refuse the logged-in character, and ask before replacing one in the list.
- **An import keeps only the earned achievements the importing character also earned.** `SetEarnedBy` stores an import's earned achievement only when the importer's own achievement info says `WasEarnedByMe` (`AchievementData.lua:55-68`), because `GetAchievementInfoTable` reads the logged-in character. Seen while writing the `datamanager` suite, which picks an achievement the player earned for that reason. Whether that's intended is Krowi's call.

## From the WoW's Anniversary reminder (2026-11-21, docs/work/2026-11-21-wows-anniversary-event)

- **One reminder per linked set.** The reminders keep one event object per calendar id (`Api/EventDataApi.lua` `AddEventData`), and `GetActiveCalendarEvents` and `GetUpcomingCalendarEvents` (`Features/EventReminders/Data/EventData.lua`) add every id the calendar lists, with no look at `LinkedEventIds`. A row whose calendar shows two of its ids at once gives two pop-ups and two side buttons. No row does today: WoW's Anniversary shows only the year's own holiday (1808 on 2026-11-21, its regional copies hidden, EU's 1587 included), but 2024's 20th had six ids. A guard that skips an event once one of its linked ids is in the list would make it impossible (code review of PR #426).
## From the reload-then-Y fix (2026-11-13, docs/work/2026-11-13-window-before-data)

- **Watch, exclude and Character Specific between the special categories and the cache** (found by [docs/work/2026-12-06-early-categories](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-06-early-categories), outside its brief).
  - What happens: the 2026-12-04 guards (`SavedForLater` in `Data/SpecialCategoryAchievements.lua`, `ReloadWatchedAchievements` in `Data/SavedData/AchievementData.lua`) ask `AreSpecialCategoriesLoaded`. So watching, excluding or Character Specific in the second or two before the cache is built puts the achievement in the tree, and the end of the load (`FinishCacheBuild`'s `LoadData`) puts it in again: every back reference twice (`links=4/2` in the `special` model, probed 2026-12-06).
  - Effect: the tree shows the achievement once. What the doubled references do on a later unwatch or include is not checked.
  - Fix: the layout options of 2026-12-06 ask `IsCacheBuilt` for this reason. Moving these three to it, as "shows once loaded", would close it.
- *Done:* "Other special categories read before the data load made them" (scope B, 2026-11-13). Its three actions were fixed by [3fda6215](https://github.com/TheKrowi/Krowi_AchievementFilter/commit/3fda6215f3ca632d82697f587b5298888db721fe) ([#450](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/450)). What was left (the layout options, a profile switch, the Open Current Zone key, Current Zone on the load state) was fixed by [docs/work/2026-12-06-early-categories](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-06-early-categories).

## Moved from session memory (2026-11-09)

- **Agent-made translations** of "Aqir Invasions" and "The Promise of Tomorrow" (12.1.5): swap for Blizzard's own names (Krowi deferred, 2026-10-14).
- **About 40 translations write a word where enUS has a `{placeholder}`** (2026-10-24 check): they lose only a colour or value. Before calling one wrong, check what the code passes to `ReplaceVars` (case-sensitive, unknown names stay as text); the fix route is the localization skill's.
- **"Alert System Overwrite Desc"** is still in the Plugins locale files though no code uses it since #373: delete it on CurseForge (Krowi's click), and the next import removes it.
- **Krowi_Reminders** still uses the old `AlertFrame` pattern #373 removed here; it needs its own work item in that repo. It also ran on KAF's copies of AceDB, AceConfig, AceConfigRegistry and AceConfigDialog (its `Options/*.lua`) and embeds none of them, so since KAF stopped loading all but AceDB (docs/work/2026-11-25-leave-acegui, docs/work/2026-11-25-leave-aceconfig) its options error when they load. If it's taken up again, it embeds what it uses. It reaches no player today: private, version 0.1, out-of-date interface.

## From the Right-click menu split (2026-11-09, docs/work/2026-11-09-right-click-menu)

- **The chat-link tooltip reads `tooltipData.id` without a secret-value probe** (`Gui/FloatingAchievementTooltip/FloatingAchievementTooltipMixin.lua:40-47`, the taint review of that work item). The generated API docs flag no secret return for the hyperlink tooltip today; probe it only if chat-link tooltips are reported failing under a communication lockdown.
- **The matrix command can be too long for the chat box** (2026-12-25, the game test of docs/work/2026-12-25-transmog-feature). With eight steps and fifteen suites `Get-AffectedSuites.ps1` prints a `Run-GameTests.ps1 -Matrix` call whose `/kaftest matrix` line has 291 characters; the game takes 255, so the run stops before its first step. Until `Run-GameTests.ps1` splits the steps itself, run them in two halves.
- **The escape suite does not say what took a press** (2026-12-27, the game test of docs/work/2026-12-27-data-load). Once on Mists, `escape/achievements` left the window open after one press, and nothing in the result says why; it did not come back in 49 more runs. A Blizzard window shown with `StaticPopupSpecial_Show` (a guild invite, a queue) takes a press and is not among what `OutsideState` in `Tests/Escape.lua` looks for, but that it was one is a guess. Let the suite note which step of the chain took the press when a scenario fails.

## From moving the library's tests out of KAF (2026-11-06, docs/work/2026-11-06-options-tests-move)

- **Krowi_Options' tests on a new game build:** done in `docs/work/2026-11-07-release-gate-suites`. The release gate now requires one green full `/kotest` run per client family on the newest build or later (once per client version), and a green run of every in-game suite; Era, Anniversary and Forever join when KAF's TOC lists them.
- **The section-by-section live steps of KAF's own 22 sections went** (Krowi chose the public smoke): nothing draws KAF's sections in game any more, so a label running into its control, or a control not showing its value, goes unseen by the suite. A KAF-content smoke would need the library's public surface to open a section by id (a tab's `Open` takes one) and a way to read what the page drew without the library's frames.
- **The KAF half of `search-all-none`** (the count of KAF's holiday list through the library's search) is not kept; the count can be checked on KAF's own `Source.Elements` without the library.
## From the category tooltip taint fix (2026-10-23, issue #300, docs/work/300-category-tooltip-taint)

- **Blizzard's tab code still runs tainted** (spec option 3, left for later by Krowi). A click on a Blizzard tab reads two values KAF wrote: the global `AchievementFrameTab_OnClick` (`Gui/Gui.lua:206`) and `AchievementFrame.numTabs`, which KAF raised when it added its own tabs (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:47-62`). So everything Blizzard's Achievements and Guild tabs build is tainted.
  - The fix for #300 only keeps that taint off `GameTooltip`.
  - Removing it means KAF's tabs leave Blizzard's tab strip and KAF stops writing the global. Other tainted writes into Blizzard's frame may remain (`Gui/BlizzardOverrides.lua`, the comment above the chat-link wrappers).
  - That work also drops #300's replacement of `AchievementFrameCategory_StatusBarTooltip`. Blizzard's list reads that global on every fill (`Blizzard_AchievementUI.lua:594`), so while KAF writes it, each fill runs tainted from that line on (the code review of the #300 fix).
  - A third route option 3 as written would not remove: `KrowiAF_CategoriesFrameMixin` shows Blizzard's category list again from KAF's own code when KAF's list hides (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:66, 75`). Blizzard's `AchievementFrameCategories_OnShow` then fills the list and creates its buttons in KAF's execution (the taint review of the #300 fix).
  - **What it may still risk:**
    - A Blizzard leave handler in that window that runs tainted hides `GameTooltip` tainted. If `GameTooltip` still shows another owner's widget tooltip (a map POI, a vignette) at that moment, #300's error can come back once. That is low likelihood, since that owner hides it on its own leave first.
    - The category buttons, Feat of Strength ones included, are not among them: their `OnLeave` was secure in game (`/kaftest tooltip`, 2026-10-24).
    - The achievement, summary and shield buttons are not measured.
- **`addon.TooltipData.Load` stays disabled** (`Krowi_AchievementFilter.lua:52`). It was turned off in 99.6 while #300 was investigated, and #300 turned out not to come from it. Turning it back on is its own work item: its `HookScript` calls on `GameTooltip` run addon code inside Blizzard's tooltip building, which needs a taint review first.

## From the event scheduler work (2026-10-21, docs/work/2026-10-21-event-scheduler)

- **The rest of Midnight from Blizzard's event scheduler, as data.** With `KrowiAF.Enum.EventSource.Scheduler` a scheduled world event is one row (`docs/how-to/add-event.md`).
  - **Next:** Aqir Invasion (POI 9045, listed twice per occurrence under one key, which the cache drops), the three Abundance sites (8525, 8527, 8528) and Void Assaults (8698). Their achievement categories exist and need `:WithId` like Curse Surges' 2571.
  - **Ongoing events:** Saltheril's Soiree, Stormarion Assault, Legends of the Haranir and Vaults of Atal'Utek have no times; the scheduler lists them under `GetOngoingEvents`.
- **Upcoming reminders for scheduled events.** The upcoming path is calendar-only (`Data/EventData.lua` `GetUpcomingCalendarEvents`, `GetNextEventOccurance`), while the scheduler and the fixed schedules (`Data/EventSchedules.lua`, whose arithmetic gives every next start as easily as the window going on) know them.

## From the fixed schedules work (2026-10-21, docs/work/2026-10-21-fixed-event-schedules)

- **The watched families go fixed once their rotation is confirmed** (Krowi, 2026-10-21): Theater Troupe, Grand Hunts, Researchers Under Fire, Dreamsurges, the N'Zoth assaults, Fyrakk Assaults, the Primal Storms (one "Primal Storms" reminder if confirmed random), and Legion Assaults (one reminder without the zone).
  - The watcher (`Data/EventObserver.lua`) prints the order it sees in debug mode, and keeps it per region in `KrowiAF_SavedData.EventObservations`.
  - `/kaftest sources` lists what it learned.
- **The soup moves into `KrowiAF.EventSchedules`,** out of `Data/CustomWidgetEventTimers.lua`, with the events suite's feast-times scenarios moved to the schedules suite.

## From the memory growth work (2026-10-19, docs/work/2026-10-18-memory-growth)

- **Event reminders on Blizzard's event scheduler and fixed schedules, without POI checks** (Krowi, 2026-10-21). Today world events need their POI on the map, asked on every refresh, and the widget-timed ones also need their widget's text.
  - **Which events:** the widget events (Community Feast, Time Rift, Superbloom, Azerothian Archives) and the widget-timed world events (Researchers Under Fire, Dreamsurges, Theater Troupe), in `Data/CustomWidgetEventTimers.lua` and `Data/CustomWorldEventTimers.lua`.
  - **What goes wrong today:** they only appear while the player is in their zone, and they cost about 1.3 KB of garbage per refresh while a POI is on its map or an event is going on.
  - **The direction:**
    - current content from `C_EventScheduler`, which has scheduled and ongoing events with start and end times and an `EVENT_SCHEDULER_UPDATE` event;
    - older content from KAF's own fixed schedules (anchor per region, interval, duration).
  - **First steps:**
    - a proof of concept with the Curse Surges (area POIs 8936-8940), which KAF does not remind of yet;
    - the soup, Community Feast, on a fixed schedule;
    - research whether the soup belongs in Blizzard's world-map Events tab (a taint question) or in a separate addon.
  - **It closes** the open targets `memory/event-refresh-poi-on-map` and `memory/event-refresh-widget-active`.
  - **Midnight is missing:** KAF reminds of no Midnight world event today. `DataAddons/Retail/12_Midnight/EventData.lua` has only Winds of Mysterious Fortune, while Blizzard's Events tab listed Saltheril's Soiree, Stormarion Assault, Legends of the Haranir, Vaults of Atal'Utek, Abundance, Aqir Invasion, Void Assaults and the Curse Surges (2026-10-21).
- **PvP Season 42 has no season data.** In debug mode the chat shows "No season data for PvP Season 42" (`Data/TemporaryObtainable.lua:62`): an achievement points at a season that `KrowiAF.AddSeasonData` never registers (seen 2026-10-21).
- **During-play garbage, measured the same way next:**
  - The world map button recounts the shown map's achievements on every map change: about 100 KB for a zone, 1-3 MB for a continent (`Features/WorldMapButton/ButtonMixin.lua:95-119`).
  - Every open popout redraws all its criteria on every `CRITERIA_UPDATE` (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua:48-64`).
  - The login data load builds a few tables per achievement id (`Data/AchievementCache.lua:104-125`).
- **Small growth on player actions:**
  - `ACHIEVEMENT_EARNED` appends the earned achievement's meta criteria to `criteriaCache` again (`Data/AchievementCache.lua:53, 188`).
  - `newAchievementsEarned` never shrinks (`Data/SavedData/AchievementData.lua:197-199`).
  - `SideButtonSystem:Load` adds two more Show/Hide hooks each time it runs again (`Features/EventReminders/SideButtonSystem.lua:108-121`).
  - `KrowiAF_SavedData.PopoutHideDebug` keeps a stack per achievement ever popped out (`Features/PopOut/AchievementPopout.lua`, `OnPopoutHide`).
- **Saved data no code reads any more**: done; migration 1 of docs/work/2026-11-25-settings-store drops `CalendarEventsCacheTest`, `VerifyHash`, `DFHashVerify` and the other keys its `renames.md` lists.

## From the 103.0 release (2026-10-14)

- **`Benchmark.lua` ships but nothing loads it.** The file is tracked and goes into every release zip, yet no `.toc` line or `Files.xml` names it; it has been so since 97.2. Remove it, or register it behind `addon.Diagnostics.DebugEnabled()` if it is still wanted.

## From the reward preview Escape review (2026-10-13, PR #340)

- **Blizzard's bulk closes leave the achievement window open.** Blizzard calls `CloseAllWindows` on death, on loss of control, at a loading screen and when the store opens.
  - Each call hides `KrowiAF_SpecialFrame` once, and its `OnHide` closes only the addon's topmost registered frame (`Gui/FramesForClosing.lua`). With a side panel, the calendar or the data manager open over the window, the window stays open.
  - That has been so for every registered frame since 101.0.
  - A fix tells a bulk close from an Escape press, for example by closing every registered frame when the call is not the Escape chain's. It gets a scenario in the escape suite.
- **Re-pinning a shown side panel keeps its old place in the Escape order.** `ShowUnpinned` on a panel that is already shown fires no `OnShow`, so moving the reward preview or the guide panel to another row leaves it where it was in `framesForClosing`. Escape may then close the other panel first. A fix raises the frame in the list when it is shown again, through `gui.RegisterSidePanel` or a new `gui:RaiseFrameForClosing`.

## From the achievement guides (2026-10-11, PR #338)

- **About 50 draft translations to review.** Every guide string in the ten non-English locale files is an agent draft:
  - the `Guide ...` and `Show Guide ...` keys;
  - `Map pin`, `Map pin and TomTom`, `Icons` and `Text links`.

  A native speaker checks them, with the game's own terms first: tier, class hall upgrade, Order Resources, waypoint, map pin.
- **The twelve Raise an Army guides.** 60981 to 60992, one per class hall: recruit 20 troops. The same class hall round in step 0 of `docs/work/2026-10-11-achievement-guides/plan.md` measured, in every hall:
  - both troop recruiters with their NPC id, map and spot;
  - the mission table (the Scouting Map, the Priest's Command Map, the Warrior's Eye of Odyn, the Warlock's Dreadscar Battle Plans), because missions wear troops out and free their slots.

  The way into each hall is the first step of its Legendary Research guide (`DataAddons/Retail/07_Legion/GuideData.lua`, `docs/work/2026-10-21-legendary-research-guides`). Unlike those guides this needs a short design look before the data. The builder's steps (`:Travel`, `:Npc`, `:Poi`, `:Area`, `:Criteria`, `:Tip`) have nothing for recruiting: `:Criteria` reads type-198 garrison talents, and these criteria are type 200 (`raw/ZoneDataDecisions.md`). Two things seen in game shape what the guide says: only recruitments since 11.2.7 count (the Paladin showed 1/20 on 60987 despite Legion-era troops), and progress is account-wide (the Paladin saw 7/20 on the Priest's 60988).
  - Saying either is free text, which only a translator can put into the other languages, and Krowi wants no new strings for the CurseForge translators (the analysis in that work item's `spec.md`).
  - The mission tables are server-side objects, so the game names them in no file.

## From the right-click menu fix (2026-10-25, docs/work/2026-10-24-menu-unknown-achievement)

- **7295 (Listen to the Drunk Fish) is in the Shared Mists file but not in the Classic 5.5.4 build** (`DataAddons/Shared/05_MistsOfPandaria/AchievementData.lua:333`; build 5.5.4.70579, looked up 2026-10-25). Shared holds only achievements identical on both clients, so it is a placeholder on Mists and may belong in the Retail file. Check the Classic client's hotfix cache first (`H:\World of Warcraft\_classic_\Cache\ADB\`), then let the `data-verifier` confirm before moving the line.
- **`Verify-AchievementData.ps1` cannot tell which client lacks an id.** For an id the first build lacks it falls back to other builds and products (wowt, wowxptr, wow_beta, every wow_classic*), and `-Build` does not turn that off. It also never reports a missing `:FactionSplit` counterpart, and has no `-Client`. The sweep in that work item's spec went through `.claude/skills/add-zone-data/_lookup_ids.ps1` in 500-id batches instead. A `-Client` switch that checks one client's live build only would answer "is anything in the data missing from this client" directly.
- **A Shared category has no name on Mists.** `DataAddons/Shared/CategoryData.lua:118` names "Cross-Expansion > Zones > Exile's Reach" through `addon.GetAchievmentName(14222)`. That is nil on Mists, which neither knows nor registers 14222, and the Classic category snapshot holds the category. Check whether Mists draws it or skips it as empty, then decide whether it belongs in the Retail tree.

## From the upcoming reminder date fix (2026-10-25, docs/work/2026-10-25-upcoming-reminder-date)

- **The `%c` date format preset prints English day and month names on every client.** `%c` is the C library's own date, and `LocalizeDateFormat` (`Features/EventReminders/AlertSystem.lua`) only replaces `%a %A %b %B` with the addon's translated names.
- **The upcoming chat message says "(In " in English** (`Features/EventReminders/AlertSystem.lua`, `ShowUpcomingCalendarEventChatMessage`). The pop-up already uses `addon.L["In"]`.
- **The upcoming calendar list is built once per session while it is not empty** (`Features/EventReminders/Data/EventData.lua`, `GetUpcomingCalendarEvents`). After an event ends in a long session, its side button can fall back to the upcoming line and show a start in the past behind "In", with an empty countdown.
- **`KrowiAF_GetUtcOffsetSeconds` drops minutes and compares `yday` without the year wrap** (`Data/EventData.lua:11-25`). A player at UTC+5:30 sees calendar times 30 minutes off. A UK player on a CET realm who logs in between 23:00 and 00:00 UTC on 31 December caches an offset of about a year for the session.
- **An escaped `%%A` in a custom date format is replaced too** (`LocalizeDateFormat`): "%%A %d" becomes "%Samstag %d", which `date` reads as `%S`. An edge case.

## From the options window work (2026-10-25, docs/work/2026-10-25-options-revamp)

- **A profile switch leaves most layout settings unapplied until a reload** (found 2026-10-26 while fixing the profile switch error). `RefreshOptions` (`Options/Layout.lua`) calls each setter with the new profile's own value, and most setters return early when `profile.X == value`, which is then always true: the new profile's widths, height, indentation, mouse wheel speeds, calendar button offsets and merge threshold are not applied to the window's frames by the switch (a `/reload` applies them). Only the header, the tabs and the special categories follow. Not verified in game yet. The fix: let `RefreshOptions` apply the frames directly instead of through the setters' change checks. Rechecked 2026-12-04 (deep dive, read in the code): still holds for 17 setters in `Layout.lua` and 2 in `General.lua`, the minimap and world map icons included. The settings store already fires a change event per setting (`addon.Settings.OnChange`) that nothing in the addon listens to, which is the other way to fix it (`docs/codebase-analysis.md` row 51). **Done** in [docs/work/2026-12-05-profile-switch](work/2026-12-05-profile-switch/) through `OnChange`, for 29 settings (Remember Position stays with its row, Krowi 2026-12-06); the settings suite's `profile-switch-*` scenarios.
- **The calendar's First Day of the Week reset with Defaults draws from the wrong day** (found 2026-12-05, code review of docs/work/2026-12-05-profile-switch). The setting's default is -1, which a login or a settings-profile action replaces with the game's first weekday; Defaults writes -1 and the calendar draws with it (`Features/AchievementCalendar/Frame/FrameMixin.lua`) until then. The fix: read -1 as the game's first weekday where the calendar uses it.
- **The ElvUI plugin's "Skin Tutorials" row reports on a frame that no longer exists** (`Plugins/ElvUI.lua:754`, `doSkin.Tutorials`). The plan kept it as ElvUI's own setting; it only told whether KAF skinned its tutorial. Removing it also deletes its string from CurseForge's Plugins namespace. Krowi's call.
- **Explore: give the options window the look of Blizzard's own Settings window** (Krowi, 2026-10-30, "something to explore later"; screenshots of Blizzard's window on Retail and Mists).
  - Blizzard's Options window looks the same on Retail and Mists. It has a gold title strip, Game/AddOns tabs and a search box on top. On the left is a category list under dark header bars (Gameplay, Accessibility, System), with the selected entry underlined in gold. The right side shows a white page title with a red Defaults button and a rule under it. Each row has a gold label and its control in one column: gold checkmarks, an arrow stepper, binding buttons, sliders with arrows and the value. The page has white subsection headers, a thin scroll bar and a red Close button at the bottom.
  - Krowi_Options draws the same on every client from `ButtonFrameTemplate`, `WowScrollBoxList`/`WowTrimScrollBar`, `SearchBoxTemplate` and `UIPanelButtonNoTooltipTemplate` (`Krowi_Options/Window.xml`), with no client branch.
  - Both clients ship the same `Blizzard_Settings_Shared` (`SettingsCategoryListTemplate`, `SettingsListTemplate`). Only `SettingsFrameTemplate` comes from a per-client folder (`Mainline/` or `Classic/`), so a window built on it would match each client by itself.
  - Taint review (2026-10-30, design stage, Retail 12.1.5 and Mists 5.5.4.70631):
    - **Never inherit `SettingsCategoryListTemplate`.** Its `OnLoad` overwrites a file-level `g_selectionBehavior` (`Blizzard_Settings_Shared/Blizzard_CategoryList.lua:4`, set at :243, Mists :210) that Blizzard's own category buttons read on every click. After that, every category click in Esc > Options runs tainted. Blizzard's controls on that page then set CVars and call `SetBinding` tainted. Its list highlight stops following clicks.
    - **Also never inherit** `SettingsCategoryListButtonTemplate`, `SettingsListTemplate`, `SettingsListSearchCategoryTemplate`, any `Settings*ControlTemplate`, `SettingsCheckboxTemplate` or `SettingsListSectionHeaderTemplate`. They touch `SettingsTooltip`, `SettingsCallbackRegistry` and `SettingsPanel`, and need Blizzard `Setting` objects.
    - **Also avoid** the `KeyBindingFrameBinding*` templates (Blizzard's global `KeybindListener`) and `UIPanelButtonTemplate`. On Retail its `OnLeave` hides GameTooltip on every mouse-leave, the #300 path.
    - **Safe:**
      - `SettingsFrameTemplate`, with its `ClosePanelButton` set to a plain `Hide`;
      - `NineSlicePanelTemplate` with layout `ButtonFrameTemplateNoPortrait`;
      - `FlatPanelBackgroundTemplate`;
      - `MinimalTabTemplate`;
      - `UIPanelButtonNoTooltipTemplate`, which has the same red art;
      - the `Options_*` atlases (`Options_CategoryHeader_1..3`, `Options_List_Active`, `Options_List_Hover`, `Options_HorizontalDivider`, `Options_InnerFrame`) in Krowi_Options' own row templates, as `Rows.xml` already does for the checkbox.
    - **Keep our own code:** `RowMixins.lua`, the key capture, `Krowi_Tooltip` and our own scroll lists.
    - **When built:** a lint rule against `inherits="Settings…"` other than `SettingsFrameTemplate`. Check in game: open KAF's window, then click several categories in Esc > Options; the highlight must follow each click.

## From the help picture margins (2026-10-30, docs/work/2026-10-26-help-picture-margins, PR #376)

- **A margin's size in UI units grows as a picture is scaled down** (code review of PR #376). `Make-HelpPictures.ps1` takes a picture's natural size from its whole output, the 50 px margins included, divided by the scale. So Window, scaled to about 0.84, has a margin of about 50 units in the enlarged view, against 42 for a tooltip at full size. Not visible in the pane so far. The fix: add the margins in UI units after the frame part is converted.
- **Rounding can push a picture taken in parts past `-MaxSide`** (same review). Each part's draw height is rounded on its own, so a picture whose scale was fitted to exactly 1024 px can come out at 1025 and be padded to a 2048 texture. No picture is near it now (Colors is 362 px high). The fix: floor the parts' sizes, or fit the scale after rounding.

## From the Y binding fix (2026-10-26, issue #197, docs/work/197-reopen-where-left-off)

- **Blizzard's toggle always opens Blizzard's own Achievements tab** (spec option 4, left for later by Krowi, 2026-10-26).
  - The addon's replacement of `AchievementFrame_ToggleAchievementFrame` (`Gui/BlizzardOverrides.lua:33-49`) calls `AchievementFrameTab_OnClick(1)` on every open.
  - Toasts, chat links and a Y still on Blizzard's Toggle Achievements go through it, so they never reopen the addon's tab and the achievement the player left.
  - The fix: open the addon's last tab and view instead while Blizzard's tab is hidden. It changes a replaced Blizzard global for every way into the window, so it needs a taint review.
- **Existing accounts keep Blizzard's Y** (spec option 1, not taken, 2026-10-26).
  - The move of Y took on no account: since 11.2.7 and 5.5.1 its API is gone, and before that it ran before the key bindings were loaded.
  - So every current player whose Y is still Blizzard's keeps seeing #197 until they press Bind to Y.
  - If reports continue, a migration in `Settings/Migrations.lua` can set `FirstTimeSetUp.YBindingPending` once for accounts that already have `AchievementTabsSwitched`.

## From the Active events chat fix (2026-10-28, docs/work/2026-10-28-active-events-chat-repeat)

- **The "Upcoming Calendar Events:" chat header can print with no line under it** (`Features/EventReminders/AlertSystem.lua`, `ShowUpcomingCalendarEventChatMessage`). It prints before the occurrence check and before the window check, the shape the active events' header had. It does not repeat in practice, because the record is set whenever an occurrence exists; the fix is the same move: print it with the first line.
- **An active event's reminder record keeps the first end it saw** (code review, 2026-10-28). `ShowActiveEventChatMessage` and `ShowActiveEventPopUp` update a record only while it holds the placeholder, and `ForgetEndedReminders` drops it once that end passes. A widget-timed world event read as "5 min" while up to 59 s more are left, or a realm clock that steps back on zoning, gets a second reminder (header, line, pop-up) for the same occurrence. Following the end on every pass instead would swallow the next occurrence of an event whose windows touch, so the fix needs the occurrence's start, which not every source gives.
- **An event whose end is the current second prints "Name ()"** (code review, 2026-10-28): the check is `>=`, and `GetSecondsLeftFormattedText(0)` is empty. Only when the second ticks between the read of the events and the read of the clock in `Refresh`.

## From the options markers (2026-11-01, docs/work/2026-10-31-options-markers)

Code review findings, deferred because none is Important and a fix would need the in-game runs again.
- **The `toggle-reset` screenshot does not show the arrow**: the step clicks it and leaves the row inside `Run`, before the capture. The fix: a separate step that enters the row and is captured with the arrow shown.

## From the options widths (2026-11-02, docs/work/2026-11-02-options-widths)

- **A field on Blizzard's achievement frame** (taint review, older than this work): `Gui/Gui.lua:117` sets `AchievementFrame.ResetPosition`, which the window's Reset position button calls (`Options/Layout.lua:697`). That breaks the rule against fields on Blizzard's frames. The fix: put `ResetAchievementWindowPosition` on `addon.Gui` and call it from the option, as its own work item.
- **The saved window width is written and never read** (code review): `lib.SetShared("Size", ...)` still stores the width, which the window now takes from the game's. Harmless; drop it with the next change to the saved shape. The removed `HeadingLines` and `ControlsFromCentre` keys were never released, so only test installs hold them.

## From the side button anchor fix (2026-11-04, docs/work/2026-11-04-side-button-anchor)

Older than the fix, found by its taint review and code review.
- **With ElvUI or GW2_UI skins, the side buttons stay beside the achievement window when their anchor is the world map** (`Plugins/ElvUI/EventReminders.lua`, `Plugins/GW2_UI/EventReminders.lua`, `SkinSideButton`). Each plugin's `SkinSideButton` places the first button at `AchievementFrame`'s top right on every `Refresh`, whatever Side Button Anchor says; EllesmereUI reads `GetAnchor()` and places them right. The fix: anchor to `addon.Gui.EventReminderSideButtonSystem:GetAnchor()`, with offsets checked on the world map in game, since 5 and 6 (13 on Classic) were set for the achievement window.

## From the Event reminders move (2026-11-12, docs/work/2026-11-12-event-reminders)

Older than the move, which changed no behaviour; found by its taint review and code review.
- **The pop-ups' follow mode registers with Blizzard's `AlertFrame`** (`Features/EventReminders/AlertSystem.lua:224`, `AlertFrame:AddQueuedAlertFrameSubSystem`), which the workspace rules forbid since #188: closing the What's New splash then updates the objective tracker tainted. Rebuilding it changes how the pop-ups sit under ElvUI, GW2_UI, EllesmereUI and Dominos Roll, so it needs those addons in game (spec, option 5).
- **A feature switched on without a reload runs its setters' code that never started** (the independent evaluation, 2026-11-12; the same for all four features). The registry greys rows by the profile's switch (`Features.lua`), not by whether the feature started, so after ticking Enable the rows are live until the reload. For Event reminders: a per-event toggle, a time line or the date format redraws side buttons on an open window (`EventOptions.lua`, `Options.lua` setters), and Side Buttons Beside hooks the new window, whose next show starts the refresh without an alert container; with no `KrowiAF_SavedData.ActiveEventPopUpsShown` yet, each tick then errors in `ForgetEnded` (`AlertSystem.lua`). The fix: grey the rows by `IsStarted` as well until the reload, in the registry, for every feature.
- **A switched-off feature's All/None buttons and grid row labels stay bright** (look gate, 2026-11-12, review-options.md row 29). Krowi_Options greys an option row while its option is disabled, but not a family row (`Sub`, `RowMixins.lua` `SubRowMixin`) whose members are all disabled, nor a grid row's label. All/None skip disabled members, so they change nothing. The fix belongs in Krowi_Options: grey a `Sub` row whose members are all disabled, and a grid row's label with its boxes.
- **A per-event toggle redraws the side buttons from the events cached at the last refresh** (`Features/EventReminders/EventOptions.lua`). Turning an event on shows its button only after the next refresh, up to Refresh interval seconds later.

## From the Overview cards (2026-11-02, docs/work/2026-11-02-overview-cards)

Code review findings, deferred because Krowi found the cards right in game (2026-11-03) and no hitch showed.
- **Card thumbnails:** Overview loads the 15 sections' full help pictures (11.5 MB of TGA) for crops 200 x 86, and Reward preview's `CardPart` (Y = 0.74, `Options/Window/Map.lua`) fits only today's `RewardPreview.tga`: a remade picture can put the zoom buttons or the title on the card, and no check notices. Small copies made for the cards by `Make-HelpPictures.ps1` fix both, and the `CardPart` with them.
- **The card's sizes stand twice** (the Krowi_Options library, `RowFrames.lua` and `RowMixins.lua`, in `Krowi_Libraries`): the picture area's 86, the line's offset and the NEW label's offsets in the builder, `pictureHeight`, `lineGap`, `cardTextInset` and `nameTop` in the mixin. A change to one side stretches the pictures or moves NEW off the name line. The fix: `CardMixin:Init` sets those sizes and anchors from the mixin's values.

## From the merged category headers (2026-12-25, docs/work/2026-12-24-merged-category-headers)

- **A row expanded at the edge of the list is not scrolled into view.** `KrowiAF_AchievementsFrameMixin:ScrollToNearest` passes an achievement to `FindFrameElementDataIndex`, which compares frames (`ScrollBoxListView.lua`), so it always gets nil and returns early. `FindElementDataIndex` looks like the intended call. Fixing it changes what a click and the expand options do, so it needs a look in game.

## From one place that counts (2026-12-26, docs/work/2026-12-26-one-place-that-counts)

- **An error in a delayed refresh blocks the later ones until a reload.** Krowi_Util's `DelayFunction` clears its entry only after the function returned, so a redraw that stops ("script ran too long" in combat) leaves every later filter click without one. The fix belongs in Krowi_Util: clear the entry before the call.
- **Include All before the window was ever opened** empties the saved list but leaves `IsExcluded` on the achievements until a reload, since no tab is selected yet to find them in.

## From the modern window for players (2026-12-29, docs/work/2026-12-29-modern-window-for-players)

- A pinned reward preview (`Features/RewardPreview/Window.lua`) stays beside its row when the list scrolls that row away or gives it another achievement; the guide panel closes then (`Features/AchievementGuides/Panel.lua`, `OnUpdate`). In both windows.