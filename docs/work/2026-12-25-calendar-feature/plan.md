# Plan: The achievement calendar as a feature that switches off
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/AchievementCalendar/` (was `Gui/AchievementCalendar/`): the registration, the button and frame, the settings, the help page.
- `Slots.lua` (`HeaderButtons`, `MovableFrames`), `Gui/HeaderButtons.lua` (new), `Gui/MovableFrames.lua`, `Gui/Gui.lua`, `Gui/FilesModern.xml`, `Gui/FilesClassic.xml`.
- `Features/EventReminders/EventReminders.lua`, `Timeline/Button.lua`: the timeline's button through the row.
- `Options/Layout.lua`, `Options/Window/Map.lua`, `Options/Window/Help/Help.lua`, `ShowMe.lua`, `Settings/Declarations.lua`: the parts that left.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua` and a part `AchievementCalendar.lua` per skin; their Event reminders parts lose the anchor.
- The languages: three texts out; the changelog, the documents, the lists that name the files.
- The suites `features`, `isolation`, `options`, `help`, `settings`, `timeline`, `navigation`, `escape`, `pictures`.

## Order of work
1. The row and the feature, the timeline's button, the skins, the tests, the documents, the reviews, the pull request.
2. The browsing history's branch starts on this one; one game test covers the three, then the merges in order.

## Risks
- **A player's choice is lost:** the keys stay; the old file's values are compared by option (`old-file-same-values`).
- **The header looks different:** `isolation` `header-row*` hold the places; the look in the game with both on, and with the calendar off.
- **A skin breaks at login:** `features` `header-row-<skin>` loads each over a stand-in of its addon; no skin runs in the game.

## Proof
- Headless, Retail and Classic: `features`, `isolation`, `options`, `help`, `settings`, `timeline`, `navigation`, `loader`, `escape`, `worldmap`, `popups` pass; the whole-tree lint has only `main`'s own error (the unused text Report Achievement).
- Suites, decided: the ones `Get-AffectedSuites.ps1` prints, plus `pictures` `calendar` and `reminders` on Retail, which read the calendar's frames; nothing else reads them.
- GW2_UI greyed the button's place options only while its notifications were on; it now does whenever it places the button.
- In game (2026-12-25, Retail 12.1.7 and Mists 5.5.4), one run for the world map button, the achievement calendar and the browsing history together: the affected suites in all 13 matrix steps (every feature on, off, and each alone), Retail 3,648 passed, Mists 3,399 passed, 0 failed, no error of the addon. Seen on both: with the calendar off the event timeline's button stands in its place, and no calendar frame exists.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: the check that a settings-profile switch leaves the calendar's place alone counted a call nothing makes any more | the settings suite counts the write of the place | `.claude/rules/tests.md` |
| Code review: no test failed when the button stopped following its position settings, when the window stopped making its row of buttons, or when a login filled the first day of the week with the calendar off | `settings` `profile-switch-window` and the new `calendar-login-weekday`, `navigation` | `.claude/rules/tests.md` |
| Code review: the button's two position rows were named unlike the same rows of Event reminders | they share its texts, the old ones are gone from every language | none: fixed on the spot |
| Code review: `OPTIONS.md`, two documents and a comment named the old places; the text Weekdays had no reader | all five | none: fixed on the spot |
| Review: an error while the button is made would give a second one in the ElvUI and GW2_UI skins | both skins leave without it | none: fixed on the spot |
| Taint review | no findings | none: nothing to learn from |