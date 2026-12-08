## ROOT
### ROOT-C01 Remember tabs by name, not by position
- **Current behaviour:** the micro-button tab and the tab-priority tab are saved as a position in `KrowiAF_SavedData.Tabs` (ROOT-144, `Settings/Declarations.lua:104,111`). When a plugin addon is removed its tabs are deleted from the list (`Gui/Gui.lua:340`), later tabs move up, and the saved positions then point at a different tab; only a position past the end is repaired (ROOT-M04).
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

## SET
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

## SV
### SV-C01 Settings that point at account-wide data, stored per profile
- **Current behaviour:** Three settings scopes don't match the data they act on:
  - The window positions are account-wide (SV-004 `RememberLastPosition`), but "Remember position" is a per-profile toggle (`Settings/Declarations.lua:107-108`). The code itself notes the mismatch (`Options/Layout.lua:343-346`).
  - Saved pop-outs are account-wide, but persistence is a per-profile toggle (`Features/PopOut/AchievementPopout.lua:12-22,227-251`).
  - The Excluded list is account-wide only (SV-004), while the Watch List can be per character through a per-profile toggle (SV-007, `SavedVariables/Achievements.lua:301-315`, `Data/SpecialCategories.lua:50-61`).
- **Proposed behaviour:** Each remembered place, open pop-out and list has one stated scope that matches its toggle. For example: positions and pop-outs per character, or account-wide with an account-wide toggle; Watch List and Excluded with the same per-character/account choice.
- **Why more intuitive for the player:** A toggle changed on one character no longer moves windows or reopens pop-outs on another. Switching profile no longer swaps which Watch List is shown.
- **Impact on existing saved data:** Positions and pop-outs would be copied to every character, or kept account-wide. The Watch List's mixed keys (`AccountWide` plus character ids) need sorting into the chosen scope.
- **Risk:** Players who rely on one shared place or list across characters would need to set it per character.

### SV-C02 First-run tab swap and Y key only for the first character's profile
- **Current behaviour:** The swap of KAF's and Blizzard's Achievements tabs and the micro-button tab are written into the current options profile only. The "done" mark is account-wide (SV-M17, `Gui/Gui.lua:357-371,388-394`). Characters on another profile keep Blizzard's tab on the micro button (default `window.microButtonTab = 1`, `Settings/Declarations.lua:104`).
- **Proposed behaviour:** The first-run defaults apply to every profile, or the default order itself puts KAF's tab where the swap puts it.
- **Why more intuitive for the player:** Every character opens the same window from the micro button and Y.
- **Impact on existing saved data:** Profiles without saved `tabs.order` entries would change behaviour; saved entries stay.
- **Risk:** A player who deliberately uses Blizzard's tab on a second profile keeps it only where they saved it.

### SV-C03 Tabs identified by position in an account-wide list
- **Current behaviour:** Settings name tabs by their index in the account-wide `KrowiAF_SavedData.Tabs`: `window.microButtonTab`, `window.tabPriority.tab` and the defaults of `tabs.order`. A session without a tab addon can delete that addon's rows, shifting every later index without adjusting those settings. Rows are deleted only when the current profile saved an order for them (SV-M16, `Gui/Gui.lua:337-340`). The tab labels are localised once and never refreshed (`Api/TabDataApi.lua:34`).
- **Proposed behaviour:** Store a tab as `addon` plus `tab name` everywhere, keep its settings while the addon is merely disabled, and build labels at display time.
- **Why more intuitive for the player:** Disabling a tab addon for one session no longer resets its order or visibility, or moves the micro button to another tab. Labels follow the game language.
- **Impact on existing saved data:** Convert the index settings to names through the `Tabs` list once.
- **Risk:** Low; a tab whose addon was removed for good would need an explicit clean-up.

### SV-C04 Settings import can stay failed forever, with a chat line every session
- **Current behaviour:** A leaf the migration does not read (an AceDB `global`/`char` section, a search profile other than Default) fails at every load. It also fails at every update, because retries never pass "unread" records. While that lasts, the old tables are kept, migrations 2 to 4 never run (so the saved data stays unconverted, SV-C10), and the "Settings Move Failed" line prints every session (SV-M08, `Settings/Check.lua:102-129,208-211`, `Krowi_AchievementFilter.lua:82-84`).
- **Proposed behaviour:** The rebuild imports legacy settings once, best effort: what it can map is carried, the rest is dropped (or listed once). It never blocks or repeats a message.
- **Why more intuitive for the player:** No recurring warning about something the player cannot fix.
- **Impact on existing saved data:** The rebuild reads `KrowiAF_Settings` (and `KrowiAF_Options` etc. where still present) once and then removes them.
- **Risk:** An unmapped value of a long-removed option is lost; today it is also not used.

### SV-C05 Profile choice keyed by name and realm
- **Current behaviour:** A character's options and filter profile choice is keyed `"<name> - <realm>"` (`Settings/Store.lua:542,550`), while its achievement data is keyed by the registry's character id, found through the GUID (SV-004, SV-007). A renamed or transferred character silently falls back to the "Default" profile. Its old `ProfileOf` entries, one in `Options` and one in `Filters`, stay under the old name and are never read again.
- **Proposed behaviour:** Key per-character choices by the same character identity as the character data, keeping the name only for display.
- **Why more intuitive for the player:** Settings survive a name change or realm transfer.
- **Impact on existing saved data:** Map `ProfileOf` keys to characters through `CharacterList` (`Name`, `Realm`), noting the realm spelling differs (`GetRealmName` vs `UnitFullName`).
- **Risk:** Entries with no matching character in `CharacterList` would need keeping by name until that character logs in.

### SV-C06 Diagnostics written into every player's file
- **Current behaviour:** Taint diagnostics are on by default and save loaded addons, character names, errors and stacks each session for every player; nothing reads them in game except the export button (SV-001, `Settings/Declarations.lua:29`).
- **Proposed behaviour:** Collect diagnostics only when the player turns them on (or in debug mode), capped, and clear them when turned off.
- **Why more intuitive for the player:** Smaller saved files; no hidden logging.
- **Impact on existing saved data:** Drop the old taint sessions.
- **Risk:** Krowi loses the passive reports from players who never turned anything on.
- **Now in the legacy addon:** the Pop Out's `PopoutHideDebug` stacks and 40-line lifecycle log are no longer written, and migration 4 deletes them (`Features/PopOut/AchievementPopout.lua:182-191`, `Settings/Conversion.lua:337-338,383-387`). The taint diagnostics are unchanged.

### SV-C07 Deleting or ignoring a character leaves data behind
- **Current behaviour:** Ignore removes only progress; earned dates and points stay (SV-M25, `Features/DataManager/Characters.lua:94-102`). Saved records of removed achievements stay in `Completed` and `NotCompleted` (no clean-up found). An import over an existing character keeps its older records (SV-007 Notes).
- **Proposed behaviour:** Delete removes everything of that character. The Data Manager states what Ignore keeps.
- **Why more intuitive for the player:** A deleted character is fully gone; a re-imported one starts clean.
- **Impact on existing saved data:** none beyond what migration 4 already did.
- **Risk:** None for current characters.
- **Now in the legacy addon:** Delete removes the character's `Watched` entries along with its earned and progress records (`SavedVariables/SavedData.lua:130-143`, `SavedVariables/Achievements.lua:209-221`), and migration 4 dropped the orphaned watches of characters deleted earlier (`Settings/Conversion.lua:182-187`). `LastCompleted` is no longer saved (SV-028).

### SV-C08 Name and realm filled with GUID parts
- **Current behaviour:** A character without a name or realm, after the old-data migration or a Data Manager import, gets its realm set to the numeric server id and its name set to the hex player id from the GUID. The Data Manager and tooltips then show those (SV-M05, SV-M25, `SavedVariables/SavedData.lua:261-263`).
- **Proposed behaviour:** Leave name and realm unknown and show a placeholder until that character logs in, which rewrites them (`SavedVariables/SavedData.lua:101-102`).
- **Why more intuitive for the player:** No hex strings in place of a character name.
- **Impact on existing saved data:** Names that match the GUID's hex part can be cleared.
- **Risk:** None.

### SV-C09 Shared filter profile rewritten to the last character's faction
- **Current behaviour:** With "Reset faction filters" on (the default), each session sets the faction filters of the current filter profile to the logged-in character's faction, and the change is saved (SV-M36, `Filters.lua:93-110`). Alliance and Horde characters sharing a filter profile overwrite each other's faction choice, and a faction filter the player set by hand lasts only until the next session.
- **Proposed behaviour:** Keep the faction filter per character, or derive "my faction" at run time without writing it into the shared profile.
- **Why more intuitive for the player:** A filter set by hand stays, and one character no longer changes another's view.
- **Impact on existing saved data:** Saved `Faction` values in filter profiles could be dropped or kept as the hand-set value.
- **Risk:** Players who rely on the automatic switch per character get it at run time instead; none lose a stored choice that is not overwritten today.

### SV-C10 An unconverted session shows only the logged-in character and saves none of its records
- **Current behaviour:** While migration 4 fails (or migration 1 waits), the character list and every achievement record are stand-ins for the session (SV-M39, SV-M40). Per code, the Data Manager, the header's character tooltip, the Earned By and Most Progress tooltips list only the logged-in character (`SavedVariables/Owner.lua:101`, `Features/DataManager/Characters.lua:52`, `Gui/AchievementTooltip/BlizzardDefault.lua:56`); other characters' watches are hidden; Watch List changes and the login walk's results are not saved. With a failed conversion, a chat line and a Lua error appear at every login (SV-036, `Krowi_AchievementFilter.lua:87-91`). Not verified in game.
- **Proposed behaviour:** The rebuild converts legacy records best effort, skipping what it cannot read and saying so once, so it never needs to run a session on stand-ins.
- **Why more intuitive for the player:** Other characters never disappear from tooltips and the Data Manager because one entry of the file is odd.
- **Impact on existing saved data:** Today a file whose check fails stays wholly in its old shape and is retried at every load (SV-M37); best effort would convert the rest of such a file at once. Entries of an unreadable shape are already dropped today when the conversion passes (`Settings/Conversion.lua:350-361`).
- **Risk:** In a file that fails the round-trip check, the entries that cause the difference would be lost instead of kept for a fixed version.

## DATA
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

## WIN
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

## GUI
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

## ER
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

## FEAT
### FEAT-C01 Importing over an existing character replaces it
- **Current behaviour:** a confirmed replace writes the export's list entry (keeping the character's registry id) but merges achievements: existing earned dates win and achievements or progress absent from the export stay; only a not-earned achievement in the export starts its progress over (FEAT-020, `Features/DataManager/Transfer.lua:125-143`, `SavedVariables/Achievements.lua:75,101-103`).
- **Proposed behaviour:** a replace first deletes the character's saved achievements and progress, then imports, so the result matches the export.
- **Why more intuitive for the player:** "Replace" in the dialog reads as replace; today an older export cannot undo newer data and a corrected export cannot fix a wrong date.
- **Impact on existing saved data:** none.
- **Risk:** a player who relied on importing a partial export to add to a character would lose the older data.

### FEAT-C02 Ticking a tooltip box on an ignored character
- **Current behaviour:** ticking any of the three tooltip boxes clears Ignore silently, the other two boxes stay unticked, and the deleted progress only returns after a login on that character; unticking Ignore itself ticks all three and, for the logged-in character, rebuilds the cache (FEAT-005 to FEAT-008, `Features/DataManager/Characters.lua:90-108`).
- **Proposed behaviour:** grey out the three boxes while Ignore is ticked, so Ignore is turned off only through its own box.
- **Why more intuitive for the player:** one click today changes two columns with different side effects.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### FEAT-C03 Pop Outs of a removed achievement and with persistence off
- **Current behaviour:** a saved Pop Out whose achievement the addon no longer has is skipped and kept for ever; with Reopen After Login off, saved Pop Outs stay in the file unused (FEAT-026, `Features/PopOut/AchievementPopout.lua:228-250`).
- **Proposed behaviour:** forget saved Pop Outs whose achievement is gone, and clear the saved list when the player turns Reopen After Login off.
- **Why more intuitive for the player:** turning the option back on months later would not reopen long-forgotten windows.
- **Impact on existing saved data:** old entries would be removed once.
- **Risk:** an entry skipped only because of a load-timing problem (the reason the code keeps it, comment `Features/PopOut/AchievementPopout.lua:247-248`) would be lost.

### FEAT-C04 Saved Pop Outs per character
- **Current behaviour:** open Pop Outs and the last Pop Out position are account-wide (FEAT-026, FEAT-027), so every character reopens the Pop Outs another character left open.
- **Proposed behaviour:** keep the open Pop Outs per character (the position may stay account-wide).
- **Why more intuitive for the player:** a Pop Out tracks one character's goal; an alt seeing the main's Pop Outs is surprising.
- **Impact on existing saved data:** the account list would be given to the first character that logs in, or dropped.
- **Risk:** a player who uses Pop Outs as an account-wide to-do list loses that on alts.

### FEAT-C05 Resizing the reward preview changes its Starting Width and Height
- **Current behaviour:** releasing the resize handle writes the size into the Starting Width/Height settings, unrounded and beyond the sliders' maximum (FEAT-070, FEAT-071, `Features/RewardPreview/WindowMixin.lua:16-21`).
- **Proposed behaviour:** either say on the setting that the last size is remembered, or clamp and round the saved size to the slider's range.
- **Why more intuitive for the player:** the slider can show a value outside its own limits.
- **Impact on existing saved data:** out-of-range saved sizes would be clamped once.
- **Risk:** a player who resized beyond 600 x 700 gets a smaller window.

### FEAT-C06 Rename Exploration > Dragon Isles option does nothing
- **Current behaviour:** the toggle is saved but never read; the rename always happens on Retail (FEAT-105, FEAT-106).
- **Proposed behaviour:** honour the toggle (no rename when off), or drop the option.
- **Why more intuitive for the player:** an option that changes nothing.
- **Impact on existing saved data:** none; a saved false would start to take effect.
- **Risk:** players who turned it off and got used to the renamed category would see Blizzard's name again.

### FEAT-C07 Transmog Sets entry without a usable set
- **Current behaviour:** the Transmog Sets submenu shows when the achievement has set ids even when none suits the character's class and faction, giving an empty submenu (FEAT-102, `Features/RightClickMenu/TransmogSets.lua:34-41`).
- **Proposed behaviour:** show the entry only when at least one set is usable.
- **Why more intuitive for the player:** no empty submenu.
- **Impact on existing saved data:** none.
- **Risk:** none found.

### FEAT-C08 GW2_UI 6.6.1 treated as unsupported
- **Current behaviour:** the version check rejects exactly 6.6.1 while the options say at least 6.6.1 is required (FEAT-124).
- **Proposed behaviour:** accept 6.6.1 and later; compare IAT's version numerically too (FEAT-129).
- **Why more intuitive for the player:** the stated minimum works.
- **Impact on existing saved data:** none.
- **Risk:** none found.

## TEST
### TEST-C01 Keep test commands and their login hooks out of the player build
- **Current behaviour:** `/kaftest` is registered for every player (TEST-017), and two login handlers run for everyone (TEST-018, TEST-040). `/kaftest login <suite>` writes `RunOnLogin` without a debug-mode check (`Tests/Tests.lua:577-586`), and `/kaftest login off`, `/kaftest matrix` and `/kaftest matrix stop` create `KrowiAF_DebugTable.Tests` before any check (`Tests/Tests.lua:459`, `Tests/Tests.lua:502`, `Tests/Tests.lua:579`); a player without debug mode then gets "enable debug mode first" in chat on every login until `/kaftest login off` (TEST-016).
- **Proposed behaviour:** for the rebuild, ship the in-game test routines as a separate dev-only addon or module that players never load, or at least gate every sub-command, `login` included, behind debug mode.
- **Why more intuitive for the player:** players never see or trip over a developer command, and never get a repeating chat line they cannot explain.
- **Impact on existing saved data:** `KrowiAF_DebugTable.Tests`, `.Pictures` and `.PicturesRestore*` could be dropped once; a pending `PicturesRestore` should be applied first so a player's colour and size settings are not lost.
- **Risk:** none for players; Krowi's own tooling (Run-GameTests.ps1, the release gate) needs the dev module loaded.

### TEST-C02 A debug-data cleanup
- **Current behaviour:** test records accumulate in `KrowiAF_DebugTable` with no shipped way to clear them: `Runs` one per suite forever (TEST-007), `History` 10+, `Pictures` 5, `Matrix.Last`, `RequestSummary` (never read, TEST-011).
- **Proposed behaviour:** a "Clear debug data" action next to the debug options, or automatic expiry by age.
- **Why more intuitive for the player:** a player who once turned on debug mode for a bug report can get their saved-variables file back to normal size.
- **Impact on existing saved data:** none needed; the action deletes.
- **Risk:** removes runs the release gate reads; only on Krowi's machine would that matter.

### TEST-C03 Undo journal for every in-game test that changes the player's state
- **Current behaviour:** Pictures journals its setting changes in the saved variables (TEST-039). Options (window saved state, TEST-042), Timeline (six settings and event toggles, TEST-034), Tracking (game tracked achievements, TEST-033) and the matrix's DebugSwitched aside, keep their undo only in memory, so a `/reload`, crash or disconnect mid-run leaves the player's settings, tracker or options-window state as the test left it.
- **Proposed behaviour:** any routine that changes player state writes its undo before the first change and applies it at the next login, as Pictures does.
- **Why more intuitive for the player:** the player's settings are never changed by a test they did not finish.
- **Impact on existing saved data:** none.
- **Risk:** an old journal applied on a later login could overwrite a change the player made in between, unless it is tied to the session or a time window.

## LIBO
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

## LIBS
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

## BULK
### BULK-C01 Show who has not earned an achievement on English clients too
- **Current behaviour:** on enUS clients `addon.L["Not earned by:"]` keeps the plain text, without the colour and the `%s` the alias adds on other clients (BULK-023, `Localization/Shared.lua:194-195`), so the tooltip line at `Gui/AchievementTooltip/BlizzardDefault.lua:80` likely shows "Not earned by:" with no character names.
- **Proposed behaviour:** one format string per language that always carries the placeholder, the same on every client.
- **Why more intuitive for the player:** English players see the same list other players see.
- **Impact on existing saved data:** none.
- **Risk:** none; verify in game first, the cause is inferred from AceLocale's default proxy.

### BULK-C02 Complete translations or say which parts are English
- **Current behaviour:** esES, esMX and itIT lack 139 KAF texts, koKR 102, ptBR 48, zhTW 5 (BULK-020); Krowi_Util ships no esES, esMX, koKR, ptBR or zhTW file (BULK-026); `"after the end of"` exists in no locale file and shows in English everywhere (`Data/TemporaryObtainable.lua:255`).
- **Proposed behaviour:** every text the rebuild shows has a line in all 11 languages, checked by a test.
- **Why more intuitive for the player:** no English words in the middle of a translated window.
- **Impact on existing saved data:** none.
- **Risk:** none.

### BULK-C03 Decide on the unit, item and spell tooltip criteria
- **Current behaviour:** about 1840 objects (Retail) of tooltip data are loaded at every login, but the tooltip hooks that would show "criterion of achievement X" on units, items and spells are disabled (BULK-012, `Krowi_AchievementFilter.lua:50`); the option `unitTooltips.criteria.show` still exists (`Data/TooltipData.lua:70`).
- **Proposed behaviour:** either ship the feature in a taint-safe way or drop the data and the option.
- **Why more intuitive for the player:** an option that does nothing is confusing.
- **Impact on existing saved data:** removing the option leaves its saved value unread.
- **Risk:** players who remember the feature may expect it back.

### BULK-C04 Every registered achievement reachable from a KAF tab
- **Current behaviour:** 89 Retail and 31 Classic achievements are registered but placed in no category of the Expansions, Events, PvP or Specials tabs (BULK-005), e.g. 879, 886-888, 1436, 2097.
- **Proposed behaviour:** place each in a category or list them in an "Uncategorized" category, so search and filters can lead to them.
- **Why more intuitive for the player:** an achievement found by search has a place to open.
- **Impact on existing saved data:** none.
- **Risk:** none.

