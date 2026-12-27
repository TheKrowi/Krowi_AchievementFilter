# Rebuild suggestions for Krowi_AchievementFilter

**These are proposals for Krowi to approve or reject.** The table under *Topics and status* says what is done, partly done, open or rejected.

**Keeping it current.** A work item that does all or part of a suggestion sets its status and note in the table before it closes, and adds a **Now in the legacy addon** line to the suggestion when the behaviour it describes changed. Work that changes what the player sees and matches no suggestion gets a new item with the next free number (S-068 to S-070 are the first), in its topic, with its status. A suggestion is never deleted; a rejected one keeps its text with Krowi's reason in the note.

**Where it comes from.** The legacy audit ("the inventory") on branch [`analysis/2026-12-08-data-inventory`](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/analysis/2026-12-08-data-inventory/analysis/data-inventory/SUMMARY.md), a snapshot of the addon at commit `cab85000` of `main`. Its slice files, `MIGRATIONS.md` and the candidates stay on that branch and are not kept current; the `file:line` citations below point into that commit, and line numbers drift as `main` moves. S-001 to S-067 come from the 78 suggestion candidates of the twelve slices ([`work/candidates-raw.md`](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/analysis/2026-12-08-data-inventory/analysis/data-inventory/work/candidates-raw.md)). Candidates that propose the same change, or describe the same current behaviour, are merged, and every source id is listed. Where the workers proposed different fixes for the same behaviour, the fixes are listed as options; no new one is made up. The result is 67 suggestions, grouped by what the player sees.

Every source candidate is player-facing, so none is dropped (see the end). Entry ids (`ROOT-144`, `SV-C03`) point into the branch's slice and category files, migration ids `M-nnn` into its [`MIGRATIONS.md`](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/analysis/2026-12-08-data-inventory/analysis/data-inventory/MIGRATIONS.md); a slice id such as `SV-M37` points at a source item not yet merged there. The file was first written at `71729da4`; ten merges later, the suggestions whose current behaviour changed were rewritten in place. It moved to `main` on 2026-12-09, with the status table and S-068 to S-070.

## Topics and status

Status: **Open**, **Partly done** (the note says which part), **Done** (the note links the work), **Rejected** (the note gives Krowi's reason). A suggestion's text below keeps the behaviour it was written against; this table is where its status lives.

| Topic | Id | Suggestion | Status | Note |
|---|---|---|---|---|
| Window and navigation | [S-001](#s-001-tabs-remembered-by-addon-and-tab-name-and-kept-while-their-addon-is-disabled) | Tabs remembered by addon and tab name, and kept while their addon is disabled | Open | for the rebuild (Krowi, 2026-12-09: "S-002 now, S-001 later"); today only Blizzard's and KAF's own tabs register, so no tab moves |
|  | [S-002](#s-002-the-first-run-tab-swap-and-y-key-for-every-profile) | The first-run tab swap and Y key for every profile | Done | the defaults give KAF's tab, existing profiles kept by migration 5 ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-09-tabs-every-profile)) |
|  | [S-003](#s-003-remember-where-the-player-was) | Remember where the player was | Open |  |
|  | [S-004](#s-004-a-modifier-click-with-no-action-bound-still-selects-the-row) | A modifier click with no action bound still selects the row | Open |  |
|  | [S-005](#s-005-the-text-window-and-the-floating-tooltip-stay-where-they-were-moved) | The text window and the floating tooltip stay where they were moved | Open |  |
|  | [S-006](#s-006-remember-frame-position-off-means-the-default-place) | "Remember frame position" off means the default place | Open |  |
|  | [S-007](#s-007-the-summarys-latest-achievements-list-keeps-its-border) | The Summary's latest-achievements list keeps its border | Open |  |
|  | [S-008](#s-008-time-limited-and-recently-added-kept-current-during-a-session) | Time Limited and Recently Added kept current during a session | Open |  |
|  | [S-009](#s-009-every-registered-achievement-reachable-from-a-kaf-tab) | Every registered achievement reachable from a KAF tab | Open |  |
|  | [S-010](#s-010-on-classic-one-click-opens-the-filter-and-options-menus) | On Classic, one click opens the filter and options menus | Open |  |
| Filters and search | [S-011](#s-011-the-sort-by-default-shown-as-picked-in-every-language) | The Sort By default shown as picked, in every language | Open |  |
|  | [S-012](#s-012-each-special-category-has-its-own-filter-defaults) | Each special category has its own filter defaults | Open |  |
|  | [S-013](#s-013-faction-filters-that-keep-the-players-choice) | Faction filters that keep the player's choice | Open |  |
|  | [S-014](#s-014-one-switch-for-placeholder-achievements) | One switch for placeholder achievements | Open |  |
|  | [S-015](#s-015-the-list-follows-a-filter-profile-switch-at-once) | The list follows a filter profile switch at once | Done | [work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-26-one-place-that-counts) |
|  | [S-016](#s-016-say-what-the-all-tabs-filters-change) | Say what the "all tabs" filters change | Open |  |
|  | [S-017](#s-017-criteria-search-with-current-texts) | Criteria search with current texts | Open |  |
|  | [S-018](#s-018-number-of-search-previews-applies-without-a-reload) | Number of search previews applies without a reload | Open |  |
| Tracking and watch list | [S-019](#s-019-watch-list-per-character-and-per-account-at-once) | Watch List: per character and per account at once | Open |  |
|  | [S-020](#s-020-watched-and-excluded-achievements-survive-a-gap-in-the-data) | Watched and excluded achievements survive a gap in the data | Open |  |
|  | [S-021](#s-021-shift-click-paste-or-track-said-in-the-options) | Shift click: paste or track, said in the options | Open |  |
| Event reminders | [S-022](#s-022-when-an-event-starts-reminders-independent-of-the-login-reminders) | "When an event starts" reminders independent of the login reminders | Open |  |
|  | [S-023](#s-023-upcoming-holidays-refreshed-during-the-session) | Upcoming holidays refreshed during the session | Open |  |
|  | [S-024](#s-024-already-reminded-records-kept-for-the-session-only) | "Already reminded" records kept for the session only | Done | only in memory since [#522](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/522) ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-08-event-reminder-lists)) |
|  | [S-025](#s-025-say-when-a-reminder-setting-needs-a-reload-or-apply-it-live) | Say when a reminder setting needs a reload, or apply it live | Open |  |
|  | [S-026](#s-026-side-button-menu-stop-tracking-at-once-and-a-title-for-holidays) | Side-button menu: Stop tracking at once, and a title for holidays | Open |  |
|  | [S-027](#s-027-upcoming-chat-lines-translated-and-complete) | Upcoming chat lines translated and complete | Open |  |
|  | [S-028](#s-028-a-linked-event-toggle-shows-its-true-state) | A linked event toggle shows its true state | Open |  |
| Tooltips | [S-029](#s-029-exclude-from-points-tooltip-always-honoured) | "Exclude from points tooltip" always honoured | Open |  |
|  | [S-030](#s-030-the-other-faction-line-has-its-own-icon-option) | The "Other faction" line has its own icon option | Open |  |
|  | [S-031](#s-031-most-progress-labels-the-faction-as-earned-by-does) | "Most progress" labels the faction as "Earned by" does | Open |  |
|  | [S-032](#s-032-transmog-objective-lines-filled-in-place) | Transmog objective lines filled in place | Done | [work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-25-transmog-tooltip-place) |
|  | [S-033](#s-033-added-in-version-for-achievements-not-in-the-data) | "Added in version" for achievements not in the data | Open |  |
|  | [S-034](#s-034-not-earned-by-shows-the-names-on-english-clients-too) | "Not earned by" shows the names on English clients too | Done | [#527](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/527) ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-09-locale-one-file)) |
|  | [S-035](#s-035-options-that-change-nothing-unit-item-and-spell-tooltip-criteria-and-the-collections-setting) | Options that change nothing: unit, item and spell tooltip criteria, and the Collections setting | Open |  |
| Calendar | [S-036](#s-036-the-calendar-and-the-last-completed-list-show-this-characters-earns) | The calendar and the last-completed list show this character's earns | Open |  |
|  | [S-037](#s-037-no-error-when-an-achievement-is-earned-while-a-calendar-day-is-selected) | No error when an achievement is earned while a calendar day is selected | Open |  |
|  | [S-038](#s-038-a-locked-calendar-redrawn-on-reopen) | A locked calendar redrawn on reopen | Open |  |
|  | [S-039](#s-039-first-weekday-an-explicit-game-default) | First weekday: an explicit "Game default" | Open |  |
| Settings and profiles | [S-040](#s-040-points-format-default-on-the-right-choice-or-on-none) | Points format: "(default)" on the right choice, or on none | Open |  |
|  | [S-041](#s-041-date-format-custom-keeps-the-current-format) | Date format: "Custom" keeps the current format | Open |  |
|  | [S-042](#s-042-the-minimap-icon-stays-where-it-was-dragged-whatever-the-profile) | The minimap icon stays where it was dragged, whatever the profile | Open |  |
|  | [S-043](#s-043-slider-limits-and-reload-markers-that-stay-as-set) | Slider limits and reload markers that stay as set | Open |  |
|  | [S-044](#s-044-each-remembered-place-and-list-has-one-scope-matching-its-toggle) | Each remembered place and list has one scope, matching its toggle | Open |  |
|  | [S-045](#s-045-the-legacy-settings-imported-once-never-a-failure-that-repeats) | The legacy settings imported once, never a failure that repeats | Open |  |
|  | [S-046](#s-046-the-profile-choice-follows-the-character-through-a-rename-or-transfer) | The profile choice follows the character through a rename or transfer | Open |  |
|  | [S-047](#s-047-the-options-windows-reload-bar-goes-away-when-nothing-needs-a-reload) | The options window's reload bar goes away when nothing needs a reload | Open |  |
|  | [S-048](#s-048-no-silent-change-of-a-dropdowns-value-when-a-page-is-opened) | No silent change of a dropdown's value when a page is opened | Open |  |
|  | [S-049](#s-049-the-options-windows-width-saved-and-used-or-not-saved) | The options window's width: saved and used, or not saved | Open |  |
|  | [S-050](#s-050-search-all-tabs-follows-what-is-visible) | "Search all tabs" follows what is visible | Open |  |
| Saved data and characters | [S-051](#s-051-diagnostics-only-when-the-player-turns-them-on) | Diagnostics only when the player turns them on | Partly done | Pop Out logs gone ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-07-saved-data-owners)); the taint probe still runs for everyone |
|  | [S-052](#s-052-deleting-a-character-removes-everything-kept-for-it-ignore-says-what-it-keeps) | Deleting a character removes everything kept for it; Ignore says what it keeps | Done | Delete removes the Watch List marks too ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-07-saved-data-owners)) |
|  | [S-053](#s-053-no-guid-parts-in-place-of-a-characters-name-and-realm) | No GUID parts in place of a character's name and realm | Open |  |
|  | [S-054](#s-054-importing-over-an-existing-character-replaces-it) | Importing over an existing character replaces it | Open |  |
|  | [S-055](#s-055-data-manager-the-tooltip-boxes-greyed-while-ignore-is-ticked) | Data Manager: the tooltip boxes greyed while Ignore is ticked | Open |  |
|  | [S-067](#s-067-old-saved-data-converted-best-effort-never-a-session-on-stand-ins) | Old saved data converted best effort, never a session on stand-ins | Open |  |
|  | [S-068](#s-068-one-owner-per-saved-variable-characters-stored-by-a-short-id) | One owner per saved variable, characters stored by a short id | Done | [#511](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/511), [#514](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/514), [#518](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/518), [#520](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/520); not released yet |
| Plugins and skins | [S-056](#s-056-rename-exploration--dragon-isles-does-what-it-says-or-goes) | "Rename Exploration > Dragon Isles" does what it says, or goes | Open |  |
|  | [S-057](#s-057-gw2_ui-661-accepted-as-the-stated-minimum) | GW2_UI 6.6.1 accepted as the stated minimum | Partly done | the stated minimum, now 12.0.0, is accepted ([#542](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/542) and its follow-up); Instance Achievement Tracker's version is still compared the old way |
| Other | [S-058](#s-058-pop-outs-of-a-removed-achievement-and-with-persistence-off) | Pop Outs of a removed achievement, and with persistence off | Open |  |
|  | [S-059](#s-059-open-pop-outs-saved-per-character) | Open Pop Outs saved per character | Open |  |
|  | [S-060](#s-060-resizing-the-reward-preview-does-not-push-its-starting-width-and-height-out-of-range) | Resizing the reward preview does not push its Starting Width and Height out of range | Open |  |
|  | [S-061](#s-061-the-transmog-sets-entry-only-when-a-set-is-usable) | The Transmog Sets entry only when a set is usable | Open |  |
|  | [S-062](#s-062-the-map-verifier-out-of-the-player-build) | The Map Verifier out of the player build | Open |  |
|  | [S-063](#s-063-test-commands-and-their-login-hooks-out-of-the-player-build) | Test commands and their login hooks out of the player build | Open |  |
|  | [S-064](#s-064-a-way-to-clear-debug-data) | A way to clear debug data | Open |  |
|  | [S-065](#s-065-an-undo-journal-for-every-in-game-test-that-changes-the-players-state) | An undo journal for every in-game test that changes the player's state | Open |  |
|  | [S-066](#s-066-complete-translations-or-say-which-parts-are-english) | Complete translations, or say which parts are English | Partly done | KAF's texts in all 11 languages, held by the `locale-complete` and `locale-missing` lint rules ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-09-locale-one-file)); Krowi_Util still lacks five languages |
|  | [S-072](#s-072-the-login-load-never-stops-the-game-whatever-the-target-frame-rate) | The login load never stops the game, whatever the target frame rate | Done | ([work](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/568-target-fps-zero)) |
| Localization | [S-069](#s-069-texts-nothing-shows-removed) | Texts nothing shows removed | Done | [#525](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/525), [#526](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/526); not released yet |
|  | [S-070](#s-070-one-locale-file-per-language-only-the-players-own-loaded) | One locale file per language, only the player's own loaded | Done | [#527](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/527), [#528](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/528); not released yet |

## Window and navigation

### S-001 Tabs remembered by addon and tab name, and kept while their addon is disabled
- **Sources:** ROOT-C01, SET-C04, SV-C03, DATA-C01, DATA-C07
- **Current behaviour:**
  - Three settings store a tab as a list position, per options profile:
    - `window.microButtonTab` and `window.tabPriority.tab` index the account-wide `KrowiAF_SavedData.Tabs` (ROOT-144, SET-143, SET-150; `Settings/Declarations.lua:104,111`);
    - `categories.shownOnTab` indexes `addon.TabsOrder` (SET-157, DATA-050; `Data/SpecialCategories.lua:322-329`, `Options/Layout.lua:268-269`).
  - The first tab-list read of a session deletes the order, the visibility and the `Tabs` and `TabKeys` rows of every tab whose addon is not loaded, then renumbers the rest (M-017; `Gui/Gui.lua:326-355`, `SavedVariables/SavedData.lua:214-222`). Only addons the current options profile saved an order for are reached (SV-C03). Later tabs move up, and the saved positions then point at another tab. Only a position past the end is repaired (M-032).
  - Tab labels in `TabKeys` are localised once and never refreshed (`Api/TabDataApi.lua:34`).
  - Defaults sets the micro button to index 1, which on a new install is Blizzard's tab.
- **Proposed behaviour:**
  - Store every tab choice as addon name plus tab name: micro button, tab priority, special-category visibility and order.
  - Keep a missing addon's tab settings, and skip them while it is absent.
  - Build labels at display time.
  - Defaults gives what a new install gives: this addon's Achievements tab for the micro button, Expansions for tab priority.
- **Why more intuitive for the player:**
  - The micro button, the minimap icon and the "show Watch List on this tab" choices keep pointing at the tab the player picked when a plugin is disabled, removed or added.
  - Disabling a plugin for one login no longer resets its tab's place and visibility.
  - Labels follow the game language.
- **Impact on existing saved data:** yes. Convert each saved index once to the tab it points at now, through `KrowiAF_SavedData.Tabs[index]` and `addon.TabsOrder[index]`.
- **Risk:**
  - A saved index that has already drifted is carried over as the wrong tab.
  - A removed plugin's rows stay in the saved data unless something cleans them up explicitly.

### S-002 The first-run tab swap and Y key for every profile
- **Sources:** SV-C02
- **Current behaviour:** the swap of KAF's and Blizzard's Achievements tabs, and the micro-button tab, are written into the current options profile only, while the "done" mark is account-wide (M-018; `Gui/Gui.lua:357-371,388-394`). Characters on another profile keep Blizzard's tab on the micro button (default `window.microButtonTab = 1`, `Settings/Declarations.lua:104`).
- **Now in the legacy addon:** the swap is gone; the defaults themselves put KAF's Achievements tab first and on the micro button, found by name in the saved tab list (`Api/TabDataApi.lua`, `SetAchievementsTabDefaults`), so every new or reset profile starts as a new install does. Migration 5 wrote the old defaults into every profile that existed before, so those show what they showed (Krowi, 2026-12-11, D1 B). The Y key was already account-wide. docs/work/2026-12-09-tabs-every-profile.
- **Proposed behaviour:** the first-run defaults apply to every profile, or the default order itself puts KAF's tab where the swap puts it.
- **Why more intuitive for the player:** every character opens the same window from the micro button and Y.
- **Impact on existing saved data:** profiles without saved `tabs.order` entries would change behaviour; saved entries stay.
- **Risk:** a player who deliberately uses Blizzard's tab on a second profile keeps it only where they saved it.

### S-003 Remember where the player was
- **Sources:** WIN-C01
- **Current behaviour:** the selected tab, each tab's selected category and achievement, the expanded category branches and the scroll positions last only for the session (WIN-023, WIN-024, WIN-030, WIN-043, WIN-045). The categories' scroll restore reads a value that nothing writes (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:57-65`).
- **Proposed behaviour:** keep them per character across reloads and logins, unless `window.resetViewOnOpen` is on.
- **Why more intuitive for the player:** after a reload the window opens where the player left it, not on the first category.
- **Impact on existing saved data:** new saved data only; nothing to convert.
- **Risk:** players used to a fresh start after a reload would need the reset option. A saved achievement or category that no longer exists must fall back cleanly.

### S-004 A modifier click with no action bound still selects the row
- **Sources:** WIN-C09
- **Current behaviour:** while any modifier is held, a left click on a row does nothing when no modifier action is bound to it (WIN-007).
- **Proposed behaviour:** fall back to selecting the row.
- **Why more intuitive for the player:** a stray Ctrl or Alt does not make the list feel unresponsive.
- **Impact on existing saved data:** none.
- **Risk:** a feature that expects every modified click (Slots `RowModifiers`) must still get it first.

### S-005 The text window and the floating tooltip stay where they were moved
- **Sources:** DATA-C05
- **Current behaviour:** the text window recentres on every show, and its drag is never saved (DATA-082, DATA-100; M-027). The floating achievement tooltip keeps its drag for the session only (DATA-074).
- **Proposed behaviour:** keep both where the player last moved them, like the achievement window and the calendar, behind the same "remember position" choice.
- **Why more intuitive for the player:** a window the player moved jumps back.
- **Impact on existing saved data:** the constant `TextFrame` entry can be replaced or dropped.
- **Risk:** a window remembered off-screen after a resolution change needs a reset.

### S-006 "Remember frame position" off means the default place
- **Sources:** SET-C08
- **Current behaviour:** with "Remember frame position" off, the window and the calendar still open at their last saved place, which is account-wide. Only new drags are not saved, and turning the option off resets the place (SET-146, SET-147; `Gui/Gui.lua:439-452`, `Gui/MovableFrames.lua:49-56`).
- **Proposed behaviour:** off means the default place on every open, and the setting and the place have the same scope (see S-044).
- **Why more intuitive for the player:** the option's name then says whether the window comes back where it was left.
- **Impact on existing saved data:** none; saved places stay for when it is on.
- **Risk:** players who moved the window once and then turned the option off would see it at the default place.

### S-007 The Summary's latest-achievements list keeps its border
- **Sources:** WIN-C06
- **Current behaviour:** once the calendar's side list has asked to hide its border, the Summary's latest-achievements list does not get its border back after it was once empty (WIN-037; `Features/AchievementCalendar/SideFrame/SideFrameMixin.lua:31`).
- **Proposed behaviour:** each list keeps its own border choice.
- **Why more intuitive for the player:** the Summary looks the same whether or not the calendar was opened.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### S-008 Time Limited and Recently Added kept current during a session
- **Sources:** DATA-C03
- **Current behaviour:**
  - Time Limited is filled once at the end of the login load. Later only holidays found late are added, and nothing is removed (DATA-052; `Data/SpecialCategories.lua:104-152`).
  - Recently Added holds only the achievements of the exact running patch x.y.z (`Data/SpecialCategories.lua:246-259`).
- **Proposed behaviour:**
  - Recompute Time Limited when an obtainable window starts or ends, or at each window open.
  - Let Recently Added cover the current major.minor patch line, or the newest patch with data.
- **Why more intuitive for the player:**
  - An event that ended mid-session stays listed as time limited until a reload.
  - On a client hotfix (x.y.z+1) without new achievements, Recently Added is empty.
- **Impact on existing saved data:** none.
- **Risk:** minor; a longer Recently Added list.

### S-009 Every registered achievement reachable from a KAF tab
- **Sources:** BULK-C04
- **Current behaviour:** 89 Retail and 31 Classic achievements are registered but placed in no category of the Expansions, Events, PvP or Specials tabs (BULK-005), for example 879, 886-888, 1436 and 2097.
- **Proposed behaviour:** place each in a category, or list them in an "Uncategorized" category, so that search and filters can lead to them.
- **Why more intuitive for the player:** an achievement found by search has a place to open.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-010 On Classic, one click opens the filter and options menus
- **Sources:** LIBS-C02
- **Current behaviour:** on Classic, `lib:Toggle` hides `DropDownList1` whenever any dropdown is open, Blizzard's or another addon's, instead of opening KAF's menu (`Libs/Krowi_Menu/Krowi_Menu.lua:105-111`). The player has to click twice.
- **Proposed behaviour:** a second click closes only KAF's own menu. When another dropdown is open, the same click closes it and opens KAF's menu.
- **Why more intuitive for the player:** one click on the filter button always opens the filter menu.
- **Impact on existing saved data:** none.
- **Risk:** none found.

## Filters and search

### S-011 The Sort By default shown as picked, in every language
- **Sources:** ROOT-C02, WIN-C03
- **Current behaviour:** the default `SortBy.Criteria` is the game's translated word for "Default" (`CHAT_DEFAULT`, `Filters.lua:36`, `Localization/Shared.lua:124`). The menu writes and checks the key `'Default'` (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:194`, `Libs/Krowi_Menu/Krowi_MenuBuilder.lua:40-43`) (ROOT-087, WIN-068). Hypothesis (ROOT-087): where that word is not "Default", the untouched default sorts as Default but no Sort By choice shows as picked.
- **Proposed behaviour:** store a language-neutral value for every sort choice, the default included (a number by name, per the repo's dropdown rule), and show "Default" as picked.
- **Why more intuitive for the player:** the Sort By menu shows the order in use from the first open, in every language.
- **Impact on existing saved data:** yes. The saved Criteria strings (`'Default'`, `'Name'`, `'Completion'`, `'ID'`, `'Points'` and translated defaults) need converting. A translated value reads as Default.
- **Risk:** a translated value the conversion misses resets that player's sort to Default.

### S-012 Each special category has its own filter defaults
- **Sources:** ROOT-C03
- **Current behaviour:** Current Zone and Selected Zone have "Tracking" on by default only because they share one default table with Tracking Achievements (ROOT-067, ROOT-086; `Filters.lua:64-73`).
- **Proposed behaviour:** give each special category its own deliberate defaults. Krowi decides whether tracking achievements show in the two zone categories.
- **Why more intuitive for the player:** what the zone categories show by default becomes a choice, and the filter menu shows it.
- **Impact on existing saved data:** profiles hold only differences (M-054), so a changed default changes what every player sees who never touched it.
- **Risk:** if the default goes to off, players see fewer achievements in Current Zone and Selected Zone without having changed anything.

### S-013 Faction filters that keep the player's choice
- **Sources:** ROOT-C04, SV-C09
- **Current behaviour:**
  - With "Reset faction filters" on (the default), the first opening of the window in each session sets the faction filters of the current filter profile to the character's faction, in every scope. The change is saved (M-026; `Filters.lua:93-110`).
  - A faction filter set by hand lasts only until the next session.
  - Alliance and Horde characters that share a filter profile overwrite each other's faction choice.
  - The faction is read once at load (ROOT-007). Hypothesis (ROOT-C04): a Pandaren who picks a faction in that session gets both faction filters off until a reload.
- **Proposed behaviour,** two options from the workers:
  - (a) reset only when the character's faction differs from the one the filters were last set for, and read the faction when the reset runs (ROOT-C04);
  - (b) keep the faction filter per character, or work out "my faction" at run time without writing it into the shared profile (SV-C09).
- **Why more intuitive for the player:** a faction filter set by hand stays, one character no longer changes another's view, and a new Pandaren faction is picked up at once.
- **Impact on existing saved data:** (a) needs a new saved value, the faction the filters were last reset for, per filter profile or per character. (b) can drop the saved `Faction` values or keep them as the hand-set value.
- **Risk:** under (a), players who share one filter profile between Alliance and Horde characters still get a reset on every switch. Under (b), players who rely on the automatic switch per character get it at run time instead; no stored choice is lost that is not overwritten today.

### S-014 One switch for placeholder achievements
- **Sources:** ROOT-C06
- **Current behaviour:** placeholders show only when the account option `advanced.placeholdersFilter` is on and the filter menu's "Show placeholders" checkbox is on (ROOT-092; `Filters.lua:266-271`). The checkbox only appears while the option is on.
- **Proposed behaviour:** a single switch.
- **Why more intuitive for the player:** one place to look when upcoming achievements do not show.
- **Impact on existing saved data:** merge the two values: on only when both are on.
- **Risk:** none found.

### S-015 The list follows a filter profile switch at once
- **Sources:** WIN-C02
- **Current behaviour:**
  - Tab buttons keep the filter tables of the profile that was active when the window loaded (WIN-025).
  - After a filter profile switch, copy or reset, the list keeps filtering with the old values while the filter menu shows the new ones.
  - The buttons are made only at the first load of Blizzard's achievement window (`Gui/Gui.lua:128`, `Krowi_AchievementFilter.lua:56,71`), so this lasts until a reload. The profile buttons call the store directly (`Options/Profiles.lua:24-27`).
- **Now in the legacy addon:** as proposed: the tab buttons keep no filters, and a switch, copy or reset redraws the open window at once and a closed one when it opens (`Filters:RefreshFilters`, on the signal of `Data/Changes.lua`). docs/work/2026-12-26-one-place-that-counts.
- **Proposed behaviour:** the list, the counts and the menu always use the active profile's filters.
- **Why more intuitive for the player:** the list does what the menu shows.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### S-016 Say what the "all tabs" filters change
- **Sources:** WIN-C05
- **Current behaviour:** a checkbox in the top-level achievement filters silently overwrites the same filter on every tab, but not on the special categories. The only hint that tabs differ is " (*)" after the label (WIN-049, WIN-052).
- **Proposed behaviour:** say in the menu that the top block applies to all tabs, and whether that includes Current Zone, Selected Zone and Tracking. Or offer per-tab and all-tabs as clearly separate choices.
- **Why more intuitive for the player:** a player who tuned one tab is not surprised when a top-level click undoes it.
- **Impact on existing saved data:** none if only labels change; a model change may need the per-tab tables kept as they are.
- **Risk:** players who use the one-click "set every tab" need it to stay one click.

### S-017 Criteria search with current texts
- **Sources:** WIN-C08
- **Current behaviour:** the criteria search reads a cache built at the first criteria search of the session, and never refreshed (WIN-076).
- **Proposed behaviour:** refresh the cache when criteria data changes, or once per search session.
- **Why more intuitive for the player:** a criterion that loaded late can still be found without a reload.
- **Impact on existing saved data:** none.
- **Risk:** a slower first criteria search after each refresh.

### S-018 Number of search previews applies without a reload
- **Sources:** WIN-C07
- **Current behaviour:** the preview rows are made once at load. Raising "Number of search previews" needs a reload; lowering it does not (WIN-085).
- **Proposed behaviour:** both directions apply at once.
- **Why more intuitive for the player:** no reload for a cosmetic count.
- **Impact on existing saved data:** none.
- **Risk:** none known.

## Tracking and watch list

### S-019 Watch List: per character and per account at once
- **Sources:** DATA-C08
- **Current behaviour:** the Watch List shows either the account-wide marks or this character's marks, switched by `categories.watchList.characterSpecific` (SV-007; `Data/SpecialCategories.lua:50-61`). The copy action copies every watched id to this character, other characters' marks included, though its comment says account-wide only (M-047; `SavedVariables/Achievements.lua:281-288`).
- **Proposed behaviour:** show the account-wide marks plus this character's own, or make the copy take only the account-wide marks.
- **Why more intuitive for the player:** switching the option makes the list look emptied, and the copy pulls in other characters' choices.
- **Impact on existing saved data:** none; the shape already holds both.
- **Risk:** a player who relied on the strict separation sees more achievements.

### S-020 Watched and excluded achievements survive a gap in the data
- **Sources:** DATA-C06
- **Current behaviour:** at each login, a watched or excluded id with no achievement object is deleted from the saved data (M-030, M-031; `Data/SpecialCategories.lua:38,63`).
- **Proposed behaviour:** keep unknown ids, or keep them for a while, and only hide them.
- **Why more intuitive for the player:** an achievement missing for one session loses the player's watch or exclusion for good. This happens after a data error, or a reload of the Watch List during the login walk (M-030).
- **Impact on existing saved data:** none.
- **Risk:** saved lists can hold ids that never come back.

### S-021 Shift click: paste or track, said in the options
- **Sources:** SET-C09
- **Current behaviour:** Paste to Chat and Toggle Tracking both default to Shift. Shift pastes while a chat line is open, and otherwise toggles tracking (SET-093, SET-095).
- **Proposed behaviour:** keep the behaviour but say it in both option descriptions, or warn when two actions share a modifier.
- **Why more intuitive for the player:** the overlap is invisible today.
- **Impact on existing saved data:** none.
- **Risk:** none.

## Event reminders

### S-022 "When an event starts" reminders independent of the login reminders
- **Sources:** ER-C01
- **Current behaviour:** the refresh ticker that shows start-of-event reminders is started only when the active or the upcoming login/reload pass could show something (ER-027; `Features/EventReminders/AlertSystem.lua:778-782,818-822`). In these cases, no start-of-event reminder comes for the whole session unless the side buttons' anchor window is opened:
  - after logging in inside an instance with the defaults (every "In instances" off);
  - with every login and reload pop-up and chat trigger off;
  - with upcoming holidays off and the active login triggers off.
- **Proposed behaviour:** start the event-start check whenever any "When an event starts" trigger is on, whatever the login triggers and wherever the player logged in.
- **Why more intuitive for the player:** the three moments are separate rows in the options; turning one off should not silently disable another.
- **Impact on existing saved data:** none.
- **Risk:** some players would start seeing event-start pop-ups (default on, ER-099) later in the session and would need to turn those off too: those who turned off the login and reload reminders to get no reminders at all, and those who log in inside instances.

### S-023 Upcoming holidays refreshed during the session
- **Sources:** ER-C02
- **Current behaviour:** the upcoming-holiday list is built once and kept for the session (ER-034; `Features/EventReminders/Data/EventData.lua:28-30`):
  - a holiday that has started keeps counting down to a start in the past;
  - a holiday that enters the Days Ahead window, or is newly ticked, does not show until a reload;
  - a holiday that is unticked stays.
- **Proposed behaviour:** rebuild the list at each refresh, or when the day or a toggle changes, and move a started holiday to the active list.
- **Why more intuitive for the player:** side buttons and pop-ups always match the calendar and the toggles.
- **Impact on existing saved data:** none.
- **Risk:** low; a player might see an "upcoming" pop-up mid-session for a holiday entering the window, which today waits for the next login.

### S-024 "Already reminded" records kept for the session only
- **Sources:** ER-C03
- **Current behaviour:** four lists record the events already reminded of (ER-018, ER-019, ER-023, ER-024). They are held in memory for the session (`Features/EventReminders/AlertSystem.lua:5-13`) and emptied at every login and reload (M-036; `Features/EventReminders/AlertSystem.lua:762-763,796-797`). A refresh before a kind's login pass reminds nothing of that kind (ER-166).
- **Now in the legacy addon:** the four lists live in memory only (`Features/EventReminders/AlertSystem.lua:7-13`), emptied with `wipe` at login and reload (`Features/EventReminders/AlertSystem.lua:762-763,796-797`); migration 4 deletes the old keys from the saved file (`Settings/Conversion.lua:337-338,383-386`) and the owner lists them as retired (`SavedVariables/SavedData.lua:43-49`). The index error is gone; since cab85000 a refresh before a kind's login pass reminds nothing of that kind (ER-166; ER-018, ER-023).
- **Proposed behaviour:** hold these records for the session only.
- **Why more intuitive for the player:** no visible change except that a possible error goes away (after a first install with a long "Delay for Active Events"). Kept as borderline: the only player-facing part is that error.
- **Impact on existing saved data:** the four keys can be dropped from `KrowiAF_SavedData`; migration 4 already does so.
- **Risk:** none known.

### S-025 Say when a reminder setting needs a reload, or apply it live
- **Sources:** ER-C04
- **Current behaviour:** "Pop-Ups at Once" is read only when the pop-up system is made (ER-096), but its description has no reload note, unlike Compact and Days Ahead (`Features/EventReminders/Options.lua:229,285,495`).
- **Proposed behaviour:** apply the maximum live, or mark the row "reload required".
- **Why more intuitive for the player:** a slider that seems to do nothing is confusing.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-026 Side-button menu: Stop tracking at once, and a title for holidays
- **Sources:** ER-C05
- **Current behaviour:**
  - Stop tracking refreshes the buttons from the cached active list, so the button stays until the next refresh (ER-035, ER-073).
  - The menu of an upcoming-holiday button is titled "Unknown" (ER-037; `Features/EventReminders/Menu/EventReminderMenu.lua:9`).
- **Proposed behaviour:** remove the button at once, and title the menu with the holiday's name.
- **Why more intuitive for the player:** the click visibly does what it says, and the menu names what it acts on.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-027 Upcoming chat lines translated and complete
- **Sources:** ER-C06
- **Current behaviour:** the upcoming-holiday chat line writes a hard-coded English "(In ...)", and the header can print with no line under it (ER-022; `Features/EventReminders/AlertSystem.lua:578-588`).
- **Proposed behaviour:** use the translated word, and print the header only before a first line.
- **Why more intuitive for the player:** one language throughout, and no empty header.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-028 A linked event toggle shows its true state
- **Sources:** ER-C07
- **Current behaviour:** an event toggle with several ids shows the first id's state but writes all ids (ER-063; `Features/EventReminders/EventOptions.lua:61-65`). Ids changed elsewhere (the timeline's per-entry toggles, older data) can disagree with the box.
- **Proposed behaviour:** show the box checked when any (or all) of the ids are on, matching the timeline's rule, which is "any" (`Features/EventReminders/Timeline/Timeline.lua:236-243`).
- **Why more intuitive for the player:** the options and the timeline agree on what is tracked.
- **Impact on existing saved data:** none.
- **Risk:** none.

## Tooltips

### S-029 "Exclude from points tooltip" always honoured
- **Sources:** WIN-C04
- **Current behaviour:** with "keep current character" off, the points tooltip ignores the per-character exclusion (WIN-015; `Gui/WindowFrames/AchievementFrameHeader.lua:71-76`).
- **Proposed behaviour:** excluded characters never show, whatever the other option says.
- **Why more intuitive for the player:** the exclusion does what it says.
- **Impact on existing saved data:** none.
- **Risk:** none known.

### S-030 The "Other faction" line has its own icon option
- **Sources:** GUI-C03
- **Current behaviour:** whether the tooltip's "Other faction" line shows the current-character icon follows `tooltips.showCurrentCharacterIconsRequiredFor` (GUI-028; `Gui/AchievementTooltip/OtherFaction.lua:32`).
- **Proposed behaviour:** give it its own option, or name the existing option so that it covers both sections.
- **Why more intuitive for the player:** changing a "Required for" option silently changes another section.
- **Impact on existing saved data:** a new option would copy the current value of the Required For option.
- **Risk:** low.

### S-031 "Most progress" labels the faction as "Earned by" does
- **Sources:** GUI-C04
- **Current behaviour:** in "Most progress", a character of the other faction gets " (`addon.L[<number>]`)" after its name (GUI-032; `Gui/AchievementTooltip/MostProgress.lua:121`). This is not the faction name that "Earned by" shows.
- **Proposed behaviour:** show "(Alliance)" or "(Horde)", as "Earned by" does.
- **Why more intuitive for the player:** the two sections label characters the same way.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-032 Transmog objective lines filled in place
- **Sources:** GUI-C05
- **Current behaviour:** when item data loads late, the transmog slot lines end up at the bottom of the tooltip, after "Most progress" and the guide (GUI-030). "Collecting data" stays, the tooltip's last line is dropped, and every copied line becomes a two-column line.
- **Proposed behaviour:** fill the transmog lines in place under "Objectives progress", and remove only the "Collecting data" line.
- **Now in the legacy addon:** done. Once the items are there the whole tooltip is built again, so the lines stand under "Objectives progress" and every other section stays (`Features/TransmogSets/Tooltip.lua`, `OnItemData`), also on the small achievement buttons. docs/work/2026-12-25-transmog-tooltip-place.
- **Why more intuitive for the player:** the sections keep a fixed order, and no line goes missing.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-033 "Added in version" for achievements not in the data
- **Sources:** GUI-C06
- **Current behaviour:** achievements without curated version data show the client's current build as "Added in version" (GUI-024).
- **Proposed behaviour:** show "Unknown", or "New, not yet catalogued".
- **Why more intuitive for the player:** the current build can be wrong for an old achievement that is only missing from the data.
- **Impact on existing saved data:** none.
- **Risk:** the hint that the achievement is new in this patch is lost, if that was the intent (GUI-024 hypothesis).

### S-034 "Not earned by" shows the names on English clients too
- **Sources:** BULK-C01
- **Current behaviour:** on enUS clients, `addon.L["Not earned by:"]` keeps the plain text, without the colour and the `%s` that the alias adds on other clients (BULK-023; `Localization/Shared.lua:194-195`). So the tooltip line at `Gui/AchievementTooltip/BlizzardDefault.lua:80` likely shows "Not earned by:" with no character names. This was inferred from AceLocale's default proxy, not seen in game.
- **Now in the legacy addon:** KAF's text table keeps the last value written, so `Localization/Shared.lua` gives every client the coloured text with `%s`, English included (`Localization/Locale.lua`, `Localization/Shared.lua`; docs/work/2026-12-09-locale-one-file, seen in game on English Retail and Mists).
- **Proposed behaviour:** one format string per language that always carries the placeholder, the same on every client.
- **Why more intuitive for the player:** English players see the same list that other players see.
- **Impact on existing saved data:** none.
- **Risk:** none; verify in game first.

### S-035 Options that change nothing: unit, item and spell tooltip criteria, and the Collections setting
- **Sources:** DATA-C04, BULK-C03, SET-C06
- **Current behaviour:**
  - The four `unitTooltips.criteria.*` options are saved and shown (SET-133 to SET-136; `Options/Layout.lua:1370-1396`).
  - About 1840 objects of tooltip data are built at every login on Retail (DATA-064, BULK-012).
  - But the tooltip hooks are never installed: `addon.TooltipData.Load()` is commented out for issue #300 (DATA-065; `Krowi_AchievementFilter.lua:50`).
  - The experimental Collections setting is saved but cannot be reached (SET-065).
- **Proposed behaviour:** either ship the criteria feature with a taint-safe hook, or leave the data and the options out until it works. Drop the Collections value.
- **Why more intuitive for the player:** no switches that do nothing.
- **Impact on existing saved data:** none, or drop the saved values (four criteria settings, the Collections value), or keep them dormant for the feature's return.
- **Risk:**
  - If the values are dropped, a player's choices are lost should the feature return.
  - A restored feature brings back the taint risk that disabling it was meant to avoid.
  - Players who remember the feature may expect it back.

## Calendar

### S-036 The calendar and the last-completed list show this character's earns
- **Sources:** GUI-C01, DATA-C02
- **Current behaviour:**
  - For an achievement another character earned (not account-wide), `GetEarnedByCharacter` and `GetEarnedByCharacterWithinDateRange` return it for this character, dated at its first earn (SV-007; `SavedVariables/Achievements.lua:155,166`).
  - So it appears on this character's calendar, counts toward the month totals (GUI-013), and appears in the Summary's latest-completed list.
  - That list can grow to twice `summary.numAchievements` (SV-028, WIN-100, M-038; `SavedVariables/Achievements.lua:249-267`). Since `19ea0037` it is kept in memory only, so nothing saved changes with it.
- **Proposed behaviour:** this character's calendar and list hold what this character earned, plus account-wide achievements, and the list is capped at the chosen number. The calendar could mark other characters' achievements instead, or offer a toggle "Include achievements earned by other characters".
- **Why more intuitive for the player:** on an alt, "recently earned" shows the main's achievements, the totals overstate the alt's history, and the list ignores the chosen length.
- **Impact on existing saved data:** none; it is computed from `Completed` (`EarnedBy[characterId]`, `FirstCompletedOn`).
- **Risk:** players who use the calendar as an account-wide earn history lose it unless the toggle exists. Account-wide achievements need a rule for which date they show.

### S-037 No error when an achievement is earned while a calendar day is selected
- **Sources:** GUI-C02
- **Current behaviour:** with the calendar open and a day selected, earning an achievement raises a Lua error one second later, because `SetSelectedDay` is called but does not exist (GUI-011; `Features/AchievementCalendar/Frame/FrameMixin.lua:239`).
- **Proposed behaviour:** keep the selected day selected, and refresh its list without an error.
- **Why more intuitive for the player:** no error pop-up, and the side list shows the new achievement.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-038 A locked calendar redrawn on reopen
- **Sources:** GUI-C08
- **Current behaviour:** with "Lock month", or with the lock after clicking an achievement, reopening the calendar shows the old grid without a redraw (GUI-016). The "today" marker and achievements earned while it was closed do not update.
- **Proposed behaviour:** keep the month, but redraw it on show.
- **Why more intuitive for the player:** a locked month still shows current data.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-039 First weekday: an explicit "Game default"
- **Sources:** SET-C03
- **Current behaviour:**
  - The stored -1 means "use the game's", filled in at load (M-019).
  - The calendar section's Defaults puts -1 back. The dropdown is then empty, and the calendar computes with -1 until the next load (SET-070; `Options/Layout.lua:19-30`, `Features/AchievementCalendar/Frame/FrameMixin.lua:311`).
  - The section also always counts the row as changed.
- **Proposed behaviour:** an explicit "Game default" choice that follows the game's first weekday when read, without writing it into the profile.
- **Why more intuitive for the player:** Defaults does what it says, and the row is not marked changed when the player never touched it.
- **Impact on existing saved data:** -1 maps to "Game default". A stored weekday equal to the game's could be read as "Game default" too.
- **Risk:** a player who deliberately picked the same day as the game would then follow future game changes.

## Settings and profiles

### S-040 Points format: "(default)" on the right choice, or on none
- **Sources:** SET-C01
- **Current behaviour:** the dropdown lists "Account wide (default)" for choice 1, but the default is choice 2, Character / Account wide (SET-012, SET-145; `Options/Layout.lua:302`, `Settings/Declarations.lua:106`).
- **Proposed behaviour:** no "(default)" in a choice's text; the window's default line already names the default.
- **Why more intuitive for the player:** the label contradicts what the addon does on a new install.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-041 Date format: "Custom" keeps the current format
- **Sources:** SET-C02
- **Current behaviour:**
  - Picking Custom writes the same format as preset 3, and the dropdown then shows preset 3 (SET-014; `Options/Layout.lua:498,504,506-513`).
  - Presets are translated strings, so a saved preset counts as "custom" in another language (SET-129).
- **Proposed behaviour:** Custom keeps the current string and only focuses the text field. Presets are stored as the format text the player saw.
- **Why more intuitive for the player:** choosing Custom should not change the format or snap to another preset.
- **Impact on existing saved data:** none; the saved value is already the format string.
- **Risk:** none known.

### S-042 The minimap icon stays where it was dragged, whatever the profile
- **Sources:** SET-C05, LIBS-C01
- **Current behaviour:**
  - The icon's position (`minimapPos`) and hide flag live in the per-profile object `minimap.icon` (LIBS-045, SET-160; `Settings/Declarations.lua:126`). LibDBIcon is bound to the object of the profile active at load (`Krowi_AchievementFilter.lua:45-46`).
  - Switching profile does not move the icon, and later drags save into the old profile. After a profile reset or copy, drags in that session are not saved.
  - The saved `hide` repeats `minimap.showIcon` and is never read (SET-097, M-023).
- **Proposed behaviour:** keep the icon's place account-wide (or per character), independent of settings profiles, and work out "hidden" from Show Minimap Icon alone. Or, if it stays per profile, move and rebind the icon on every profile switch, copy and reset.
- **Why more intuitive for the player:** players see the minimap icon as part of their screen layout, not of the filter settings; a drag should always stick.
- **Impact on existing saved data:** pick one `minimapPos` from the profiles once: the profile of the character that logs in first, or the `Default` profile. Remove the per-profile positions and drop `hide`.
- **Risk:** players with a different icon place per profile lose that.

### S-043 Slider limits and reload markers that stay as set
- **Sources:** SET-C07
- **Current behaviour:**
  - Number of summary achievements is declared 1..25, but its slider maximum becomes the total number of achievements after login (SET-107, DATA-025).
  - The maximum of Number of search previews depends on the window height, and silently lowers the saved value when the height shrinks (SET-102, M-044).
  - Window height offset says "requires a reload", yet applies at once (SET-137).
- **Proposed behaviour:** fixed, documented limits. A smaller height trims the shown previews without overwriting the saved count. Reload markers only where a reload is needed.
- **Why more intuitive for the player:** a slider's range and the saved value stay as set.
- **Impact on existing saved data:** values above a new fixed maximum are clamped once.
- **Risk:** players who rely on more than 25 summary rows would be capped.

### S-044 Each remembered place and list has one scope, matching its toggle
- **Sources:** SV-C01
- **Current behaviour:** three settings scopes do not match the data they act on:
  - Window positions are account-wide (SV-004 `RememberLastPosition`), but "Remember position" is a per-profile toggle (`Settings/Declarations.lua:107-108`). The code notes this itself (`Options/Layout.lua:343-346`).
  - Saved Pop Outs are account-wide, but persistence is a per-profile toggle (`Features/PopOut/AchievementPopout.lua:9-14,227-251`).
  - The Excluded list is account-wide only (SV-004). The Watch List can be per character through a per-profile toggle (SV-007; `SavedVariables/Achievements.lua:301-315`, `Data/SpecialCategories.lua:50-61`).
- **Proposed behaviour:** each remembered place, open Pop Out and list has one stated scope that matches its toggle. For example: positions and Pop Outs per character, or account-wide with an account-wide toggle; Watch List and Excluded with the same per-character or account choice. Related: S-006, S-019, S-059.
- **Why more intuitive for the player:** a toggle changed on one character no longer moves windows or reopens Pop Outs on another, and a profile switch no longer swaps which Watch List is shown.
- **Impact on existing saved data:** positions and Pop Outs are copied to every character, or kept account-wide. The Watch List's mixed keys (`AccountWide` plus character ids) need sorting into the chosen scope.
- **Risk:** players who rely on one shared place or list across characters would need to set it per character.

### S-045 The legacy settings imported once, never a failure that repeats
- **Sources:** SV-C04
- **Current behaviour:**
  - Some leaves the migration does not read fail at every load: an AceDB `global` or `char` section, or a search profile other than Default.
  - They also fail at every update, because retries never pass "unread" records.
  - While that lasts, the old tables are kept, migrations 2 to 4 never run (so the saved data also stays unconverted, see S-067), and the "Settings Move Failed" line prints every session (M-008; `Settings/Check.lua:102-129,208-211`, `Krowi_AchievementFilter.lua:82-84`).
- **Proposed behaviour:** the rebuild imports legacy settings once, best effort. What it can map is carried, and the rest is dropped (or listed once). It never blocks or repeats a message.
- **Why more intuitive for the player:** no recurring warning about something the player cannot fix.
- **Impact on existing saved data:** the rebuild reads `KrowiAF_Settings` once (and `KrowiAF_Options` etc. where still present), then removes them.
- **Risk:** an unmapped value of a long-removed option is lost; today it is also unused.

### S-046 The profile choice follows the character through a rename or transfer
- **Sources:** SV-C05
- **Current behaviour:**
  - A character's options and filter profile choice is keyed `"<name> - <realm>"` (`Settings/Store.lua:542,550`). Its achievement data is keyed by the registry's character id, found through the GUID (SV-004, SV-007; `SavedVariables/SavedData.lua:67-70`).
  - A renamed or transferred character silently falls back to the "Default" profile.
  - Its old `ProfileOf` entries, one in `Options` and one in `Filters`, stay under the old name and are never read again.
- **Proposed behaviour:** key per-character choices by the same character identity as the character data, and keep the name for display only.
- **Why more intuitive for the player:** settings survive a name change or a realm transfer.
- **Impact on existing saved data:** map the `ProfileOf` keys to characters through `CharacterList` (`Name`, `Realm`). The realm spelling differs (`GetRealmName` against `UnitFullName`).
- **Risk:** entries with no matching character in `CharacterList` would need keeping by name until that character logs in.

### S-047 The options window's reload bar goes away when nothing needs a reload
- **Sources:** LIBO-C01
- **Current behaviour:** once any option that needs a reload changes, the reload bar stays for the rest of the session, even after the option is set back (LIBO-059; `Libs/Krowi_Options/WindowPage.lua:326`).
- **Proposed behaviour:** show the bar only while at least one such option differs from its value at login (or since the last reload).
- **Why more intuitive for the player:** a player who tries a setting and undoes it is not told to reload for nothing.
- **Impact on existing saved data:** none (session state).
- **Risk:** it needs a per-option baseline. A player could miss a reload where the baseline is wrong for options with side effects when set (feature switches).

### S-048 No silent change of a dropdown's value when a page is opened
- **Sources:** LIBO-C02
- **Current behaviour:** drawing a dropdown whose saved value is no longer a choice silently writes the default or the first choice (M-043; `Libs/Krowi_Options/RowMixins.lua:402-421`).
- **Proposed behaviour:** show the dropdown empty, or with a "no longer available" note, until the player picks. Or repair it once at load through a settings migration.
- **Why more intuitive for the player:** settings do not change just because a page was opened.
- **Impact on existing saved data:** none; stale values would be handled by a migration instead.
- **Risk:** a player who relied on the automatic fix to clear a broken value would see an empty dropdown.

### S-049 The options window's width: saved and used, or not saved
- **Sources:** LIBO-C03
- **Current behaviour:** resizing changes the height only. The width follows the pane and the wide view, and `Size[1]` is saved but never read (LIBO-012).
- **Proposed behaviour:** store only the height, or let the player resize the width in the wide view and honour it.
- **Why more intuitive for the player:** a wide-screen player could size the window as they like.
- **Impact on existing saved data:** `Window.Size` would be read as height only; the old width is ignored.
- **Risk:** none for the height-only variant.

### S-050 "Search all tabs" follows what is visible
- **Sources:** LIBO-C04
- **Current behaviour:** the checkbox shows only with two or more Krowi addons loaded, and its saved value is shared across addons (LIBO-014).
- **Proposed behaviour:** keep it hidden with one addon, but reset the scope to "this tab" when only one tab exists. A value set while KEVU was loaded then does not surprise later.
- **Why more intuitive for the player:** the search scope matches what is visible.
- **Impact on existing saved data:** none.
- **Risk:** low.

## Saved data and characters

### S-051 Diagnostics only when the player turns them on
- **Sources:** ROOT-C05, SV-C06
- **Current behaviour:**
  - The taint probe is on for every player by default (`Settings/Declarations.lua:29`). It chains the error handler and sweeps twice a second. It saves the character name, the realm, the full loaded-addon list, errors and stacks of the last 5 sessions (ROOT-036 to ROOT-039, SV-001, M-025).
  - None of this is read in game, except by the taint export button.
- **Now in the legacy addon:** the Pop Out's `PopoutHideDebug` stacks and 40-line lifecycle log are no longer written, and migration 4 deletes them (`Features/PopOut/AchievementPopout.lua:182-191`, `Settings/Conversion.lua:337-338,383-387`). The taint diagnostics are unchanged.
- **Proposed behaviour:** off by default. Collect only when the player turns diagnostics on (for example when asked to help with a taint report) or in debug mode, capped, and clear them when turned off.
- **Why more intuitive for the player:** no background job, no hidden logging, no personal data stored unless the player chooses it, and smaller saved files.
- **Impact on existing saved data:** drop the old taint sessions, or keep them; no conversion. The Pop Out logs are already gone.
- **Risk:** Krowi loses the passive reports from players who never turned anything on, and a player who reports a taint error has no data from before they switched it on.

### S-052 Deleting a character removes everything kept for it; Ignore says what it keeps
- **Sources:** SV-C07
- **Current behaviour:**
  - Delete removes the character's registry entry and every record keyed by its id: earned dates, progress and Watch List marks. The character comes back with a new id at its next login (M-049; `Features/DataManager/Characters.lua:116-122`, `SavedVariables/SavedData.lua:128-143`, `SavedVariables/Achievements.lua:208-221`).
  - Ignore removes only progress; earned dates and points stay (`Features/DataManager/Characters.lua:94-108`). The Data Manager does not say so.
  - Saved records of removed achievements stay in `Completed` and `NotCompleted`; no clean-up was found. A row slot set to `false` on an earn, and a row with no slot left, are never removed either (SV-007).
- **Now in the legacy addon:** Delete removes the character's `Watched` entries along with its earned and progress records (`SavedVariables/SavedData.lua:130-143`, `SavedVariables/Achievements.lua:209-221`), and migration 4 dropped the orphaned watches of characters deleted earlier (`Settings/Conversion.lua:182-187`). `LastCompleted` is no longer saved (SV-028).
- **Proposed behaviour:** Delete removes everything kept for that character, and the Data Manager states what Ignore keeps.
- **Why more intuitive for the player:** a deleted character is fully gone, and a re-imported one starts clean.
- **Impact on existing saved data:** none beyond what migration 4 already did.
- **Risk:** none for current characters.

### S-053 No GUID parts in place of a character's name and realm
- **Sources:** SV-C08
- **Current behaviour:** a character without a name or realm, after the old-data migration or a Data Manager import, gets its realm set to the numeric server id and its name to the hex player id from the GUID. The Data Manager and the tooltips then show those (M-005, M-049; `SavedVariables/SavedData.lua:261-263`).
- **Proposed behaviour:** leave the name and realm unknown and show a placeholder until that character logs in, which rewrites them (`SavedVariables/SavedData.lua:101-102`).
- **Why more intuitive for the player:** no hex strings in place of a character name.
- **Impact on existing saved data:** names that match the GUID's hex part can be cleared.
- **Risk:** none.

### S-054 Importing over an existing character replaces it
- **Sources:** FEAT-C01
- **Current behaviour:** a confirmed replace writes the export's list entry, keeping the character's registry id, but merges the achievements: existing earned dates win, and achievements or progress absent from the export stay. Only a not-earned achievement in the export starts its progress over (FEAT-020; `Features/DataManager/Transfer.lua:125-143`, `SavedVariables/SavedData.lua:259`, `SavedVariables/Achievements.lua:75,101-103`).
- **Proposed behaviour:** a replace first deletes the character's saved achievements and progress, then imports, so the result matches the export.
- **Why more intuitive for the player:** "Replace" in the dialog reads as replace. Today an older export cannot undo newer data, and a corrected export cannot fix a wrong date.
- **Impact on existing saved data:** none.
- **Risk:** a player who imported partial exports to add to a character would lose the older data.

### S-055 Data Manager: the tooltip boxes greyed while Ignore is ticked
- **Sources:** FEAT-C02
- **Current behaviour:** ticking any of the three tooltip boxes silently clears Ignore (FEAT-005 to FEAT-008; `Features/DataManager/Characters.lua:90-108`):
  - the other two boxes stay unticked;
  - the deleted progress returns only after a login on that character.

  Unticking Ignore itself ticks all three and, for the logged-in character, rebuilds the cache.
- **Proposed behaviour:** grey out the three boxes while Ignore is ticked, so Ignore is turned off only through its own box.
- **Why more intuitive for the player:** today one click changes two columns, with different side effects.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### S-067 Old saved data converted best effort, never a session on stand-ins
- **Sources:** SV-C10
- **Current behaviour:**
  - Migration 4 converts `KrowiAF_SavedData.CharacterList` and the whole of `KrowiAF_Achievements` to character ids, all or nothing, after a round-trip check (SV-M37; `Settings/Migrations.lua:331-355`). While it fails, or while migration 1 waits for an update (S-045), the character list and every achievement record are stand-ins for the session, and nothing of them is saved (SV-M39, SV-M40; `SavedVariables/Owner.lua:185-209`). A file from a newer KAF is also run on a stand-in (`SavedVariables/Owner.lua:162-173`).
  - Per code, the Data Manager, the header's character tooltip, and the Earned By and Most Progress tooltips then list only the logged-in character (`SavedVariables/Owner.lua:101`, `Features/DataManager/Characters.lua:52`, `Gui/AchievementTooltip/BlizzardDefault.lua:56`). Other characters' watches are hidden, and Watch List changes and the login walk's results are not saved.
  - With a failed conversion, a chat line and a Lua error appear at every login (SV-036; `Krowi_AchievementFilter.lua:87-91`). The file stays wholly in its old shape and is retried at every load. Not verified in game.
- **Proposed behaviour:** the rebuild converts legacy records best effort, skipping what it cannot read and saying so once, so it never needs to run a session on stand-ins.
- **Why more intuitive for the player:** other characters never disappear from tooltips and the Data Manager because one entry of the file is odd.
- **Impact on existing saved data:** best effort would convert the rest of a file whose check fails at once. Entries of an unreadable shape are already dropped today when the conversion passes, and reported in debug mode (`Settings/Conversion.lua:350-361`, `Krowi_AchievementFilter.lua:92-95`).
- **Risk:** in a file that fails the round-trip check, the entries that cause the difference would be lost instead of kept for a fixed version.

### S-068 One owner per saved variable, characters stored by a short id
- **Sources:** work item, not an inventory candidate: docs/work/2026-12-07-saveddata-owner and docs/work/2026-12-07-saved-data-owners, built on the inventory and the data-load benchmark.
- **Behaviour before:**
  - KAF's saved file was the largest single cost of its loading screen: 107-116 ms warm for Krowi's 6.5 MB file, 4.0 MB of it `NotCompleted`, a table per achievement per character that had not earned it, keyed by the full GUID. It grew with every character.
  - A character was stored by its GUID in four places, and 30 files read or wrote `KrowiAF_SavedData` directly.
  - Some saved data was never read back or grew without end: `LastCompleted`, the four reminder lists, Watch List marks of deleted characters, the Pop Out's logs.
- **Now in the legacy addon:** each saved variable has one owner in `SavedVariables/` that alone writes it, held by lint rules and the test write check. Characters have a registry id; `NotCompleted` is one array per achievement. The data is converted once at the first login with the new version (migration 4), and older versions can no longer read it. Measured on Krowi's Retail account: a reload's saved-file load went from 102-119 ms to 67-76 ms, and the addon's memory after the load from 79.4 to 60.7 MB; the one-time conversion took 587 ms at the first login.
- **Why more intuitive for the player:** logging in takes less time and the addon uses less memory, more so the more characters the player has.
- **Impact on existing saved data:** converted once; see S-067 for a conversion that fails.
- **Risk:** a player who goes back to an older version loses access to the converted data.

## Plugins and skins

### S-056 "Rename Exploration > Dragon Isles" does what it says, or goes
- **Sources:** FEAT-C06
- **Current behaviour:** the toggle is saved but never read; the rename always happens on Retail (FEAT-105, FEAT-106).
- **Proposed behaviour:** honour the toggle (no rename when it is off), or drop the option.
- **Why more intuitive for the player:** an option that changes nothing.
- **Impact on existing saved data:** none; a saved false would start to take effect.
- **Risk:** players who turned it off and got used to the renamed category would see Blizzard's name again.

### S-057 GW2_UI 6.6.1 accepted as the stated minimum
- **Sources:** FEAT-C08
- **Current behaviour:** the version check rejects exactly 6.6.1, while the options say that 6.6.1 or later is required (FEAT-124). Instance Achievement Tracker's version is compared the same way (FEAT-129).
- **Proposed behaviour:** accept 6.6.1 and later, and compare IAT's version numerically too.
- **Why more intuitive for the player:** the stated minimum works.
- **Impact on existing saved data:** none.
- **Risk:** none found.

## Other

### S-058 Pop Outs of a removed achievement, and with persistence off
- **Sources:** FEAT-C03
- **Current behaviour:** a saved Pop Out whose achievement the addon no longer has is skipped and kept for ever. With Reopen After Login off, saved Pop Outs stay in the file, unused (FEAT-026; `Features/PopOut/AchievementPopout.lua:228-250`).
- **Proposed behaviour:** forget saved Pop Outs whose achievement is gone, and clear the saved list when the player turns Reopen After Login off.
- **Why more intuitive for the player:** turning the option back on months later would not reopen long-forgotten windows.
- **Impact on existing saved data:** old entries are removed once.
- **Risk:** an entry skipped only because of a load-timing problem (the reason the code keeps it, comment at `Features/PopOut/AchievementPopout.lua:247-248`) would be lost.

### S-059 Open Pop Outs saved per character
- **Sources:** FEAT-C04
- **Current behaviour:** the open Pop Outs and the last Pop Out position are account-wide (FEAT-026, FEAT-027), so every character reopens the Pop Outs another character left open.
- **Proposed behaviour:** keep the open Pop Outs per character; the position may stay account-wide. Related: S-044.
- **Why more intuitive for the player:** a Pop Out tracks one character's goal, and an alt seeing the main's Pop Outs is surprising.
- **Impact on existing saved data:** the account list goes to the first character that logs in, or is dropped.
- **Risk:** a player who uses Pop Outs as an account-wide to-do list loses that on alts.

### S-060 Resizing the reward preview does not push its Starting Width and Height out of range
- **Sources:** FEAT-C05
- **Current behaviour:** releasing the resize handle writes the size into the Starting Width and Height settings, unrounded and beyond the sliders' maximum (FEAT-070, FEAT-071; `Features/RewardPreview/WindowMixin.lua:16-21`).
- **Proposed behaviour:** either say on the setting that the last size is remembered, or clamp and round the saved size to the slider's range.
- **Why more intuitive for the player:** today the slider can show a value outside its own limits.
- **Impact on existing saved data:** out-of-range saved sizes are clamped once.
- **Risk:** a player who resized beyond 600 x 700 gets a smaller window.

### S-061 The Transmog Sets entry only when a set is usable
- **Sources:** FEAT-C07
- **Current behaviour:** the Transmog Sets submenu shows when the achievement has set ids, even when none suits the character's class and faction. The submenu is then empty (FEAT-102; `Features/TransmogSets/MenuEntry.lua`, `CheckAdd`).
- **Proposed behaviour:** show the entry only when at least one set is usable.
- **Why more intuitive for the player:** no empty submenu.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### S-062 The Map Verifier out of the player build
- **Sources:** GUI-C07
- **Current behaviour:** a developer tool for tagging map ids (GUI-053, GUI-056) ships to every player. It opens with debug mode on (`/kafmapverify`, or the options' Debug section) and writes its own account-wide saved variable.
- **Proposed behaviour:** keep it out of the player build (a separate developer addon, or a maintainer-only load), or keep it hidden as today.
- **Why more intuitive for the player:** players who turn on debug mode see a tool that does nothing for them.
- **Impact on existing saved data:** a player's `KrowiAF_MapVerifier` would be orphaned. The maintainer's copy round-trips through `raw/MapVerifier.csv`, so nothing is lost there.
- **Risk:** low; only debug-mode users ever see it.

### S-063 Test commands and their login hooks out of the player build
- **Sources:** TEST-C01
- **Current behaviour:**
  - `/kaftest` is registered for every player (TEST-017), and two login handlers run for everyone (TEST-018, TEST-040).
  - `/kaftest login <suite>` writes `RunOnLogin` without a debug-mode check (`Tests/Tests.lua:577-586`).
  - `/kaftest login off`, `/kaftest matrix` and `/kaftest matrix stop` create `KrowiAF_DebugTable.Tests` before any check (`Tests/Tests.lua:459,502,579`).
  - A player without debug mode then gets "enable debug mode first" in chat at every login, until `/kaftest login off` (TEST-016).
- **Proposed behaviour:** ship the in-game test routines as a separate developer-only addon or module that players never load, or at least gate every sub-command, `login` included, behind debug mode.
- **Why more intuitive for the player:** players never see or trip over a developer command, and never get a repeating chat line they cannot explain.
- **Impact on existing saved data:** `KrowiAF_DebugTable.Tests`, `.Pictures` and `.PicturesRestore*` can be dropped once. A pending `PicturesRestore` should be applied first, so that a player's colour and size settings are not lost (M-033).
- **Risk:** none for players. Krowi's own tooling (`Run-GameTests.ps1`, the release gate) needs the developer module loaded.

### S-064 A way to clear debug data
- **Sources:** TEST-C02
- **Current behaviour:** test records accumulate in `KrowiAF_DebugTable`, and no shipped action clears them (M-035):
  - `Runs`, one per suite, kept for ever (TEST-007);
  - `History`, 10 or more;
  - `Pictures`, 5;
  - `Matrix.Last`;
  - `RequestSummary`, never read (TEST-011).
- **Proposed behaviour:** a "Clear debug data" action next to the debug options, or automatic expiry by age.
- **Why more intuitive for the player:** a player who once turned on debug mode for a bug report can get their saved-variables file back to normal size. Kept as borderline: only players who ran `/kaftest` have these records.
- **Impact on existing saved data:** none needed; the action deletes.
- **Risk:** it removes runs the release gate reads; only on Krowi's machine would that matter.

### S-065 An undo journal for every in-game test that changes the player's state
- **Sources:** TEST-C03
- **Current behaviour:** Pictures journals its setting changes in the saved variables (TEST-039; M-033). Other routines keep their undo only in memory:
  - Options (the window's saved state, TEST-042);
  - Timeline (six settings and the event toggles, TEST-034);
  - Tracking (the game's tracked achievements, TEST-033);
  - the matrix, except its `DebugSwitchedByRun` flag.

  So a `/reload`, crash or disconnect mid-run leaves the player's settings, tracker or options-window state as the test left it.
- **Proposed behaviour:** any routine that changes player state writes its undo before the first change and applies it at the next login, as Pictures does.
- **Why more intuitive for the player:** a test the player did not finish never changes their settings. Kept as borderline: only someone who runs `/kaftest` is affected; moot if S-063 removes the tests from the player build.
- **Impact on existing saved data:** none.
- **Risk:** an old journal applied at a later login could overwrite a change the player made in between, unless it is tied to the session or a time window.

### S-066 Complete translations, or say which parts are English
- **Sources:** BULK-C02
- **Current behaviour:**
  - esES, esMX and itIT lack 139 KAF texts, koKR 102, ptBR 48 and zhTW 5 (BULK-020).
  - Krowi_Util ships no esES, esMX, koKR, ptBR or zhTW file (BULK-026).
  - `"after the end of"` is in no locale file and shows in English everywhere (`Data/TemporaryObtainable.lua:255`).
- **Now in the legacy addon:** every KAF text has a line in all 11 languages, `"after the end of"` included. Two lint rules hold it: `locale-complete` (every English text in every language, since docs/work/2026-12-06-translation-sweep) and `locale-missing` (every text the code reads has an English line, since docs/work/2026-12-09-locale-one-file). Krowi_Util's missing languages are unchanged.
- **Proposed behaviour:** every text the rebuild shows has a line in all 11 languages, checked by a test.
- **Why more intuitive for the player:** no English words in the middle of a translated window.
- **Impact on existing saved data:** none.
- **Risk:** none.

### S-072 The login load never stops the game, whatever the target frame rate
- **Sources:** work item, not an inventory candidate: docs/work/568-target-fps-zero.
- **Behaviour before:** with `targetFPS` at 0 the whole login load ran in one frame, and the game stood still for about 0.4 seconds.
- **Now in the legacy addon:** without a usable target the load follows the actual frame rate, else 60, always within 8 to 200 FPS.
- **Why more intuitive for the player:** logging in is as smooth as with any other target.
- **Impact on existing saved data:** none.
- **Risk:** none known; with a target of 8 to 200 nothing changed.

## Localization

### S-069 Texts nothing shows removed
- **Sources:** work item, not an inventory candidate: docs/work/2026-12-09-locale-unused-texts.
- **Behaviour before:** 141 texts were in all 11 language files and on CurseForge though no code showed them, so translators kept translating them.
- **Now in the legacy addon:** the 141 texts and their 840 translations are gone from the files and from CurseForge; the `locale-unused` lint rule keeps new ones out.
- **Why more intuitive for the player:** nothing visible; translators spend their time on texts players see.
- **Impact on existing saved data:** none.
- **Risk:** none; a text the code still read would have been caught by the check.

### S-070 One locale file per language, only the player's own loaded
- **Sources:** work item, not an inventory candidate: docs/work/2026-12-09-locale-one-file.
- **Behaviour before:** each language had up to three files (the base, the Plugins namespace and, on Classic, the WrathClassic namespace), and every language's files loaded on every client through AceLocale, which kept only the player's language.
- **Now in the legacy addon:** one file per language. The `.toc` loads English and the player's own language only, into KAF's own text table (the libraries keep AceLocale). Loading the texts on a reload takes 1.6 ms instead of 13 on Retail and 1.8 ms instead of 17 on Mists (English clients). CurseForge has only the base namespace left. The same change fixed S-034 and the missing `"after the end of"` of S-066, found by the new `locale-missing` lint rule.
- **Why more intuitive for the player:** logging in and reloading take less time.
- **Impact on existing saved data:** none.
- **Risk:** a second language loading was proven in an earlier spike (German Retail), not in this work's own in-game run, whose clients were English.

## Achievement list

### S-071 Merged small categories listed under their own headers
- **Sources:** work item, not an inventory candidate: docs/work/2026-12-24-merged-category-headers.
- **Behaviour before:** with Merge Small Categories on, the achievements of the merged categories stood in one flat list with the parent's own, all sorted together.
- **Now in the legacy addon:** the parent's own achievements come first, then each merged category under a header with its name; the sort and the filters work inside each group, and a group with nothing shown has no header.
- **Why more intuitive for the player:** the list shows which achievements belong together.
- **Impact on existing saved data:** none.
- **Risk:** other addons' code that takes every row of the list for an achievement; the skins and Zygor's icons in Plugins/ skip or skin a header.

## Dropped candidates

None. All 78 candidates describe something the player sees, sets or loses, so none is code style or internal only. Three are kept as borderline, and their "Why" says so: ER-C03 (S-024), TEST-C02 (S-064) and TEST-C03 (S-065). ER-C03 (S-024) is now done in the legacy addon, and is kept as the record of the rule.