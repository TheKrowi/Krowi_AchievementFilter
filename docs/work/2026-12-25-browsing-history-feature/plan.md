# Plan: The browsing history as a feature that switches off
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/BrowsingHistory/` (was `BrowsingHistory.lua` and `Gui/BrowsingHistory/`): the registration, the records, the arrows, the settings with the key bindings, the help page.
- `Slots.lua` (`TabFrames`, `SelectionWatchers`), `Gui/Gui.lua`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`, `Gui/FilesModern.xml`, `Gui/FilesClassic.xml`, `Bindings.xml`, `Krowi_AchievementFilter.lua`, `Krowi_AchievementFilter.toc`.
- `Options/Layout.lua`, `Options/Window/Map.lua`, `Settings/Declarations.lua`: the parts that left.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua` and a part `BrowsingHistory.lua` per skin.
- The languages: five texts in, three out, one shorter; the changelog and the documents that name the files.
- The suites `features`, `isolation`, `options`, `help`, `settings`, `navigation`.

## Order of work
1. The slots and the feature, the skins, the tests, the documents, the reviews, the pull request.
2. The game test for the three features, then the merges in order.

## Risks
- **A player's key or choice is lost:** the commands and the setting keep their names (`features` `-binding`, `settings` `old-file-same-values`).
- **The arrows stand elsewhere or on Blizzard's tabs:** `navigation` selects each tab over the real loader; the look in the game.
- **A skin breaks at login:** `features` `header-row-<skin>` loads each over a stand-in of its addon; no skin runs in the game.

## Proof
- Headless, Retail and Classic: `features`, `isolation`, `options`, `help`, `settings`, `navigation`, `loader` pass; the whole-tree lint has only `main`'s own error (the unused text Report Achievement).
- In game (2026-12-25, Retail 12.1.7 and Mists 5.5.4), one run for the world map button, the achievement calendar and the browsing history together: the affected suites in all 13 matrix steps (every feature on, off, and each alone), Retail 3,648 passed, Mists 3,399 passed, 0 failed, no error of the addon. Seen on both: the keys do nothing before the window's first load and with the switch off, stop at the start of the history and go forward again with one press; the arrows leave at once when the switch goes off (Retail).
- By hand on both clients, since no suite presses it: Show me of all three help pages; on Retail also the world map button off after a reload.
- Suites, decided: every suite of the tool's list in every matrix step, plus `pictures` `calendar` and `reminders` on Retail, because the moved files load with every suite; the skins' functions run in no suite in the game and are held by the headless `header-row-<skin>`.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: the help text sent players to AddOns in the game's key bindings; the keys stand under the addon's own name | the text, in every language | none: fixed on the spot |
| Both reviews: with arrows that could not be made, Show me and the ElvUI and GW2_UI skins raised a second error | each leaves without them; `isolation` `history-show-me` | none: fixed on the spot |
| Code review: no test failed when a selected achievement no longer reached the history | the `isolation` history scenarios go through the list's own selection handler | `.claude/rules/tests.md` |
| Code review: nor when recording did not resume, when the arrows showed although switched off before the window's load, or when Show me ignored the switch | `isolation` `history-switched-on-again`, `history-off-before-window`, `history-show-me` | `.claude/rules/tests.md` |
| Code review: the German name read as progress of earned achievements; the card had the event timeline's icon; stale `OPTIONS.md` and comments | all of them; the Korean name stays, the word the arrows always used | none: fixed on the spot |
| Taint review | no taint finding | none: nothing to learn from |