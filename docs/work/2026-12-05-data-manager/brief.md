# Brief: The Data Manager becomes a feature, redesigned, and no box in it deletes data without the player knowing
Asked by Krowi (maintainer), 2026-12-05. Source: the deep dive's work item 1 ([docs/backlog.md](../../backlog.md), "Ask before wiping data", its Data Manager part), rows 35 and 39 of [docs/codebase-analysis.md](../../codebase-analysis.md), and the 106 split (Data Manager is step 9 on the [split page](https://claude.ai/artifact/3K1pLezZFEFh4gcXkuVWKt)).
Status: done (signed by Krowi 2026-12-05; merged through [#462](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/462); the CurseForge export and deletion after the merge are recorded on that PR)

## What you want and why
The Data Manager was an afterthought: a window, opened by clicking the achievement points in the window's header, where a player manages the characters the addon has seen and what each one shows in the tooltips. Krowi wants it split out as a feature now, its data-loss trap fixed, and redone: a window that resizes, that is easier to understand, with an explanation of what each column does, and if possible no separate window at all but a section of the options window.

### How it works today (`main` 61fa0950)
- **What it shows.** `KrowiAF_SavedData.CharacterList`, one entry per character GUID: name, realm, class, faction, points and four flags. Nothing else.
- **Where the data comes from.** At every login (phase 3) `addon.BuildCacheAsync` walks every achievement id for the logged-in character only (`Data/AchievementCache.lua:159-195`).
  - It writes the character's entry (`CharacterData.Upsert`, `Data/SavedData/CharacterData.lua:10-21`), sets its points to 0 and adds the points of each achievement it earned (`AchievementCache.lua:36-41`).
  - It saves the date each achievement was earned, per character, in `KrowiAF_Achievements.Completed[id].EarnedBy[guid]`; for account-wide ones only the first date (`AchievementData.lua:55-69`).
  - It saves the criteria progress of each achievement not earned yet in `KrowiAF_Achievements.NotCompleted[id][guid]` (`AchievementCache.lua:59-65, 92-96`).
  - Every other character holds what was saved the last time the player logged in on it, or what an import brought in.
- **The table.** A 1034 x 426 window (`Gui/DataManager/Frame/Frame.xml:5`), not resizable, with 11 columns 1010 px wide in total (`CharacterListFrame/CharacterListFrameMixin.lua:3-60`): Name, Realm, Class (icon), Faction (icon), Points, then the check boxes Header tooltip, Earned By, Most progress and Ignore, then the buttons Delete and Export. An Import button sits under the list. The column titles are the only explanation.
- **What the columns do.**
  - *Header tooltip, Earned By, Most progress:* unticked, the character is left out of the points tooltip on the header (`Gui/WindowFrames/AchievementFrameHeader.lua:81`), the Earned By lines of an achievement's tooltip (`Gui/AchievementTooltip/BlizzardDefault.lua:20`) or its Most progress lines (`Gui/AchievementTooltip/MostProgress.lua:19`).
  - *Ignore:* ticking it unticks the three boxes, **deletes the character's earned dates and progress** and sets its points to 0, with no question (`CharacterListEntry/CharacterListEntryMixin.lua:122-134`, `AchievementData.lua:146-150`).
  - *Delete:* asks, then removes the character and its data (`CharacterListEntryMixin.lua:157-200`).
  - *Export / Import:* the character's entry, earned dates and progress as text, through the text window (`Gui/DataManager/DataManager.lua:68-197`, docs/work/2026-12-04-data-manager-import).
- **The debug tabs.** In debug mode, on Retail, the window shows a tab per entry of `Slots.DataManagerTabs`: today only Event reminders' log of what its schedule watcher saw (`Frame/FrameMixin.lua:70-160`).
- **The settings.** Remember position and Reset position (Window > Position) and the list's scroll speed (Window > Data Manager): `window.rememberPosition.dataManager`, `dataManager.mouseWheelPanScalar` (`Options/Layout.lua:320-330, 592-600, 652-668, 1536-1540`).

## Done when
1. **Test first.** A non-frame module holds the list's data and actions (sort, the flags, Ignore, Delete), so the headless suite can model it. Its scenarios in `Tests/DataManager.lua` and `run-tests.lua`, `Recorded` the behaviour on `main`, `Target` the fixed one:
   - `ignore-wipes` (row 35): `Recorded` "earned dates and progress deleted, points 0"; `Target` "progress deleted, earned dates and points kept" (decision 2C).
   - `list-after-delete` (row 39): after a sort on the Delete or Export column, a deleted character still lists; `Recorded` "stale", `Target` "gone".
   - `sort-kept` (row 39): every refresh flips the sort; `Recorded` "flips", `Target` "kept".
   - `delete-own-character`: deleting the logged-in character; `Recorded` "the header errors", `Target` "no Delete on its row".
2. **The before-run.** `Run-GameTests.ps1 datamanager` on Retail is green on this branch before the change starts (`docs/sdlc-playbook.md`).
3. **A feature.** `Features/DataManager/`, registered without a switch (Krowi, 2026-11-13), passes the `feature-boundary` rule and the headless `features` suite (always started; its section and help page). The core names no part of it.
4. **The look**, per decision 1. With the options window:
   - Its section (under Achievement window, after Calendar) shows the table as on the approved mockups (decision 1): faction icon, the name in its class colour, the realm in grey, "you" on the logged-in character's row, Points, the four check boxes, Export and Delete, and Import beside the Characters heading.
   - Hovering a column title or a cell shows what that column does in the help pane, and the section's help page explains the whole of it.
   - Clicking the points in the header opens the options window at that section.
   - The old window, its three settings rows and `KrowiAF_DataManagerFrame` are gone.
   - The `options`, `escape` and `help` suites follow the change.
5. **Export and import work as before.** `export-roundtrip`, `import-roundtrip` and the 2026-12-04 import scenarios are green in game on Retail and Mists.
6. **The debug log** of every `Slots.DataManagerTabs` entry shows read-only in debug mode, on Retail, through the slot's unchanged `{Order, Name, GetText}`. `log-read-only` and the `features` suite's tab check are green.
7. **Texts.** Every text of the feature in all 11 languages (`feature-texts`); `Check-Repo.ps1` 0 errors.
8. **In game.** Krowi's look on Retail first; then `/kaftest matrix` on Retail and Mists, `Read-GameErrors.ps1` with no new row, and the memory after login.
9. **Reviews.** `krowi:taint-reviewer` and `/code-review` find nothing, or their findings are listed in the PR.
10. **With decision 1A, the library part.** The new element kind in Krowi_Options, proven by its own headless suite and test addon, merged there and **released (2.2) before KAF's PR merges**. KAF releases every few days (107.1 on 2026-12-04), and `krowi:release`'s preflight fails on a library pinned past its newest release, so an unreleased library on KAF's `main` would block every KAF release.

## Root cause
Three of the changes are bug fixes.
- **Ignore deletes on a tick** (row 35). `ToggleIgnoreCharacter` calls `DeleteForCharacter` as soon as the box is ticked (`CharacterListEntryMixin.lua:122-129`). Unticking clears the flags and rebuilds only the logged-in character's data (`:135-146`): an alt's earned dates and progress are gone until the player logs in on it. Ticking any of the three tooltip boxes also unticks Ignore without bringing anything back (`:84-88, 97-101, 110-114`). While a character is ignored, its progress is not saved (`AchievementCache.lua:92`, `AchievementData.lua:72, 81`), but its earned dates and points are saved again at its next login (`AchievementCache.lua:86-88`; `SetEarnedBy` and `AddPoints` do not read Ignore). So Ignore deletes more than it then keeps out.
- **The list freezes and the sort flips** (row 39). `GetSortedCharacters` keeps the last clicked column and returns the cached list whenever that column is Delete or Export (`CharacterListFrameMixin.lua:83-89`). It also flips the column's direction on every call, and `Refresh` calls it on every show, hide and earned achievement (`:115-176, 236-244, 258-261`).
- **Deleting the logged-in character** (found by reading, not reproduced yet). Its row has a Delete button like any other. After it, `KrowiAF_SavedData.CharacterList[UnitGUID("player")]` is nil until the next login, and the header's points text indexes it on every refresh (`Gui/WindowFrames/AchievementFrameHeader.lua:236`, in a hook on `SetText`, `:223`), so it should error each time the header redraws.

## Decisions
**1. Options window or own window** (Krowi's question).
- **A. (Recommended) A section of the options window.**
  - *What you see:* "Data Manager" under Achievement window, after Calendar. The table is a list of rows on the page, the help pane on the right explains the column under the mouse, and the section's help page explains the whole tool when nothing is hovered. The options window resizes **in height only** (its width is fixed by the library, `WindowLayout.lua:22-31`), so more characters show as it grows taller, never wider. Clicking the header's points opens it there; Export and Import still open the text window.
  - *The row must shrink* from 1010 px to the page's 635. Class becomes the name's colour, faction an icon before it, realm grey after it:

    ```
    Character                     Points   Points   Earned   Most      Ignore
                                           tooltip  By       progress
    [A] Krowi - Frostmane          21 430    [x]      [x]      [x]       [ ]     Export  Delete
    [H] Krowidhone - Doomhammer    12 005    [x]      [ ]      [x]       [ ]     Export  Delete
    [Import a character]
    ```
  - *Cost:* the library has no element that can draw this (its Grid is five check boxes per row, `RowMixins.lua:694-760`), so Krowi_Options gets a table kind: its own work folder and PR in `Krowi_Libraries\Krowi_Options`, and a 2.2 release on your go **before KAF's PR can merge** (Done when 10). The session "Options profiles data loss protection" is giving Krowi_Options its playbook (your word, 2026-12-05), then moves the Profiles page into the library with Confirm on button rows, in the same files (`Kinds.lua`, `RowFrames.lua`, `RowMixins.lua`). A new kind only adds to those files, so either can go first; which one is your call. You decided in that session that 2.2 waits for the table kind (2026-12-05, "Wait for the table"): both ship in 2.2, under its one changelog entry, each file's minor raised once, and KAF's own Profiles change starts after that release. Three settings rows go (remember position, reset position, scroll speed), and so does `KrowiAF_DataManagerFrame`, a frame name the grill kept public (no addon is known to use it).
  - *What it saves:* no window of its own to move, remember, skin or close. The split then needs none of the window parts the split page planned for it (window build phase, skins' `Apply`, movable windows), which Browsing history and Calendar were to build first.
- **B. Its own window, made resizable.**
  - *What you see:* today's window, resizable in both directions, with a tooltip on each column title saying what it does.
  - *Cost:* no library change. The split builds the movable-windows slot and new ElvUI and EllesmereUI skin parts now, ahead of Calendar and Browsing history; the position and scroll-speed rows move into the Data Manager's own section.

Without a decision nothing is built. Recommendation: A. It answers "resizable" in height only, but it puts the explanations where the options window already shows them and removes a whole window and its settings, which outweighs the library change.

Answered by Krowi, 2026-12-05: **A, after mockups compared against today's view** ("D1A i want to see mockups first compared against this view", with a screenshot of today's window). The mockups: [Data Manager mockups: today vs the options window](https://claude.ai/artifact/Aok1En3oBwBQ9HkuF9LK22), today's screenshot beside the section drawn to the window's real sizes, with the help pane answering a hover on each column. Krowi's verdict on them, 2026-12-05: "Looks good". The in-game look gate (rollout step 6) still decides the real look.

Amended by Krowi at the look gate, 2026-12-05: the section looked cramped beside the help pane ("it would benefit more from the space how it works is using"). Asked whether the Data Manager belongs in the options at all, Krowi chose a setting of the options window instead: "add a setting to the options window (krowi_options work) to have a wide view option that affects the entire options screen and not a single window ... use the talent frame's width for the 'wide' setting". So Krowi_Options 2.2 also gets a Wide view check box in the window's footer, shared by every addon's tab like its other window settings; with it on, the window is as wide as Retail's talent frame (`PlayerSpellsFrame`, 1618 px, `Blizzard_PlayerSpellsFrame.xml:11`) and the page grows with it (635 to about 953 px), the help pane keeping its width. A table's columns grow in proportion to fill a wider page. Decided by the session: 1618 is the whole window's width with the pane open, which still fits a 1920 px screen; a second look gate judges it.

**2. What Ignore does.**
- **A. Ignore keeps deleting, and asks first.**
  - *What you see:* ticking Ignore asks "Ignore <name>? Its saved earned dates and progress are deleted; they come back only when you log in on <name>." Yes deletes, as today; No leaves the box unticked.
  - *Cost:* one question in 11 languages. A box that deletes is still a box that deletes, behind a question.
- **B. (Recommended) Ignore never deletes.**
  - *What you see:* Ignore hides the character from the three tooltips and stops saving its progress; whatever is saved stays, and unticking shows it all again. Delete stays the one action that removes data, and it already asks.
  - *Cost:* ignoring a character no longer frees saved-variable space; a player who wants that uses Delete. Characters ignored before keep what Ignore already deleted.
  - *The rest stays as today:* ticking Ignore unticks the three tooltip boxes, unticking it ticks them again, and ticking one of them unticks Ignore. Points are no longer set to 0; they keep the last saved value.

Without a decision the box keeps deleting silently. Recommendation: B. It removes the trap instead of guarding it, and its help text can say exactly what the code does.

Krowi's question, 2026-12-05: Ignore deletes because it was easier at runtime not to check for it, and once ignored nothing was written for the character either; what is the impact of never deleting? The facts:
- **Runtime:** no new check. Every place that reads another character's data already skips an ignored one through the three flags Ignore sets: the points tooltip (`AchievementFrameHeader.lua:81`), Earned by (`BlizzardDefault.lua:20`) and Most progress (`MostProgress.lua:19`). The deletion is not what keeps it out.
- **What is written while ignored:** its progress is not (`AchievementCache.lua:92`, `AchievementData.lua:72, 81`), but its earned dates and points are, at its next login (`AchievementCache.lua:86-88`). So "nothing written" holds for progress only.
- **Size**, measured on Krowi's WoW1 saved variables (6.4 MB, 34 characters, none ignored): the per-character data is 4.4 MB, about 130 KB a character, almost all of it progress (about 138 KB for an alt) and about 2 KB of earned dates. Under B an ignored character keeps that, in the file and in memory at every login, and it does not grow, since its progress is not saved while ignored.
- **A middle way, C:** ticking Ignore deletes only the progress, without asking, and keeps the earned dates. That frees nearly all the space; the progress comes back at the first login on that character after Ignore is unticked, and it is never shown while the character is ignored. Still a box that deletes, but only what the game gives back.

Answered by Krowi, 2026-12-05: **C** ("C: delete progress only"). Decided by the session with it: the points keep their last saved value, the earned dates and the last-completed list stay, and the rest stays as today (ticking Ignore unticks the three tooltip boxes, unticking it ticks them again, ticking one of them unticks Ignore; unticking it for the logged-in character rebuilds its data at once). Ignore's help says the progress is deleted and comes back at the first login after unticking.

**Decided earlier by Krowi, applied here:**
- No switch: the Data Manager is a feature that is always on (split page, 2026-11-13).
- Its section sits under Achievement window, after Calendar (split page default, 2026-11-13).

**Decided by the session:**
- *Registration without a switch* (split page part A) is built here, since Pet battle links has not split yet.
- *The text window moves to the core* (part H): `Gui/TextFrame/`, its name `KrowiAF_TextFrame` kept. The core's debug exports, Map Verifier and the two skins' hooks use the core getter.
- *The header's points click* is set by the feature on the core's button `KrowiAF_AchievementFrameHeaderButton`. Part F (one slot for the hover and the click) stays with the points tooltip split.
- *The log slot keeps its name and shape* (`Slots.DataManagerTabs`, `{Order, Name, GetText}`). The session "Event reminder schedules" asked for this; it touches none of these files.
- *Map Verifier stays core* where it is; only its include leaves the Data Manager's manifest. Its own split comes later.
- *The table kind's shape* (columns with a title, a width and a help text; cells as text, icon, check box or button) is designed in the library's work folder. The per-character flags are not options there: the section's Defaults button and the changed count never touch them.
- *The logged-in character's row has no Delete*, as the import already refuses that character (2026-12-04): the addon keeps its data from the game. A scenario `delete-own-character` records today's error first.
- *The list's logic leaves the frames first, unchanged* (rollout step 4), so the headless suite can record `main`'s behaviour before anything is fixed.
- *The two Krowi_Options changes merge in the order they are ready*; the second is cut from `main` after the first and raises only the minors the first did not raise for 2.2. Nothing a player sees depends on the order.
- *The old window's saved values go with it* (with 1A), through migration 2 (`Settings/Migrations.lua`): `window.rememberPosition.dataManager`, `dataManager.mouseWheelPanScalar` and `KrowiAF_SavedData.RememberLastPosition.DataManager`, so no value stays saved under a key nothing declares; `Settings/Renames.lua:65, 191`, which rename older keys into them, lose those two lines. Reversed by reverting: the settings come back at their defaults (Undo). (This bullet lost its opening words in 862ee0b5 and was split out again on 2026-12-05; its text is unchanged otherwise. Built differently: `Renames.lua` keeps its two lines, see `plan.md`, Progress.)

## Rollout
1. Krowi decides 1 and 2 and signs. This branch `feature/2026-12-05-data-manager`, worktree `feature-2026-12-05-data-manager`.
2. The before-run (Done when 2).
3. **With 1A:** the table kind in Krowi_Options (its playbook merged 2026-12-05, TheKrowi/Krowi_Options#18), in its own work folder, branch and PR, merged by the session; its test set is every headless suite and `/kotest` on Retail and Mists (Krowi_Options' playbook).
4. **Core parts, behaviour unchanged:** registration without a switch, the core text window, and the list's logic moved out of the frames into a module. The `features`, `escape`, `options` and `datamanager` suites stay green.
5. **Test first** (Done when 1): the scenarios recorded red against the moved, unchanged logic. Then the feature: the table, Ignore, the logged-in character's row, the header click, the log entries. The old window, its settings rows and their saved values go, the values through a numbered migration (`Settings/Migrations.lua`).
6. **Look gate:** deployed to Retail, Krowi checks the section in game.
7. The suites the change reaches, `/kaftest matrix` on Retail and Mists, the memory, the reviews.
8. **Gated, with 1A:** the Krowi_Options 2.2 release on Krowi's go, then KAF's `Libs/Krowi_Options` moved to its tag.
9. PR into `main`, merged by the session; `_Packaging/Changelog.md` lines (`Krowi_Options library updated to 2.2` among them).
10. The CurseForge export of the new texts (standing permission). Deleting the retired ones there asks Krowi.

## Undo
- **KAF:** revert the merge commit. The window and its three rows come back; the migration dropped the two position and scroll-speed values, so those return to their defaults (position not remembered, speed 1). The progress an Ignore deleted under 2C is not restored by a revert; it comes back at the first login on that character after Ignore is unticked, as today.
- **Krowi_Options:** the kind only adds; an addon that does not use it sees no change. A released 2.2 cannot be taken off the hosts; a fix ships as 2.2.1.

## Areas of concern
- **Data leaving the machine, money, live devices:** none.
- **Anything irreversible:** deleting a character's saved data. Delete keeps its question. Ignore (2C) deletes only the progress, which the game gives back at the first login after unticking; the earned dates, which a character no longer played could never get back, stay. The migration that drops three saved values runs once, one way (Undo above).
- **Taint and secret values:** the options window is the library's own frame and the table its own rows; no Blizzard frame or hook changes. The questions use the library's or Krowi_PopupDialog, not a new `StaticPopupDialogs` entry. Saved data only, no secret values. `krowi:taint-reviewer` on the diff.
- **Retail, Mists and Forever:** the table and the export work on Retail and Mists; the debug log stays Retail only, as today. Forever does not load KAF.
- **Plugins and skins:** with 1A, the ElvUI and EllesmereUI Data Manager skins go with the window (`Plugins/ElvUI.lua:455-507`, `Plugins/EllesmereUI.lua:673-700`); their text window skins hook the core getter instead.
- **Saved variables and migrations:** `CharacterList`, `KrowiAF_Achievements` and the flags keep their shape. One migration drops `window.rememberPosition.dataManager`, `dataManager.mouseWheelPanScalar` and `KrowiAF_SavedData.RememberLastPosition.DataManager`.
- **Every locale:** about 55 existing Data Manager texts miss in esES, esMX, itIT, koKR and ptBR (split research), plus the new column help, section card and help page; all 11 languages in this change.
- **Embedded libraries:** with 1A, Krowi_Options changes in `Krowi_Libraries`, never in `Libs/`; its minors raised per file, its two-copy gate at its release.
- **The data snapshots and the headless pipeline:** unchanged; no data file moves.
- **Background jobs that allocate:** the list's `ACHIEVEMENT_EARNED` refresh, only while the list shows, gets a `Check-Repo.jobs` line at its new path.
- **Player-facing text:** column names and help texts follow `REVIEW.md` (Texts); the changelog says what the player now sees.

### Rules nothing enforces
- The before-run comes before the change.
- Krowi's look in the real client before the merge.
- Only the suites the change can reach run.
- The style of player-facing text.

## Needs you
- The signature.
- The look gate: the section (or window) on Retail, in game.
- Deleting the retired texts on CurseForge.
- With 1A: the go for the Krowi_Options 2.2 release, which comes before KAF's merge.

The signature covers: this branch and worktree; with 1A a branch, work folder and PR in `Krowi_Libraries\Krowi_Options`; the edits in the files named above, the tests, the locale files and the migration; deploys to Retail and Mists and the in-game runs (asking first when the PC was used in the last 5 minutes); pushing both branches; the PRs and their merges; the CurseForge export of the new texts.

## Out of scope
- What the event reminders' log says (session "Event reminder schedules").
- The Krowi_Options profile questions, and Clear all and Include all (the other two parts of deep-dive item 1).
- The Map Verifier split, the points tooltip split (part F) and the zip-only list.
- What an import keeps (done in docs/work/2026-12-04-data-manager-import).