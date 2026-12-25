# Plan: The browsing history as a feature that switches off
Brief: [brief.md](brief.md). Status: draft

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
- In game: pending, with the two features before this one.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: the help text sent players to AddOns in the game's key bindings; the keys stand under the addon's own name | the text, in every language | none beyond this item |
| Both reviews: with arrows that could not be made, Show me and the ElvUI and GW2_UI skins raised a second error | each leaves without them; `isolation` `history-show-me` | none beyond this item |
| Code review: no test failed when a selected achievement no longer reached the history | the `isolation` history scenarios go through the list's own selection handler | none beyond this item |
| Code review: nor when recording did not resume, when the arrows showed although switched off before the window's load, or when Show me ignored the switch | `isolation` `history-switched-on-again`, `history-off-before-window`, `history-show-me` | none beyond this item |
| Code review: the German name read as progress of earned achievements; the card had the event timeline's icon; stale `OPTIONS.md` and comments | all of them; the Korean name stays, the word the arrows always used | none beyond this item |
| Taint review | no taint finding | none beyond this item |