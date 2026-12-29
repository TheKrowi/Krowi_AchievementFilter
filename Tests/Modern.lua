local addonName, addon = ...
addon.Tests.Modern = {}
local modern = addon.Tests.Modern
local modernWindow = addon.ModernWindow -- nil on Classic, whose .toc line leaves its files out
local savedData = addon.SavedVariables.SavedData

-- The modern window (docs/work/2026-12-28-modern-window, Features/ModernWindow/): the real window opened and closed the
-- ways a player does, in game and headlessly (.claude/tools/headless/modern-model.lua, where every read of a global only
-- Blizzard_AchievementUI has raises, and every way to load it is counted). The feature is off by default: a run without
-- it is a SKIP per scenario; its state against its switch is the features suite's.

local positionKey = "ModernWindow"

-- Headless: only a model can say it (the screen's size, a drag, the moment before the first opening). Both: with today's
-- window open next to it, after the scenarios without
modern.Scenarios = {
    -- after the login, before anything opened it
    {Name = "not-made-at-login", Headless = true, Recorded = "no frame", Target = "no frame"},
    -- the same in the other login: the entry in a player's menu opens it, with Guild as the first tab
    {Name = "player-menu-first", Both = true, Headless = true, Recorded = "opened on Expansions, asked", Target = "opened on Expansions, asked"},
    -- the first opening of the session, before any other scenario draws a tab
    {Name = "tab-counts-itself-only", Headless = true, Recorded = "the first with a button, the open tab only", Target = "the first with a button, the open tab only"},
    {Name = "icon-opens", Recorded = "opened", Target = "opened"},
    {Name = "icon-closes", Recorded = "closed", Target = "closed"},
    {Name = "x-closes", Recorded = "closed", Target = "closed"},
    {Name = "escape-closes", Recorded = "closed", Target = "closed"},
    -- opening it must never pull Blizzard's window in
    {Name = "blizzard-not-loaded", Recorded = "not loaded by it", Target = "not loaded by it"},
    -- without a remembered place: 8 beside today's window where that fits, else in the middle
    {Name = "first-place", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-moved", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    -- today's window exists but shows no tab of the addon's, so it is still as narrow as Blizzard makes it
    {Name = "first-place-narrow-today", Headless = true, Recorded = "right of today's by 8", Target = "right of today's by 8"},
    {Name = "first-place-small-screen", Headless = true, Recorded = "in the middle", Target = "in the middle"},
    -- closed somewhere else and opened again, and what a reload would read
    {Name = "place-kept", Recorded = "same place, saved", Target = "same place, saved"},
    {Name = "drag-saves", Headless = true, Recorded = "moved, saved", Target = "moved, saved"},
    -- Make windows movable off; headless, since the setting also rebuilds how today's window moves
    {Name = "not-movable", Headless = true, Recorded = "stays", Target = "stays"},
    -- [[ The tabs ]]
    {Name = "tab-click", Recorded = "every tab opens", Target = "every tab opens"},
    -- a category and an achievement selected, another tab, and back
    {Name = "tab-remembers", Recorded = "same category and achievement, in view", Target = "same category and achievement, in view"},
    {Name = "tab-remembers-far-down", Recorded = "out of view, in view", Target = "out of view, in view"},
    -- the place and the switch each tab has in the options
    {Name = "tabs-order", Headless = true, Recorded = "the other way round", Target = "the other way round"},
    {Name = "tab-hidden", Headless = true, Recorded = "no button, stays open, opens", Target = "no button, stays open, opens"},
    {Name = "tabs-all-hidden", Headless = true, Recorded = "no buttons, where it last was", Target = "no buttons, where it last was"},
    {Name = "tabs-all-hidden-first", Headless = true, Recorded = "Expansions", Target = "Expansions"},
    -- the Watch List was loaded again, by one of its options
    {Name = "tab-loaded-again", Headless = true, Recorded = "the open one at its first, the other where it was", Target = "the open one at its first, the other where it was"},
    -- one another addon registers, under that addon's name in the options
    {Name = "tab-plugin", Headless = true, Recorded = "its button, its own categories", Target = "its button, its own categories"},
    {Name = "tabs-fit", GameOnly = true, Recorded = "fit, cut, fit again", Target = "fit, cut, fit again"},
    -- [[ The categories ]]
    {Name = "category-first", Recorded = "the Summary, its page", Target = "the Summary, its page"},
    {Name = "category-row", Recorded = "name and counts, highlighted, next not, Summary: its name, arrow", Target = "name and counts, highlighted, next not, Summary: its name, arrow"},
    -- a click folds one open and selects it, one below it is indented, and a second click folds it again
    {Name = "category-click", Recorded = "open and selected, indented, folded and selected", Target = "open and selected, indented, folded and selected"},
    {Name = "category-tooltip", Recorded = "its name and counts, Summary: none", Target = "its name and counts, Summary: none"},
    -- a change redraws it where it was scrolled to
    {Name = "category-scroll-kept", Headless = true, Recorded = "at the same category", Target = "at the same category"},
    -- the selected one is no longer listed, here because the filters hide everything in it
    {Name = "category-gone", Headless = true, Recorded = "the first one", Target = "the first one"},
    -- the data is not loaded yet at the first opening, then it is; and loaded again later
    {Name = "category-not-loaded", Headless = true, Recorded = "empty, then the first one", Target = "empty, then the first one"},
    {Name = "category-loaded-again", Headless = true, Recorded = "the first one, at the top", Target = "the first one, at the top"},
    -- on every tab, every category folded open in turn, with Merge Small Categories on and off: the list and the counts of today's window
    {Name = "categories-same", Both = true, Headless = true, Recorded = "every list the same", Target = "every list the same"},
    {Name = "categories-apart", Both = true, Recorded = "neither moved the other", Target = "neither moved the other"},
    -- closed during the change, it shows it at its next opening
    {Name = "categories-changed-closed", Both = true, Headless = true, Recorded = "the same after opening", Target = "the same after opening"},
    -- [[ The achievements ]]
    {Name = "achievement-row", Recorded = "every row right", Target = "every row right"},
    -- a description of one line, of two and of many: under the name and inside the row, the first two whole.
    -- GameOnly: only the game measures a text
    {Name = "achievement-row-fits", GameOnly = true, Recorded = "every text fits", Target = "every text fits"},
    {Name = "achievement-click", Recorded = "selected, moved, let go", Target = "selected, moved, let go"},
    {Name = "achievement-other-category", Recorded = "let go, at the top", Target = "let go, at the top"},
    {Name = "achievement-right-click", Recorded = "its menu, not selected", Target = "its menu, not selected"},
    {Name = "achievement-modifier", Recorded = "handled, not selected", Target = "handled, not selected"},
    {Name = "achievement-tooltip", Recorded = "its own", Target = "its own"},
    -- the game says it is tracked, then no longer, and once while the window is closed
    {Name = "achievement-tracked", Headless = true, Recorded = "mark, none, mark at the opening", Target = "mark, none, mark at the opening"},
    -- a change redraws it where it was scrolled to, with the same one selected
    {Name = "achievement-scroll-kept", Headless = true, Recorded = "same place, same one selected", Target = "same place, same one selected"},
    -- gone from the list while it is selected
    {Name = "achievement-rejected", Headless = true, Recorded = "let go", Target = "let go"},
    -- selected by the shared code though the filters hide it, as a chat link does in today's window
    {Name = "achievement-hidden-shown", Headless = true, Recorded = "listed and selected", Target = "listed and selected"},
    {Name = "achievement-into-view", Recorded = "in view, selected", Target = "in view, selected"}, -- the last of the list, selected by the shared code
    {Name = "achievement-texts", Headless = true, Recorded = "not loaded, failed, none selected, empty, no text", Target = "not loaded, failed, none selected, empty, no text"},
    -- for every category of every tab: the achievements of today's window in the same order under the same merged categories,
    -- with Merge Small Categories on and off, and with each way of sorting
    {Name = "achievements-same", Both = true, Headless = true, Recorded = "every list the same", Target = "every list the same"},
    {Name = "achievements-apart", Both = true, Recorded = "neither moved the other", Target = "neither moved the other"},
    -- an earn with both open: both show it, and it counts no more than with today's alone
    {Name = "achievements-earn", Both = true, Headless = true, Recorded = "shown in both, counted once", Target = "shown in both, counted once"},
    -- [[ The open achievement ]]
    -- two texts, a bar and another achievement, with the game's functions stood in for: all of it in its row, which is as high as the
    -- list reckons with, and nothing of it on another
    {Name = "open-shows", Recorded = "description, reward, 1 done of 2, 3 / 10, One done, higher row", Target = "description, reward, 1 done of 2, 3 / 10, One done, higher row"},
    {Name = "open-series", Recorded = "3 steps in order", Target = "3 steps in order"},
    {Name = "open-nameless", Recorded = "3 / 10, others left out", Target = "3 / 10, others left out"}, -- today's has an empty line for each
    {Name = "open-nothing-more", Headless = true, Recorded = "selected, as high as before, a long description opens", Target = "selected, as high as before, a long description opens"},
    {Name = "open-columns", Headless = true, Recorded = "as fit 3, one 1, forced 2, cut, runs over, own line", Target = "as fit 3, one 1, forced 2, cut, runs over, own line"},
    -- the one selected next stands below it, above it, or partly out of the list; and one higher than the list
    {Name = "open-stays-in-place", Headless = true, Recorded = "below, above, whole in view, from its top, also by a click, in view when closed, stays when it changes in view, a redraw and the game's news above the view move nothing",
        Target = "below, above, whole in view, from its top, also by a click, in view when closed, stays when it changes in view, a redraw and the game's news above the view move nothing"},
    -- the game hides one: when it is opened, and later
    {Name = "open-secrets", Headless = true, Recorded = "stays closed, stays as it was", Target = "stays closed, stays as it was"},
    -- Compare: the other's date hangs from the top of the row, whatever its height
    {Name = "open-compare-date", Recorded = "from the top", Target = "from the top"},
    {Name = "open-one-at-a-time", Recorded = "moved, closed, gone with its row, back", Target = "moved, closed, gone with its row, back"},
    {Name = "open-comes-back", Recorded = "after another tab, after closing, after a redraw", Target = "after another tab, after closing, after a redraw"},
    {Name = "open-search", Recorded = "none among results, open again", Target = "none among results, open again"},
    {Name = "open-link", Headless = true, Recorded = "goes to it, its menu, its tooltip, unknown: nothing", Target = "goes to it, its menu, its tooltip, unknown: nothing"},
    -- the game's event a hundred times: asked again once, a second later, drawn only when it differs, and only while one is open and shown
    {Name = "open-follows", Headless = true, Recorded = "told to the game, nothing yet, new value, not drawn when the same, one wait after reopening, seen at the opening, deaf when none is open, deaf when closed",
        Target = "told to the game, nothing yet, new value, not drawn when the same, one wait after reopening, seen at the opening, deaf when none is open, deaf when closed"},
    -- GameOnly: only the game measures a text. Every achievement of a category
    {Name = "open-fits", GameOnly = true, Recorded = "every part in its row", Target = "every part in its row"},
    {Name = "open-as-todays", Both = true, GameOnly = true, Recorded = "every achievement the same", Target = "every achievement the same"},
    {Name = "open-most-objectives", Both = true, GameOnly = true, Recorded = "no slower than today's", Target = "no slower than today's"},
    -- [[ What a row says and does ]]
    -- every mark an achievement of the addon's can have, with its tooltip, in a line under the points; none of them later on
    {Name = "row-marks", Headless = true, Recorded = "warband, watched, guide, Alliance, with their tooltips, side by side, gone, none by their settings",
        Target = "warband, watched, guide, Alliance, with their tooltips, side by side, gone, none by their settings"},
    -- GameOnly: headlessly today's rows are not drawn. Every achievement of a category
    {Name = "row-marks-as-todays", Both = true, GameOnly = true, Recorded = "every row the same", Target = "every row the same"},
    -- the tick can be clicked: under the mouse, also on its way over a mark, and on the selected row, not on an earned one
    {Name = "row-check-mouse", Headless = true, Recorded = "none, dimmed under the mouse, still there over a mark, none after it, none under a menu, none on an earned one",
        Target = "none, dimmed under the mouse, still there over a mark, none after it, none under a menu, none on an earned one"},
    {Name = "row-check-click", Recorded = "dimmed on the selected, tracked, no longer tracked", Target = "dimmed on the selected, tracked, no longer tracked"},
    -- the click itself, with the key held down, and what is saved or told to the game after it; on both windows' rows
    {Name = "row-modifiers", Headless = true, Recorded = "tracked, not tracked, watched, not watched, excluded, included, link, not selected",
        Target = "tracked, not tracked, watched, not watched, excluded, included, link, not selected"},
    {Name = "row-modifiers-todays", Both = true, Headless = true, Recorded = "watched, not watched, excluded, included, link", Target = "watched, not watched, excluded, included, link"},
    -- the guide's steps under what an open one shows, by their setting
    {Name = "row-guide", Recorded = "steps below it, row higher by them, nothing without the setting, nothing on another, drawn again after a fight", Target = "steps below it, row higher by them, nothing without the setting, nothing on another, drawn again after a fight"},
    -- on the tick and on a mark without a click of its own: a right click, a key held down, and a click on the mark
    {Name = "row-parts-clicks", Headless = true, Recorded = "tick: menu, watched, not tracked; mark: menu, selected; guide: its own", Target = "tick: menu, watched, not tracked; mark: menu, selected; guide: its own"},
    -- one the filters show has no mark that says it is shown for now, after a search and after coming from the other window
    {Name = "row-shown-for-now", Headless = true, Recorded = "no mark after a search", Target = "no mark after a search"},
    -- [[ The filter button ]]
    {Name = "filter-built-at-click", Headless = true, Recorded = "nothing before", Target = "nothing before"}, -- Blizzard's builds it at once for a button that shows
    {Name = "filter-opens", Recorded = "open, closed", Target = "open, closed"},
    {Name = "filter-menu-same", Both = true, Recorded = "every entry the same", Target = "every entry the same"},
    -- a pick in either window's menu, one of each kind of change: both windows redraw, and show the same
    {Name = "filter-pick-reaches-both", Both = true, Headless = true, Recorded = "every pick in both", Target = "every pick in both"},
    -- [[ The search ]]
    -- a name, a part of a description, a reward, an id, "#" and "@", with every option of the search and without each: what is shown is what
    -- is found, in that order, and today's box and list stay as they are
    {Name = "search-same", Both = true, Headless = true, Recorded = "every search the same, today's as it was", Target = "every search the same, today's as it was"},
    {Name = "search-short", Recorded = "results, back where it was", Target = "results, back where it was"},
    {Name = "search-none", Recorded = "one line, none", Target = "one line, none"}, -- and the line goes again
    {Name = "search-mark", Recorded = "marked, not marked, marked, not when drawn anew; the same", Target = "marked, not marked, marked, not when drawn anew; the same"},
    {Name = "search-click", Recorded = "selected on its tab, box empty", Target = "selected on its tab, box empty"},
    {Name = "search-hidden-achievement", Headless = true, Recorded = "listed and selected", Target = "listed and selected"},
    {Name = "search-no-category", Headless = true, Recorded = "nothing happens", Target = "nothing happens"}, -- an achievement the addon has in no category
    -- one the filters hide, selected by a click on its result: another search and the switch button in the middle of one leave it
    {Name = "search-keeps-hidden", Both = true, Headless = true, Recorded = "still selected, selected in today's", Target = "still selected, selected in today's"},
    {Name = "search-changes", Headless = true, Recorded = "place kept, excluded gone, results without the category, results at reopening", Target = "place kept, excluded gone, results without the category, results at reopening"},
    -- by the category that is selected already, another one, a tab; and a right click in the box
    {Name = "search-ends", Recorded = "same category, other category, tab, right click", Target = "same category, other category, tab, right click"},
    {Name = "search-switch", Both = true, Recorded = "ended, not in today's", Target = "ended, not in today's"},
    {Name = "search-escape", Recorded = "emptied, let go, Enter lets go, closed", Target = "emptied, let go, Enter lets go, closed"},
    {Name = "search-row", Recorded = "its menu, handled, still results", Target = "its menu, handled, still results"},
    {Name = "search-reopened", Recorded = "still there", Target = "still there"},
    -- Only Search Filtered on, then a filter changes; and another option of the search chosen in today's window
    {Name = "search-follows", Headless = true, Recorded = "the filter, left alone, the option", Target = "the filter, left alone, the option"},
    -- the game stops a script that runs too long in combat: the list is as it was, and the same text can be searched again
    {Name = "search-stopped", Headless = true, Recorded = "as it was, then found", Target = "as it was, then found"},
    {Name = "search-not-loaded", Headless = true, Recorded = "not loaded, then found", Target = "not loaded, then found"},
    -- [[ Statistics ]] --
    -- every category: its own, then those of each category below it under its name, without the ones the game says to skip, and
    -- the value of every row in view
    {Name = "statistics-lists", Recorded = "every category as the game has it", Target = "every category as the game has it"},
    {Name = "statistics-blizzards", Both = true, GameOnly = true, Recorded = "as in Blizzard's tab", Target = "as in Blizzard's tab"},
    {Name = "statistics-values", Headless = true, Recorded = "nothing --, hidden ?, 12", Target = "nothing --, hidden ?, 12"},
    {Name = "statistics-folds", Recorded = "opened, set in, folded, still selected", Target = "opened, set in, folded, still selected"},
    {Name = "statistics-comes-back", Recorded = "filters off, filters on, same category", Target = "filters off, filters on, same category"},
    -- the game's event a hundred times: asked again once, a second later, and only while the tab shows
    {Name = "statistics-follow", Headless = true, Recorded = "nothing yet, once, new value, again, one wait after quick searches, right after a search, deaf on another tab, deaf when closed", Target = "nothing yet, once, new value, again, one wait after quick searches, right after a search, deaf on another tab, deaf when closed"},
    {Name = "statistics-search", Recorded = "results, filters on, statistics again, a category ends it, goes to the hit", Target = "results, filters on, statistics again, a category ends it, goes to the hit"},
    -- the addon's tab beneath, after a search on Statistics: its own list, and a selected achievement the filters hide is still there
    {Name = "statistics-search-beneath", Headless = true, Recorded = "own list, still selected, new results", Target = "own list, still selected, new results"},
    {Name = "statistics-scroll", Headless = true, Recorded = "kept, another from its top", Target = "kept, another from its top"},
    {Name = "statistics-first", Headless = true, Recorded = "opens on it, first one folded open, then Events", Target = "opens on it, first one folded open, then Events"}, -- before any tab of the addon's was open
    {Name = "statistics-switch", Both = true, Recorded = "to today's, to the modern one", Target = "to today's, to the modern one"},
    {Name = "guild-switch", Both = true, Recorded = "to today's, to the modern one", Target = "to today's, to the modern one"},
    -- [[ Guild ]] --
    -- every category with each of the tab's own filters, the counts at its row, and the name, points and date of every row in view
    {Name = "guild-lists", Recorded = "every category as the game has it", Target = "every category as the game has it"},
    {Name = "guild-blizzards", Both = true, GameOnly = true, Recorded = "as in Blizzard's tab", Target = "as in Blizzard's tab"},
    {Name = "guild-filter-button", Headless = true, Recorded = "3 radios, All, from the top, picks, addon's on Expansions, addon's over results, kept", Target = "3 radios, All, from the top, picks, addon's on Expansions, addon's over results, kept"},
    {Name = "guild-members", Headless = true, Recorded = "asked once, names, not asked again, let go", Target = "asked once, names, not asked again, let go"},
    {Name = "guild-empty", Headless = true, Recorded = "no achievements, Feats of Strength, none beside a list", Target = "no achievements, Feats of Strength, none beside a list"},
    {Name = "guild-tooltip", Headless = true, Recorded = "name and description, criteria without names, not asked while not earned, closes with a redraw", Target = "name and description, criteria without names, not asked while not earned, closes with a redraw"},
    -- a long list fills over the frames
    {Name = "guild-fills", Headless = true, Recorded = "bit by bit, place kept, whole, at once when known, tooltip closes, changes once whole, fills on when reopened, another category", Target = "bit by bit, place kept, whole, at once when known, tooltip closes, changes once whole, fills on when reopened, another category"},
    {Name = "statistics-known", Headless = true, Recorded = "not looked for again", Target = "not looked for again"},
    {Name = "statistics-hidden-places", Headless = true, Recorded = "left out, listed", Target = "left out, listed"},
    {Name = "guild-link", Headless = true, Recorded = "only with the key", Target = "only with the key"},
    {Name = "guild-criteria", Headless = true, Recorded = "Part 1|Someone, Part 2", Target = "Part 1|Someone, Part 2"},
    -- where the game hides them: a name, whether one is done, how many earned it
    {Name = "guild-secrets", Headless = true, Recorded = "One|?, Part 1|?, not done, no names, not asked", Target = "One|?, Part 1|?, not done, no names, not asked"},
    {Name = "guild-members-game", GameOnly = true, Recorded = "names arrive", Target = "names arrive"},
    {Name = "guild-follow", Headless = true, Recorded = "own earn ignored, guild's listed, during a search, deaf on Statistics, deaf when closed", Target = "own earn ignored, guild's listed, during a search, deaf on Statistics, deaf when closed"},
    {Name = "guild-none", Headless = true, Recorded = "one line, joined: lists, left: one line", Target = "one line, joined: lists, left: one line"},
    {Name = "guild-disabled", Headless = true, Recorded = "no button", Target = "no button"},
    -- [[ Compare ]] --
    -- another addon's answer is not ours, and what the game forgets right after ours stays
    -- the first one of a session: the game's ids first, bit by bit from the mouse on the button on, and only then the question
    {Name = "compare-first", Headless = true, Recorded = "starts at the mouse, not asked yet, another target by then: No answer, not asked, asked at once from then on", Target = "starts at the mouse, not asked yet, another target by then: No answer, not asked, asked at once from then on"},
    {Name = "compare-dates", Headless = true, Recorded = "waiting, another's ignored, date, Incomplete, ?, 12,345 achievement points, stays, under your own", Target = "waiting, another's ignored, date, Incomplete, ?, 12,345 achievement points, stays, under your own"},
    {Name = "row-marks-compare", Headless = true, Recorded = "marks, the other's date instead, what a mark showed is closed, marks", Target = "marks, the other's date instead, what a mark showed is closed, marks"},
    -- where the game hides them: part of a date, the points, the name, whether it is a player, yourself or can be inspected
    {Name = "compare-secrets", Headless = true, Recorded = "?, ?, ?, not possible, no player, not yourself", Target = "?, ?, ?, not possible, no player, not yourself"},
    -- the copy is whole or not there; before the addon's own data is loaded it is as whole
    {Name = "compare-whole", Headless = true, Recorded = "nothing when stopped, whole before the load", Target = "nothing when stopped, whole before the load"},
    {Name = "compare-interface-hidden", Headless = true, Recorded = "still there", Target = "still there"},
    {Name = "compare-statistics", Headless = true, Recorded = "none, 42, --, ?, own beside it, cut ones in the tooltip, money in gold, whole in the tooltip, whole after it, both in gold again, back at the end", Target = "none, 42, --, ?, own beside it, cut ones in the tooltip, money in gold, whole in the tooltip, whole after it, both in gold again, back at the end"},
    {Name = "compare-button", Headless = true, Recorded = "no target, a creature, yourself, out of reach, hidden, a player, comparing, within reach since, right when opened", Target = "no target, a creature, yourself, out of reach, hidden, a player, comparing, within reach since, right when opened"},
    {Name = "compare-ends", Headless = true, Recorded = "click, closing, answer after the end ignored, never cleared", Target = "click, closing, answer after the end ignored, never cleared"},
    {Name = "compare-late", Headless = true, Recorded = "waiting, No answer, 1 achievement points, an old wait changes nothing", Target = "waiting, No answer, 1 achievement points, an old wait changes nothing"},
    {Name = "compare-stays", Headless = true, Recorded = "another target, another tab, not on Guild, in results over Guild, back", Target = "another target, another tab, not on Guild, in results over Guild, back"},
    {Name = "compare-goes-over", Headless = true, Recorded = "asked for both, empty until the new answer, the first's ignored", Target = "asked for both, empty until the new answer, the first's ignored"},
    -- a player as the target, else skipped: what the window shows against what the game answers at that moment
    {Name = "compare-game", GameOnly = true, Recorded = "answered, every date, every statistic, the points, stays after a second question", Target = "answered, every date, every statistic, the points, stays after a second question"},
    -- [[ The entry in the menu of a right-click on a player ]]
    {Name = "player-menu", Headless = true, Recorded = "only in Blizzard's four, greyed when not inspectable, not for yourself, no player, an enemy, no unit or a secret", Target = "only in Blizzard's four, greyed when not inspectable, not for yourself, no player, an enemy, no unit or a secret"},
    {Name = "player-menu-opens", Headless = true, Recorded = "on the last tab, Expansions for Guild, over to the next on the same tab, nothing when out of reach, nothing with another target", Target = "on the last tab, Expansions for Guild, over to the next on the same tab, nothing when out of reach, nothing with another target"},
    {Name = "compare-listens", Headless = true, Recorded = "only while waiting, target only while shown", Target = "only while waiting, target only while shown"},
    -- [[ Switching: a click on the button in one window shows the same in the other ]]
    {Name = "switch-to-modern", Both = true, Recorded = "same category and achievement, both open", Target = "same category and achievement, both open"},
    {Name = "switch-to-todays", Both = true, Recorded = "same category and achievement, both open", Target = "same category and achievement, both open"},
    -- none selected here, one selected there before
    {Name = "switch-without-achievement", Both = true, Recorded = "none selected, none selected", Target = "none selected, none selected"},
    -- one of the addon's other tabs, and back from it
    {Name = "switch-from-other-tab", Both = true, Recorded = "same tab and category", Target = "same tab and category"},
    {Name = "switch-to-other-tab", Both = true, Recorded = "same tab and category", Target = "same tab and category"},
    -- today's window on a tab of Blizzard's: the modern one where it last was
    {Name = "switch-from-blizzards-tab", Both = true, Headless = true, Recorded = "where it last was", Target = "where it last was"},
    -- a Summary, whose tab still has an achievement of the category before it
    {Name = "switch-from-summary", Both = true, Recorded = "the start page, back to the Summary", Target = "the start page, back to the Summary"},
    {Name = "switch-hidden-achievement", Both = true, Headless = true, Recorded = "shown in the modern one", Target = "shown in the modern one"},
    -- an earlier step of a series, where the filters collapse series but this category lists them all
    {Name = "switch-series-step", Both = true, Headless = true, Recorded = "the same step", Target = "the same step"},
    -- the modern window with no category to show: today's on Expansions, where it last was there
    {Name = "switch-from-nothing", Both = true, Headless = true, Recorded = "same tab, where it last was", Target = "same tab, where it last was"},
    {Name = "switch-from-todays-nothing", Both = true, Headless = true, Recorded = "same tab", Target = "same tab"},
    -- [[ Which window opens ]]
    -- every way with Modern chosen, without Blizzard's part loaded; closed again before each
    {Name = "opens-ways", Recorded = "key, guild key, icon, link, category, reminder, objective, calendar row, current zone", Target = "key, guild key, icon, link, category, reminder, objective, calendar row, current zone"},
    -- the player's settings about opening: the same key again; another key with Toggle Window on and off; Reset View
    {Name = "opens-toggles", Recorded = "closed, closed, where it was, the other tab, closed by the same key, its first category, by the icon too", Target = "closed, closed, where it was, the other tab, closed by the same key, its first category, by the icon too"},
    -- the same ways with Classic chosen
    {Name = "opens-classic", Both = true, Headless = true, Recorded = "today's 6, modern closed", Target = "today's 6, modern closed"},
    -- one of Blizzard's tabs the modern one has not; a Summary it has
    {Name = "opens-what-it-lacks", Both = true, Headless = true, Recorded = "today's, modern", Target = "today's, modern"},
    -- Go to in the menu of a row, of something on a row, and of something outside, each with the other one chosen
    {Name = "opens-inside", Both = true, Headless = true, Recorded = "from modern: modern, from today's: today's, part of a row: today's, outside: modern", Target = "from modern: modern, from today's: today's, part of a row: today's, outside: modern"},
    -- Blizzard's functions: its key; a toggle and a selection right after; the same with the window open; statistics; an
    -- achievement the addon has not; one selected on Blizzard's tab in today's window; Classic
    {Name = "opens-blizzards-ways", Both = true, Headless = true, Recorded = "opened at the next frame, only selected, not closed between, Statistics to Guild and closed, Blizzard's own shown and selected, pets in today's, pets in today's, micro button let go, stays in today's, classic: today's at once", Target = "opened at the next frame, only selected, not closed between, Statistics to Guild and closed, Blizzard's own shown and selected, pets in today's, pets in today's, micro button let go, stays in today's, classic: today's at once"},
    -- with Tab Priority on, one that is also below that tab's Summary
    {Name = "opens-tab-priority", Recorded = "below the Summary", Target = "below the Summary"},
    {Name = "opens-other-by-icon", Both = true, Headless = true, Recorded = "says modern, says classic, opens today's", Target = "says modern, says classic, opens today's"},
    -- Step 4: the history, the points and the features' buttons in the title bar
    -- back and forward with the arrows, each achievement in its category, with one filtered out in between; the arrows off at the ends
    {Name = "history-walk", Headless = true, Recorded = "none yet, back, back, at the first, forward, a filtered one: its category only, a new one ends what was ahead", Target = "none yet, back, back, at the first, forward, a filtered one: its category only, a new one ends what was ahead"},
    -- each window its own, and the keys act on the one in front, on the open one, or with none open on the chosen one
    {Name = "history-windows", Both = true, Headless = true, Recorded = "apart, in front: modern, in front: today's, only modern open, chosen one", Target = "apart, in front: modern, in front: today's, only modern open, chosen one"},
    {Name = "header-tabs", Recorded = "arrows, not on Statistics, back", Target = "arrows, not on Statistics, back"},
    -- its own switch button is no feature's button there; the calendar's button loads what the calendar needs only at the click
    {Name = "header-buttons", Recorded = "calendar, timeline, a row, not today's", Target = "calendar, timeline, a row, not today's"},
    {Name = "header-calendar", Both = true, Headless = true, Recorded = "asked for Blizzard's part first, opened", Target = "asked for Blizzard's part first, opened"},
    {Name = "header-points", Headless = true, Recorded = "11,111, 222 / 11,111, 222, after an earn, 3,333 of the guild, its tooltip, the Data Manager, away while comparing", Target = "11,111, 222 / 11,111, 222, after an earn, 3,333 of the guild, its tooltip, the Data Manager, away while comparing"},
    {Name = "search-options", Headless = true, Recorded = "searched again at once", Target = "searched again at once"},
    -- [[ The start page ]]
    -- on every tab: what each of the two windows drew, with Merge Small Categories and Show Not Obtainable on and off
    {Name = "start-same", Both = true, Headless = true, Recorded = "every bar, total and latest the same", Target = "every bar, total and latest the same"},
    -- not one whose achievements follow the place the player is in
    {Name = "start-which-bars", Headless = true, Recorded = "one fewer, back", Target = "one fewer, back"},
    {Name = "start-same-number", Both = true, Headless = true, Recorded = "3 in both", Target = "3 in both"},
    -- the rows' own height decides how many
    {Name = "start-number-by-itself", Headless = true, Recorded = "as many as fit, bars right below", Target = "as many as fit, bars right below"},
    {Name = "start-row", Recorded = "none open or selected, goes to it", Target = "none open or selected, goes to it"},
    {Name = "start-compare", Headless = true, Recorded = "own only, the other's in its category", Target = "own only, the other's in its category"},
    {Name = "start-bar", Recorded = "tooltip, total stays, goes there", Target = "tooltip, total stays, goes there"},
    -- away and back: a click on a category, a tab of the game's, closing, a search
    {Name = "start-comes-and-goes", Recorded = "achievements, page, not on Statistics, page, after closing, not over results, after a search", Target = "achievements, page, not on Statistics, page, after closing, not over results, after a search"},
    -- the results stood in the list meanwhile
    {Name = "start-after-search", Headless = true, Recorded = "the category's own", Target = "the category's own"},
    -- the first opening of a session with nothing drawn on the right before
    {Name = "start-without-summary", Headless = true, Recorded = "the first category, its achievements", Target = "the first category, its achievements"},
    {Name = "start-data", Headless = true, Recorded = "why it is empty, page, page when the category is gone", Target = "why it is empty, page, page when the category is gone"},
    {Name = "start-earn", Headless = true, Recorded = "first of the latest, counted", Target = "first of the latest, counted"},
    -- the other window read the latest before the earn, and this one is made after it
    {Name = "start-earn-between", Both = true, Headless = true, Recorded = "the modern one has it, today's has it", Target = "the modern one has it, today's has it"},
    -- the whole list of what the character earned is walked and sorted for it
    {Name = "start-reads-once", Both = true, Headless = true, Recorded = "once for both windows, not again", Target = "once for both windows, not again"},
    -- one another character earned can be tracked with Earned By on Character
    {Name = "start-tracking", Headless = true, Recorded = "dimmed under the mouse, tracked, no longer tracked, tracked while closed, deaf when closed", Target = "dimmed under the mouse, tracked, no longer tracked, tracked while closed, deaf when closed"},
    {Name = "start-nothing-earned", Headless = true, Recorded = "says so, bars", Target = "says so, bars"}
}

local steps = {}

local function Frame()
    return KrowiAF_ModernWindow
end

-- The entry behind Ctrl + Left click on the minimap icon, pressed as Icon.lua does
local function ClickIcon()
    for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
        if entry.Owner == "ModernWindow" then
            entry.Run()
            return
        end
    end
    error("no icon click", 0)
end

local function State()
    return Frame() and Frame():IsShown() and "opened" or "closed"
end

local function Place()
    return math.floor(Frame():GetLeft() + 0.5), math.floor(Frame():GetTop() - UIParent:GetHeight() + 0.5)
end

local function Saved()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    if position then
        return math.floor(position.X + 0.5), math.floor(position.Y + 0.5)
    end
end

steps["not-made-at-login"] = function(env)
    return env.MadeAtLogin and "a frame" or "no frame"
end

steps["icon-opens"] = function()
    ClickIcon()
    return State()
end

steps["icon-closes"] = function()
    modernWindow.Open()
    ClickIcon()
    return State()
end

steps["x-closes"] = function()
    modernWindow.Open()
    Frame().CloseButton:Click()
    return State()
end

steps["escape-closes"] = function(env)
    modernWindow.Open()
    env.PressEscape()
    return State()
end

steps["blizzard-not-loaded"] = function(env)
    modernWindow.Open()
    Frame():Hide()
    return env.HasLoadedBlizzards() and "loaded" or "not loaded by it"
end

-- The place it takes with today's window at x, on a screen this wide
local function FirstPlace(env, screenWidth, x)
    modernWindow.Open()
    local today = savedData.Get("RememberLastPosition") and savedData.Get("RememberLastPosition").AchievementWindow
    if x then
        savedData.SetPosition("AchievementWindow", {X = x, Y = -50})
    end
    local put = env.WithScreen(screenWidth, function()
        Frame():ResetPosition()
        local left = Frame():GetLeft()
        local todaysRight = (x or 96) + 768 + addon.Settings.Get("window.categoriesFrameWidthOffset") + addon.Settings.Get("window.achievementsFrameWidthOffset")
        if left == (screenWidth - Frame():GetWidth()) / 2 then
            return "in the middle"
        end
        return ("%s today's by %d"):format(left >= todaysRight and "right of" or "over", left - todaysRight)
    end)
    if x then
        savedData.SetPosition("AchievementWindow", today)
    end
    return put
end

steps["first-place"] = function(env)
    return FirstPlace(env, 2133) -- 16:9 at the smallest interface scale
end

steps["first-place-moved"] = function(env)
    return FirstPlace(env, 2133, 20)
end

steps["first-place-narrow-today"] = function(env)
    return env.WithTodaysFrame(20, 768, function()
        return FirstPlace(env, 2133, 20)
    end)
end

steps["first-place-small-screen"] = function(env)
    return FirstPlace(env, 1366)
end

steps["place-kept"] = function()
    modernWindow.Open()
    Frame():ClearAllPoints()
    Frame():SetPoint("TOPLEFT", 40, -60)
    Frame():Hide()
    local savedX, savedY = Saved()
    modernWindow.Open()
    local x, y = Place()
    addon.Gui:SetFrameToLastPosition(Frame(), positionKey) -- as after a reload
    local againX, againY = Place()
    return ("%s, %s"):format(x == 40 and y == -60 and againX == x and againY == y and "same place" or ("at %d %d"):format(x, y),
        savedX == 40 and savedY == -60 and "saved" or "not saved")
end

steps["drag-saves"] = function(env)
    modernWindow.Open()
    local x, y = Place()
    env.Drag(Frame(), 30, -20)
    local newX, newY = Place()
    local savedX, savedY = Saved()
    return ("%s, %s"):format(newX == x + 30 and newY == y - 20 and "moved" or "not moved", savedX == newX and savedY == newY and "saved" or "not saved")
end

steps["not-movable"] = function()
    local movable = addon.Settings.Get("window.movable")
    addon.Settings.Set("window.movable", false)
    local ok, got = pcall(function()
        Frame():Hide()
        modernWindow.Open()
        local x, y = Place()
        Frame():GetScript("OnDragStart")(Frame(), "LeftButton")
        Frame():GetScript("OnDragStop")(Frame())
        local newX, newY = Place()
        return not Frame():IsMovable() and x == newX and y == newY and "stays" or "moves"
    end)
    addon.Settings.Set("window.movable", movable)
    if not ok then
        error(got, 0)
    end
    return got
end

-- [[ The categories ]] --

local function Window()
    return modernWindow.Window
end

local function Listed(categoriesFrame)
    local listed = {}
    local provider = categoriesFrame.ScrollBox:GetDataProvider()
    if provider then
        provider:ForEach(function(category) tinsert(listed, category) end)
    end
    return listed
end

local function Row(category)
    return Window().CategoriesFrame.ScrollBox:FindFrame(category)
end

-- Opens it on Expansions with nothing folded open, the first category selected
local function StartOver()
    modernWindow.Open("Expansions")
    local tab = Window().Tab
    tab:Collapse({Level = 1})
    tab.SelectedCategory = nil
    Window().CategoriesFrame:Update()
    return Listed(Window().CategoriesFrame), tab
end

local function IsFirst(category)
    local first = Listed(Window().CategoriesFrame)[1]
    return first ~= nil and category == first
end

-- The first category listed that can be folded open
local function Foldable(listed)
    for _, category in ipairs(listed) do
        if category.ShowCollapseIcon and category.Children and #category.Children > 0 then
            return category
        end
    end
    error("no category folds open with the filters in use", 0)
end

-- [[ The tabs ]] --

local function Buttons()
    local buttons = {}
    for _, button in ipairs(Frame().TabStrip.Buttons) do
        if button:IsShown() then
            tinsert(buttons, button)
        end
    end
    return buttons
end

local function ButtonOf(name)
    for _, button in ipairs(Buttons()) do
        if button.Name == name then
            return button
        end
    end
end

local function ButtonNames()
    local names = {}
    for i, button in ipairs(Buttons()) do
        names[i] = button.Name
    end
    return table.concat(names, " ")
end

-- Runs it with entries of the tabs' options changed (func gets a setter) and puts them back
local function WithTabOptions(func)
    local before = {}
    local function Set(key, name, value)
        local addonNameOfTab = (modernWindow.GameTabs[name] or addon.Tabs[name]).AddonName
        tinsert(before, 1, {key, addonNameOfTab, name, addon.Settings.GetEntry(key, addonNameOfTab, name)})
        addon.Settings.SetEntry(key, addonNameOfTab, name, value)
    end
    local ok, got = pcall(func, Set)
    for _, entry in ipairs(before) do
        addon.Settings.SetEntry(unpack(entry, 1, 4))
    end
    if not ok then
        error(got, 0)
    end
    return got
end

steps["tab-counts-itself-only"] = function()
    if Frame() then
        return "opened before"
    end
    local function IsCounted(name)
        for _, category in ipairs(addon.Tabs[name].Categories or {}) do
            if category.NumOfAch ~= nil and not category.IsSummary then
                return true
            end
        end
        return false
    end
    local before = {}
    for _, name in ipairs(addon.TabsOrder) do
        before[name] = IsCounted(name)
    end
    return WithTabOptions(function(Set)
        Set("tabs.show", "Expansions", false) -- else a window that always opens on Expansions would pass
        local first = modernWindow.GetShownTabs()[1]
        modernWindow.Open()
        local open = Window().Tab.Name
        for _, name in ipairs(addon.TabsOrder) do
            if name ~= open and IsCounted(name) and not before[name] then
                return name .. " too"
            end
        end
        return (open == first and open ~= "Expansions" and "the first with a button" or open) .. ", "
            .. (not before[open] and IsCounted(open) and "the open tab only" or "not the open tab")
    end)
end

steps["tab-click"] = function()
    StartOver()
    local count = #Buttons()
    for i = count, 1, -1 do
        local button = Buttons()[i]
        local name = button.Name
        button:Click()
        if modernWindow.GetOpenTabName() ~= name then
            return name .. " does not open"
        end
        for _, other in ipairs(Buttons()) do
            if other:IsEnabled() == (other.Name == name) then
                return other.Name .. " looks wrong on " .. name
            end
        end
        local isGameTab = modernWindow.GameTabs[name] ~= nil
        local isOnStartPage = not isGameTab and Window().Tab.SelectedCategory.IsSummary == true
        if Window().CategoriesFrame:IsShown() == isGameTab or Window().AchievementsFrame:IsShown() ~= (not isGameTab and not isOnStartPage) or Window().SummaryFrame:IsShown() ~= isOnStartPage
                or isGameTab ~= (Window().GameCategoriesFrame ~= nil and Window().GameCategoriesFrame:IsShown()) then
            return name .. " shows the wrong lists"
        end
        local selected = Window().Tab.SelectedCategory
        local first = Listed(Window().CategoriesFrame)[1]
        if not isGameTab and (not selected or selected:GetTree()[1].TabName ~= name or first:GetTree()[1].TabName ~= name) then
            return name .. " lists another tab"
        end
    end
    return count > 1 and "every tab opens" or count .. " tabs"
end

steps["tabs-order"] = function()
    StartOver()
    return WithTabOptions(function(Set)
        local names, turned = {}, {}
        for i, button in ipairs(Buttons()) do
            names[i] = button.Name
        end
        for i, name in ipairs(names) do
            turned[i] = names[#names + 1 - i]
            Set("tabs.order", name, #names + 1 - i)
        end
        ButtonOf(Window().Tab.Name == names[1] and names[2] or names[1]):Click()
        return #names > 1 and ButtonNames() == table.concat(turned, " ") and "the other way round" or ButtonNames()
    end)
end

steps["tab-hidden"] = function()
    StartOver()
    local category = Window().Tab.SelectedCategory
    return WithTabOptions(function(Set)
        Set("tabs.show", "Expansions", false)
        Frame():Hide()
        modernWindow.Open()
        local hasButton, staysOpen = ButtonOf("Expansions"), Window().Tab.Name == "Expansions"
        Buttons()[1]:Click()
        local left = Window().Tab.Name ~= "Expansions"
        Window():SelectCategory(category)
        return ("%s, %s, %s"):format(hasButton and "a button" or "no button", staysOpen and "stays open" or "closed",
            left and Window().Tab.Name == "Expansions" and "opens" or "does not open")
    end)
end

steps["tabs-all-hidden"] = function()
    StartOver()
    ButtonOf("Events"):Click() -- not the one it falls back on
    return WithTabOptions(function(Set)
        for _, name in ipairs(addon.TabsOrder) do
            Set("tabs.show", name, false)
        end
        for _, name in ipairs(modernWindow.GameTabsOrder) do
            Set("tabs.show", name, false)
        end
        Frame():Hide()
        modernWindow.Open()
        return ("%s, %s"):format(#Buttons() == 0 and "no buttons" or "buttons", modernWindow.GetOpenTabName() == "Events" and "where it last was" or "another tab")
    end)
end

-- The first opening of a session with every button hidden: no tab was open before
steps["tabs-all-hidden-first"] = function()
    StartOver()
    return WithTabOptions(function(Set)
        for _, name in ipairs(addon.TabsOrder) do
            Set("tabs.show", name, false)
        end
        for _, name in ipairs(modernWindow.GameTabsOrder) do
            Set("tabs.show", name, false)
        end
        Frame():Hide()
        Window().Tab = nil
        modernWindow.Open()
        return modernWindow.GetOpenTabName()
    end)
end

steps["tab-loaded-again"] = function()
    local listed, tab = StartOver()
    Row(listed[3]):Click()
    ButtonOf("Events"):Click()
    local events = Listed(Window().CategoriesFrame)
    Row(events[2]):Click()
    addon.Changes.Fire("Loaded")
    local isFirst = IsFirst(Window().Tab.SelectedCategory) and Window().CategoriesFrame.ScrollBox:GetScrollIndex() == 1
    ButtonOf("Expansions"):Click()
    return ("%s, %s"):format(isFirst and "the open one at its first" or "the open one where it was", tab.SelectedCategory == listed[3] and "the other where it was" or "the other at its first")
end

steps["tab-plugin"] = function()
    StartOver()
    local button = assert(ButtonOf("TestPlugin"), "no button")
    button:Click()
    local names = {}
    for _, category in ipairs(Listed(Window().CategoriesFrame)) do
        names[category.Name] = true
    end
    return ("%s, %s"):format(button.Text:GetText() == "Test plugin" and "its button" or "another text", names.First and names.Second and not names.Below and "its own categories" or "others")
end

-- As many tabs as fit nowhere, made up for the strip only
steps["tabs-fit"] = function()
    StartOver()
    local strip = Frame().TabStrip
    local function Fits()
        local buttons = Buttons()
        return buttons[#buttons]:GetRight() <= strip:GetRight() + 0.5
    end
    local fit, made = Fits(), {}
    local ok, problem = pcall(function()
        repeat -- until they no longer fit; many more would not fit at Blizzard's smallest width either
            local name = "KrowiAF_Test" .. #made + 1
            addon.Tabs[name] = {Name = name, Text = "A tab with a long name " .. #made + 1, AddonName = addonName}
            tinsert(addon.TabsOrder, name)
            addon.Settings.SetEntry("tabs.show", addonName, name, true)
            tinsert(made, name)
            strip:Update()
        until strip.maxTabWidth or #made == 10
    end)
    local cut = ok and Fits() and ButtonOf("KrowiAF_Test1").Text:IsTruncated()
    for _, name in ipairs(made) do
        addon.Tabs[name] = nil
        tremove(addon.TabsOrder)
        addon.Settings.SetEntry("tabs.show", addonName, name, nil)
    end
    strip:Update()
    if not ok then
        error(problem, 0)
    end
    return ("%s, %s, %s"):format(fit and "fit" or "too wide", cut and "cut" or "not cut", Fits() and not Buttons()[1].Text:IsTruncated() and "fit again" or "still cut")
end

steps["category-first"] = function()
    local listed, tab = StartOver()
    return ("%s, %s"):format(listed[1].IsSummary and tab.SelectedCategory == listed[1] and "the Summary" or "another one",
        Window().SummaryFrame:IsShown() and not Window().AchievementsFrame:IsShown() and "its page" or "achievements")
end

steps["category-row"] = function()
    local listed = StartOver()
    local category, summary = listed[2], Row(listed[1])
    local isFoldable = listed[1].ShowCollapseIcon
    listed[1].ShowCollapseIcon = false -- as when nothing below it has achievements
    summary:SetCategory(listed[1])
    listed[1].ShowCollapseIcon = isFoldable
    local hasArrow = summary.Arrow:IsShown()
    Row(category):Click()
    local first, second = Row(category), Row(listed[3]) or Row(Listed(Window().CategoriesFrame)[3])
    local counts = ("%d/%d"):format(category.NumOfCompAch, category.NumOfAch)
    return ("%s, %s, next %s, Summary: %s"):format(first.Label:GetText() == category.Name and first.Count:GetText() == counts and "name and counts" or "other texts",
        first.Selected:IsShown() and "highlighted" or "not highlighted", second.Selected:IsShown() and "too" or "not",
        summary.Label:GetText() == listed[1].Name and (summary.Count:GetText() or "") == "" and "its name" .. (hasArrow and ", arrow" or "") or "more")
end

steps["category-click"] = function()
    local listed, tab = StartOver()
    local category = Foldable(listed)
    Row(category):Click()
    local child
    for _, other in ipairs(Listed(Window().CategoriesFrame)) do
        child = child or other.Parent == category and other
    end
    local opened = tab:IsExpanded(category) and child and tab.SelectedCategory == category
    local childRow = child and Row(child)
    local indented = childRow and select(4, childRow.Label:GetPoint(1)) > select(4, Row(category).Label:GetPoint(1))
    Row(category):Click()
    return ("%s, %s, %s"):format(opened and "open and selected" or "not open", indented and "indented" or "not indented",
        not tab:IsExpanded(category) and tab.SelectedCategory == category and #Listed(Window().CategoriesFrame) == #listed and "folded and selected" or "not folded")
end

steps["category-tooltip"] = function()
    local summary, category = unpack((StartOver()))
    local row, show, got = Row(category), addon.Gui.ShowStatusBarTooltip, nil
    addon.Gui.ShowStatusBarTooltip = function(frame) got = frame end
    local ok, problem = pcall(function()
        row:SetTooltipData(category) -- takes the function above
        row:GetScript("OnEnter")(row)
    end)
    addon.Gui.ShowStatusBarTooltip = show
    row:SetTooltipData(category)
    if not ok then
        error(problem, 0)
    end
    return ("%s, Summary: %s"):format(got == row and row.Text == category.Name and row.NumOfAch == category.NumOfAch and row.NumOfCompAch == category.NumOfCompAch and "its name and counts" or "something else",
        Row(summary).showTooltipFunc and "one" or "none")
end

steps["category-scroll-kept"] = function(env)
    local category = Foldable(StartOver())
    Row(category):Click()
    local box = Window().CategoriesFrame.ScrollBox
    local listed = Listed(Window().CategoriesFrame)
    box:ScrollToElementData(listed[4])
    local at = box:GetScrollIndex()
    addon.Changes.Fire("Lists")
    env.World.RunTimers()
    return at > 1 and box:GetScrollIndex() == at and "at the same category" or ("at %d of %d"):format(box:GetScrollIndex(), at)
end

steps["category-gone"] = function(env)
    local listed, tab = StartOver()
    tab.SelectedCategory = {Level = 1} -- one that is not there any more
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    return IsFirst(tab.SelectedCategory) and #listed > 0 and "the first one" or "gone"
end

steps["category-not-loaded"] = function()
    local _, tab = StartOver()
    Frame():Hide()
    local expansions = addon.Tabs.Expansions
    local categories = expansions.Categories
    expansions.Categories, tab.SelectedCategory = nil, nil
    local ok, empty = pcall(function()
        modernWindow.Open()
        return #Listed(Window().CategoriesFrame)
    end)
    expansions.Categories = categories
    if not ok then
        error(empty, 0)
    end
    addon.Changes.Fire("Loaded")
    return ("%s, then %s"):format(empty == 0 and "empty" or "not empty", IsFirst(tab.SelectedCategory) and "the first one" or "none")
end

steps["category-loaded-again"] = function()
    local listed, tab = StartOver()
    Row(listed[3]):Click()
    Window().CategoriesFrame.ScrollBox:ScrollToElementData(listed[3])
    addon.Changes.Fire("Loaded")
    return ("%s, %s"):format(IsFirst(tab.SelectedCategory) and "the first one" or "another one",
        Window().CategoriesFrame.ScrollBox:GetScrollIndex() == 1 and "at the top" or "scrolled")
end

-- How the two lists differ, nil when they do not
local function CompareLists()
    local todays, own = Listed(addon.Windows.Today.CategoriesFrame), Listed(Window().CategoriesFrame)
    if #todays ~= #own then
        return ("%d categories, today's %d"):format(#own, #todays)
    end
    for i, category in ipairs(own) do
        if category ~= todays[i] then
            return category.Name .. " in place of " .. todays[i].Name
        end
        local row = Row(category) -- the ones in view
        if row and (row.Label:GetText() ~= category.Name or row.Count:GetText() ~= (category.IsSummary and "" or category.NumOfCompAch .. "/" .. category.NumOfAch)) then
            return category.Name .. " shows " .. tostring(row.Count:GetText())
        end
    end
    return #own == 0 and "both empty" or nil
end

-- Folds the same category open in both, and draws them
local function ExpandInBoth(category)
    for _, window in ipairs{addon.Windows.Today, Window()} do
        window.Tab:ExpandPath(category)
        window.Tab.SelectedCategory = category
        window.CategoriesFrame:Update()
    end
end

-- Runs it with both windows on each tab that has categories in turn; count() says how much it did so far. Returns the
-- first tab where it did nothing
local function OnEveryTab(env, count, func)
    local idle
    for _, name in ipairs(addon.TabsOrder) do
        if addon.Tabs[name].Categories then
            env.OpenToday(name)
            modernWindow.Open(name)
            local before = count()
            func(addon.Tabs[name].Categories)
            idle = idle or count() == before and "nothing on " .. name or nil
        end
    end
    return idle
end

steps["categories-same"] = function(env)
    local filters = addon.Settings.GetObject("filters")
    local merge = filters.MergeSmallCategories
    local lists, problem = 0, nil
    local function Walk(categories)
        for _, category in ipairs(categories) do
            if category.Children and #category.Children > 0 then
                ExpandInBoth(category)
                lists, problem = lists + 1, problem or CompareLists()
                Walk(category.Children)
            end
        end
    end
    local ok, err = pcall(function()
        for _, merged in ipairs{true, false} do
            filters.MergeSmallCategories = merged
            addon.Counts.AllChanged()
            problem = OnEveryTab(env, function() return lists end, Walk) or problem
        end
    end)
    filters.MergeSmallCategories = merge
    addon.Counts.AllChanged()
    if not ok then
        error(err, 0)
    end
    tinsert(env.Observations, ("categories-same: %d lists"):format(lists))
    return problem or lists > 20 and "every list the same" or lists .. " lists"
end

steps["categories-apart"] = function(env)
    env.OpenToday()
    local listed, tab = StartOver()
    local today = addon.Windows.Today
    local category = Foldable(listed)
    local selected, count = today.Tab.SelectedCategory, #Listed(today.CategoriesFrame)
    local expanded = today.Tab:IsExpanded(category)
    Row(category):Click()
    local todayMoved = today.Tab.SelectedCategory ~= selected or today.Tab:IsExpanded(category) ~= expanded or #Listed(today.CategoriesFrame) ~= count
    count = #Listed(Window().CategoriesFrame)
    local other = listed[1] == category and listed[2] or listed[1]
    today.CategoriesFrame:SelectCategory(other)
    local modernMoved = tab.SelectedCategory ~= category or #Listed(Window().CategoriesFrame) ~= count
    return todayMoved and "today's moved" or modernMoved and "the modern one moved" or "neither moved the other"
end

steps["categories-changed-closed"] = function(env)
    env.OpenToday()
    local listed = StartOver()
    ExpandInBoth(Foldable(listed))
    Frame():Hide()
    local filters = addon.Settings.GetObject("filters")
    local merge = filters.MergeSmallCategories
    filters.MergeSmallCategories = not merge
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    modernWindow.Open()
    local problem = CompareLists()
    filters.MergeSmallCategories = merge
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    return problem or CompareLists() or "the same after opening"
end

-- [[ The achievements ]] --

local function AchievementList()
    return Window().AchievementsFrame
end

-- The achievements listed, and the name of the merged category each stands under
local function ListedAchievements()
    local achievements, mergedNames, name = {}, {}, nil
    for _, element in ipairs(Listed(AchievementList())) do
        if element.Achievement then
            tinsert(achievements, element.Achievement)
            mergedNames[element.Achievement] = name
        else
            name = element.Name
        end
    end
    return achievements, mergedNames
end

local function AchievementRow(achievement)
    local found
    AchievementList().ScrollBox:ForEachFrame(function(frame)
        if frame.Achievement == achievement and frame:IsShown() and AchievementList():IsShown() then -- not behind the start page
            found = frame
        end
    end)
    return found
end

-- Opens it on a category with enough achievements to scroll, none selected
local function OpenAchievements()
    StartOver()
    local function Find(categories)
        for _, category in ipairs(categories) do
            if not category.IsSummary and not category.HasFlexibleData and not category.Merged then
                if (category.NumOfAch or 0) > 0 and #(category.Achievements or {}) > 15 then
                    Window():SelectCategory(category)
                    local achievements = ListedAchievements()
                    if #achievements > 15 then
                        return achievements
                    end
                end
                local found = Find(category.Children or {})
                if found then
                    return found
                end
            end
        end
    end
    return assert(Find(addon.Tabs.Expansions.Categories), "no category lists more than 15 achievements with the filters in use"), Window().Tab
end

steps["achievement-row"] = function()
    local rows, problem = 0, nil
    OpenAchievements()
    AchievementList().ScrollBox:ForEachFrame(function(row)
        local achievement = row.Achievement
        if not achievement or not row:IsShown() then
            return
        end
        local id, name, points, completed, _, day, _, description, _, _, _, _, wasEarnedByMe = addon.GetAchievementInfo(achievement.Id)
        local isEarned = addon.Filters.IsShownAsEarned(completed, wasEarnedByMe)
        local showsDate = isEarned and day and not addon.Settings.Get("achievements.hideDateCompleted")
        rows = rows + 1
        if row.Label:GetText() ~= name or row.Description:GetText() ~= description then
            problem = problem or id .. " has other texts"
        elseif tostring(row.Points:GetText() or "") ~= (points > 0 and tostring(addon.GetSeriesPoints(id)) or "") then
            problem = problem or id .. " has other points"
        elseif ((row.Date:GetText() or "") ~= "") ~= (showsDate and true or false) then
            problem = problem or id .. " has the wrong date"
        elseif row.NotObtainable:IsShown() ~= (not isEarned and achievement:GetObtainableState() == "Past") then
            problem = problem or id .. " has the wrong mark"
        end
    end)
    return problem or rows > 3 and "every row right" or rows .. " rows"
end

steps["achievement-row-fits"] = function()
    local row = AchievementRow(OpenAchievements()[1])
    local text, word = row.Description:GetText(), "Complete the quest line "
    local problem
    for _, words in ipairs({1, 4, 20}) do
        row.Description:SetText(word:rep(words))
        if row.Description:GetTop() > row.Label:GetBottom() + 0.5 then
            problem = problem or words .. ": over the name"
        elseif row.Description:GetBottom() < row:GetBottom() then
            problem = problem or ("%d: %.1f below the row"):format(words, row:GetBottom() - row.Description:GetBottom())
        elseif row.Description:IsTruncated() ~= (words == 20) then
            problem = problem or words .. (words == 20 and ": not cut" or ": cut")
        end
    end
    row.Description:SetText(text)
    return problem or "every text fits"
end

steps["achievement-click"] = function()
    local achievements, tab = OpenAchievements()
    local first, second = achievements[1], achievements[2]
    AchievementRow(first):Click()
    local selected = tab.SelectedAchievement == first and AchievementRow(first).Selected:IsShown() and not AchievementRow(second).Selected:IsShown()
    AchievementRow(second):Click()
    local moved = tab.SelectedAchievement == second and AchievementRow(second).Selected:IsShown() and not AchievementRow(first).Selected:IsShown()
    AchievementRow(second):Click()
    local letGo = tab.SelectedAchievement == nil and not AchievementRow(second).Selected:IsShown()
    return ("%s, %s, %s"):format(selected and "selected" or "not selected", moved and "moved" or "not moved", letGo and "let go" or "kept")
end

steps["achievement-other-category"] = function()
    local achievements = OpenAchievements()
    local tab = Window().Tab
    AchievementRow(achievements[1]):Click()
    AchievementList().ScrollBox:ScrollToElementData(Listed(AchievementList())[12])
    local other
    for _, category in ipairs(Listed(Window().CategoriesFrame)) do
        if category ~= tab.SelectedCategory and not category.IsSummary then
            other = category
            break
        end
    end
    Window().CategoriesFrame:SelectCategory(other)
    local listed = ListedAchievements()
    return ("%s, %s"):format(tab.SelectedAchievement == nil and "let go" or "kept",
        (#listed == 0 or AchievementRow(listed[1])) and "at the top" or "scrolled")
end

steps["achievement-right-click"] = function()
    local achievement = OpenAchievements()[1]
    local menu, got = addon.Slots.AchievementMenu, nil
    local open = menu.Open
    menu.Open = function(row, which) got = row.Achievement == achievement and which == achievement and row.Window == Window() end
    local ok, problem = pcall(function() AchievementRow(achievement):Click("RightButton") end)
    menu.Open = open
    if not ok then
        error(problem, 0)
    end
    return ("%s, %s"):format(got and "its menu" or "no menu", Window().Tab.SelectedAchievement and "selected" or "not selected")
end

steps["achievement-modifier"] = function()
    local achievement = OpenAchievements()[1]
    local button, got = addon.Gui.AchievementButton, nil
    local process = button.ProcessModifiers
    button.ProcessModifiers = function(row) got = row.Achievement == achievement and row.ToggleTracking ~= nil return true end
    local ok, problem = pcall(function() AchievementRow(achievement):Click() end)
    button.ProcessModifiers = process
    if not ok then
        error(problem, 0)
    end
    return ("%s, %s"):format(got and "handled" or "not asked", Window().Tab.SelectedAchievement and "selected" or "not selected")
end

steps["achievement-tooltip"] = function()
    local achievement = OpenAchievements()[1]
    local row, tooltip, got = AchievementRow(achievement), addon.Gui.AchievementTooltip, nil
    local show = tooltip.ShowTooltip
    tooltip.ShowTooltip = function(_, anchor, which) got = anchor == row and which == achievement end
    local ok, problem = pcall(row:GetScript("OnEnter"), row)
    tooltip.ShowTooltip = show
    if not ok then
        error(problem, 0)
    end
    return got and "its own" or "another"
end

steps["achievement-tracked"] = function(env)
    local achievement = OpenAchievements()[1]
    local slots, tracked = addon.Gui.TrackingSlots, false
    local isTracked = slots.IsAchievementTracked
    slots.IsAchievementTracked = function(id) return tracked and id == achievement.Id end
    local function Mark()
        return AchievementRow(achievement).Check:IsShown() and "mark" or "none"
    end
    local ok, got = pcall(function()
        local marks = {}
        for _, now in ipairs{true, false} do
            tracked = now
            env.Fire("CONTENT_TRACKING_UPDATE", Enum.ContentTrackingType.Achievement, achievement.Id, now)
            tinsert(marks, Mark())
        end
        Frame():Hide()
        tracked = true
        env.Fire("CONTENT_TRACKING_UPDATE", Enum.ContentTrackingType.Achievement, achievement.Id, true)
        modernWindow.Open()
        tinsert(marks, Mark() .. " at the opening")
        return table.concat(marks, ", ")
    end)
    slots.IsAchievementTracked = isTracked
    if not ok then
        error(got, 0)
    end
    return got
end

steps["achievement-scroll-kept"] = function(env)
    local achievements = OpenAchievements()
    local box = AchievementList().ScrollBox
    AchievementRow(achievements[3]):Click()
    box:ScrollToElementData(Listed(AchievementList())[4])
    local at = box:GetScrollIndex()
    addon.Changes.Fire("Lists")
    env.World.RunTimers()
    return ("%s, %s"):format(at > 1 and box:GetScrollIndex() == at and "same place" or "moved",
        Window().Tab.SelectedAchievement == achievements[3] and "same one selected" or "let go")
end

steps["achievement-rejected"] = function(env)
    local achievement = OpenAchievements()[1]
    AchievementRow(achievement):Click()
    addon.ExcludeAchievement(achievement)
    addon.Counts.AllChanged()
    addon.Changes.Fire("Lists")
    env.World.RunTimers()
    local got = Window().Tab.SelectedAchievement
    addon.IncludeAchievement(achievement)
    env.World.RunTimers()
    return got == achievement and "still selected" or got == nil and "let go" or "another one"
end

steps["achievement-hidden-shown"] = function(env)
    local achievement = OpenAchievements()[2]
    local category = Window().Tab.SelectedCategory
    addon.ExcludeAchievement(achievement)
    env.World.RunTimers()
    local before = tContains(ListedAchievements(), achievement)
    achievement.AlwaysVisible = true -- as SelectAchievement does for one the filters hide
    Window():SelectAchievementWithCategory(achievement, category)
    local listed, selected = tContains(ListedAchievements(), achievement), Window().Tab.SelectedAchievement == achievement
    addon.IncludeAchievement(achievement)
    env.World.RunTimers()
    return before and "listed before" or listed and selected and "listed and selected" or "not shown"
end

steps["achievement-into-view"] = function()
    local achievements = OpenAchievements()
    local last = achievements[#achievements]
    local before = AchievementRow(last)
    Window():SelectAchievementWithCategory(last, Window().Tab.SelectedCategory)
    local row = AchievementRow(last)
    return before and "in view before" or ("%s, %s"):format(row and "in view" or "out of view", row and row.Selected:IsShown() and "selected" or "not selected")
end

-- [[ The open achievement ]] --

local function Block()
    return AchievementList().Block
end

-- The game's answers stood in for: criteria by id, each {text, type, isDone, quantity, reqQuantity, flags, assetId, quantityString},
-- none for the others; previous by id; and the description and reward of one, infos[id] = {description, reward, completed}
local function WithGame(answers, func)
    local GetCount, GetCriterion, GetPrevious, GetInfo = addon.GetAchievementNumCriteria, addon.GetAchievementCriteriaInfo, addon.GetPreviousAchievement, addon.GetAchievementInfo
    addon.GetAchievementNumCriteria = function(id) return #(answers.Criteria and answers.Criteria[id] or {}) end
    addon.GetAchievementCriteriaInfo = function(id, i)
        answers.Asked = (answers.Asked or 0) + 1
        local criterion = answers.Criteria[id][i]
        return criterion[1], criterion[2], criterion[3], criterion[4], criterion[5], nil, criterion[6], criterion[7], criterion[8]
    end
    addon.GetPreviousAchievement = function(id) return answers.Previous and answers.Previous[id] end
    addon.GetAchievementInfo = function(id)
        local values = {GetInfo(id)}
        local info = answers.Infos and answers.Infos[id]
        if info then
            values[8], values[11] = info[1], info[2]
            values[4], values[13] = info[3], info[3]
            values[5], values[6], values[7] = 1, 2, 24
        end
        return unpack(values, 1, 16)
    end
    local ok, got = pcall(func)
    addon.GetAchievementNumCriteria, addon.GetAchievementCriteriaInfo, addon.GetPreviousAchievement, addon.GetAchievementInfo = GetCount, GetCriterion, GetPrevious, GetInfo
    if Window().Tab then
        AchievementList():ClearFullSelection()
    end
    if not ok then
        error(got, 0)
    end
    return got
end

local function Text(text, isDone)
    return {text, 0, isDone or false, isDone and 1 or 0, 1, 0, 0, ""}
end

local function ShownTexts()
    local shown = {}
    for _, part in ipairs(Block().Parts.Texts) do
        if part.Label:IsShown() then
            tinsert(shown, part)
        end
    end
    return shown
end

local function Shown(kind)
    local shown = {}
    for _, part in ipairs(Block().Parts[kind]) do
        if part:IsShown() then
            tinsert(shown, part)
        end
    end
    return shown
end

-- The game gives a height back a hair off what was set
local function IsHigh(row, height)
    return math.abs(row:GetHeight() - height) < 0.01
end

-- In the game the other features can be off
local function MissesFeature(...)
    for _, name in ipairs({...}) do
        if not addon.Features.IsStarted(name) then
            return name .. " is off"
        end
    end
end

-- Whether it is open: the block on its row, the row as high as the list reckons with, and its short description gone
local function IsOpen(achievement)
    local row, block = AchievementRow(achievement), Block()
    if not (row and block and block:IsVisible() and block:GetParent() == row) then
        return false
    end
    return IsHigh(row, AchievementList().OpenedHeight) and row:GetHeight() > 53 and not row.Description:IsShown()
end

local function IsClosed(achievement)
    local row = AchievementRow(achievement)
    return IsHigh(row, 52) and row.Description:IsShown() and not (Block() and Block():IsShown() and Block():GetParent() == row)
end

steps["open-shows"] = function()
    local achievements = OpenAchievements()
    local achievement, other = achievements[2], achievements[3]
    return WithGame({
        Infos = {[achievement.Id] = {"All of it", "Title: One", false}},
        Criteria = {[achievement.Id] = {Text("First", true), {"", 8, true, 1, 1, 0, other.Id, ""}, Text("Second"), {"Bar", 0, false, 3, 10, 1, 0, "3 / 10"}}}
    }, function()
        AchievementRow(achievement):Click()
        local texts, bars, links = ShownTexts(), Shown("Bars"), Shown("Links")
        local _, high = bars[1]:GetMinMaxValues()
        local isRight = #texts == 2 and texts[1].Label:GetText() == "First" and texts[2].Label:GetText() == "Second" and #bars == 1 and #links == 1
            and links[1].Id == other.Id and links[1].Check:IsShown() and links[1].Label:GetText() == (select(2, addon.GetAchievementInfo(other.Id)))
            and bars[1]:GetValue() == 3 and high == 10 and IsClosed(other)
        return ("%s, %s, %d done of %d, %s, %s, %s"):format(Block().Description:GetText() == "All of it" and "description" or "another description",
            Block().Reward:IsShown() and Block().Reward:GetText() == "Title: One" and "reward" or "no reward",
            select("#", (function() if texts[1].Label:GetTextColor() > 0.9 then return 1 end end)()), #texts, bars[1].Text:GetText(), isRight and "One done" or "other parts",
            IsOpen(achievement) and "higher row" or "not open")
    end)
end

steps["open-series"] = function()
    local achievements = OpenAchievements()
    local first, second, third = achievements[4].Id, achievements[3].Id, achievements[2].Id
    return WithGame({
        Infos = {[third] = {"Last", "", true}},
        Previous = {[third] = second, [second] = first},
        Criteria = {[third] = {Text("Not shown", true)}}
    }, function()
        AchievementRow(achievements[2]):Click()
        local links, isInOrder = Shown("Links"), true
        for i, id in ipairs({first, second, third}) do
            isInOrder = isInOrder and links[i] ~= nil and links[i].Id == id and links[i].Check:IsShown()
        end
        return ("%d steps %s"):format(#links, isInOrder and #ShownTexts() == 0 and not Block():HasChanged() and "in order" or "not in order")
    end)
end

steps["open-nameless"] = function()
    local achievement = OpenAchievements()[2]
    return WithGame({Criteria = {[achievement.Id] = {{"", 0, false, 3, 10, 0, 0, ""}, {"", 0, false, 0, 1, 0, 0, ""}, {nil, 0, true, 1, nil, 0, 0, ""}}}}, function()
        AchievementRow(achievement):Click()
        local texts = ShownTexts()
        return ("%s, %s"):format(texts[1] and texts[1].Label:GetText() or "nothing", #texts == 1 and "others left out" or #texts .. " lines")
    end)
end

steps["open-nothing-more"] = function()
    local achievements = OpenAchievements()
    local achievement, long = achievements[2], achievements[3]
    return WithGame({Infos = {[achievement.Id] = {"Short", "", false}, [long.Id] = {("Long "):rep(60), "", false}}}, function()
        AchievementRow(achievement):Click()
        local isSelected, isClosed = AchievementRow(achievement).Selected:IsShown(), IsClosed(achievement)
        AchievementRow(long):Click()
        return ("%s, %s, %s"):format(isSelected and "selected" or "not selected", isClosed and "as high as before" or "changed",
            IsOpen(long) and #ShownTexts() == 0 and "a long description opens" or "a long description does not")
    end)
end

-- Where the texts stand: how many on the first line
local function CountColumns()
    local texts, count = ShownTexts(), 0
    local _, _, _, _, firstY = texts[1].Label:GetPoint()
    for _, part in ipairs(texts) do
        local _, _, _, _, y = part.Label:GetPoint()
        if y == firstY then
            count = count + 1
        end
    end
    return count
end

steps["open-columns"] = function()
    local achievement = OpenAchievements()[2]
    local forced, threshold, behaviour = "achievements.objectives.forceTwoColumns", "achievements.objectives.forceTwoColumnsThreshold", "achievements.objectives.criteriaBehaviour"
    local keys = {forced, threshold, behaviour}
    local before = {}
    for _, key in ipairs(keys) do
        before[key] = addon.Settings.Get(key)
    end
    local Set = addon.Settings.Set
    local function Open(...)
        AchievementList():ClearFullSelection()
        local criteria = {}
        for _, text in ipairs({...}) do
            tinsert(criteria, Text(text))
        end
        return criteria
    end
    local answers = {Criteria = {}}
    local long, behaviours = ("x"):rep(40), addon.Enum.CriteriaBehaviour -- 240 wide, of 352
    local ok, got = pcall(WithGame, answers, function()
        local seen = {}
        local function Try(name, ...)
            answers.Criteria[achievement.Id] = Open(...)
            AchievementRow(achievement):Click()
            tinsert(seen, name .. CountColumns())
        end
        Set(forced, false)
        Try("as fit ", "a", "b", "c")
        Try("one ", long, "b", "c", "d")
        Set(forced, true)
        Set(threshold, 4)
        Set(behaviour, behaviours.Truncate)
        Try("forced ", "a", long, "c", "d")
        local columnWidth = ShownTexts()[1].Label:GetWidth()
        tinsert(seen, ShownTexts()[2].Label:GetWidth() == columnWidth and "cut" or "not cut")
        Set(behaviour, behaviours.Overflow)
        Try("", "a", long, "c", "d")
        seen[#seen] = CountColumns() == 2 and ShownTexts()[2].Label:GetWidth() == 0 and "runs over" or "does not run over"
        Set(behaviour, behaviours.Flexible)
        Try("", "a", long, "c", "d")
        local texts, ys = ShownTexts(), {}
        for i, part in ipairs(texts) do
            ys[i] = select(5, part.Label:GetPoint())
        end
        seen[#seen] = ys[1] > ys[2] and ys[2] > ys[3] and ys[3] == ys[4] and texts[2].Label:GetWidth() > columnWidth and "own line" or "no own line"
        return table.concat(seen, ", ")
    end)
    for _, key in ipairs(keys) do
        Set(key, before[key])
    end
    if not ok then
        error(got, 0)
    end
    return got
end

local function ManyTexts(count)
    local criteria = {}
    for i = 1, count do
        criteria[i] = Text(("Objective %d "):format(i):rep(5)) -- each on a line of its own
    end
    return criteria
end

-- How far below the list's top a row stands
local function PlaceOf(achievement)
    local box, provider = AchievementList().ScrollBox, AchievementList().ScrollBox:GetDataProvider()
    local at = 0
    for _, element in ipairs(provider:GetCollection()) do
        if element.Achievement == achievement then
            return at - box:GetDerivedScrollOffset()
        end
        at = at + (element.Achievement and (element.Achievement == AchievementList().Opened and AchievementList().OpenedHeight or 52) or 26)
    end
end

steps["open-stays-in-place"] = function(env)
    local achievements = OpenAchievements()
    local criteria = {}
    for _, i in ipairs({8, 11}) do
        criteria[achievements[i].Id] = ManyTexts(6)
    end
    criteria[achievements[5].Id] = ManyTexts(80)
    local upper, lower = achievements[8], achievements[11]
    return WithGame({Criteria = criteria}, function()
        local seen = {}
        local box = AchievementList().ScrollBox
        box:ScrollToElementData(Listed(AchievementList())[7])
        AchievementRow(upper):Click()
        local before = PlaceOf(lower)
        AchievementRow(lower):Click() -- the one above it closes
        tinsert(seen, PlaceOf(lower) == before and IsOpen(lower) and "below" or ("from %s to %s"):format(before, PlaceOf(lower)))
        before = PlaceOf(upper)
        AchievementRow(upper):Click()
        tinsert(seen, before > 0 and PlaceOf(upper) == before and IsOpen(upper) and "above" or ("from %s to %s"):format(before, PlaceOf(upper)))
        AchievementList():ClearFullSelection()
        box:ScrollToElementData(Listed(AchievementList())[1])
        local last
        AchievementList().ScrollBox:ForEachFrame(function(row) last = row.Achievement end)
        criteria[last.Id] = ManyTexts(6)
        AchievementRow(last):Click()
        local place = PlaceOf(last)
        tinsert(seen, place > 0 and place + AchievementList().OpenedHeight == box:GetVisibleExtent() and "whole in view" or "partly out of view")
        AchievementList():ShowAchievement(achievements[5])
        tinsert(seen, PlaceOf(achievements[5]) == 0 and AchievementList().OpenedHeight > box:GetVisibleExtent() and "from its top" or "not from its top")
        AchievementList():ClearFullSelection()
        box:ScrollToElementData(Listed(AchievementList())[4])
        AchievementRow(achievements[5]):Click()
        tinsert(seen, PlaceOf(achievements[5]) == 0 and "also by a click" or "not by a click")
        box:SetScrollPercentage((box:GetDerivedScrollOffset() + 300) / box:GetDerivedScrollRange())
        AchievementRow(achievements[5]):Click()
        tinsert(seen, AchievementRow(achievements[5]) and IsClosed(achievements[5]) and "in view when closed" or "out of view when closed")

        AchievementList():ShowAchievement(achievements[5])
        box:SetScrollPercentage((box:GetDerivedScrollOffset() + 100) / box:GetDerivedScrollRange())
        before = PlaceOf(achievements[5])
        criteria[achievements[5].Id] = ManyTexts(60)
        env.Fire("CRITERIA_UPDATE")
        env.World.RunTimers()
        tinsert(seen, PlaceOf(achievements[5]) == before and "stays when it changes in view" or "moves when it changes in view")
        criteria[achievements[5].Id] = ManyTexts(80)
        local function FarBelow()
            box:ScrollToElementData(Listed(AchievementList())[20])
            return PlaceOf(achievements[20])
        end
        local isKept = FarBelow() == 0
        criteria[achievements[5].Id] = ManyTexts(10)
        AchievementList():OnChanged()
        isKept = isKept and PlaceOf(achievements[20]) == 0
        criteria[achievements[5].Id] = ManyTexts(30)
        env.Fire("CRITERIA_UPDATE")
        env.World.RunTimers()
        isKept = isKept and PlaceOf(achievements[20]) == 0
        criteria[achievements[5].Id] = nil
        AchievementList():OnChanged()
        tinsert(seen, isKept and PlaceOf(achievements[20]) == 0 and AchievementList().Opened == nil and "a redraw and the game's news above the view move nothing" or "moved below it")
        return table.concat(seen, ", ")
    end)
end

steps["open-secrets"] = function(env)
    local achievement = OpenAchievements()[1]
    local hidden = env.Compare.Hidden
    local criterion = Text("One")
    return WithGame({Criteria = {[achievement.Id] = {Text("Zero"), criterion}}}, function()
        criterion[4] = hidden
        AchievementRow(achievement):Click()
        local isClosed = IsClosed(achievement) and AchievementRow(achievement).Selected:IsShown()
        AchievementRow(achievement):Click()
        criterion[4] = 0
        AchievementRow(achievement):Click()
        criterion[4] = hidden
        return ("%s, %s"):format(isClosed and "stays closed" or "opened", IsOpen(achievement) and not Block():HasChanged() and "stays as it was" or "changes")
    end)
end

steps["open-compare-date"] = function()
    local other = AchievementRow(OpenAchievements()[1]).Other
    for i = 1, other:GetNumPoints() do
        if not other:GetPoint(i):find("^TOP") then
            return "hangs on " .. other:GetPoint(i)
        end
    end
    return "from the top"
end

steps["open-one-at-a-time"] = function()
    local achievements = OpenAchievements()
    local first, second = achievements[1], achievements[2]
    return WithGame({Criteria = {[first.Id] = ManyTexts(3), [second.Id] = ManyTexts(2)}}, function()
        AchievementRow(first):Click()
        AchievementRow(second):Click()
        local moved = IsClosed(first) and IsOpen(second) and #ShownTexts() == 2
        AchievementRow(second):Click()
        local closed = IsClosed(second) and not Block():IsVisible()
        AchievementRow(first):Click()
        local box, listed = AchievementList().ScrollBox, Listed(AchievementList())
        box:ScrollToElementData(listed[#listed], ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
        local gone = not AchievementRow(first) and not Block():IsVisible()
        box:ScrollToElementData(listed[1], ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
        return ("%s, %s, %s, %s"):format(moved and "moved" or "not moved", closed and "closed" or "still open", gone and "gone with its row" or "still there", IsOpen(first) and "back" or "not back")
    end)
end

steps["open-comes-back"] = function()
    local achievement = OpenAchievements()[1]
    return WithGame({Criteria = {[achievement.Id] = ManyTexts(3)}}, function()
        local seen = {}
        AchievementRow(achievement):Click()
        modernWindow.Open("Events")
        local isGone = not Block():IsVisible()
        modernWindow.Open("Expansions")
        tinsert(seen, isGone and IsOpen(achievement) and "after another tab" or "not after another tab")
        Frame():Hide()
        modernWindow.Open()
        tinsert(seen, IsOpen(achievement) and "after closing" or "not after closing")
        AchievementList():OnChanged()
        tinsert(seen, IsOpen(achievement) and "after a redraw" or "not after a redraw")
        return table.concat(seen, ", ")
    end)
end

steps["open-search"] = function()
    local achievement = OpenAchievements()[1]
    return WithGame({Criteria = {[achievement.Id] = ManyTexts(3)}}, function()
        AchievementRow(achievement):Click()
        AchievementList():ShowResults("#" .. achievement.Id)
        local row = AchievementRow(achievement)
        local isClosed = (not row or IsClosed(achievement)) and not Block():IsVisible()
        AchievementList():ShowResults(nil)
        return ("%s, %s"):format(isClosed and "none among results" or "open among results", IsOpen(achievement) and "open again" or "not open again")
    end)
end

steps["open-link"] = function()
    local achievements = OpenAchievements()
    local achievement, other = achievements[1], achievements[9]
    local menu, tooltip = addon.Slots.AchievementMenu, addon.Gui.AchievementTooltip
    local open, show = menu.Open, tooltip.ShowTooltip
    local opened, shown = {}, {}
    menu.Open = function(_, which) tinsert(opened, which or false) end
    tooltip.ShowTooltip = function(_, _, which) tinsert(shown, which or false) end
    local ok, got = pcall(WithGame, {Criteria = {[achievement.Id] = {{"", 8, false, 0, 1, 0, other.Id, ""}, {"", 8, false, 0, 1, 0, 987654321, ""}}}}, function()
        AchievementRow(achievement):Click()
        local links = Shown("Links")
        links[2]:Click()
        links[2]:Click("RightButton")
        links[2]:GetScript("OnEnter")(links[2])
        local isQuiet = #opened == 0 and #shown == 0 and Window().Tab.SelectedAchievement == achievement
        links[1]:Click("RightButton")
        links[1]:GetScript("OnEnter")(links[1])
        links[1]:Click()
        return ("%s, %s, %s, %s"):format(Window().Tab.SelectedAchievement == other and AchievementRow(other) and "goes to it" or "stays",
            opened[1] == other and "its menu" or "no menu", shown[1] == other and "its tooltip" or "no tooltip", isQuiet and "unknown: nothing" or "unknown: something")
    end)
    menu.Open, tooltip.ShowTooltip = open, show
    if not ok then
        error(got, 0)
    end
    return got
end

steps["open-follows"] = function(env)
    local achievements = OpenAchievements()
    local achievement, other = achievements[1], achievements[2]
    local criterion = {"Bar", 0, false, 3, 10, 1, 0, "3 / 10"}
    local answers = {Criteria = {[achievement.Id] = {criterion}, [other.Id] = {Text("Only")}}}
    return WithGame(answers, function()
        local seen, draws = {}, 0
        local function Tell(times)
            for _ = 1, times or 1 do
                env.Fire("CRITERIA_UPDATE")
            end
        end
        local function Is(name, isRight, otherwise)
            tinsert(seen, isRight and name or otherwise or "not " .. name)
        end
        local function Value(value)
            criterion[4], criterion[8] = value, value .. " / 10"
        end
        local function Drawn()
            return Shown("Bars")[1].Text:GetText()
        end
        AchievementRow(achievement):Click()
        Is("told to the game", env.GetFocused() == achievement.Id)
        local block = Block()
        local draw = block.Draw
        block.Draw = function(...) draws = draws + 1 return draw(...) end
        Value(4)
        answers.Asked = 0
        Tell(100)
        Is("nothing yet", Drawn() == "3 / 10" and answers.Asked == 0, "at once")
        env.World.RunTimers()
        Is("new value", Drawn() == "4 / 10" and draws == 1 and IsOpen(achievement))
        Tell(100)
        answers.Asked = 0
        env.World.RunTimers()
        Is("not drawn when the same", draws == 1 and answers.Asked == 1, "drawn")
        Tell()
        Frame():Hide()
        modernWindow.Open()
        answers.Asked = 0
        Tell()
        env.World.RunTimers()
        Is("one wait after reopening", answers.Asked == 1, answers.Asked .. " waits after reopening")
        Frame():Hide()
        Value(5)
        modernWindow.Open()
        Is("seen at the opening", Drawn() == "5 / 10")
        AchievementRow(achievement):Click()
        Is("deaf when none is open", not AchievementList():IsEventRegistered("CRITERIA_UPDATE"), "listens when none is open")
        AchievementRow(achievement):Click()
        local isListening = AchievementList():IsEventRegistered("CRITERIA_UPDATE")
        Frame():Hide()
        Is("deaf when closed", isListening and not AchievementList():IsEventRegistered("CRITERIA_UPDATE"), "listens when closed")
        block.Draw = draw
        modernWindow.Open()
        return table.concat(seen, ", ")
    end)
end

steps["open-fits"] = function(env)
    local problem
    for _, achievement in ipairs(OpenAchievements()) do
        Window():SelectAchievementWithCategory(achievement, Window().Tab.SelectedCategory)
        env.Pause() -- the list has laid its rows out
        local row, block = AchievementRow(achievement), Block()
        if AchievementList().Opened then
            local lowest, right = block.Description:GetBottom(), block.Description:GetRight()
            local function Take(part)
                lowest, right = min(lowest, part:GetBottom()), max(right, part:GetRight())
            end
            for _, part in ipairs(ShownTexts()) do
                Take(part.Label)
            end
            for _, kind in ipairs({"Bars", "Links"}) do
                for _, part in ipairs(Shown(kind)) do
                    Take(part)
                end
            end
            if not IsOpen(achievement) then
                problem = problem or achievement.Id .. " is not open"
            elseif lowest < row:GetBottom() + 1 then
                problem = problem or ("%d: %.1f below its row"):format(achievement.Id, row:GetBottom() - lowest)
            elseif right > row:GetRight() + 0.5 then
                problem = problem or ("%d: %.1f beside its row"):format(achievement.Id, right - row:GetRight())
            end
        elseif not IsClosed(achievement) then
            problem = problem or achievement.Id .. " is neither open nor closed"
        end
    end
    return problem or "every part in its row"
end

-- Today's objectives of the selected achievement as text; both lists are read from what stands on the screen
local function DescribeToday(objectives)
    local lines = {}
    local function Add(parts, describe)
        for _, part in ipairs(parts) do
            if part:IsShown() then
                tinsert(lines, describe(part))
            end
        end
    end
    Add(objectives.progressBarTable, function(bar) return "bar " .. (bar.Text:GetText() or "") end)
    Add(objectives.criteriaTable, function(line)
        local text = line.Label:GetText()
        return text and text ~= "" and "text " .. text .. (line.Check:IsShown() and " done" or "") or nil
    end)
    Add(objectives.metaCriteriaTable, function(meta) return "link " .. meta.Id .. (meta.Check:IsShown() and " done" or "") end)
    Add(objectives.miniTable, function(step) return "link " .. step.Id .. " done" end)
    return table.concat(lines, "|")
end

local function DescribeModern(names)
    if not AchievementList().Opened then
        return ""
    end
    local lines = {}
    for _, bar in ipairs(Shown("Bars")) do
        tinsert(lines, "bar " .. (bar.Text:GetText() or ""))
    end
    for i, part in ipairs(ShownTexts()) do
        if names[part.Label:GetText()] then -- the count of a nameless one is the modern window's own
            tinsert(lines, "text " .. part.Label:GetText() .. (Block().Contents.Texts[i].IsDone and " done" or ""))
        end
    end
    for _, link in ipairs(Shown("Links")) do
        tinsert(lines, "link " .. link.Id .. (link.Check:IsShown() and " done" or ""))
    end
    return table.concat(lines, "|")
end

steps["open-as-todays"] = function(env)
    env.OpenToday()
    local achievements, problem = OpenAchievements(), nil
    local category = Window().Tab.SelectedCategory
    for _, achievement in ipairs(achievements) do
        addon.Windows.Today:SelectAchievementWithCategory(achievement, category)
        Window():SelectAchievementWithCategory(achievement, category)
        env.Pause()
        local names = {}
        for i = 1, addon.GetAchievementNumCriteria(achievement.Id) do
            names[addon.GetAchievementCriteriaInfo(achievement.Id, i) or ""] = true
        end
        local today, here = DescribeToday(addon.Windows.Today.Objectives), DescribeModern(names)
        if today ~= here then
            problem = problem or ("%d: today's [%s], here [%s]"):format(achievement.Id, today, here)
        end
    end
    return problem or "every achievement the same"
end

steps["open-most-objectives"] = function(env)
    env.OpenToday()
    OpenAchievements()
    local most, count = assert(addon.Data.Achievements[6]), 0
    for id, achievement in next, addon.Data.Achievements do
        local criteria = achievement.Category and achievement.Category:IsOnTab() and addon.GetAchievementNumCriteria(id) or 0
        if criteria > count then
            most, count = achievement, criteria
        end
    end
    local function Time(window)
        window:SelectAchievement(most)
        window.AchievementsFrame:ClearFullSelection()
        env.Pause()
        local start = debugprofilestop()
        window.AchievementsFrame:ShowAchievement(most)
        return debugprofilestop() - start
    end
    local today, here = Time(addon.Windows.Today), Time(Window())
    tinsert(env.Observations, ("%d with %d objectives: today's %.1f ms, the modern one %.1f ms"):format(most.Id, count, today, here))
    return here <= max(today + 2, today * 1.1) and "no slower than today's" or ("%.1f ms, today's %.1f ms"):format(here, today)
end

-- [[ What a row says and does ]] --

-- The marks in view, in their order
local function Marks(row)
    local marks = {}
    for _, icon in ipairs(row.ExtraIcons or {}) do
        if icon:IsShown() then
            tinsert(marks, icon)
        end
    end
    return marks
end

-- A pcall that a step can pause in: a coroutine cannot yield across the real one
local function CallProtected(func)
    local inner = coroutine.create(func)
    while true do
        local ok, got = coroutine.resume(inner)
        if not ok or coroutine.status(inner) == "dead" then
            return ok, got
        end
        coroutine.yield()
    end
end

-- With these settings, which are put back
local function WithSettings(values, func)
    local before = {}
    for key, value in next, values do
        before[key] = addon.Settings.Get(key)
        addon.Settings.Set(key, value)
    end
    local ok, got = CallProtected(func)
    for key, value in next, before do
        addon.Settings.Set(key, value)
    end
    if not ok then
        error(got, 0)
    end
    return got
end

-- An open achievement this character still has to earn; isWarband: also one for the whole warband
local function FindUnearned(achievements, isWarband)
    for _, achievement in ipairs(achievements) do
        local _, _, _, completed, _, _, _, _, flags = addon.GetAchievementInfo(achievement.Id)
        if not completed and AchievementRow(achievement) and (not isWarband or bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) > 0) then
            return achievement
        end
    end
    error("no such achievement in view", 0)
end

local function FindEarned(achievements)
    for _, achievement in ipairs(achievements) do
        if select(13, addon.GetAchievementInfo(achievement.Id)) and AchievementRow(achievement) then
            return achievement
        end
    end
    error("no earned achievement in view", 0)
end

local markSettings = {["achievements.showWarbandIcon"] = true, ["achievements.showAllianceFactionIcon"] = true, ["guides.icon"] = true}

steps["row-marks"] = function(env)
    local achievement = FindUnearned(OpenAchievements(), true)
    local guide, faction = achievement.Guide, achievement.Faction
    return WithSettings(markSettings, function()
        achievement.Guide, achievement.Faction = {}, KrowiAF.Enum.Faction.Alliance
        addon.WatchAchievement(achievement)
        env.World.RunTimers()
        local names = {[addon.L["Warband Achievement"]] = "warband", [addon.L["Achievement is watched"]:K_ReplaceVars(addon.L["Watch List"])] = "watched",
            [addon.L["Guide"]] = "guide", [addon.L["Alliance"]] = "Alliance"}
        local got, lastX, areBeside, haveTooltip = {}, nil, true, true
        for _, icon in ipairs(Marks(AchievementRow(achievement))) do
            local text = icon.Lines and icon.Lines[1] or icon.Text
            tinsert(got, names[text] or tostring(text))
            local _, _, _, x, y = icon:GetPoint()
            areBeside = areBeside and icon:GetNumPoints() == 1 and y == -37 and (not lastX or x == lastX - icon:GetWidth())
            lastX = x
            icon:GetScript("OnEnter")(icon)
            haveTooltip = haveTooltip and env.Guild.Tooltip[1] == text
        end
        tinsert(got, haveTooltip and "with their tooltips" or "without a tooltip")
        tinsert(got, areBeside and "side by side" or "over each other")
        addon.Settings.Set("achievements.showWarbandIcon", false)
        addon.Settings.Set("achievements.showAllianceFactionIcon", false)
        addon.Settings.Set("guides.icon", false)
        env.World.RunTimers()
        local left = #Marks(AchievementRow(achievement))
        addon.ClearWatchAchievement(achievement)
        env.World.RunTimers()
        tinsert(got, #Marks(AchievementRow(achievement)) == 0 and "gone" or "not gone")
        tinsert(got, left == 1 and "none by their settings" or left .. " by their settings")
        achievement.Guide, achievement.Faction = guide, faction
        return table.concat(got, ", ")
    end)
end

steps["row-marks-as-todays"] = function(env)
    env.OpenToday()
    local achievements = OpenAchievements()
    local category, problem = Window().Tab.SelectedCategory, nil
    local function Describe(row, skipped)
        local atlases = {}
        for _, icon in ipairs(row and Marks(row) or {}) do
            local atlas = icon.Texture:GetAtlas() or tostring(icon.Texture:GetTexture())
            if not skipped[atlas] then
                tinsert(atlases, atlas)
            end
        end
        return table.concat(atlases, " ")
    end
    local factions = {["worldquest-icon-alliance"] = true, ["worldquest-icon-horde"] = true} -- today's has them as an emblem
    for _, achievement in ipairs(achievements) do
        addon.Windows.Today:SelectAchievementWithCategory(achievement, category)
        Window():SelectAchievementWithCategory(achievement, category)
        env.Pause()
        local today
        addon.Windows.Today.AchievementsFrame.ScrollBox:ForEachFrame(function(frame)
            today = frame.Achievement == achievement and frame or today
        end)
        local there, here = Describe(today, {}), Describe(AchievementRow(achievement), factions)
        if not today or there ~= here then
            problem = problem or ("%d: today's [%s], here [%s]"):format(achievement.Id, there, here)
        end
    end
    return problem or "every row the same"
end

steps["row-check-mouse"] = function(env)
    local achievements = OpenAchievements()
    local achievement, earned = FindUnearned(achievements), FindEarned(achievements)
    addon.WatchAchievement(achievement) -- for a mark
    env.World.RunTimers()
    local row, got = AchievementRow(achievement), {}
    local function Add(text)
        tinsert(got, row.Check:IsShown() and (row.Check.Icon:IsDesaturated() and "dimmed" or "full") .. text or "none" .. text)
    end
    Add("")
    row._hovered = true
    row:GetScript("OnEnter")(row)
    Add(" under the mouse")
    local mark = Marks(row)[1]
    row._hovered = false
    row:GetScript("OnLeave")(row)
    local isThere = row.Check:IsShown()
    mark._hovered = true
    env.World.RunTimers()
    got[#got + 1] = isThere and row.Check:IsShown() and "still there over a mark" or "gone over a mark"
    mark._hovered = false -- straight out of the row
    mark:GetScript("OnLeave")(mark)
    env.World.RunTimers()
    Add(" after it")
    row:GetScript("OnEnter")(row)
    row.IsMouseOver = function() return true end
    row:GetScript("OnLeave")(row) -- to a menu that opens over it
    env.World.RunTimers()
    row.IsMouseOver = nil
    Add(" under a menu")
    row = AchievementRow(earned)
    row._hovered = true
    row:GetScript("OnEnter")(row)
    Add(" on an earned one")
    row._hovered = false
    row:GetScript("OnLeave")(row)
    addon.ClearWatchAchievement(achievement)
    env.World.RunTimers()
    return table.concat(got, ", ")
end

steps["row-check-click"] = function(env)
    local slots = addon.Gui.TrackingSlots
    if slots.GetNumTracked() >= slots.GetMaxTracked() then
        return nil, "the tracker is full"
    end
    OpenAchievements()
    local achievement
    for id, one in next, addon.Data.Achievements do
        if (not achievement or id < achievement.Id) and one.Category and one.Category:IsOnTab() and not one.Category.IsSummary
            and not select(4, addon.GetAchievementInfo(id)) and slots.CanTrack(id) and not slots.IsAchievementTracked(id) then
            achievement = one
        end
    end
    Window():SelectAchievement(assert(achievement, "every achievement is earned"))
    local got = {}
    local function Add(isWanted, text)
        local check = AchievementRow(achievement).Check
        tinsert(got, check:IsShown() and isWanted == slots.IsAchievementTracked(achievement.Id) and check.Icon:IsDesaturated() == not isWanted and text or "not " .. text)
    end
    Add(false, "dimmed on the selected")
    AchievementRow(achievement).Check:Click()
    env.Pause()
    Add(true, "tracked")
    AchievementRow(achievement).Check:Click()
    env.Pause()
    Add(false, "no longer tracked")
    return table.concat(got, ", ")
end

local function IsWatchSaved(achievement)
    return addon.SavedVariables.Achievements.IsWatchedBy(achievement.Id, UnitGUID("player")) and achievement.IsWatched and true or false
end

local function IsExclusionSaved(achievement)
    local excluded = addon.SavedVariables.SavedData.Get("ExcludedAchievements")
    return excluded ~= nil and excluded[achievement.Id] == true
end

-- Clicks for the lists and the link: click(key) clicks the achievement's row with the key held down
local function ClickLists(env, achievement, got, click)
    click("Alt")
    tinsert(got, IsWatchSaved(achievement) and "watched" or "click does not watch")
    click("Alt")
    tinsert(got, not IsWatchSaved(achievement) and "not watched" or "still watched")
    click("Ctrl")
    tinsert(got, IsExclusionSaved(achievement) and "excluded" or "click does not exclude")
    click("Ctrl")
    tinsert(got, not IsExclusionSaved(achievement) and "included" or "still excluded")
    local modifiers, count = addon.Enum.Modifier, #env.Links
    addon.Settings.Set("keys.modifiers.toggleTracking", modifiers.None)
    addon.Settings.Set("keys.modifiers.pasteToChat", modifiers.Shift)
    click("Shift")
    tinsert(got, #env.Links == count + 1 and tremove(env.Links) == GetAchievementLink(achievement.Id) and "link" or "no link")
end

local function GetModifierSettings()
    local modifiers = addon.Enum.Modifier
    return {["keys.modifiers.toggleTracking"] = modifiers.Shift, ["keys.modifiers.pasteToChat"] = modifiers.None,
        ["keys.modifiers.toggleWatchList"] = modifiers.Alt, ["keys.modifiers.toggleExcluded"] = modifiers.Ctrl, ["popOut.modifier"] = modifiers.None}
end

steps["row-parts-clicks"] = function(env)
    local achievement = FindUnearned(OpenAchievements(), true)
    local menu, guide = addon.Slots.AchievementMenu, achievement.Guide
    local open, opened = menu.Open, nil
    menu.Open = function(_, which) opened = which end
    local settings = GetModifierSettings()
    settings["achievements.showWarbandIcon"], settings["guides.icon"] = true, true
    achievement.Guide = {{Type = "Tip", Text = "First"}}
    local ok, got = pcall(WithSettings, settings, function()
        AchievementList():OnChanged()
        local function Took()
            local isRight = opened == achievement
            opened = nil
            return isRight and "menu" or "no menu"
        end
        local row = AchievementRow(achievement)
        row.Check:Click("RightButton")
        local tick = {Took()}
        env.WithKey("Alt", function() row.Check:Click() end)
        tinsert(tick, achievement.IsWatched and "watched" or "not watched")
        tinsert(tick, addon.Gui.TrackingSlots.IsAchievementTracked(achievement.Id) and "tracked" or "not tracked")
        addon.ClearWatchAchievement(achievement)
        env.World.RunTimers()

        row = AchievementRow(achievement)
        local marks, panel, pinned = Marks(row), addon.Gui.Guide.Panel, 0
        for _, icon in ipairs(marks) do
            icon._hovered = true
        end
        marks[1]:GetScript("OnMouseUp")(marks[1], "RightButton")
        local mark = {Took()}
        local toggle = panel.TogglePin
        panel.TogglePin = function() pinned = pinned + 1 end
        marks[2]:GetScript("OnMouseUp")(marks[2], "LeftButton")
        panel.TogglePin = toggle
        local isOwn = pinned == 1 and Window().Tab.SelectedAchievement == nil
        marks[1]:GetScript("OnMouseUp")(marks[1], "LeftButton")
        tinsert(mark, Window().Tab.SelectedAchievement == achievement and "selected" or "not selected")
        for _, icon in ipairs(marks) do
            icon._hovered = false
        end
        return ("tick: %s; mark: %s; guide: %s"):format(table.concat(tick, ", "), table.concat(mark, ", "), isOwn and "its own" or "the row's")
    end)
    menu.Open, achievement.Guide = open, guide
    if not ok then
        error(got, 0)
    end
    return got
end

steps["row-modifiers"] = function(env)
    local achievement = FindUnearned(OpenAchievements())
    return WithSettings(GetModifierSettings(), function()
        local got, slots = {}, addon.Gui.TrackingSlots
        local function Click(key)
            achievement.AlwaysVisible = true -- an excluded one leaves the list, and is clicked again here
            AchievementList():OnChanged()
            env.WithKey(key, function() AchievementRow(achievement):Click() end)
            env.World.RunTimers()
        end
        Click("Shift")
        tinsert(got, slots.IsAchievementTracked(achievement.Id) and AchievementRow(achievement).Check:IsShown() and "tracked" or "click does not track")
        Click("Shift")
        tinsert(got, not slots.IsAchievementTracked(achievement.Id) and "not tracked" or "still tracked")
        ClickLists(env, achievement, got, Click)
        achievement.AlwaysVisible = nil
        tinsert(got, not Window().Tab.SelectedAchievement and "not selected" or "selected")
        return table.concat(got, ", ")
    end)
end

-- Today's own click handler on a stand-in row, as headlessly today's rows are not drawn
steps["row-modifiers-todays"] = function(env)
    local achievement = FindUnearned(OpenAchievements())
    return WithSettings(GetModifierSettings(), function()
        local got, row = {}, setmetatable({Achievement = achievement}, {__index = KrowiAF_AchievementButtonMixin})
        ClickLists(env, achievement, got, function(key)
            env.WithKey(key, function() row:OnClick("LeftButton") end)
            env.World.RunTimers()
        end)
        return table.concat(got, ", ")
    end)
end

steps["row-guide"] = function(env)
    local missing = MissesFeature("AchievementGuides")
    if missing then
        return nil, missing
    end
    local achievements = OpenAchievements()
    local achievement, other = achievements[2], achievements[3]
    local guide = achievement.Guide
    achievement.Guide = {{Type = "Tip", Text = "First"}, {Type = "Tip", Text = "Second"}}
    -- the guide is all it has to show below its row
    local ok, got = pcall(WithGame, {Infos = {[achievement.Id] = {"Short", "", false}}}, function() return WithSettings({["guides.expandedRow"] = true}, function()
        local seen = {}
        AchievementRow(achievement):Click()
        local steps = Block().GuideBlock
        local _, under, side = steps:GetPoint()
        local isUnderMarks = 6 + Block().OneLine:GetStringHeight() + Block():GetHeight() >= 50.9
        tinsert(seen, isUnderMarks and steps:IsVisible() and steps.NumGuideLines == 2 and under == Block() and side == "BOTTOMLEFT" and IsOpen(achievement) and "steps below it" or "no steps")
        local with = AchievementList().OpenedHeight
        AchievementList():ClearFullSelection()
        addon.Settings.Set("guides.expandedRow", false)
        AchievementRow(achievement):Click()
        local without = AchievementList().OpenedHeight or 52
        tinsert(seen, with >= without + 8 and with >= steps:GetHeight() + 51.9 and "row higher by them" or "row not higher")
        tinsert(seen, not steps:IsShown() and "nothing without the setting" or "steps without the setting")
        addon.Settings.Set("guides.expandedRow", true)
        AchievementRow(other):Click()
        tinsert(seen, not (Block().GuideBlock:IsVisible()) and "nothing on another" or "steps on another")
        AchievementRow(achievement):Click()
        local render, count = addon.Gui.Guide.Content.Render, 0
        if env.Headless then
            env.SetCombat(true)
            env.Fire("PLAYER_REGEN_DISABLED")
            addon.Gui.Guide.Content.Render = function(...) count = count + 1 return render(...) end
            env.World.RunTimers()
            env.SetCombat(false)
            env.Fire("PLAYER_REGEN_ENABLED")
            env.World.RunTimers()
            addon.Gui.Guide.Content.Render = render
        end
        tinsert(seen, (count == 2 or not env.Headless) and "drawn again after a fight" or "old after a fight")
        AchievementList():ClearFullSelection()
        return table.concat(seen, ", ")
    end) end)
    achievement.Guide = guide
    if not ok then
        error(got, 0)
    end
    return got
end

steps["achievement-texts"] = function()
    OpenAchievements()
    local tab, list, loadState = Window().Tab, AchievementList(), addon.LoadState
    local expansions, areLoaded = addon.Tabs.Expansions, loadState.AreCategoriesLoaded
    local categories, texts = expansions.Categories, {}
    local known = {
        [addon.L["Categories not loaded"]:KAF_InjectAddonName()] = "not loaded",
        [addon.L["Categories failed to load"]:KAF_InjectAddonName()] = "failed",
        [addon.L["No category selected"]] = "none selected",
        [addon.L["This category has no achievements"]] = "empty"
    }
    local function Add(category)
        tab.SelectedCategory = category
        list:Update()
        tinsert(texts, list.Text:IsShown() and (known[list.Text:GetText()] or "another text") or "no text")
    end
    local selected = tab.SelectedCategory
    local ok, problem = pcall(function()
        expansions.Categories = nil
        loadState.AreCategoriesLoaded = function() return false end
        Add(nil)
        loadState.AreCategoriesLoaded = function() return true end
        Add(nil)
        expansions.Categories = categories
        Add(nil)
        local empty = setmetatable({Achievements = {}}, {__index = selected})
        empty.MergedCategories = {}
        Add(empty)
        Add(selected)
    end)
    expansions.Categories, loadState.AreCategoriesLoaded = categories, areLoaded
    if not ok then
        error(problem, 0)
    end
    return table.concat(texts, ", ")
end

-- How the lists of the selected category differ, nil when they do not
local function CompareAchievements()
    local today = addon.Windows.Today.AchievementsFrame
    local own, ownNames = ListedAchievements()
    local index = 0
    for _, element in ipairs(Listed(today)) do
        if not element.HeaderText then -- today's look can go without a header, so the names are compared
            index = index + 1
            if own[index] ~= element then
                return ("%s in place of %s"):format(own[index] and own[index].Id or "none", element.Id)
            elseif ownNames[element] ~= today.MergedNames[element] then
                return element.Id .. " under another category"
            end
        end
    end
    return #own ~= index and ("%d achievements, today's %d"):format(#own, index) or nil
end

local function SelectInBoth(category)
    for _, window in ipairs{addon.Windows.Today, Window()} do
        window.Tab:ExpandPath(category)
        window.Tab.SelectedCategory = category
        window.AchievementsFrame:Update()
    end
end

steps["achievements-same"] = function(env)
    local filters = addon.Settings.GetObject("filters")
    local merge, before = filters.MergeSmallCategories, {}
    for name, tab in next, addon.Tabs do
        before[name] = {tab.Filters.SortBy.Criteria, tab.Filters.SortBy.ReverseSort}
    end
    local function Sort(by, reverse)
        for _, tab in next, addon.Tabs do
            tab.Filters.SortBy.Criteria, tab.Filters.SortBy.ReverseSort = by, reverse
        end
    end
    local lists, merged, problem = 0, 0, nil
    local function Walk(categories)
        for _, category in ipairs(categories) do
            if not category.IsSummary then
                if category.Achievements then
                    SelectInBoth(category)
                    lists, problem = lists + 1, problem or CompareAchievements()
                    merged = merged + (next(select(2, ListedAchievements())) and 1 or 0)
                end
                Walk(category.Children or {})
            end
        end
    end
    local function WalkAll()
        addon.Counts.AllChanged()
        addon.Changes.Fire("Order")
        env.World.RunTimers()
        problem = OnEveryTab(env, function() return lists end, Walk) or problem
    end
    local ok, err = pcall(function()
        for _, isMerged in ipairs{true, false} do
            filters.MergeSmallCategories = isMerged
            for _, by in ipairs{"Default", "Name", "Completion", "ID", "Points"} do
                Sort(by, false)
                WalkAll()
            end
            Sort("Points", true)
            WalkAll()
        end
    end)
    filters.MergeSmallCategories = merge
    for name, sort in next, before do
        addon.Tabs[name].Filters.SortBy.Criteria, addon.Tabs[name].Filters.SortBy.ReverseSort = sort[1], sort[2]
    end
    addon.Counts.AllChanged()
    addon.Changes.Fire("Order")
    env.World.RunTimers()
    if not ok then
        error(err, 0)
    end
    tinsert(env.Observations, ("achievements-same: %d lists, %d with a merged category"):format(lists, merged))
    return problem or lists > 1000 and merged > 20 and "every list the same" or lists .. " lists"
end

steps["achievements-apart"] = function(env)
    env.OpenToday()
    local achievements = OpenAchievements()
    local today, tab = addon.Windows.Today, Window().Tab
    today:SelectCategory(tab.SelectedCategory)
    local own, other = achievements[1], achievements[2]
    today.AchievementsFrame.SelectionBehavior:SelectElementData(other)
    AchievementRow(own):Click()
    local todayMoved = today.Tab.SelectedAchievement ~= other
    local marked = AchievementRow(other).Selected:IsShown() or own.selected
    AchievementRow(own):Click()
    todayMoved = todayMoved or today.Tab.SelectedAchievement ~= other
    AchievementRow(own):Click()
    today.AchievementsFrame:ClearFullSelection()
    return todayMoved and "today's moved" or marked and "marked in both" or tab.SelectedAchievement ~= own and "the modern one moved" or "neither moved the other"
end

steps["achievements-earn"] = function(env)
    env.OpenToday()
    local achievements = OpenAchievements()
    local category, achievement = Window().Tab.SelectedCategory, nil
    for _, candidate in ipairs(achievements) do
        if not select(4, addon.GetAchievementInfo(candidate.Id)) and AchievementRow(candidate) then
            achievement = achievement or candidate
        end
    end
    assert(achievement, "no open achievement in view")
    addon.Windows.Today:SelectCategory(category)
    local count, rows = addon.GetAchievementNumbers, 0
    addon.GetAchievementNumbers = function(...) rows = rows + 1 return count(...) end
    local ok, problem = pcall(function()
        Frame():Hide()
        env.Earn(achievement)
        local alone = rows
        env.UndoEarn(achievement)
        modernWindow.Open()
        rows = 0
        env.Earn(achievement)
        local both = rows
        local row = AchievementRow(achievement)
        local shown = row and row.Date:GetText() ~= "" or row == nil and not tContains(ListedAchievements(), achievement)
        local same = CompareAchievements() or CompareLists()
        return ("%s, %s"):format(same or shown and "shown in both" or "not shown", alone > 0 and both == alone and "counted once" or ("%d rows, alone %d"):format(both, alone))
    end)
    addon.GetAchievementNumbers = count
    env.UndoEarn(achievement)
    if not ok then
        error(problem, 0)
    end
    return problem
end

-- The last one of a list longer than the window, with the list of another tab drawn in between
steps["tab-remembers-far-down"] = function()
    local listed, longest = StartOver(), nil
    for _, category in ipairs(listed) do
        if category.ShowCollapseIcon and not category.IsSummary and #(category.Children or {}) > (longest and #longest.Children or 0) then
            longest = category
        end
    end
    assert(longest, "no category folds open with the filters in use")
    Window().CategoriesFrame.ScrollBox:ScrollToElementData(longest)
    Row(longest):Click()
    listed = Listed(Window().CategoriesFrame)
    local last = listed[#listed]
    local wasInView = Row(last)
    Window():SelectCategory(last)
    ButtonOf("Events"):Click()
    ButtonOf("Expansions"):Click()
    return ("%s, %s"):format(wasInView and "in view" or "out of view", Window().Tab.SelectedCategory == last and Row(last) and "in view" or "out of view")
end

steps["tab-remembers"] = function()
    local achievements = OpenAchievements()
    local category, last = Window().Tab.SelectedCategory, achievements[#achievements]
    Window():SelectAchievementWithCategory(last, category)
    local other
    for _, button in ipairs(Buttons()) do
        other = other or button.Name ~= "Expansions" and button
    end
    assert(other, "no other tab"):Click()
    local left = Window().Tab.Name ~= "Expansions" and not AchievementRow(last)
    ButtonOf("Expansions"):Click()
    local tab, row = Window().Tab, AchievementRow(last)
    return ("%s, %s"):format(left and tab.SelectedCategory == category and tab.SelectedAchievement == last and "same category and achievement" or "something else",
        row and row.Selected:IsShown() and Row(category) and "in view" or "out of view")
end

-- [[ Switching ]] --

-- One category in today's window and another in the modern one, with an achievement of its own selected in each; returns
-- the categories and the achievements, today's first
local function OpenBothApart(env)
    env.OpenToday()
    local achievements = OpenAchievements()
    local today, category = addon.Windows.Today, Window().Tab.SelectedCategory
    today:SelectAchievementWithCategory(achievements[2], category)
    local other
    for _, candidate in ipairs(Listed(Window().CategoriesFrame)) do
        if candidate ~= category and not other and not candidate.IsSummary then
            Window():SelectCategory(candidate)
            other = ListedAchievements()[1] and candidate
        end
    end
    assert(other, "no second category with achievements")
    local own = ListedAchievements()[1]
    AchievementRow(own):Click()
    return category, achievements[2], other, own
end

local function Shows(window, category, achievement)
    return window.Tab ~= nil and window.Tab.SelectedCategory == category and window.Tab.SelectedAchievement == achievement
end

local function AreBothOpen()
    return Frame():IsShown() and AchievementFrame:IsShown()
end

steps["switch-to-modern"] = function(env)
    local category, achievement = OpenBothApart(env)
    env.GetHeaderButton():Click()
    return ("%s, %s"):format(Shows(Window(), category, achievement) and Shows(addon.Windows.Today, category, achievement) and AchievementRow(achievement)
        and "same category and achievement" or "something else", AreBothOpen() and "both open" or "one closed")
end

steps["switch-to-todays"] = function(env)
    local _, _, category, achievement = OpenBothApart(env)
    Frame().SwitchButton:Click()
    return ("%s, %s"):format(Shows(addon.Windows.Today, category, achievement) and Shows(Window(), category, achievement) and "same category and achievement" or "something else",
        AreBothOpen() and "both open" or "one closed")
end

steps["switch-without-achievement"] = function(env)
    local category = OpenBothApart(env)
    local today = addon.Windows.Today
    today.AchievementsFrame:ClearFullSelection()
    env.GetHeaderButton():Click()
    local toModern = Shows(Window(), category, nil)
    today:SelectAchievementWithCategory(ListedAchievements()[1], category)
    Frame().SwitchButton:Click()
    return ("%s, %s"):format(toModern and "none selected" or "one selected", Shows(today, category, nil) and "none selected" or "one selected")
end

-- A category of Events that is no Summary, selected in the window
local function SelectOnEvents(window)
    for _, category in ipairs(addon.Tabs.Events.Categories) do
        if not category.IsSummary and #(category.Children or {}) > 0 then
            return window:SelectCategory(category)
        end
    end
end

steps["switch-from-other-tab"] = function(env)
    OpenBothApart(env)
    local category = SelectOnEvents(addon.Windows.Today)
    Frame():Hide()
    env.GetHeaderButton():Click()
    local got = Frame():IsShown() and Window().Tab.Name == "Events" and Shows(Window(), category, nil)
    env.OpenToday()
    return got and "same tab and category" or "somewhere else"
end

steps["switch-to-other-tab"] = function(env)
    OpenBothApart(env)
    local category = SelectOnEvents(Window())
    Frame().SwitchButton:Click()
    local got = addon.Windows.Today.Tab.Name == "Events" and Shows(addon.Windows.Today, category, nil)
    env.OpenToday()
    return got and "same tab and category" or "somewhere else"
end

steps["switch-from-blizzards-tab"] = function(env)
    local _, _, category, achievement = OpenBothApart(env)
    env.OpenBlizzardsTab()
    env.GetHeaderButton():Click()
    local got = Shows(Window(), category, achievement)
    env.OpenToday()
    return got and "where it last was" or "somewhere else"
end

steps["switch-from-summary"] = function(env)
    local category, achievement, _, ownAchievement = OpenBothApart(env)
    local today, tab, summary = addon.Windows.Today, addon.Windows.Today.Tab, nil
    for _, candidate in ipairs(addon.Tabs.Expansions.Categories) do
        summary = summary or candidate.IsSummary and candidate
    end
    assert(summary, "the tab has no Summary")
    tab.SelectedCategory = summary -- as a click there does
    env.GetHeaderButton():Click()
    local got = Window().Tab.SelectedCategory == summary and Window().SummaryFrame:IsShown() and Window().Tab.SelectedAchievement == ownAchievement
    today:SelectAchievementWithCategory(achievement, category)
    Window().Tab.SelectedAchievement = achievement
    Frame().SwitchButton:Click()
    local back = today.Tab.SelectedCategory == summary and today.SummaryFrame:IsShown()
    today:SelectAchievementWithCategory(achievement, category)
    return ("%s, %s"):format(got and "the start page" or "somewhere else", back and "back to the Summary" or "not back")
end

steps["switch-hidden-achievement"] = function(env)
    local category, achievement = OpenBothApart(env)
    achievement.IsExcluded = true -- not told to the windows, so today's still shows it
    env.GetHeaderButton():Click()
    local got = Shows(Window(), category, achievement) and AchievementRow(achievement)
    achievement.IsExcluded = nil
    addon.Counts.AllChanged()
    addon.Changes.Fire("Lists")
    env.World.RunTimers()
    return got and "shown in the modern one" or "not shown"
end

steps["switch-series-step"] = function(env)
    local category, achievement = OpenBothApart(env)
    local filters, highest = addon.Filters, addon.Filters.GetHighestAchievementWhenCollapseSeries
    local other = ListedAchievements()[1]
    filters.GetHighestAchievementWhenCollapseSeries = function() return other end
    local ok, problem = pcall(function() env.GetHeaderButton():Click() end)
    filters.GetHighestAchievementWhenCollapseSeries = highest
    if not ok then
        error(problem, 0)
    end
    return Shows(Window(), category, achievement) and "the same step" or "another one"
end

steps["switch-from-nothing"] = function(env)
    env.OpenToday("Events") -- a tab that is not the first, so a window that always went there would show
    local today = addon.Windows.Today
    today:SelectCategory(Listed(today.CategoriesFrame)[2])
    local category = today.Tab.SelectedCategory
    KrowiAF_ToggleAchievementFrame(addonName, "Expansions", nil, true)
    modernWindow.Open("Events")
    Window().Tab.SelectedCategory = nil
    Frame().SwitchButton:Click()
    return ("%s, %s"):format(today.Tab.Name == "Events" and "same tab" or "another tab", category ~= nil and today.Tab.SelectedCategory == category and "where it last was" or "somewhere else")
end

-- The data not loaded yet, or the filters hiding all of a tab without a Summary
steps["switch-from-todays-nothing"] = function(env)
    modernWindow.Open("Expansions")
    env.OpenToday("Events")
    addon.Windows.Today.Tab.SelectedCategory = nil
    env.GetHeaderButton():Click()
    return Window().Tab.Name == "Events" and "same tab" or "another tab"
end

-- [[ The filter button ]] --

-- What a menu is made with: keeps every entry with what it stands under, its text and what it does
local function Record(button)
    local entries = {}
    local function Element(path)
        local element = {}
        local function Add(kind)
            return function(_, text, isSelected, setSelected)
                local entry = {Kind = kind, Path = path .. "/" .. tostring(text), IsSelected = setSelected and isSelected, Pick = setSelected or isSelected}
                tinsert(entries, entry)
                return Element(entry.Path)
            end
        end
        element.CreateCheckbox, element.CreateRadio, element.CreateButton = Add("checkbox"), Add("radio"), Add("button")
        element.CreateTitle, element.CreateDivider = Add("title"), Add("divider")
        return setmetatable(element, {__index = function() return function() end end}) -- how it scrolls and what a pick does to it
    end
    button:CreateMenu(Element(""))
    return entries
end

local function Pick(button, path)
    for _, entry in ipairs(Record(button)) do
        if entry.Path:gsub(" %(%*%)", "") == path then
            entry.Pick()
            return
        end
    end
    error("no entry " .. path, 0)
end

steps["filter-built-at-click"] = function()
    modernWindow.Open()
    return Frame().FilterButton.BuiltEarly and "built with the window" or "nothing before"
end

steps["filter-opens"] = function()
    modernWindow.Open()
    local button = Frame().FilterButton
    button:OpenMenu()
    local isOpen = button:IsMenuOpen()
    button:CloseMenu()
    return (isOpen and "open" or "not open") .. ", " .. (button:IsMenuOpen() and "still open" or "closed")
end

steps["filter-menu-same"] = function(env)
    env.OpenToday()
    modernWindow.Open()
    local todays, own = Record(env.GetTodaysFilterButton()), Record(Frame().FilterButton)
    for i, entry in ipairs(todays) do
        local other = own[i]
        if not other or other.Kind ~= entry.Kind or other.Path ~= entry.Path then
            return ("%s in place of %s"):format(other and other.Path or "nothing", entry.Path)
        elseif entry.IsSelected and (entry.IsSelected() and true or false) ~= (other.IsSelected() and true or false) then
            return entry.Path .. " is not the same"
        end
    end
    tinsert(env.Observations, ("filter-menu-same: %d entries"):format(#own))
    return #own ~= #todays and ("%d entries, today's %d"):format(#own, #todays) or #own > 100 and "every entry the same" or #own .. " entries"
end

steps["filter-pick-reaches-both"] = function(env)
    env.OpenToday()
    OpenAchievements()
    ExpandInBoth(Window().Tab.SelectedCategory)
    SelectInBoth(Window().Tab.SelectedCategory)
    -- what the modern window lists; the comparison says today's lists the same
    local function State()
        local state = {}
        for _, category in ipairs(Listed(Window().CategoriesFrame)) do
            tinsert(state, ("%s %s/%s"):format(category.Name, tostring(category.NumOfCompAch), tostring(category.NumOfAch)))
        end
        for _, achievement in ipairs((ListedAchievements())) do
            tinsert(state, achievement.Id)
        end
        return table.concat(state, " ")
    end
    local tab, sortBy = "/" .. addon.Tabs.Expansions.Text, "/" .. addon.L["Sort By"]
    local buttons = {(assert(Frame().FilterButton, "no filter button")), (assert(env.GetTodaysFilterButton(), "no filter button in today's window"))}
    local problem
    -- there with the one button and back with the other, both ways round
    local function Try(path, back)
        for i, button in ipairs(buttons) do
            local before = State()
            Pick(button, path)
            env.World.RunTimers()
            local changed = State() ~= before
            local apart = CompareLists() or CompareAchievements()
            Pick(buttons[3 - i], back or path)
            env.World.RunTimers()
            problem = problem or not changed and path .. " changes nothing" or apart and path .. ": " .. apart
                or State() ~= before and path .. " not undone" or CompareLists() or CompareAchievements()
        end
    end
    Try("/" .. addon.L["Completed"])
    Try(tab .. "/" .. addon.L["Not Completed"])
    Try(tab .. "/" .. addon.L["Past Obtainable"])
    Try(tab .. sortBy .. "/" .. addon.L["Name"], tab .. sortBy .. "/" .. addon.L["Default"])
    Try(tab .. sortBy .. "/" .. addon.L["Reverse Sort"])
    Try("/" .. addon.L["Earned By"] .. "/" .. addon.Filters.CharacterOnly, "/" .. addon.L["Earned By"] .. "/" .. addon.Filters.Account)
    if not addon.Settings.GetObject("filters").MergeSmallCategories then
        error("small categories are not merged", 0)
    end
    local function FindMerged(categories)
        for _, category in ipairs(categories) do
            local found = not category.IsSummary and (category.MergedCategories and #category.MergedCategories > 0 and category or FindMerged(category.Children or {}))
            if found then
                return found
            end
        end
    end
    ExpandInBoth((assert(FindMerged(addon.Tabs.Expansions.Categories), "no category has small ones merged into it")))
    SelectInBoth(Window().Tab.SelectedCategory)
    Try("/" .. addon.L["Merge Small Categories"])
    return problem or "every pick in both"
end

-- [[ The search ]] --

local function Box()
    return Window().SearchBox
end

-- The game can tell of the new text a frame later, so it is told here
local function Type(text)
    Box():SetText(text)
    Box():GetScript("OnTextChanged")(Box())
    return (ListedAchievements())
end

local function IsSameList(a, b)
    if #a ~= #b then
        return false
    end
    for i, achievement in ipairs(a) do
        if achievement ~= b[i] then
            return false
        end
    end
    return true
end

-- An achievement of another tab than Expansions with a name no other has
local function FindElsewhere()
    for _, achievement in ipairs(addon.Gui.AchievementSearch.GetResults("#1")) do
        local category = achievement.Category
        local tabName = category and category:IsOnTab() and category:GetTree()[1].TabName
        if tabName and tabName ~= "Expansions" and #addon.Gui.AchievementSearch.GetResults("#" .. achievement.Id) == 1 then
            return achievement, tabName
        end
    end
    error("no achievement on another tab", 0)
end

steps["search-same"] = function(env)
    env.OpenToday()
    OpenAchievements()
    local today, search = addon.Windows.Today, addon.Settings.GetObject("search")
    local category, count = today.Tab.SelectedCategory, #Listed(today.AchievementsFrame)
    local sample, criteria
    for _, id in ipairs(addon.Data.AchievementIds) do
        sample = sample or id > 999 and addon.Data.Achievements[id] -- an id is found from three characters on
        local text = not criteria and addon.GetAchievementNumCriteria(id) > 0 and addon.GetAchievementCriteriaInfo(id, 1)
        criteria = criteria or text and #text > 3 and text:sub(1, 4) or nil
    end
    local _, name, _, _, _, _, _, description = GetAchievementInfo(sample.Id)
    local texts = {name, name:sub(1, 4), description:sub(1, 6), "title", tostring(sample.Id), "#" .. sample.Id, "#1", "@" .. assert(criteria, "no criteria"), "@no criteria is this"}
    local problem, searches, found = nil, 0, 0
    local function TryAll()
        for _, text in ipairs(texts) do
            Type("")
            local shown, results = Type(text), addon.Gui.AchievementSearch.GetResults(text)
            searches, found = searches + 1, found + (#results > 0 and 1 or 0)
            problem = problem or not IsSameList(shown, results) and ("%s: %d shown, %d found"):format(text, #shown, #results)
        end
    end
    TryAll()
    for _, option in ipairs{"SearchIds", "SearchNames", "SearchDescriptions", "SearchRewards", "SearchCriteria"} do
        local value = search[option]
        search[option] = not value
        local ok, err = pcall(TryAll)
        search[option] = value
        if not ok then
            error(err, 0)
        end
    end
    Type("")
    tinsert(env.Observations, ("search-same: %d searches, %d with results"):format(searches, found))
    local isTodaysSame = today.Tab.SelectedCategory == category and #Listed(today.AchievementsFrame) == count
    return ("%s, %s"):format(problem or found > 20 and "every search the same" or found .. " found something", isTodaysSame and "today's as it was" or "today's moved")
end

steps["search-short"] = function()
    local before = OpenAchievements()
    local list = AchievementList()
    list.ScrollBox:SetScrollPercentage(0.5, ScrollBoxConstants.NoScrollInterpolation)
    local percentage = list.ScrollBox:GetScrollPercentage()
    local results = Type("#1")
    Type("#12") -- a second text loses nothing of the place before the first
    local isFound = not IsSameList(results, before) and #results > 0 and list.ScrollBox:GetScrollPercentage() == 0
    local after = Type("1") -- fewer than the option asks
    return ("%s, %s"):format(isFound and "results" or "no results",
        IsSameList(after, before) and math.abs(list.ScrollBox:GetScrollPercentage() - percentage) < 0.02 and "back where it was" or "somewhere else")
end

steps["search-none"] = function()
    OpenAchievements()
    local results = Type("no achievement is called this")
    local text = AchievementList().Text
    local line = #results == 0 and text:IsShown() and text:GetText() == addon.L["No achievements found"] and "one line" or "no line"
    Type("")
    return line .. ", " .. (text:IsShown() and text:GetText() or "none")
end

-- The list shows no category while it shows results, so none looks selected on the left
steps["search-mark"] = function()
    local function Try(categoriesFrame, isSelected)
        local got = {}
        local function Look(text)
            if text then
                Type(text)
            end
            local isMarked = false
            categoriesFrame.ScrollBox:ForEachFrame(function(button)
                isMarked = isMarked or button.Selected:IsShown() and isSelected(button.Category)
            end)
            tinsert(got, isMarked and "marked" or "not marked")
        end
        Look()
        Look("#1")
        Look("")
        Type("#1")
        if categoriesFrame.Draw then
            categoriesFrame:Draw()
        else
            categoriesFrame:Update(nil, true)
        end
        Look()
        Type("")
        return ("%s, %s, %s, %s"):format(got[1], got[2], got[3], got[4] == "marked" and "marked when drawn anew" or "not when drawn anew")
    end
    OpenAchievements()
    local own = Try(Window().CategoriesFrame, function(category) return category == Window().Tab.SelectedCategory end)
    modernWindow.Open("Statistics")
    local games = Try(Window().GameCategoriesFrame, function(category) return category.Id == modernWindow.GameTab.SelectedId end)
    return ("%s; %s"):format(own, games == own and "the same" or games)
end

steps["search-click"] = function()
    OpenAchievements()
    local achievement, tabName = FindElsewhere()
    Box():SetFocus()
    Type("#" .. achievement.Id)
    assert(AchievementRow(achievement), "not in the results"):Click()
    local tab = Window().Tab
    return ("%s, %s"):format(tab.Name == tabName and tab.SelectedAchievement == achievement and AchievementRow(achievement) and AchievementRow(achievement).Selected:IsShown()
        and "selected on its tab" or "not selected", Box():GetText() == "" and not Box():HasFocus() and "box empty" or "box not empty")
end

steps["search-hidden-achievement"] = function()
    local achievements = OpenAchievements()
    local category, achievement = Window().Tab.SelectedCategory, achievements[1]
    local filters = addon.Tabs.Expansions.Filters
    local completed, notCompleted = filters.Completion.Completed, filters.Completion.NotCompleted
    filters.Completion.Completed, filters.Completion.NotCompleted = false, false
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    local ok, got = pcall(function()
        Type("#" .. achievement.Id)
        assert(AchievementRow(achievement), "not in the results"):Click()
        return Window().Tab.SelectedCategory == category and Window().Tab.SelectedAchievement == achievement and AchievementRow(achievement) and "listed and selected" or "not there"
    end)
    filters.Completion.Completed, filters.Completion.NotCompleted = completed, notCompleted
    addon.Counts.AllChanged()
    addon.Changes.Fire("Filters")
    if not ok then
        error(got, 0)
    end
    return got
end

-- With both completion filters off the category lists nothing
local function WithCompletion(env, isCompletedShown, isNotCompletedShown, act)
    local completion = addon.Tabs.Expansions.Filters.Completion
    local completed, notCompleted = completion.Completed, completion.NotCompleted
    local function Set(isCompleted, isNotCompleted)
        completion.Completed, completion.NotCompleted = isCompleted, isNotCompleted
        addon.Counts.AllChanged()
        addon.Changes.Fire("Filters")
        env.World.RunTimers() -- the redraw waits a moment
    end
    Set(isCompletedShown, isNotCompletedShown)
    local ok, got = pcall(act)
    Set(completed, notCompleted)
    if not ok then
        error(got, 0)
    end
    return got
end

local function WithNothingShown(env, act)
    return WithCompletion(env, false, false, act)
end

steps["search-keeps-hidden"] = function(env)
    env.OpenToday()
    local achievement = OpenAchievements()[1]
    return WithNothingShown(env, function()
        Type("#" .. achievement.Id)
        assert(AchievementRow(achievement), "not in the results"):Click()
        Type("#1")
        Type("")
        local got = Window().Tab.SelectedAchievement == achievement and AchievementRow(achievement) and "still selected" or "lost"
        Type("#1")
        Frame().SwitchButton:Click()
        return ("%s, %s"):format(got, addon.Windows.Today.Tab.SelectedAchievement == achievement and "selected in today's" or "lost in today's")
    end)
end

steps["search-changes"] = function(env)
    local inCategory = OpenAchievements()[1]
    local list, got = AchievementList(), {}
    local results = Type("#1")
    list.ScrollBox:SetScrollPercentage(0.5, ScrollBoxConstants.NoScrollInterpolation)
    addon.Changes.Fire("Order")
    tinsert(got, math.abs(list.ScrollBox:GetScrollPercentage() - 0.5) < 0.02 and "place kept" or "place lost")
    local excludeExcluded, achievement = addon.Settings.Get("searchBox.excludeExcluded"), results[1]
    addon.Settings.Set("searchBox.excludeExcluded", true)
    Type("#12")
    results = Type("#1")
    achievement.IsExcluded = true
    addon.Changes.Fire("Lists")
    tinsert(got, results[1] == achievement and not tContains((ListedAchievements()), achievement) and "excluded gone" or "excluded still there")
    achievement.IsExcluded = nil
    addon.Settings.Set("searchBox.excludeExcluded", excludeExcluded)
    addon.Changes.Fire("Lists")
    local only = addon.Settings.Get("searchBox.onlySearchFiltered")
    addon.Settings.Set("searchBox.onlySearchFiltered", true)
    local text = select(2, GetAchievementInfo(inCategory.Id)):sub(1, 4)
    local count = #Type(text)
    tinsert(got, WithNothingShown(env, function() -- which also takes the selected category away
        local listed = ListedAchievements()
        return #listed < count and IsSameList(listed, addon.Gui.AchievementSearch.GetResults(text)) and "results without the category" or ("old results: %d before, %d listed, %d found"):format(count, #listed, #addon.Gui.AchievementSearch.GetResults(text))
    end))
    addon.Settings.Set("searchBox.onlySearchFiltered", only)
    results = Type("#1")
    Frame():Hide()
    addon.Changes.Fire("Order")
    modernWindow.Open()
    tinsert(got, IsSameList((ListedAchievements()), results) and "results at reopening" or "none at reopening")
    Type("")
    return table.concat(got, ", ")
end

steps["search-no-category"] = function()
    OpenAchievements()
    local achievement
    for _, id in ipairs(addon.Data.AchievementIds) do
        local candidate = addon.Data.Achievements[id]
        achievement = achievement or not candidate.Category and not candidate.IsTracking and GetAchievementInfo(id) and candidate
    end
    Type("#" .. assert(achievement, "every achievement has a category").Id)
    local row = assert(AchievementRow(achievement), "not in the results")
    local ok = pcall(row.Click, row)
    local isStill = AchievementRow(achievement) == row
    Type("")
    return not ok and "error" or isStill and "nothing happens" or "the results are gone"
end

steps["search-ends"] = function()
    local before = OpenAchievements()
    local category = Window().Tab.SelectedCategory
    local ended = {}
    local function Try(name, act, isBefore)
        Window():SelectCategory(category)
        local results = Type("#1")
        act()
        local listed = ListedAchievements()
        if Box():GetText() == "" and not AchievementList().Query and not IsSameList(listed, results) and IsSameList(listed, before) == isBefore then
            tinsert(ended, name)
        end
    end
    Try("same category", function() Row(category):Click() end, true)
    Try("other category", function()
        local listed = Listed(Window().CategoriesFrame)
        for i, other in ipairs(listed) do
            if other == category then
                Window().CategoriesFrame.ScrollBox:ScrollToElementData(listed[i - 1])
                Row(listed[i - 1]):Click()
                return
            end
        end
    end, false)
    Try("tab", function() ButtonOf("Events"):Click() end, false)
    ButtonOf("Expansions"):Click()
    if addon.Settings.Get("searchBox.clearOnRightClick") then
        Try("right click", function() Box():GetScript("OnMouseDown")(Box(), "RightButton") end, true)
    end
    return table.concat(ended, ", ")
end

steps["search-switch"] = function(env)
    env.OpenToday()
    OpenAchievements()
    Type("#1")
    local todaysText = addon.Windows.Today.SearchBox and addon.Windows.Today.SearchBox:GetText() or ""
    Frame().SwitchButton:Click()
    return ("%s, %s"):format(Box():GetText() == "" and not AchievementList().Query and "ended" or "still there", todaysText == "" and "not in today's" or "in today's")
end

steps["search-escape"] = function(env)
    OpenAchievements()
    Box():SetFocus()
    Type("#1")
    local got = {}
    Box():GetScript("OnEscapePressed")(Box())
    tinsert(got, Box():GetText() == "" and Box():HasFocus() and not AchievementList().Query and "emptied" or "not emptied")
    Box():GetScript("OnEscapePressed")(Box())
    tinsert(got, not Box():HasFocus() and Frame():IsShown() and "let go" or "not let go")
    Box():SetFocus()
    Box():GetScript("OnEnterPressed")(Box())
    tinsert(got, not Box():HasFocus() and "Enter lets go" or "Enter does nothing")
    env.PressEscape()
    tinsert(got, State())
    return table.concat(got, ", ")
end

steps["row-shown-for-now"] = function()
    local achievement = OpenAchievements()[2]
    AchievementRow(achievement):Click()
    Type("#1")
    -- asked while the row is drawn: here, unlike in the game, the list draws it once more after it
    local rowIcons, isMarked = addon.Slots.RowIcons, false
    local set = rowIcons.Set
    rowIcons.Set = function(_, which) isMarked = isMarked or which == achievement and which.AlwaysVisible == true end
    Type("")
    rowIcons.Set = set
    return isMarked and "a mark after a search" or "no mark after a search"
end

steps["search-row"] = function()
    OpenAchievements()
    local results = Type("#1")
    local row = AchievementRow(results[1])
    local menu, opened = addon.Slots.AchievementMenu.Open, nil
    local modifiers, handled = addon.Gui.AchievementButton.ProcessModifiers, nil
    addon.Slots.AchievementMenu.Open = function(_, achievement) opened = achievement end
    addon.Gui.AchievementButton.ProcessModifiers = function(self) handled = self.Achievement return true end
    local ok, err = pcall(function()
        row:Click("RightButton")
        row:Click("LeftButton")
    end)
    addon.Slots.AchievementMenu.Open, addon.Gui.AchievementButton.ProcessModifiers = menu, modifiers
    if not ok then
        error(err, 0)
    end
    local isStill = AchievementList().Query == "#1"
    Type("")
    return ("%s, %s, %s"):format(opened == results[1] and "its menu" or "no menu", handled == results[1] and "handled" or "not handled", isStill and "still results" or "ended")
end

steps["search-reopened"] = function()
    OpenAchievements()
    local results = Type("#1")
    Frame():Hide()
    modernWindow.Open()
    local isStill = Box():GetText() == "#1" and IsSameList((ListedAchievements()), results)
    Type("")
    return isStill and "still there" or "gone"
end

steps["search-follows"] = function()
    OpenAchievements()
    local got = {}
    local search, filters = addon.Settings.GetObject("search"), addon.Tabs.Expansions.Filters
    local only, completed = addon.Settings.Get("searchBox.onlySearchFiltered"), filters.Completion.Completed
    local options = {"SearchIds", "SearchNames", "SearchDescriptions", "SearchRewards", "SearchCriteria"}
    local before = {}
    for _, option in ipairs(options) do
        before[option] = search[option]
    end
    local ok, err = pcall(function()
        addon.Settings.Set("searchBox.onlySearchFiltered", true)
        local text = select(2, GetAchievementInfo(6)):sub(1, 4)
        local count = #Type(text)
        filters.Completion.Completed = not completed
        addon.Changes.Fire("Filters")
        AchievementList():OnChanged()
        tinsert(got, count ~= #ListedAchievements() and IsSameList((ListedAchievements()), addon.Gui.AchievementSearch.GetResults(text)) and "the filter" or "not the filter")
        local results = AchievementList().Results
        Box():SetFocus()
        tinsert(got, AchievementList().Results == results and "left alone" or "searched again")
        Box():ClearFocus()
        for _, option in ipairs(options) do -- nothing left to search in
            search[option] = false
        end
        Box():SetFocus()
        tinsert(got, count > 0 and #ListedAchievements() == 0 and "the option" or "not the option")
        Box():ClearFocus()
    end)
    addon.Settings.Set("searchBox.onlySearchFiltered", only)
    filters.Completion.Completed = completed
    for option, value in next, before do
        search[option] = value
    end
    addon.Counts.AllChanged()
    Type("")
    addon.Changes.Fire("Filters")
    if not ok then
        error(err, 0)
    end
    return table.concat(got, ", ")
end

steps["search-stopped"] = function()
    local before = OpenAchievements()
    local search = addon.Gui.AchievementSearch
    local GetResults = search.GetResults
    search.GetResults = function() error("script ran too long", 0) end
    pcall(Type, "#1")
    search.GetResults = GetResults
    local ok, err = pcall(addon.Changes.Fire, "Order")
    local isAsBefore = ok and IsSameList((ListedAchievements()), before)
    Box():GetScript("OnTextChanged")(Box())
    local isFound = IsSameList((ListedAchievements()), GetResults("#1"))
    Type("")
    return ("%s, %s"):format(isAsBefore and "as it was" or err or "changed", isFound and "then found" or "then nothing")
end

steps["search-not-loaded"] = function()
    OpenAchievements()
    local areLoaded, tab = addon.LoadState.AreCategoriesLoaded, Window().Tab
    local GetCategories = rawget(tab, "GetCategories")
    addon.LoadState.AreCategoriesLoaded, tab.GetCategories = function() return false end, function() end
    local ok, got = pcall(function()
        return #Type("#1") == 0 and AchievementList().Text:IsShown() and AchievementList().Text:GetText() == addon.L["Categories not loaded"]:KAF_InjectAddonName() and "not loaded" or "found"
    end)
    addon.LoadState.AreCategoriesLoaded, tab.GetCategories = areLoaded, GetCategories
    addon.Changes.Fire("Loaded")
    local count = #ListedAchievements()
    Type("")
    if not ok then
        error(got, 0)
    end
    return ("%s, %s"):format(got, count > 0 and not AchievementList().Text:IsShown() and "then found" or "then nothing")
end

-- [[ Statistics ]] --

local function OpenStatistics()
    modernWindow.Open("Statistics")
    return Window().GameCategoriesFrame, modernWindow.GameTabs.Statistics
end

local function CategoryRow(categoriesFrame, id)
    for _, category in ipairs(Listed(categoriesFrame)) do
        if category.Id == id then
            categoriesFrame.ScrollBox:ScrollToElementData(category)
            return categoriesFrame.ScrollBox:FindFrame(category)
        end
    end
end

-- What a list of statistics holds, in one line: ids, and the names of the headers
local function Contents(scrollBox, getHeader)
    local contents = {}
    scrollBox:GetDataProvider():ForEach(function(element)
        tinsert(contents, tostring(getHeader(element) or element.Id or element.id))
    end)
    return table.concat(contents, " ")
end

-- What the game lists comes in over the frames (FillList.lua)
local function WaitForList(env, gameTab)
    for _ = 1, 3000 do
        if not gameTab.List:GetScript("OnUpdate") then
            return
        end
        env.Pause()
    end
    error("the list never gets whole")
end

local function StatisticsContents(gameTab)
    return Contents(gameTab.List.ScrollBox, function(element) return element.Name end)
end

-- Straight from the game: {Id, Parent, Below} of each category
local function ReadStatisticsCategories()
    local categories, byId = {}, {}
    for _, id in ipairs(GetStatisticsCategoryList()) do
        byId[id] = {Id = id, Parent = select(2, GetCategoryInfo(id)), Below = {}}
        tinsert(categories, byId[id])
    end
    for _, category in ipairs(categories) do
        if byId[category.Parent] then
            tinsert(byId[category.Parent].Below, category)
        end
    end
    return categories, byId
end

steps["statistics-lists"] = function(env)
    local categoriesFrame, gameTab = OpenStatistics()
    local categories, byId = ReadStatisticsCategories()
    local count, rows, slowest, known = 0, 0, 0, {}
    for _, category in ipairs(categories) do
        env.Pause()
        if byId[category.Parent] and not CategoryRow(categoriesFrame, category.Id) then
            CategoryRow(categoriesFrame, category.Parent):Click()
        end
        local button = assert(CategoryRow(categoriesFrame, category.Id), "category " .. category.Id .. " is not listed")
        if gameTab.SelectedId ~= category.Id then
            local start = debugprofilestop()
            button:Click()
            slowest = max(slowest, debugprofilestop() - start)
        end
        WaitForList(env, gameTab)
        local expected = {}
        local function Add(id)
            if not known[id] then
                env.Pause() -- finding them by their place takes the game up to half a second
                known[id] = {}
                for index = 1, (GetCategoryNumAchievements(id)) do
                    local _, isSkipped, statistic = GetStatistic(id, index)
                    if not isSkipped then
                        tinsert(known[id], tostring(statistic))
                    end
                end
            end
            tAppendAll(expected, known[id])
            count = count + #known[id]
        end
        Add(category.Id)
        for _, below in ipairs(category.Below) do
            tinsert(expected, (GetCategoryInfo(below.Id)))
            Add(below.Id)
        end
        if StatisticsContents(gameTab) ~= table.concat(expected, " ") then
            return "other statistics in category " .. category.Id
        end
        local wrong
        gameTab.List.ScrollBox:ForEachFrame(function(frame)
            if frame.Id then
                rows = rows + 1
                local value = GetStatistic(frame.Id)
                wrong = wrong or (canaccessvalue(value) and frame.Value:GetText() ~= (value or "--") or frame.Label:GetText() ~= select(2, GetAchievementInfo(frame.Id))) and frame.Id
            end
        end)
        if wrong then
            return "another value or name for " .. wrong
        end
    end
    tinsert(env.Observations, ("statistics-lists: %d categories, %d statistics, %d rows in view, slowest click %.1f ms"):format(#categories, count, rows, slowest))
    if slowest > 50 then
        return ("a click of %.0f ms"):format(slowest)
    end
    return count > 0 and "every category as the game has it" or "no statistics"
end

steps["statistics-blizzards"] = function(env)
    env.OpenBlizzardsTab("Statistics")
    local categoriesFrame, gameTab = OpenStatistics()
    local categories, byId = ReadStatisticsCategories()
    for _, category in ipairs(categories) do
        env.Pause()
        if byId[category.Parent] and not CategoryRow(categoriesFrame, category.Id) then
            CategoryRow(categoriesFrame, category.Parent):Click()
        end
        if gameTab.SelectedId ~= category.Id then
            CategoryRow(categoriesFrame, category.Id):Click()
        end
        WaitForList(env, gameTab)
        AchievementFrame_UpdateAndSelectCategory(category.Id)
        local own = GetCategoryInfo(category.Id) -- Blizzard's starts with the name of the category itself
        local blizzards = Contents(AchievementFrameStats.ScrollBox, function(element) return element.header and GetCategoryInfo(element.id) end)
        local contents = StatisticsContents(gameTab)
        if blizzards ~= (contents == "" and own or own .. " " .. contents) then
            return "another list for category " .. category.Id
        end
    end
    return "as in Blizzard's tab"
end

steps["statistics-values"] = function(env)
    OpenAchievements()
    local values = env.Statistics.Values
    values[90102], values[90103] = env.Statistics.Hidden, "12"
    local _, gameTab = OpenStatistics()
    CategoryRow(Window().GameCategoriesFrame, 902):Click()
    CategoryRow(Window().GameCategoriesFrame, 901):Click()
    local shown = {}
    gameTab.List.ScrollBox:ForEachFrame(function(frame)
        if frame.Id then
            shown[frame.Id] = frame.Value:GetText()
        end
    end)
    values[90102], values[90103] = nil, nil
    return ("nothing %s, hidden %s, %s"):format(shown[90101], shown[90102], shown[90103])
end

steps["statistics-folds"] = function()
    local categoriesFrame, gameTab = OpenStatistics()
    local categories = ReadStatisticsCategories()
    local parent
    for _, category in ipairs(categories) do
        parent = parent or #category.Below > 0 and category or nil
    end
    for _, category in ipairs(categories) do -- away from it first
        if category.Id ~= parent.Id and CategoryRow(categoriesFrame, category.Id) and category.Parent ~= parent.Id then
            CategoryRow(categoriesFrame, category.Id):Click()
            break
        end
    end
    CategoryRow(categoriesFrame, parent.Id):Click()
    local below = CategoryRow(categoriesFrame, parent.Below[1].Id)
    local opened = below and "opened" or "not opened"
    local x, hasArrow = below and select(4, below.Label:GetPoint(1)), below and below.Arrow:IsShown()
    local above = CategoryRow(categoriesFrame, parent.Id)
    opened = opened .. (above.Arrow:IsShown() and not hasArrow and x and x > select(4, above.Label:GetPoint(1)) and ", set in" or ", looks the same")
    CategoryRow(categoriesFrame, parent.Id):Click()
    local folded = CategoryRow(categoriesFrame, parent.Below[1].Id) and "still open" or "folded"
    local button = CategoryRow(categoriesFrame, parent.Id)
    return ("%s, %s, %s"):format(opened, folded, gameTab.SelectedId == parent.Id and button.Selected:IsShown() and "still selected" or "not selected")
end

steps["statistics-comes-back"] = function()
    OpenAchievements()
    local categoriesFrame, gameTab = OpenStatistics()
    local listed = Listed(categoriesFrame)
    CategoryRow(categoriesFrame, listed[#listed].Id):Click()
    local id, got = gameTab.SelectedId, {Frame().FilterButton:IsEnabled() and "filters on" or "filters off"}
    ButtonOf("Expansions"):Click()
    tinsert(got, Frame().FilterButton:IsEnabled() and Window().CategoriesFrame:IsShown() and "filters on" or "filters off")
    ButtonOf("Statistics"):Click()
    tinsert(got, gameTab.SelectedId == id and gameTab.List.ShownId == id and CategoryRow(categoriesFrame, id).Selected:IsShown() and "same category" or "another category")
    return table.concat(got, ", ")
end

steps["statistics-follow"] = function(env)
    OpenAchievements()
    local categoriesFrame, gameTab = OpenStatistics()
    CategoryRow(categoriesFrame, 902):Click()
    env.World.RunTimers()
    local statistics, got = env.Statistics, {}
    local function Fire()
        statistics.Asked = 0
        for _ = 1, 100 do
            env.Fire("CRITERIA_UPDATE")
        end
    end
    statistics.Values[90201] = "7"
    Fire()
    tinsert(got, statistics.Asked == 0 and "nothing yet" or "at once")
    env.World.RunTimers()
    tinsert(got, statistics.Asked > 0 and statistics.Asked <= 12 and "once" or statistics.Asked .. " times")
    local value
    gameTab.List.ScrollBox:ForEachFrame(function(frame) value = value or frame.Id == 90201 and frame.Value:GetText() end)
    tinsert(got, value == "7" and "new value" or "old value")
    Fire()
    local delay = env.World.Timers[#env.World.Timers].Delay
    env.World.RunTimers()
    tinsert(got, statistics.Asked > 0 and delay == 1 and "again" or "only the first time")
    for _ = 1, 3 do
        Fire()
        Type("#1")
        Type("")
    end
    Fire()
    local waits = 0
    for _, timer in ipairs(env.World.Timers) do
        waits = waits + (timer.Delay == 1 and 1 or 0)
    end
    tinsert(got, waits == 1 and "one wait after quick searches" or waits .. " waits after quick searches")
    env.World.RunTimers()
    Type("#1")
    statistics.Values[90201] = "8"
    Type("")
    value = nil
    gameTab.List.ScrollBox:ForEachFrame(function(frame) value = value or frame.Id == 90201 and frame.Value:GetText() end)
    tinsert(got, value == "8" and "right after a search" or "old after a search")
    ButtonOf("Expansions"):Click()
    Fire()
    env.World.RunTimers()
    tinsert(got, statistics.Asked == 0 and not gameTab.List:IsEventRegistered("CRITERIA_UPDATE") and "deaf on another tab" or "listens on another tab")
    ButtonOf("Statistics"):Click()
    env.Fire("CRITERIA_UPDATE") -- a wait that ends after it closed
    Frame():Hide()
    Fire()
    env.World.RunTimers()
    tinsert(got, statistics.Asked == 0 and not gameTab.List:IsEventRegistered("CRITERIA_UPDATE") and "deaf when closed" or "listens when closed")
    statistics.Values[90201] = nil
    return table.concat(got, ", ")
end

steps["statistics-search"] = function(env)
    OpenAchievements()
    local achievement, tabName = FindElsewhere()
    local _, gameTab = OpenStatistics()
    WaitForList(env, gameTab)
    local contents, got = StatisticsContents(gameTab), {}
    local results = Type("#1")
    tinsert(got, #results > 0 and AchievementList():IsVisible() and not gameTab.List:IsShown() and "results" or "no results")
    tinsert(got, Frame().FilterButton:IsEnabled() and "filters on" or "filters off")
    Type("")
    tinsert(got, gameTab.List:IsVisible() and not AchievementList():IsShown() and StatisticsContents(gameTab) == contents
        and not Frame().FilterButton:IsEnabled() and "statistics again" or "no statistics")
    Type("#1")
    local listed = Listed(Window().GameCategoriesFrame)
    CategoryRow(Window().GameCategoriesFrame, listed[#listed].Id):Click()
    tinsert(got, gameTab.List:IsVisible() and not AchievementList():IsShown() and "a category ends it" or "a category changes nothing")
    Type("#" .. achievement.Id)
    AchievementRow(achievement):Click()
    tinsert(got, modernWindow.GetOpenTabName() == tabName and Window().Tab.SelectedAchievement == achievement and AchievementList():IsVisible()
        and AchievementRow(achievement) and not gameTab.List:IsShown() and "goes to the hit" or "goes elsewhere")
    return table.concat(got, ", ")
end

steps["statistics-search-beneath"] = function(env)
    local achievement, got = OpenAchievements()[1], {}
    local before = ListedAchievements()
    local function SearchOnStatistics()
        OpenStatistics()
        Type("#1")
        Type("")
        ButtonOf("Expansions"):Click()
    end
    SearchOnStatistics()
    tinsert(got, IsSameList((ListedAchievements()), before) and "own list" or "another list")
    for _, listed in ipairs(before) do -- an earned one, in a category that keeps others when those are hidden
        achievement = select(4, GetAchievementInfo(listed.Id)) and listed or achievement
    end
    tinsert(got, WithCompletion(env, false, true, function()
        if tContains((ListedAchievements()), achievement) then
            return "not hidden"
        end
        Type("#" .. achievement.Id)
        AchievementRow(achievement):Click()
        SearchOnStatistics()
        return Window().Tab.SelectedAchievement == achievement and AchievementRow(achievement) and "still selected" or "lost"
    end))
    OpenStatistics()
    local excludeExcluded, results = addon.Settings.Get("searchBox.excludeExcluded"), Type("#1")
    addon.Settings.Set("searchBox.excludeExcluded", true)
    Frame():Hide()
    results[1].IsExcluded = true
    addon.Changes.Fire("Lists")
    modernWindow.Open()
    tinsert(got, AchievementList():IsVisible() and not tContains((ListedAchievements()), results[1]) and "new results" or "old results")
    results[1].IsExcluded = nil
    addon.Settings.Set("searchBox.excludeExcluded", excludeExcluded)
    addon.Changes.Fire("Lists")
    Type("")
    return table.concat(got, ", ")
end

steps["statistics-scroll"] = function()
    OpenAchievements()
    local categoriesFrame, gameTab = OpenStatistics()
    CategoryRow(categoriesFrame, 902):Click()
    local scrollBox = gameTab.List.ScrollBox
    scrollBox:ScrollToElementData(scrollBox:GetDataProvider():GetCollection()[3])
    Frame():Hide()
    modernWindow.Open()
    local kept = scrollBox:GetScrollIndex() == 3 and "kept" or "lost"
    CategoryRow(categoriesFrame, 901):Click()
    return kept .. ", another " .. (scrollBox:GetScrollIndex() == 1 and "from its top" or "halfway")
end

steps["statistics-first"] = function()
    StartOver()
    return WithTabOptions(function(Set)
        Set("tabs.order", "Statistics", 0)
        Frame():Hide()
        Window().Tab, modernWindow.GameTab = nil, nil
        local gameTab = modernWindow.GameTabs.Statistics
        gameTab.SelectedId, gameTab.ExpandedIds = -5, nil -- one the game no longer has
        modernWindow.Open()
        local first = modernWindow.GetOpenTabName() == "Statistics" and Window().GameCategoriesFrame:IsVisible() and "opens on it" or "opens elsewhere"
        local top = Listed(Window().GameCategoriesFrame)
        first = first .. (gameTab.SelectedId == top[1].Id and top[2].Level == 2 and ", first one folded open" or ", nothing folded open")
        if #Type("#1") == 0 then
            return first .. ", finds nothing"
        end
        Type("")
        ButtonOf("Events"):Click()
        return first .. ", then " .. modernWindow.GetOpenTabName()
    end)
end

local function SwitchAndBack(env, name)
    env.OpenToday()
    OpenAchievements()
    modernWindow.Open(name)
    Frame().SwitchButton:Click()
    local got = env.GetBlizzardsTab() == name and "to today's" or "elsewhere in today's"
    ButtonOf("Expansions"):Click()
    env.OpenBlizzardsTab(name)
    env.GetHeaderButton():Click()
    return ("%s, %s"):format(got, modernWindow.GetOpenTabName() == name and Window().GameCategoriesFrame:IsVisible() and "to the modern one" or "elsewhere")
end

steps["statistics-switch"] = function(env) return SwitchAndBack(env, "Statistics") end
steps["guild-switch"] = function(env) return SwitchAndBack(env, "Guild") end

-- [[ Guild ]] --

local function OpenGuild()
    modernWindow.Open("Guild")
    return Window().GameCategoriesFrame, modernWindow.GameTabs.Guild
end

local function GuildContents(gameTab)
    return Contents(gameTab.List.ScrollBox, function() end)
end

-- Runs func(category) with each category of the guild selected, until it says something
local function WithGuildCategories(env, categoriesFrame, gameTab, func)
    local ids, parents = GetGuildCategoryList(), {}
    for _, id in ipairs(ids) do
        parents[id] = select(2, GetCategoryInfo(id))
    end
    for _, id in ipairs(ids) do
        env.Pause()
        if parents[parents[id]] and not CategoryRow(categoriesFrame, id) then
            CategoryRow(categoriesFrame, parents[id]):Click()
        end
        local button = assert(CategoryRow(categoriesFrame, id), "category " .. id .. " is not listed")
        if gameTab.SelectedId ~= id then
            button:Click()
        end
        local got = func(id, parents)
        if got then
            return got .. " in category " .. id
        end
    end
end

local function WrongGuildRow(gameTab)
    local wrong
    gameTab.List.ScrollBox:ForEachFrame(function(frame)
        local _, name, points, isEarned, month, day, year, description, _, icon = GetAchievementInfo(frame.Id)
        local dateText = isEarned and not addon.Settings.Get("achievements.hideDateCompleted") and FormatShortDate(day, month, year) or ""
        local pointsText = points > 0 and tostring(addon.GetSeriesPoints(frame.Id)) or ""
        if frame.Label:GetText() ~= name or (frame.Date:GetText() or "") ~= dateText or tostring(frame.Points:GetText() or "") ~= pointsText
            or (frame.Description:GetText() or "") ~= description or frame.Icon:GetTexture() ~= icon then
            wrong = frame.Id
        end
    end)
    return wrong
end

steps["guild-lists"] = function(env)
    if not IsInGuild() then
        return nil, "not in a guild"
    end
    local categoriesFrame, gameTab = OpenGuild()
    local rows = 0
    local got = WithGuildCategories(env, categoriesFrame, gameTab, function(id, parents)
        local all, earned, missing = {}, {}, {}
        for index = 1, (GetCategoryNumAchievements(id)) do
            local achievement, _, _, isEarned = GetAchievementInfo(id, index)
            tinsert(all, achievement)
            tinsert(isEarned and earned or missing, achievement)
        end
        for filter, expected in next, {All = all, Earned = earned, Missing = missing} do
            gameTab.SetFilter(filter)
            WaitForList(env, gameTab)
            if GuildContents(gameTab) ~= table.concat(expected, " ") then
                gameTab.SetFilter("All")
                return "another list with " .. filter
            end
        end
        gameTab.SetFilter("All")
        WaitForList(env, gameTab)
        rows = rows + #all
        local count, numEarned = 0, 0
        for other in next, parents do
            if other == id or parents[other] == id then
                local otherCount, otherEarned = GetCategoryNumAchievements(other, true) -- with every step of a series, as Blizzard counts
                count, numEarned = count + otherCount, numEarned + otherEarned
            end
        end
        local text = CategoryRow(categoriesFrame, id).Count:GetText() or ""
        if text ~= (id == 15093 and "" or numEarned .. "/" .. count) then
            return "another count, " .. text .. ","
        end
        local wrong = WrongGuildRow(gameTab)
        return wrong and "another name, date, points, description or icon for " .. wrong
    end)
    tinsert(env.Observations, ("guild-lists: %d achievements"):format(rows))
    return got or rows > 0 and "every category as the game has it" or "no achievements"
end

steps["guild-blizzards"] = function(env)
    if not IsInGuild() then
        return nil, "not in a guild"
    end
    env.OpenBlizzardsTab("Guild")
    local categoriesFrame, gameTab = OpenGuild()
    local ranges = {
        All = AchievementFrame_GetCategoryNumAchievements_All,
        Earned = AchievementFrame_GetCategoryNumAchievements_Complete,
        Missing = AchievementFrame_GetCategoryNumAchievements_Incomplete
    }
    local got = WithGuildCategories(env, categoriesFrame, gameTab, function(id)
        AchievementFrame_UpdateAndSelectCategory(id)
        for filter, GetBlizzardsRange in next, ranges do
            gameTab.SetFilter(filter)
            WaitForList(env, gameTab)
            local count, _, offset = GetBlizzardsRange(id)
            local expected = {}
            for index = offset + 1, offset + count do
                tinsert(expected, (GetAchievementInfo(id, index)))
            end
            local contents = GuildContents(gameTab)
            -- the filter Blizzard's own list has is the player's: only that one is held against the list itself
            if contents ~= table.concat(expected, " ") or GetBlizzardsRange == ACHIEVEMENTUI_SELECTEDFILTER
                and Contents(AchievementFrameAchievements.ScrollBox, function() end) ~= contents then
                return "another list with " .. filter
            end
        end
        local count, numEarned = AchievementFrame_GetCategoryTotalNumAchievements(id, true)
        if id ~= 15093 and CategoryRow(categoriesFrame, id).Count:GetText() ~= numEarned .. "/" .. count then
            return "another count"
        end
    end)
    gameTab.SetFilter("All")
    return got or "as in Blizzard's tab"
end

local function OpenGuildAt(categoryId)
    OpenAchievements()
    local categoriesFrame, gameTab = OpenGuild()
    if gameTab.SelectedId ~= categoryId then
        CategoryRow(categoriesFrame, categoryId):Click()
    end
    return gameTab
end

local function GetGuildIds(categoryId, isEarnedWanted)
    local ids = {}
    for index = 1, (GetCategoryNumAchievements(categoryId)) do
        local id, _, _, isEarned = GetAchievementInfo(categoryId, index)
        if isEarned == isEarnedWanted then
            tinsert(ids, id)
        end
    end
    return table.concat(ids, " ")
end

steps["guild-empty"] = function()
    local gameTab, got = OpenGuildAt(952), {}
    gameTab.SetFilter("Earned")
    tinsert(got, gameTab.List.Text:IsShown() and gameTab.List.Text:GetText() == addon.L["This category has no achievements"] and "no achievements" or "another text")
    gameTab.SetFilter("All")
    OpenGuildAt(15093)
    tinsert(got, gameTab.List.Text:IsShown() and gameTab.List.Text:GetText() == GUILD_FEAT_OF_STRENGTH_DESCRIPTION and "Feats of Strength" or "another text")
    OpenGuildAt(951)
    tinsert(got, gameTab.List.Text:IsShown() and "still a text" or "none beside a list")
    return table.concat(got, ", ")
end

steps["guild-filter-button"] = function()
    local gameTab = OpenGuildAt(951)
    local own, addons, got = gameTab.FilterButton, Frame().FilterButton, {}
    own:OpenMenu()
    local radios = own._menu.Radios
    tinsert(got, #radios .. " radios")
    local first, last = GetGuildIds(951, true), GetGuildIds(951, false)
    tinsert(got, radios[1].IsSelected(radios[1].Data) and not radios[2].IsSelected(radios[2].Data) and "All" or "another one")
    local before = GuildContents(gameTab)
    gameTab.List.ScrollBox:ScrollToElementData(gameTab.List.ScrollBox:GetDataProvider():GetCollection()[10])
    radios[2].Select(radios[2].Data)
    tinsert(got, gameTab.List.ScrollBox:GetScrollIndex() == 1 and "from the top" or "halfway")
    local earned = GuildContents(gameTab)
    radios[3].Select(radios[3].Data)
    tinsert(got, earned == first and GuildContents(gameTab) == last and before == first .. " " .. last and radios[2].Text == ACHIEVEMENTFRAME_FILTER_COMPLETED
        and radios[3].Text == ACHIEVEMENTFRAME_FILTER_INCOMPLETE and "picks" or "picks another")
    radios[2].Select(radios[2].Data)
    ButtonOf("Expansions"):Click()
    tinsert(got, addons:IsVisible() and addons:IsEnabled() and not own:IsShown() and "addon's on Expansions" or "wrong button on Expansions")
    ButtonOf("Guild"):Click()
    Type("#1")
    tinsert(got, addons:IsVisible() and addons:IsEnabled() and not own:IsShown() and "addon's over results" or "wrong button over results")
    Type("")
    tinsert(got, own:IsVisible() and not addons:IsShown() and GuildContents(gameTab) == earned and "kept" or "lost")
    gameTab.SetFilter("All")
    return table.concat(got, ", ")
end

local function GuildRow(gameTab, id)
    for _, element in ipairs(gameTab.List.ScrollBox:GetDataProvider():GetCollection()) do
        if element.Id == id then
            gameTab.List.ScrollBox:ScrollToElementData(element)
            return gameTab.List.ScrollBox:FindFrame(element)
        end
    end
end

steps["guild-members"] = function(env)
    local gameTab, guild, id, got = OpenGuildAt(951), env.Guild, 95100001, {}
    local button = GuildRow(gameTab, id)
    button:OnEnter()
    tinsert(got, #guild.AskedFor == 1 and guild.AskedFor[1] == id and "asked once" or "asked " .. #guild.AskedFor .. " times")
    env.Fire("RECEIVED_ACHIEVEMENT_MEMBER_LIST", 95100003) -- another's
    guild.Names[id] = {"One", "Two", "Three"}
    env.Fire("RECEIVED_ACHIEVEMENT_MEMBER_LIST", id)
    local text = table.concat(guild.Tooltip, " ")
    tinsert(got, text:find("One|Two Three", 1, true) and "names" or "no names")
    guild.Names[id] = nil
    button:OnEnter()
    env.Fire("RECEIVED_ACHIEVEMENT_MEMBER_LIST", id) -- nobody
    env.Fire("RECEIVED_ACHIEVEMENT_MEMBER_LIST", id)
    tinsert(got, #guild.AskedFor == 2 and "not asked again" or "asked again")
    button:OnEnter()
    button:OnLeave()
    local isLetGo = not gameTab.List:IsEventRegistered("RECEIVED_ACHIEVEMENT_MEMBER_LIST") and #guild.Tooltip == 0
    button:OnEnter()
    ButtonOf("Expansions"):Click()
    tinsert(got, isLetGo and not gameTab.List:IsEventRegistered("RECEIVED_ACHIEVEMENT_MEMBER_LIST") and "let go" or "still listens")
    guild.AskedFor = {}
    return table.concat(got, ", ")
end

steps["guild-secrets"] = function(env)
    local gameTab, guild, hidden, got = OpenGuildAt(951), env.Guild, env.Statistics.Hidden, {}
    local lines, membersId, criteriaId = guild.Tooltip, 95100001, 95100002 -- scrolled to anew each time: the rows are used again
    guild.Names[membersId] = {"One", hidden}
    GuildRow(gameTab, membersId):OnEnter()
    tinsert(got, lines[#lines])
    guild.Criteria = {true, hidden}
    GuildRow(gameTab, criteriaId):OnEnter()
    tinsert(got, lines[#lines - 1])
    guild.Criteria = {hidden, hidden}
    GuildRow(gameTab, criteriaId):OnEnter()
    tinsert(got, lines[#lines - 1] == "Part 1" and "not done" or lines[#lines - 1])
    guild.Criteria = {true, "Someone"}
    guild.Names[membersId] = hidden
    guild.AskedFor = {}
    GuildRow(gameTab, membersId):OnEnter()
    tinsert(got, tContains(lines, GUILD_ACHIEVEMENT_EARNED_BY) and "names" or "no names")
    tinsert(got, #guild.AskedFor == 0 and "not asked" or "asked")
    guild.Names[membersId] = nil
    GuildRow(gameTab, membersId):OnLeave()
    return table.concat(got, ", ")
end

steps["guild-tooltip"] = function(env)
    local gameTab, guild, got = OpenGuildAt(951), env.Guild, {}
    local lines = guild.Tooltip
    GuildRow(gameTab, 95100004):OnEnter()
    tinsert(got, lines[1] == "Guild achievement 95100004" and lines[2] == "Description 95100004" and "name and description" or "another text")
    local text = table.concat(lines, " ")
    tinsert(got, text:find("Part 1", 1, true) and text:find("Part 2", 1, true) and not text:find("Someone", 1, true) and "criteria without names" or "no criteria")
    guild.AskedFor = {}
    GuildRow(gameTab, 95100027):OnEnter() -- not earned
    tinsert(got, #guild.AskedFor == 0 and "not asked while not earned" or "asked while not earned")
    -- the list is drawn anew under the mouse: the row may be another achievement's or gone
    local id = 95100001
    GuildRow(gameTab, id):OnEnter()
    guild.Earn(952)
    env.Fire("ACHIEVEMENT_EARNED", 95200001)
    guild.UndoEarn(952)
    local isClosed = #lines == 0
    guild.Names[id] = {"One"}
    env.Fire("RECEIVED_ACHIEVEMENT_MEMBER_LIST", id)
    tinsert(got, isClosed and #lines == 0 and "closes with a redraw" or "stays after a redraw")
    guild.Names[id], guild.AskedFor = nil, {}
    return table.concat(got, ", ")
end

steps["guild-fills"] = function(env)
    local gameTab, guild, got = OpenGuildAt(951), env.Guild, {}
    local whole = GuildContents(gameTab)
    guild.Earn(951) -- what was read before no longer counts
    env.WithSlowGame(function()
        gameTab.SetFilter("All")
        local before = GuildContents(gameTab)
        env.Pause()
        local after = GuildContents(gameTab)
        tinsert(got, #before > 0 and #before < #after and #after < #whole and whole:sub(1, #after) == after and "bit by bit" or "in one go")
        for _ = 1, 20 do -- until there are more than are in view
            if #gameTab.List.ScrollBox:GetDataProvider():GetCollection() < 14 then
                env.Pause()
            end
        end
        gameTab.List.ScrollBox:ScrollToElementData(gameTab.List.ScrollBox:GetDataProvider():GetCollection()[2])
        env.Pause()
        tinsert(got, gameTab.List:GetScript("OnUpdate") and gameTab.List.ScrollBox:GetScrollIndex() == 2 and "place kept" or "jumps")
        WaitForList(env, gameTab)
        tinsert(got, GuildContents(gameTab) == whole and "whole" or "not whole")
        gameTab.SetFilter("Earned")
        tinsert(got, GuildContents(gameTab) == GetGuildIds(951, true) and not gameTab.List:GetScript("OnUpdate") and "at once when known" or "read again")
        local earned = GuildContents(gameTab)
        env.Fire("ACHIEVEMENT_EARNED", guild.Earn(951))
        env.Pause()
        local isKept = GuildContents(gameTab) == earned
        local first = gameTab.List.ScrollBox:FindFrame(gameTab.List.ScrollBox:GetDataProvider():GetCollection()[1])
        first:OnEnter()
        local hasTooltip = #guild.Tooltip > 0
        WaitForList(env, gameTab)
        tinsert(got, hasTooltip and #guild.Tooltip == 0 and "tooltip closes" or "tooltip left behind")
        tinsert(got, isKept and GuildContents(gameTab) == GetGuildIds(951, true) and GuildContents(gameTab) ~= earned and "changes once whole" or "empties")
        gameTab.SetFilter("All")
        guild.Earn(951)
        gameTab.SetFilter("All")
        env.Pause()
        local count = #GuildContents(gameTab)
        Frame():Hide()
        modernWindow.Open()
        env.Pause()
        tinsert(got, #GuildContents(gameTab) > count and #GuildContents(gameTab) < #whole and "fills on when reopened" or "waits when reopened")
        OpenGuildAt(952) -- in the middle of it
        WaitForList(env, gameTab)
        tinsert(got, GuildContents(gameTab) == GetGuildIds(952, false) and "another category" or "mixed")
    end)
    for _ = 1, 3 do
        guild.UndoEarn(951)
    end
    gameTab.SetFilter("All")
    return table.concat(got, ", ")
end

steps["statistics-known"] = function(env)
    local categoriesFrame = OpenStatistics()
    CategoryRow(categoriesFrame, 902):Click()
    CategoryRow(categoriesFrame, 901):Click()
    env.Statistics.Found = 0
    CategoryRow(categoriesFrame, 902):Click()
    Frame():Hide()
    modernWindow.Open()
    return env.Statistics.Found < 30 and "not looked for again" or "looked for again"
end

steps["statistics-hidden-places"] = function(env)
    local categoriesFrame, gameTab = OpenStatistics()
    CategoryRow(categoriesFrame, 901):Click()
    local function EndsWithNewOne()
        CategoryRow(categoriesFrame, 902):Click()
        local isListed = StatisticsContents(gameTab):find("90231", 1, true)
        CategoryRow(categoriesFrame, 901):Click()
        return isListed and "listed" or "left out"
    end
    env.Statistics.Counts[902], env.Statistics.IsPlaceHidden = 31, true
    local hidden = EndsWithNewOne()
    env.Statistics.IsPlaceHidden = nil
    local shown = EndsWithNewOne()
    env.Statistics.Counts[902] = 30
    return hidden .. ", " .. shown
end

-- [[ Compare ]] --

local function CompareButton()
    return Frame().CompareButton
end

-- Someone the game knows, with the first achievements of the open list: one earned, one not, one hidden
local function NewOther(env, achievements)
    return {Guid = "Player-1-A", Name = "Someone", IsPlayer = true, IsHuman = true, CanInspect = true, Points = 12345,
        Earned = {[achievements[1].Id] = {3, 14, 20}, [achievements[3].Id] = env.Compare.Hidden},
        Statistics = {[90101] = "42", [90103] = env.Compare.Hidden}}
end

-- The window on Expansions, with the other as the target
local function MeetOther(env)
    local achievements = OpenAchievements()
    modernWindow.EndCompare()
    local other = NewOther(env, achievements)
    env.Compare.Units.target = other
    return other, achievements
end

local function OtherText(achievement)
    return AchievementRow(achievement).Other:GetText() or "nothing"
end

local function StatisticRow(id)
    local found
    modernWindow.GameTabs.Statistics.List.ScrollBox:ForEachFrame(function(frame) found = found or frame.Id == id and frame end)
    return found
end

steps["compare-first"] = function(env)
    MeetOther(env)
    local button, got, asked = CompareButton(), {}, #env.Compare.Asked
    env.WithSlowGame(function()
        button:GetScript("OnEnter")(button)
        tinsert(got, button:GetScript("OnUpdate") and "starts at the mouse" or "does not start at the mouse")
        env.Pause()
        button:Click()
        env.Pause()
        tinsert(got, button:GetScript("OnUpdate") and #env.Compare.Asked == asked and "not asked yet" or "asked too early")
        env.Compare.Units.target = {Guid = "Player-1-B", Name = "Another", IsPlayer = true, CanInspect = true}
        for _ = 1, 3000 do
            if button:GetScript("OnUpdate") then
                env.Pause()
            end
        end
    end)
    tinsert(got, "another target by then: " .. button.State:GetText())
    tinsert(got, #env.Compare.Asked == asked and "not asked" or "asked")
    button:Click()
    button:Click()
    tinsert(got, not button:GetScript("OnUpdate") and #env.Compare.Asked == asked + 1 and "asked at once from then on" or "not asked at once")
    modernWindow.EndCompare()
    return table.concat(got, ", ")
end

steps["compare-secrets"] = function(env)
    local other, achievements = MeetOther(env)
    local hidden, L, got = env.Compare.Hidden, addon.L, {}
    other.Earned[achievements[1].Id], other.Earned[achievements[2].Id], other.Earned[achievements[3].Id] = {hidden, 14, 20}, {3, hidden, 20}, {3, 14, hidden}
    other.Points, other.Name = hidden, hidden
    CompareButton():Click()
    env.Compare.Answer(other)
    local isEach = OtherText(achievements[1]) == "?" and OtherText(achievements[2]) == "?" and OtherText(achievements[3]) == "?"
    tinsert(got, isEach and "?" or "part of a date")
    tinsert(got, CompareButton().State:GetText() == L["Compare Points"]:K_ReplaceVars("?") and "?" or "the points")
    tinsert(got, CompareButton().Name:GetText() == "?" and "?" or "the name")
    modernWindow.EndCompare()
    local function Reason(field)
        local before = other[field]
        other[field] = hidden
        CompareButton():GetScript("OnEnter")(CompareButton())
        other[field] = before
        return env.Guild.Tooltip[2]
    end
    tinsert(got, Reason("CanInspect") == L["Compare Not Possible"] and "not possible" or "inspected")
    tinsert(got, Reason("IsPlayer") == L["Compare No Target"] and "no player" or "a player")
    tinsert(got, Reason("IsSelf") == L["Compare Start Desc"] and "not yourself" or "yourself")
    return table.concat(got, ", ")
end

steps["compare-whole"] = function(env)
    local other, achievements = MeetOther(env)
    CompareButton():Click()
    env.Compare.IsStopped = true
    local isStopped = not pcall(env.Compare.Answer, other)
    env.Compare.IsStopped = nil
    AchievementList():OnChanged()
    local got = isStopped and OtherText(achievements[1]) == "nothing" and "nothing when stopped" or "a part when stopped"
    local data = addon.Data.Achievements
    addon.Data.Achievements = {}
    env.Compare.Answer(other)
    addon.Data.Achievements = data
    AchievementList():OnChanged()
    local isWhole = OtherText(achievements[1]) == FormatShortDate(14, 3, 20)
    modernWindow.EndCompare()
    return ("%s, %s"):format(got, isWhole and "whole before the load" or "not whole before the load")
end

steps["compare-interface-hidden"] = function(env)
    local other, achievements = MeetOther(env)
    CompareButton():Click()
    env.Compare.Answer(other)
    UIParent:Hide()
    UIParent:Show()
    local isThere = OtherText(achievements[2]) == INCOMPLETE and CompareButton():IsEventRegistered("PLAYER_TARGET_CHANGED")
    modernWindow.EndCompare()
    return isThere and "still there" or "ended"
end

steps["compare-dates"] = function(env)
    local other, achievements = MeetOther(env)
    local got, compare = {}, env.Compare
    CompareButton():Click()
    tinsert(got, OtherText(achievements[1]) == "nothing" and CompareButton().State:GetText() == addon.L["Compare Waiting"] and CompareButton().Name:GetText() == "Someone" and "waiting" or "not waiting")
    compare.Answer(other, "Player-1-B")
    compare.Answer(other, compare.Hidden)
    tinsert(got, OtherText(achievements[1]) == "nothing" and "another's ignored" or "another's taken")
    compare.Answer(other)
    tinsert(got, OtherText(achievements[1]) == FormatShortDate(14, 3, 20) and "date" or OtherText(achievements[1]))
    tinsert(got, OtherText(achievements[2]))
    tinsert(got, OtherText(achievements[3]))
    tinsert(got, CompareButton().State:GetText())
    compare.Cleared()
    AchievementList():OnChanged()
    tinsert(got, OtherText(achievements[1]) == FormatShortDate(14, 3, 20) and "stays" or "gone")
    local row = AchievementRow(achievements[1])
    tinsert(got, select(5, row.Other:GetPoint()) <= select(5, row.Date:GetPoint()) - 12 and "under your own" or "over your own")
    modernWindow.EndCompare()
    return table.concat(got, ", ")
end

steps["row-marks-compare"] = function(env)
    local other, achievements = MeetOther(env)
    local achievement = achievements[1]
    addon.WatchAchievement(achievement)
    env.World.RunTimers()
    local got = {}
    local function Add()
        local date = AchievementRow(achievement).Other:GetText()
        tinsert(got, #Marks(AchievementRow(achievement)) > 0 and not date and "marks" or date and #Marks(AchievementRow(achievement)) == 0 and "the other's date instead" or "both or none")
    end
    Add()
    local closed = 0
    CompareButton():Click()
    local mark = Marks(AchievementRow(achievement))[1]
    mark._hovered, mark.OnLeaveCallback = true, function() closed = closed + 1 end
    env.Compare.Answer(other)
    mark._hovered = false
    Add()
    tinsert(got, closed == 1 and "what a mark showed is closed" or "what a mark showed stays")
    modernWindow.EndCompare()
    Add()
    addon.ClearWatchAchievement(achievement)
    env.World.RunTimers()
    return table.concat(got, ", ")
end

steps["compare-statistics"] = function(env)
    local other = MeetOther(env)
    env.Statistics.Values[90101] = "7"
    local categoriesFrame = OpenStatistics()
    CategoryRow(categoriesFrame, 902):Click()
    CategoryRow(categoriesFrame, 901):Click()
    local got = {StatisticRow(90101).Other:GetText() or "none"}
    local x = select(4, StatisticRow(90101).Value:GetPoint())
    modernWindow.StartCompare("target")
    env.Compare.Answer(other)
    CategoryRow(categoriesFrame, 902):Click()
    assert(StatisticRow(90201).Other:GetText() == "--", "a row drawn since shows another one's value")
    CategoryRow(categoriesFrame, 901):Click()
    for _, id in ipairs({90101, 90102, 90103}) do
        tinsert(got, StatisticRow(id).Other:GetText() or "nothing")
    end
    local comparedX = select(4, StatisticRow(90101).Value:GetPoint())
    tinsert(got, StatisticRow(90101).Value:GetText() == "7" and comparedX < x - StatisticRow(90101).Other:GetWidth() and StatisticRow(90101).Value:GetWidth() == StatisticRow(90101).Other:GetWidth() and "own beside it" or "one over the other")
    local row = StatisticRow(90101)
    row.Other._truncated = true
    row:OnEnter()
    row.Other._truncated = nil
    tinsert(got, table.concat(env.Guild.Tooltip, " ") == "Statistic 90101 7 42" and "cut ones in the tooltip" or "not in the tooltip")
    local gold = "28339|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t"
    local money = gold .. " 94|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:2:0|t"
    env.Statistics.Values[90101] = money
    row:Update()
    tinsert(got, row.Value:GetText() == gold and "money in gold" or row.Value:GetText())
    row:OnEnter()
    tinsert(got, env.Guild.Tooltip[2] == money and "whole in the tooltip" or "not whole in the tooltip")
    modernWindow.EndCompare()
    tinsert(got, row.Value:GetText() == money and "whole after it" or "short after it")
    other.Statistics[90101] = money
    modernWindow.StartCompare("target")
    env.Compare.Answer(other)
    tinsert(got, row.Value:GetText() == gold and row.Other:GetText() == gold and "both in gold again" or "not both in gold again")
    env.Statistics.Values[90101] = "7"
    row:Update()
    modernWindow.EndCompare()
    tinsert(got, select(4, StatisticRow(90101).Value:GetPoint()) == x and not StatisticRow(90101).Other:GetText() and "back at the end" or "not back")
    env.Statistics.Values[90101] = nil
    return table.concat(got, ", ")
end

steps["compare-button"] = function(env)
    local other = MeetOther(env)
    local button, units, L = CompareButton(), env.Compare.Units, addon.L
    local got, asked = {}, #env.Compare.Asked
    local function Try(name, target, line, isGreyed)
        units.target = target
        env.Fire("PLAYER_TARGET_CHANGED")
        local isRight = button.IsGreyed == isGreyed and button.Icon:IsDesaturated() == isGreyed
        button:GetScript("OnEnter")(button)
        if isGreyed then
            button:Click()
        end
        tinsert(got, isRight and env.Guild.Tooltip[2] == line and #env.Compare.Asked == asked and name or name .. " wrong")
    end
    Try("no target", nil, L["Compare No Target"], true)
    Try("a creature", {Guid = "Creature-1", Name = "A bear", CanInspect = false}, L["Compare No Target"], true)
    Try("yourself", {Guid = "Player-1-S", IsPlayer = true, CanInspect = true, IsSelf = true}, L["Compare No Target"], true)
    Try("out of reach", {Guid = "Player-1-A", IsPlayer = true}, L["Compare Not Possible"], true)
    Try("hidden", {Guid = env.Compare.Hidden, IsPlayer = true, CanInspect = true}, L["Compare Not Possible"], true)
    Try("a player", other, L["Compare Start Desc"], false)
    button:Click()
    asked = asked + 1
    Try("comparing", nil, L["Compare End Desc"], false)
    modernWindow.EndCompare()
    units.target = other -- no event tells of it
    button:GetScript("OnEnter")(button)
    tinsert(got, not button.IsGreyed and "within reach since" or "still greyed")
    Frame():Hide()
    units.target = nil
    modernWindow.Open()
    tinsert(got, button.IsGreyed and "right when opened" or "as it was when opened")
    return table.concat(got, ", ")
end

steps["compare-ends"] = function(env)
    local other, achievements = MeetOther(env)
    local got = {}
    local function Compare()
        env.Compare.Units.target = other
        CompareButton():Click()
        env.Compare.Answer(other)
        assert(OtherText(achievements[2]) == INCOMPLETE, "not compared")
    end
    Compare()
    env.Compare.Units.target = nil
    CompareButton():Click()
    tinsert(got, OtherText(achievements[2]) == "nothing" and not CompareButton().Name:GetText() and "click" or "a click does not end it")
    Compare()
    Frame():Hide()
    modernWindow.Open()
    tinsert(got, OtherText(achievements[2]) == "nothing" and not modernWindow.IsComparing() and "closing" or "closing does not end it")
    CompareButton():Click()
    CompareButton():Click()
    env.Compare.Answer(other)
    tinsert(got, OtherText(achievements[2]) == "nothing" and "answer after the end ignored" or "answer after the end taken")
    tinsert(got, env.Compare.Clears == 0 and "never cleared" or "cleared the game's")
    return table.concat(got, ", ")
end

steps["compare-late"] = function(env)
    local other = MeetOther(env)
    local got, timers = {}, env.World.Timers
    env.World.RunTimers()
    CompareButton():Click()
    tinsert(got, #timers == 1 and timers[1].Delay == 10 and CompareButton().State:GetText() == addon.L["Compare Waiting"] and "waiting" or "not waiting")
    env.World.RunTimers()
    tinsert(got, CompareButton().State:GetText())
    other.Points = 1
    env.Compare.Answer(other)
    tinsert(got, CompareButton().State:GetText())
    CompareButton():Click()
    CompareButton():Click()
    CompareButton():Click()
    CompareButton():Click()
    tremove(env.World.Timers) -- the newest one's own
    env.World.RunTimers()
    tinsert(got, CompareButton().State:GetText() == addon.L["Compare Waiting"] and "an old wait changes nothing" or "an old wait ends the new one")
    modernWindow.EndCompare()
    return table.concat(got, ", ")
end

steps["compare-stays"] = function(env)
    local other, achievements = MeetOther(env)
    local got = {}
    CompareButton():Click()
    env.Compare.Answer(other)
    env.Compare.Units.target = {Guid = "Player-1-B", Name = "Another", IsPlayer = true, CanInspect = true}
    env.Fire("PLAYER_TARGET_CHANGED")
    tinsert(got, CompareButton().Name:GetText() == "Someone" and OtherText(achievements[2]) == INCOMPLETE and "another target" or "gone with another target")
    ButtonOf("Events"):Click()
    local row
    AchievementList().ScrollBox:ForEachFrame(function(frame) row = row or frame.Achievement and frame end)
    tinsert(got, assert(row, "no row on Events").Other:GetText() == INCOMPLETE and "another tab" or "not on another tab")
    local gameTab, hasOther = OpenGuildAt(951), false
    gameTab.List.ScrollBox:ForEachFrame(function(frame) hasOther = hasOther or frame.Other ~= nil end)
    tinsert(got, not hasOther and modernWindow.IsComparing() and "not on Guild" or "wrong on Guild")
    local results = Type("#" .. achievements[2].Id)
    tinsert(got, results[1] and OtherText(results[1]) ~= "nothing" and "in results over Guild" or "not in results")
    Type("")
    ButtonOf("Expansions"):Click()
    tinsert(got, OtherText(achievements[2]) == INCOMPLETE and "back" or "gone")
    modernWindow.EndCompare()
    return table.concat(got, ", ")
end

-- The addon's entry in the menu on the unit; nil without one
local function PlayerMenuEntry(env, unit, tag)
    local entries = env.Menus.Open(tag or "MENU_UNIT_PLAYER", {unit = unit})
    assert(#entries == 0 or #entries == 1 and entries[1].Text == addon.L["Compare in the Modern Window"], "other entries")
    return entries[1]
end

steps["player-menu-first"] = function(env)
    assert(not Frame(), "it was opened before")
    env.Compare.Units.target = {Guid = "Player-1-A", Name = "Someone", IsPlayer = true, IsHuman = true, CanInspect = true}
    local GetShownTabs = modernWindow.GetShownTabs
    modernWindow.GetShownTabs = function() return {"Guild", "Expansions"} end
    local isClicked, err = pcall(PlayerMenuEntry(env, "target").Click)
    modernWindow.GetShownTabs = GetShownTabs
    assert(isClicked, err)
    for _ = 1, 3000 do
        if CompareButton():GetScript("OnUpdate") then
            env.Pause()
        end
    end
    local isAsked = #env.Compare.Asked == 1
    env.Compare.Units.target = nil
    return ("opened on %s, %s"):format(Frame():IsShown() and modernWindow.GetOpenTabName() or "nothing", isAsked and "asked" or "not asked")
end

steps["player-menu"] = function(env)
    local other = MeetOther(env)
    local hidden, got, isInAll = env.Compare.Hidden, {}, true
    for _, tag in ipairs({"PLAYER", "PARTY", "RAID_PLAYER", "ENEMY_PLAYER"}) do
        local entry = PlayerMenuEntry(env, "target", "MENU_UNIT_" .. tag)
        isInAll = isInAll and entry and entry.IsEnabled
    end
    local count = 0
    for _ in next, env.Menus.Added do
        count = count + 1
    end
    tinsert(got, isInAll and count == 4 and "only in Blizzard's four" or "in others")
    local function With(field, value)
        local before = other[field]
        other[field] = value
        local entry = PlayerMenuEntry(env, "target")
        other[field] = before
        return entry
    end
    local unable, unknown = With("CanInspect", false), With("CanInspect", hidden)
    tinsert(got, unable and not unable.IsEnabled and unknown and not unknown.IsEnabled and "greyed when not inspectable" or "not greyed")
    local shown = {}
    for name, entry in next, {yourself = With("IsSelf", true), ["no player"] = With("IsHuman", false), enemy = With("IsEnemy", true),
        ["secret player"] = With("IsHuman", hidden), ["secret enemy"] = With("IsEnemy", hidden), ["no unit"] = PlayerMenuEntry(env, nil),
        ["secret unit"] = PlayerMenuEntry(env, hidden)} do
        tinsert(shown, entry and name)
    end
    tinsert(got, #shown == 0 and "not for yourself, no player, an enemy, no unit or a secret" or "for " .. table.concat(shown, " and "))
    return table.concat(got, ", ")
end

steps["player-menu-opens"] = function(env)
    local other, achievements = MeetOther(env)
    local got, asked = {}, env.Compare.Asked
    local function ClickFrom(tabName)
        modernWindow.Open(tabName)
        Frame():Hide()
        local count = #asked
        PlayerMenuEntry(env, "target").Click()
        return Frame():IsShown() and #asked == count + 1 and modernWindow.GetOpenTabName()
    end
    tinsert(got, ClickFrom("Statistics") == "Statistics" and ClickFrom("Events") == "Events" and "on the last tab" or "on another tab")
    tinsert(got, ClickFrom("Guild") == "Expansions" and "Expansions for Guild" or "another for Guild")
    env.Compare.Answer(other)
    local second = NewOther(env, achievements)
    second.Guid, second.Name = "Player-1-B", "Another"
    env.Compare.Units.focus = second
    modernWindow.Open("Events")
    PlayerMenuEntry(env, "focus").Click()
    local isOver = asked[#asked] == second.Guid and CompareButton().Name:GetText() == "Another"
    tinsert(got, isOver and modernWindow.GetOpenTabName() == "Events" and "over to the next on the same tab" or "not over")
    Frame():Hide()
    local entry, count = PlayerMenuEntry(env, "target"), #asked
    other.CanInspect = false
    entry.Click()
    tinsert(got, not Frame():IsShown() and #asked == count and "nothing when out of reach" or "opens all the same")
    other.CanInspect = true
    entry = PlayerMenuEntry(env, "target")
    env.Compare.Units.target = second
    entry.Click()
    tinsert(got, not Frame():IsShown() and #asked == count and "nothing with another target" or "compares with another target")
    modernWindow.Open("Expansions")
    return table.concat(got, ", ")
end

steps["compare-goes-over"] = function(env)
    local other, achievements = MeetOther(env)
    local second = NewOther(env, achievements)
    second.Guid, second.Name, second.Earned = "Player-1-B", "Another", {}
    env.Compare.Units.focus = second
    local got, asked = {}, #env.Compare.Asked
    CompareButton():Click()
    env.Compare.Answer(other)
    modernWindow.StartCompare("focus")
    tinsert(got, env.Compare.Asked[asked + 1] == other.Guid and env.Compare.Asked[asked + 2] == second.Guid and "asked for both" or "not asked for both")
    tinsert(got, OtherText(achievements[1]) == "nothing" and CompareButton().Name:GetText() == "Another" and "empty until the new answer" or "the first's still shown")
    env.Compare.Answer(other)
    local isIgnored = OtherText(achievements[1]) == "nothing"
    env.Compare.Answer(second)
    tinsert(got, isIgnored and OtherText(achievements[1]) == INCOMPLETE and "the first's ignored" or "the first's taken")
    modernWindow.EndCompare()
    env.Compare.Units.focus = nil
    return table.concat(got, ", ")
end

steps["compare-game"] = function(env)
    if not UnitIsPlayer("target") or UnitIsUnit("target", "player") or not CanInspect("target") then
        return nil, "no other player as the target"
    end
    OpenAchievements()
    modernWindow.EndCompare()
    local ids = {}
    for _, categoryId in ipairs(GetStatisticsCategoryList()) do
        for index = 1, (GetCategoryNumAchievements(categoryId)) do
            local _, isSkipped, id = GetStatistic(categoryId, index)
            if id and not isSkipped then
                tinsert(ids, id)
            end
            if index % 10 == 0 then
                env.Pause()
            end
        end
    end
    local dates, statistics, points, duration = {}, {}, nil, 0
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("INSPECT_ACHIEVEMENT_READY")
    listener:SetScript("OnEvent", function()
        local start = debugprofilestop()
        for id in next, addon.Data.Achievements do
            local isEarned, month, day, year = GetAchievementComparisonInfo(id)
            dates[id] = isEarned and FormatShortDate(day, month, year) or INCOMPLETE
        end
        for _, id in ipairs(ids) do
            statistics[id] = GetComparisonStatistic(id) or "--"
        end
        points = BreakUpLargeNumbers(GetComparisonAchievementPoints())
        duration = debugprofilestop() - start
    end)
    local function Ask()
        points = nil
        CompareButton():Click()
        local start = GetTime()
        while not modernWindow.GetOthersDate(6) and GetTime() - start < 10 do
            env.Pause()
        end
        return modernWindow.GetOthersDate(6) ~= nil
    end
    local function Count(expected, Get)
        local wrong = 0
        for id, value in next, expected do
            wrong = wrong + (Get(id) ~= value and 1 or 0)
        end
        return wrong
    end
    local start = debugprofilestop()
    local isAnswered = Ask()
    tinsert(env.Observations, ("compare-game: answer after %.0f ms, %d statistics listed, all read in %.0f ms"):format(debugprofilestop() - start, #ids, duration))
    local got = {isAnswered and "answered" or "no answer"}
    if isAnswered then
        local wrong = Count(dates, modernWindow.GetOthersDate)
        tinsert(got, wrong == 0 and "every date" or wrong .. " dates differ")
        wrong = Count(statistics, modernWindow.GetOthersStatistic)
        tinsert(got, wrong == 0 and "every statistic" or wrong .. " statistics differ")
        tinsert(got, points and CompareButton().State:GetText() == addon.L["Compare Points"]:K_ReplaceVars(points) and "the points" or "other points")
        CompareButton():Click()
        local before = CopyTable(statistics)
        local isAgain = Ask()
        tinsert(env.Observations, ("compare-game: %d statistics of the other changed between two answers"):format(isAgain and Count(before, modernWindow.GetOthersStatistic) or -1))
        tinsert(got, isAgain and Count(statistics, modernWindow.GetOthersStatistic) == 0 and Count(dates, modernWindow.GetOthersDate) == 0 and "stays after a second question" or "no second answer")
    end
    modernWindow.EndCompare()
    listener:UnregisterAllEvents()
    return table.concat(got, ", ")
end

steps["compare-listens"] = function(env)
    local other = MeetOther(env)
    local button = CompareButton()
    local before = button:IsEventRegistered("INSPECT_ACHIEVEMENT_READY")
    button:Click()
    local waiting = button:IsEventRegistered("INSPECT_ACHIEVEMENT_READY")
    env.Compare.Answer(other)
    local after = button:IsEventRegistered("INSPECT_ACHIEVEMENT_READY") or button:GetScript("OnUpdate") ~= nil
    button:Click()
    button:Click()
    local shown = button:IsEventRegistered("PLAYER_TARGET_CHANGED")
    Frame():Hide()
    local closed = button:IsEventRegistered("PLAYER_TARGET_CHANGED") or button:IsEventRegistered("INSPECT_ACHIEVEMENT_READY") or button:GetScript("OnUpdate") ~= nil
    modernWindow.Open()
    return ("%s, %s"):format(not before and waiting and not after and "only while waiting" or "not only while waiting", shown and not closed and "target only while shown" or "still listening when closed")
end

steps["guild-link"] = function(env)    local row, links = GuildRow(OpenGuildAt(951), 95100002), env.Guild.Links
    local IsCustomDown = addon.IsCustomModifierKeyDown
    addon.IsCustomModifierKeyDown = IsModifierKeyDown
    local ok, problem = pcall(function()
        row:Click()
        env.Guild.IsKeyDown = true
        row:Click()
    end)
    env.Guild.IsKeyDown, addon.IsCustomModifierKeyDown = false, IsCustomDown
    if not ok then
        error(problem, 0)
    end
    return #links == 1 and links[1] == GetAchievementLink(95100002) and "only with the key" or #links .. " links"
end

steps["guild-criteria"] = function(env)
    local gameTab = OpenGuildAt(951)
    GuildRow(gameTab, 95100002):OnEnter()
    local lines = env.Guild.Tooltip
    return lines[#lines - 1] .. ", " .. lines[#lines]
end

steps["guild-members-game"] = function(env)
    if not IsInGuild() then
        return nil, "not in a guild"
    end
    -- the mouse on them until one has names, each until the game's answer is in the tooltip or 3 seconds are over: it has names
    -- for about one in five only
    local categoriesFrame, gameTab = OpenGuild()
    local asked, answered, withNames, withoutAsking = 0, 0, 0, 0
    WithGuildCategories(env, categoriesFrame, gameTab, function(category)
        for index = 1, (select(2, GetCategoryNumAchievements(category))) do
            local id, _, _, _, _, _, _, _, flags = GetAchievementInfo(category, index)
            if withNames == 0 and asked + withoutAsking < 80 and bit.band(flags, ACHIEVEMENT_FLAGS_SHOW_GUILD_MEMBERS) ~= 0 then
                WaitForList(env, gameTab)
                local button = GuildRow(gameTab, id)
                button:OnEnter()
                local isAsked, start = gameTab.List:IsEventRegistered("RECEIVED_ACHIEVEMENT_MEMBER_LIST"), GetTime()
                while gameTab.List:IsEventRegistered("RECEIVED_ACHIEVEMENT_MEMBER_LIST") and GetTime() - start < 3 do
                    env.Pause()
                end
                local hasNames = false
                answered = answered + (isAsked and not gameTab.List:IsEventRegistered("RECEIVED_ACHIEVEMENT_MEMBER_LIST") and 1 or 0)
                for i = 1, Krowi_Tooltip:NumLines() do
                    hasNames = hasNames or _G["Krowi_TooltipTextLeft" .. i]:GetText() == GUILD_ACHIEVEMENT_EARNED_BY and Krowi_Tooltip:NumLines() > i
                end
                asked, withoutAsking = asked + (isAsked and 1 or 0), withoutAsking + (isAsked and 0 or 1)
                withNames = withNames + (isAsked and hasNames and 1 or 0)
                button:OnLeave()
            end
        end
    end)
    tinsert(env.Observations, ("guild-members-game: asked for %d, answered %d, names came for %d, %d known before"):format(asked, answered, withNames, withoutAsking))
    if answered == 0 then
        return nil, "no answers: the game asks its server once for each in a login"
    end
    return withNames > 0 and "names arrive" or "no names"
end

steps["guild-follow"] = function(env)
    local gameTab, guild, got = OpenGuildAt(952), env.Guild, {}
    gameTab.SetFilter("Earned")
    local id = guild.Earn(952)
    env.Fire("ACHIEVEMENT_EARNED", 6)
    tinsert(got, GuildContents(gameTab) == "" and "own earn ignored" or "own earn listed")
    env.Fire("ACHIEVEMENT_EARNED", id)
    tinsert(got, GuildContents(gameTab) == tostring(id) and not gameTab.List.Text:IsShown() and "guild's listed" or "guild's not listed")
    Type("#1")
    local second = guild.Earn(952)
    env.Fire("ACHIEVEMENT_EARNED", second)
    local isHidden = not gameTab.List:IsShown() and AchievementList():IsVisible()
    Type("")
    tinsert(got, isHidden and GuildContents(gameTab) == id .. " " .. second and "during a search" or "not during a search")
    ButtonOf("Statistics"):Click()
    tinsert(got, not Window().GameCategoriesFrame:IsEventRegistered("ACHIEVEMENT_EARNED") and "deaf on Statistics" or "listens on Statistics")
    ButtonOf("Guild"):Click()
    Frame():Hide()
    tinsert(got, not Window().GameCategoriesFrame:IsEventRegistered("ACHIEVEMENT_EARNED") and "deaf when closed" or "listens when closed")
    guild.UndoEarn(952)
    guild.UndoEarn(952)
    modernWindow.Open()
    gameTab.SetFilter("All")
    return table.concat(got, ", ")
end

steps["guild-none"] = function(env)
    local gameTab, guild, got = OpenGuildAt(951), env.Guild, {}
    local function Shown()
        local text = gameTab.List.Text
        local isEmpty = #Listed(Window().GameCategoriesFrame) == 0 and GuildContents(gameTab) == ""
        if text:IsShown() then
            return isEmpty and text:GetText() == ERR_GUILD_PLAYER_NOT_IN_GUILD and "one line" or "another line"
        end
        return isEmpty and "nothing" or "lists"
    end
    guild.Member = false
    Frame():Hide()
    modernWindow.Open()
    tinsert(got, Shown())
    guild.Member = true
    env.Fire("PLAYER_GUILD_UPDATE", "nameplate1")
    local isIgnored = Shown() == "one line"
    env.Fire("PLAYER_GUILD_UPDATE", "player")
    tinsert(got, "joined: " .. (isIgnored and Shown() or "too early"))
    guild.Member = false
    env.Fire("PLAYER_GUILD_UPDATE", "player")
    tinsert(got, "left: " .. Shown())
    guild.Member = true
    env.Fire("PLAYER_GUILD_UPDATE", "player")
    return table.concat(got, ", ")
end

steps["guild-disabled"] = function(env)
    OpenAchievements()
    env.Guild.IsEnabled = false
    Frame():Hide()
    modernWindow.Open()
    local got = ButtonOf("Guild") and "a button" or "no button"
    env.Guild.IsEnabled = true
    return got
end

-- [[ Which window opens ]] --

local function WithChosen(name, func, more)
    local settings = {["modernWindow.opens"] = modernWindow.Enum.Window[name], ["window.toggleWindow"] = true, ["window.resetViewOnOpen"] = false}
    for key, value in next, more or {} do
        settings[key] = value
    end
    return WithSettings(settings, func)
end

local function GetTabIndex(name)
    for index, tab in ipairs(savedData.Get("Tabs")) do
        if tab.AddonName == addonName and tab.Name == name then
            return index
        end
    end
end

-- An achievement with a place on Expansions, and the category it is in
local function FindKnown()
    local achievement = OpenAchievements()[2]
    return achievement, Window().Tab.SelectedCategory
end

-- {Name, Do, IsDone(window)}; IsDone: whether that window shows what the way asks for
local function GetWays()
    local achievement, category = FindKnown()
    local function IsSelected(window)
        return window.Tab ~= nil and window.Tab.SelectedAchievement ~= nil and window.Tab.SelectedAchievement.Id == achievement.Id
    end
    local function IsCategory(window)
        return window.Tab ~= nil and window.Tab.SelectedCategory == category
    end
    local ways = {
        {Name = "key", Do = function() KrowiAF_ToggleAchievementFrame(addonName, "Events") end, IsDone = function(window) return window.Tab.Name == "Events" end},
        {Name = "icon", Do = function() addon.Icon.OnLeftClick() end, IsDone = function(window) return window.Tab.Name == "PvP" end},
        {Name = "link", Do = function() KrowiAF_SelectAchievementFromID(achievement.Id) end, IsDone = IsSelected},
        {Name = "category", Do = function() KrowiAF_SelectCategory(category) end, IsDone = IsCategory},
        {Name = "objective", Do = function() KrowiAF_AchievementsObjectivesOtherAchievementMixin.OnClick({Id = achievement.Id, GetParent = function() end}, "LeftButton") end, IsDone = IsSelected},
        {Name = "calendar row", Do = function() KrowiAF_AchievementButtonLightMixin.OnClick({Achievement = achievement}, "LeftButton") end, IsDone = IsSelected}
    }
    return ways, category
end

-- Closed, on another tab and category, with nothing selected
local function StartElsewhere(window)
    window:SelectCategory(addon.Tabs.Specials.Categories[1])
    window.AchievementsFrame:ClearFullSelection()
    Frame():Hide()
end

steps["opens-ways"] = function(env)
    local ways, category = GetWays()
    tinsert(ways, 2, {Name = "guild key", Do = function() KrowiAF_ToggleAchievementFrame("Blizzard_AchievementUI", "Guild") end,
        IsDone = function() return modernWindow.GetOpenTabName() == "Guild" end})
    tinsert(ways, 6, {Name = "reminder", Do = function() addon.EventReminders.ShowCategory(category, "An event") end,
        IsDone = function(window) return window.Tab.SelectedCategory == category end})
    tinsert(ways, {Name = "current zone", Do = function() KrowiAF_OpenCurrentZone(true) end,
        IsDone = function(window) return window.Tab.SelectedCategory.IsCurrentZone end})
    return WithChosen("Modern", function()
        local got = {}
        for _, way in ipairs(ways) do
            StartElsewhere(Window())
            way.Do()
            env.NextFrame()
            tinsert(got, (Frame():IsShown() and way.IsDone(Window()) and "" or "not ") .. way.Name)
        end
        if env.HasLoadedBlizzards() then
            tinsert(got, "Blizzard's part loaded")
        end
        return table.concat(got, ", ")
    end, {["window.microButtonTab"] = GetTabIndex("PvP"), ["window.toggleWindow"] = false})
end

steps["opens-toggles"] = function()
    OpenAchievements()
    local function Press(name)
        KrowiAF_ToggleAchievementFrame(addonName, name)
        return Frame():IsShown() and modernWindow.GetOpenTabName() or "closed"
    end
    local got = {}
    WithChosen("Modern", function()
        tinsert(got, Press("Expansions"))
        modernWindow.Open("Expansions")
        tinsert(got, Press("Events"))
        tinsert(got, Press("Events") == "Expansions" and "where it was" or "moved")
    end)
    WithChosen("Modern", function()
        tinsert(got, Press("Events") == "Events" and "the other tab" or "not there")
        tinsert(got, Press("Events") == "closed" and "closed by the same key" or "still open")
    end, {["window.toggleWindow"] = false})
    local listed = Listed(Window().CategoriesFrame)
    Window():SelectCategory(listed[#listed])
    Frame():Hide()
    WithChosen("Modern", function()
        modernWindow.Open("Expansions")
        Frame():Hide()
        Press("Events")
        local category = Window().Tab.SelectedCategory
        tinsert(got, IsFirst(category) and not category.IsWatchList and category.NumOfAch > 0 and "its first category" or "another category")
    end, {["window.resetViewOnOpen"] = true})
    listed = Listed(Window().CategoriesFrame)
    Window():SelectCategory(listed[#listed])
    Frame():Hide()
    WithChosen("Classic", function()
        ClickIcon()
        tinsert(got, IsFirst(Window().Tab.SelectedCategory) and "by the icon too" or "not by the icon")
    end, {["window.resetViewOnOpen"] = true})
    return table.concat(got, ", ")
end

steps["opens-classic"] = function(env)
    local ways = GetWays()
    local today, count = addon.Windows.Today, 0
    return WithChosen("Classic", function()
        for _, way in ipairs(ways) do
            env.OpenToday("Specials")
            StartElsewhere(Window())
            way.Do()
            count = count + (way.IsDone(today) and 1 or 0)
        end
        return ("today's %d, modern %s"):format(count, State())
    end, {["window.microButtonTab"] = GetTabIndex("PvP")})
end

steps["opens-what-it-lacks"] = function(env)
    OpenAchievements()
    env.OpenToday("Events")
    Frame():Hide()
    return WithChosen("Modern", function()
        env.OpenBlizzardsTab("Guild")
        KrowiAF_ToggleAchievementFrame("Blizzard_AchievementUI", "Achievements")
        local first = AchievementFrame.selectedTab == 1 and not Frame():IsShown()
        local summary
        for _, category in ipairs(addon.Tabs.Expansions.Categories) do
            summary = summary or category.IsSummary and category
        end
        KrowiAF_SelectCategory(assert(summary, "no Summary"))
        local second = not Frame():IsShown() or Window().Tab.SelectedCategory ~= summary
        return ("%s, %s"):format(first and "today's" or "modern", second and "today's" or "modern")
    end)
end

steps["opens-inside"] = function(env)
    local today, got = addon.Windows.Today, {}
    -- chosen: the window that is not the one meant
    local function GoTo(what, chosen, getCaller)
        local category, _, other = OpenBothApart(env)
        local target = ListedAchievements()[1]
        local function Go()
            local click
            local root = setmetatable({}, {__index = function(self) return function() return self end end}) -- takes every line
            root.CreateButton = function(_, _, func)
                click = func
                return root
            end
            local menu = addon.Gui.RightClickMenu.AchievementMenu
            menu:CreateMenu(root, target, getCaller())
            menu:AddGoToAchievementWithCategoryLine(root, target, other) -- the last line, as the sections add theirs
            assert(click, "no line")()
        end
        today:SelectCategory(category)
        Window():SelectCategory(category)
        WithChosen(chosen, Go)
        tinsert(got, ("%s: %s"):format(what, today.Tab.SelectedCategory == other and "today's" or Window().Tab.SelectedCategory == other and "modern" or "nowhere"))
    end
    GoTo("from modern", "Classic", function() return {Window = Window()} end)
    GoTo("from today's", "Modern", function() return {Window = today} end)
    GoTo("part of a row", "Modern", function() return {GetParent = function() return {Window = today} end} end)
    GoTo("outside", "Modern", function() return {Window = {}} end)
    return table.concat(got, ", ")
end

steps["opens-blizzards-ways"] = function(env)
    local achievement = FindKnown()
    local hides, got = 0, {}
    local close = modernWindow.Close
    env.OpenToday("Events")
    StartElsewhere(Window())
    local ok, problem = pcall(env.WithBlizzards, function(blizzards)
        WithChosen("Modern", function()
            blizzards.Toggle()
            local before = Frame():IsShown()
            env.World.RunTimers()
            tinsert(got, not before and Frame():IsShown() and "opened at the next frame" or "opened at another time")

            StartElsewhere(Window())
            modernWindow.Close = function() hides = hides + 1 close() end
            blizzards.Toggle()
            blizzards.Select(achievement.Id)
            env.World.RunTimers()
            tinsert(got, Frame():IsShown() and Window().Tab.SelectedAchievement == achievement and "only selected" or "not selected")
            blizzards.Toggle()
            blizzards.Select(achievement.Id)
            env.World.RunTimers()
            tinsert(got, Frame():IsShown() and hides == 0 and "not closed between" or "closed between")

            Frame():Hide()
            Window():OpenTab("Specials")
            modernWindow.GameTab = nil
            blizzards.Toggle(true)
            env.World.RunTimers()
            local opened = tostring(modernWindow.GetOpenTabName())
            blizzards.Toggle(false, true)
            env.World.RunTimers()
            opened = ("%s to %s"):format(opened, tostring(modernWindow.GetOpenTabName()))
            blizzards.Toggle(false, true)
            env.World.RunTimers()
            tinsert(got, ("%s and %s"):format(opened, State()))

            Frame():Hide()
            blizzards.Toggle(false, true)
            blizzards.Select(987654321)
            env.World.RunTimers()
            tinsert(got, blizzards.Frame.shown and blizzards.Original[1] == 987654321 and not Frame():IsShown() and "Blizzard's own shown and selected" or "nothing of Blizzard's")

            for _, isShown in ipairs({false, true}) do -- the pet journal, with today's window closed and open
                blizzards.Frame.shown, blizzards.Frame.selectedTab, blizzards.Category = isShown, 3, nil
                Frame():Hide()
                blizzards.Toggle()
                AchievementFrame_UpdateAndSelectCategory(15117)
                env.World.RunTimers()
                local isRight = blizzards.Frame.shown and blizzards.Frame.selectedTab == 1 and blizzards.Category == 15117 and not Frame():IsShown()
                tinsert(got, isRight and "pets in today's" or "pets elsewhere")
            end

            blizzards.Frame.shown = false
            blizzards.MicroButton:Click()
            tinsert(got, Frame():IsShown() and not blizzards.MicroButton.IsPressed and "micro button let go" or "micro button pressed")
            Frame():Hide()
            blizzards.Frame.shown = true

            env.World.Selection.SetOpen(nil)
            blizzards.Select(achievement.Id)
            tinsert(got, not Frame():IsShown() and addon.Windows.Today.Tab and addon.Windows.Today.Tab.SelectedAchievement and "stays in today's" or "left it")
        end)
        WithChosen("Classic", function()
            blizzards.Frame.shown = false
            blizzards.Toggle()
            tinsert(got, blizzards.Frame.shown and not Frame():IsShown() and "classic: today's at once" or "classic: something else")
        end)
    end)
    modernWindow.Close = close
    env.OpenToday()
    if not ok then
        error(problem, 0)
    end
    return table.concat(got, ", ")
end

steps["opens-tab-priority"] = function()
    local achievement = FindKnown()
    local summary
    for _, candidate in ipairs(addon.Tabs.Expansions.Categories) do
        summary = summary or candidate.IsSummary and candidate
    end
    assert(summary, "no Summary")
    local more = achievement.MoreCategories
    local below = summary.Children[1]
    achievement.MoreCategories = {below}
    local ok, got = pcall(WithChosen, "Modern", function()
        KrowiAF_SelectAchievementFromID(achievement.Id)
        return Window().Tab.SelectedCategory == below and AchievementList():IsShown() and "below the Summary" or "elsewhere"
    end, {["window.tabPriority.enabled"] = true, ["window.tabPriority.tab"] = GetTabIndex("Expansions")})
    achievement.MoreCategories = more
    if not ok then
        error(got, 0)
    end
    return got
end

steps["opens-other-by-icon"] = function(env)
    env.OpenToday("Events")
    local function GetLabel()
        for _, entry in ipairs(addon.Slots.IconClicks.Entries) do
            if entry.Owner == "ModernWindow" then
                return entry.GetLabel()
            end
        end
    end
    local first = WithChosen("Classic", GetLabel) == addon.L["Icon Ctrl Left click"] and "says modern" or "says something else"
    return WithChosen("Modern", function()
        local second = GetLabel() == addon.L["Icon Ctrl Left click Classic"] and "says classic" or "says something else"
        ClickIcon()
        return ("%s, %s, %s"):format(first, second, addon.Windows.Today.Tab.Name == "PvP" and State() == "closed" and "opens today's" or "opens something else")
    end, {["window.microButtonTab"] = GetTabIndex("PvP")})
end

-- [[ The title bar ]] --

local function Arrows()
    local history = addon.BrowsingHistory.Of(Window())
    return history.PrevButton, history.NextButton, history
end


-- What the open window has selected, once it is recorded
local function Pick(env, category, achievement)
    Window():SelectAchievementWithCategory(achievement, category)
    env.World.RunTimers()
end

steps["history-walk"] = function(env)
    local first = OpenAchievements()[2]
    local category, other = Window().Tab.SelectedCategory, nil
    for _, candidate in ipairs(Listed(Window().CategoriesFrame)) do
        if candidate ~= category and not other and not candidate.IsSummary and not candidate.HasFlexibleData then -- those are recorded as the achievement's own
            Window():SelectCategory(candidate)
            other = ListedAchievements()[2] and candidate
        end
    end
    assert(other, "no second category with achievements")
    local second = ListedAchievements()[1]
    env.World.RunTimers()
    addon.BrowsingHistory.Histories[Window()].Records = {}
    local prev, next, history = Arrows()
    history.Index, history.LastAdded, history.IsLocked = 0, nil, nil
    history:Update()
    local got = {not prev:IsEnabled() and not next:IsEnabled() and "none yet" or "something already"}
    local third = ListedAchievements()[2]
    Pick(env, category, first)
    Pick(env, other, second)
    Pick(env, other, third)
    local function Go(button, toCategory, achievement, name)
        button:Click()
        env.World.RunTimers()
        local tab = Window().Tab
        tinsert(got, tab.SelectedCategory == toCategory and tab.SelectedAchievement == achievement and AchievementRow(achievement) and name or "not " .. name)
    end
    Go(prev, other, second, "back")
    Go(prev, category, first, "back")
    tinsert(got, not prev:IsEnabled() and next:IsEnabled() and "at the first" or "not at the first")
    Go(next, other, second, "forward")
    addon.ExcludeAchievement(third)
    next:Click()
    env.World.RunTimers()
    local tab = Window().Tab
    tinsert(got, tab.SelectedCategory == other and not tab.SelectedAchievement and not next:IsEnabled() and "a filtered one: its category only" or "a filtered one: something else")
    addon.IncludeAchievement(third)
    Go(prev, other, second, "back")
    tremove(got)
    Pick(env, category, first)
    tinsert(got, not next:IsEnabled() and history:GetMaxIndex() == 3 and "a new one ends what was ahead" or "still something ahead")
    return table.concat(got, ", ")
end

steps["history-windows"] = function(env)
    local feature, today, got = addon.BrowsingHistory, addon.Windows.Today, {}
    OpenBothApart(env)
    local own, todays = feature.Of(Window()), feature.Of(today)
    local before = todays:GetMaxIndex()
    AchievementRow(ListedAchievements()[2]):Click()
    env.World.RunTimers()
    tinsert(got, own ~= todays and own:GetMaxIndex() > 0 and todays:GetMaxIndex() == before and "apart" or "shared")

    local pressed
    local function Button(name)
        return {IsEnabled = function() return true end, SetEnabled = function() end, SetShown = function() end, Click = function() pressed = name end}
    end
    local prev, todaysPrev = own.PrevButton, todays.PrevButton
    own.PrevButton, todays.PrevButton = Button("modern"), Button("today's")
    local todaysFrame, level = today.GetFrame, Frame():GetFrameLevel()
    local isShown = true
    today.GetFrame = function() return {IsShown = function() return isShown end, GetFrameLevel = function() return 50 end} end
    local function Press()
        pressed = "none"
        feature.PressPrev()
        return pressed
    end
    local ok, problem = pcall(function()
        Frame():SetFrameLevel(60)
        tinsert(got, "in front: " .. Press())
        Frame():SetFrameLevel(40)
        tinsert(got, "in front: " .. Press())
        isShown = false
        tinsert(got, "only " .. Press() .. " open")
        Frame():Hide()
        local isRight = WithChosen("Classic", Press) == "today's" and WithChosen("Modern", Press) == "modern"
        tinsert(got, isRight and "chosen one" or "another one")
    end)
    Frame():SetFrameLevel(level)
    today.GetFrame, own.PrevButton, todays.PrevButton = todaysFrame, prev, todaysPrev
    if not ok then
        error(problem, 0)
    end
    return table.concat(got, ", ")
end

steps["header-tabs"] = function()
    local missing = MissesFeature("BrowsingHistory")
    if missing then
        return nil, missing
    end
    modernWindow.Open("Expansions")
    local prev = Arrows()
    local got = {prev:IsVisible() and "arrows" or "no arrows"}
    modernWindow.Open("Statistics")
    tinsert(got, prev:IsVisible() and "on Statistics too" or "not on Statistics")
    modernWindow.Open("Events")
    tinsert(got, prev:IsVisible() and "back" or "gone")
    return table.concat(got, ", ")
end

steps["header-buttons"] = function()
    local missing = MissesFeature("AchievementCalendar", "EventReminders")
    if missing then
        return nil, missing
    end
    modernWindow.Open("Expansions")
    local got, previous, isRow = {}, Frame().SwitchButton, true
    for _, entry in ipairs(addon.Slots.HeaderButtons.Entries) do
        if entry.MakeIn then
            tinsert(got, entry.Owner == "AchievementCalendar" and "calendar" or entry.Owner == "EventReminders" and "timeline" or entry.Owner)
        end
    end
    local button = Frame().LastHeaderButton
    local count = 0
    while button ~= previous do
        count = count + 1
        isRow = isRow and button:IsVisible() and button ~= KrowiAF_AchievementFrameCalendarButton and button ~= addon.EventReminders.Timeline.Button
        button = select(2, button:GetPoint(1))
    end
    tinsert(got, count == #got and "a row" or "not all there")
    tinsert(got, isRow and "not today's" or "today's")
    return table.concat(got, ", ")
end

steps["header-calendar"] = function(env)
    modernWindow.Open("Expansions")
    local got, globals = {}, env.World.env
    local prepare, before = addon.Windows.Today.Prepare, rawget(globals, "KrowiAF_AchievementCalendarFrame")
    addon.Windows.Today.Prepare = function()
        tinsert(got, "asked for Blizzard's part first")
        rawset(globals, "KrowiAF_AchievementCalendarFrame", {Show = function() tinsert(got, "opened") end})
    end
    local button = select(2, Frame().LastHeaderButton:GetPoint(1)) -- the timeline's stands left of it
    local ok, problem = pcall(button.Click, button)
    addon.Windows.Today.Prepare = prepare
    rawset(globals, "KrowiAF_AchievementCalendarFrame", before)
    if not ok then
        error(problem, 0)
    end
    return table.concat(got, ", ")
end

steps["header-points"] = function(env)
    local formats, got = addon.Enum.PointsFormat, {}
    local points = {Own = 222, Account = 11111, Guild = 3333}
    return env.WithPoints(points, function()
        modernWindow.Open("Expansions")
        local function Text()
            return Frame().Points.Text:GetText()
        end
        WithSettings({["window.pointsFormat"] = formats.Account}, function()
            tinsert(got, Text())
            addon.Settings.Set("window.pointsFormat", formats.CharacterAndAccount)
            tinsert(got, Text())
            addon.Settings.Set("window.pointsFormat", formats.Character)
            tinsert(got, Text())
            points.Own = 232
            addon.Changes.Fire("Earned")
            env.World.RunTimers()
            tinsert(got, Text() == "232" and "after an earn" or "not after an earn")
        end)
        modernWindow.Open("Guild")
        tinsert(got, Text() .. " of the guild")
        modernWindow.Open("Expansions")
        tinsert(got, Frame().Points:GetScript("OnEnter") and "its tooltip" or "no tooltip")
        local open, section = addon.Options.Open, nil
        addon.Options.Open = function(_, id) section = id end
        Frame().Points:Click()
        addon.Options.Open = open
        tinsert(got, section == addon.DataManager.SectionId and "the Data Manager" or "no Data Manager")
        env.Compare.Units.target = env.Compare.Units.target or {Guid = "Player-1-other", Name = "Someone", IsPlayer = true, CanInspect = true}
        local isStarted = modernWindow.StartCompare("target")
        local isAway = not Frame().Points:IsShown()
        modernWindow.EndCompare()
        tinsert(got, isStarted and isAway and Frame().Points:IsShown() and "away while comparing" or "there while comparing")
        return table.concat(got, ", ")
    end)
end

steps["search-options"] = function()
    modernWindow.Open("Expansions")
    local box, shown = Window().SearchBox, 0
    box:SetText("the")
    local showResults = AchievementList().ShowResults
    AchievementList().ShowResults = function(...)
        shown = shown + 1
        showResults(...)
    end
    local search = addon.Settings.GetObject("search")
    local before = search.SearchDescriptions
    local ok, problem = pcall(box.OptionsButton.menuBuilder.callbacks.OnCheckboxSelect, search, {"SearchDescriptions"})
    local isChanged = search.SearchDescriptions ~= before
    search.SearchDescriptions = before
    AchievementList().ShowResults = showResults
    modernWindow.EndSearch()
    if not ok then
        error(problem, 0)
    end
    return isChanged and shown == 1 and "searched again at once" or "not searched again"
end

-- [[ The start page ]] --

-- Opens it on the start page of the tab, Expansions without a name
local function OpenStartPage(tabName)
    modernWindow.Open(tabName or "Expansions")
    local summary
    for _, category in ipairs(addon.Tabs[tabName or "Expansions"].Categories) do
        summary = summary or category.IsSummary and category
    end
    Window():SelectCategory(assert(summary, "no Summary"))
    return Window().SummaryFrame, summary
end

local function IsOnStartPage()
    return Window().SummaryFrame:IsVisible() and not AchievementList():IsShown()
end

local function ShownBars(page)
    local shown = {}
    for _, cell in ipairs(page.Cells) do
        if cell:IsShown() then
            tinsert(shown, cell)
        end
    end
    return shown
end

local function LatestIds(list)
    local ids = {}
    for _, element in ipairs(Listed(list)) do
        tinsert(ids, (element.Achievement or element).Id)
    end
    return ids
end

-- What a bar says, wherever the window keeps it
local function DescribeBar(bar, counts)
    return ("%s %s/%s/%s/%s"):format(tostring(counts.Text), tostring(counts.NumOfAch), tostring(counts.NumOfCompAch), tostring(counts.NumOfFutureAch), tostring(counts.NumOfNotObtAch))
        .. (bar.Category and " " .. tostring(bar.Category.Id) or "")
end

local function DescribeStartPages()
    local page, summary = Window().SummaryFrame, addon.Windows.Today.SummaryFrame
    local own, todays = {DescribeBar({}, page.Total)}, {DescribeBar({}, summary.TotalStatusBar)}
    for _, cell in ipairs(ShownBars(page)) do
        tinsert(own, DescribeBar(cell, cell))
    end
    for _, bar in ipairs(summary.StatusBars) do
        if bar:IsShown() then
            tinsert(todays, DescribeBar(bar.Button, bar.Button))
        end
    end
    return table.concat(own, "\n") .. "\n" .. table.concat(LatestIds(page.Latest), " "),
        table.concat(todays, "\n") .. "\n" .. table.concat(LatestIds(summary.AchievementsFrame), " "), #own - 1
end

steps["start-same"] = function(env)
    local filters = addon.Settings.GetObject("filters")
    local merge = filters.MergeSmallCategories
    local bars, problem = 0, nil
    local ok, err = pcall(function()
        for _, isOn in ipairs{true, false} do
            filters.MergeSmallCategories = isOn
            addon.Counts.AllChanged()
            WithSettings({["categories.tooltip.showNotObtainable"] = isOn}, function()
                problem = OnEveryTab(env, function() return bars end, function(categories)
                    for _, category in ipairs(categories) do
                        if category.IsSummary then
                            Window():SelectCategory(category)
                            addon.Windows.Today:SelectCategory(category)
                            local own, todays, count = DescribeStartPages()
                            bars = bars + count
                            problem = problem or own ~= todays and ("%s:\n%s\ntoday's:\n%s"):format(category:GetTree()[1].TabName, own, todays)
                        end
                    end
                end) or problem
            end)
        end
    end)
    filters.MergeSmallCategories = merge
    addon.Counts.AllChanged()
    if not ok then
        error(err, 0)
    end
    tinsert(env.Observations, ("start-same: %d bars, %d latest"):format(bars, #LatestIds(Window().SummaryFrame.Latest)))
    return problem or bars > 20 and #LatestIds(Window().SummaryFrame.Latest) >= 5 and "every bar, total and latest the same" or bars .. " bars"
end

steps["start-which-bars"] = function()
    local page = OpenStartPage()
    local count, category = #ShownBars(page), ShownBars(page)[1].Category
    local isFlexible = category.HasFlexibleData
    category.HasFlexibleData = true
    page:OnChanged()
    category.HasFlexibleData = isFlexible
    local isGone = #ShownBars(page) == count - 1 and ShownBars(page)[1].Category ~= category
    page:OnChanged()
    return ("%s, %s"):format(isGone and "one fewer" or "still there", #ShownBars(page) == count and "back" or "not back")
end

steps["start-same-number"] = function(env)
    env.OpenToday()
    local page, summary = OpenStartPage()
    addon.Windows.Today:SelectCategory(summary)
    return WithSettings({["summary.numAchievements"] = 3}, function()
        env.World.RunTimers()
        local own, todays = #LatestIds(page.Latest), #LatestIds(addon.Windows.Today.SummaryFrame.AchievementsFrame)
        return own == todays and own .. " in both" or own .. " and " .. todays
    end)
end

steps["start-number-by-itself"] = function()
    local latest, ids, all = addon.Gui.SummaryContents.GetLatest, {}, 20
    for i, achievement in ipairs(OpenAchievements()) do
        ids[i] = achievement.Id
    end
    for i = #ids + 1, all do
        ids[i] = ids[1]
    end
    return WithSettings({["summary.autoNumAchievements"] = true}, function()
        addon.Gui.SummaryContents.GetLatest = function() return ids end
        local isOpened, page = pcall(OpenStartPage)
        addon.Gui.SummaryContents.GetLatest = latest
        assert(isOpened, page)
        local count, height = #LatestIds(page.Latest), modernWindow.AchievementRowHeight
        local left = page:GetHeight() - page.Bars:GetHeight() - page.Latest:GetHeight()
        return ("%s, %s"):format(count > 0 and count < all and page.Latest:GetHeight() == count * height and left < 2 * height and left >= 0 and "as many as fit" or count .. " of " .. all,
            select(2, page.Bars:GetPoint(1)) == page.Latest and "bars right below" or "bars elsewhere")
    end)
end

-- The first row on the start page, and its achievement
local function FirstLatest(page)
    local first
    page.Latest.ScrollBox:ForEachFrame(function(frame)
        first = first or frame
    end)
    assert(first, "no latest achievement")
    return first, first.Achievement
end

steps["start-row"] = function()
    local page = OpenStartPage()
    local _, achievement = FirstLatest(page)
    Window():SelectAchievement(achievement) -- the tab keeps it, and it is among the latest
    local category = Window().Tab.SelectedCategory
    assert(Window().Tab.SelectedAchievement == achievement, "not selected in its category")
    OpenStartPage(Window().Tab.Name) -- the latest can stand on another tab than the one it started on
    local row = FirstLatest(page)
    local problem = row.Achievement ~= achievement and "another one first" or Window().Tab.SelectedAchievement ~= achievement and "the tab let go of it"
        or row.Selected:IsShown() and "selected" or not IsHigh(row, modernWindow.AchievementRowHeight) and "high" or not row.Description:IsShown() and "without its description"
    row:Click()
    return ("%s, %s"):format(problem or "none open or selected",
        Window().Tab.SelectedCategory == category and Window().Tab.SelectedAchievement == achievement and AchievementRow(achievement) and "goes to it" or "goes elsewhere")
end

steps["start-compare"] = function(env)
    local other = MeetOther(env)
    local page = OpenStartPage()
    local _, achievement = FirstLatest(page)
    other.Earned[achievement.Id] = {3, 14, 20}
    modernWindow.StartCompare("target")
    env.Compare.Answer(other)
    OpenStartPage()
    local row = FirstLatest(page)
    local isOwn = row.Achievement == achievement and not row.Other:GetText()
    row:Click()
    local date = OtherText(achievement)
    modernWindow.EndCompare()
    return ("%s, %s"):format(isOwn and "own only" or "the other's too", date ~= "nothing" and "the other's in its category" or "nowhere")
end

steps["start-bar"] = function()
    local page = OpenStartPage()
    local cell, show, shown = ShownBars(page)[2], addon.Gui.ShowStatusBarTooltip, {}
    addon.Gui.ShowStatusBarTooltip = function(frame) shown[frame] = true end
    local ok, problem = pcall(function()
        cell:GetScript("OnEnter")(cell)
        page.Total:GetScript("OnEnter")(page.Total)
    end)
    addon.Gui.ShowStatusBarTooltip = show
    if not ok then
        error(problem, 0)
    end
    cell:GetScript("OnLeave")(cell)
    page.Total:Click()
    local stays, category = IsOnStartPage(), cell.Category
    cell:Click()
    return ("%s, %s, %s"):format(shown[cell] and shown[page.Total] and "tooltip" or "no tooltip", stays and "total stays" or "total goes",
        Window().Tab.SelectedCategory == category and AchievementList():IsShown() and not page:IsShown() and "goes there" or "goes nowhere")
end

steps["start-comes-and-goes"] = function()
    local page, summary = OpenStartPage()
    local got = {}
    local function Check(isExpected, name)
        tinsert(got, isExpected and name or "not " .. name)
    end
    Row(ShownBars(page)[1].Category):Click()
    Check(AchievementList():IsShown() and not page:IsShown(), "achievements")
    Row(summary):Click()
    Check(IsOnStartPage(), "page")
    modernWindow.Open("Statistics")
    Check(not page:IsShown() and not AchievementList():IsShown(), "not on Statistics")
    modernWindow.Open("Expansions")
    Check(IsOnStartPage(), "page")
    Frame():Hide()
    modernWindow.Open()
    Check(IsOnStartPage(), "after closing")
    Type("#1")
    Check(AchievementList():IsShown() and not page:IsShown(), "not over results")
    Type("")
    Check(IsOnStartPage(), "after a search")
    return table.concat(got, ", ")
end

steps["start-after-search"] = function()
    OpenAchievements()
    local category = Window().Tab.SelectedCategory
    local before = ListedAchievements()
    OpenStartPage()
    Type("#1")
    Type("")
    Window():SelectCategory(category)
    return AchievementList():IsShown() and IsSameList(ListedAchievements(), before) and "the category's own" or "something else"
end

steps["start-without-summary"] = function()
    OpenStartPage()
    local expansions, without = addon.Tabs.Expansions, {}
    local categories = expansions.Categories
    for _, category in ipairs(categories) do
        if not category.IsSummary then
            tinsert(without, category)
        end
    end
    expansions.Categories = without
    local ok, got = pcall(function()
        local listed, tab = StartOver()
        return ("%s, %s"):format(not listed[1].IsSummary and tab.SelectedCategory == listed[1] and "the first category" or "the Summary",
            AchievementList():IsShown() and not Window().SummaryFrame:IsShown() and "its achievements" or "its page")
    end)
    expansions.Categories = categories
    if not ok then
        error(got, 0)
    end
    return got
end

steps["start-data"] = function(env)
    OpenStartPage()
    local expansions = addon.Tabs.Expansions
    local categories = expansions.Categories
    expansions.Categories = nil
    local ok, problem = pcall(addon.Changes.Fire, "Loaded")
    local got = {AchievementList():IsShown() and AchievementList().Text:IsShown() and not Window().SummaryFrame:IsShown() and "why it is empty" or "an old page"}
    expansions.Categories = categories
    if not ok then
        error(problem, 0)
    end
    addon.Changes.Fire("Loaded")
    tinsert(got, IsOnStartPage() and "page" or "no page")
    OpenAchievements()
    Window().Tab.SelectedCategory = {Level = 1}
    addon.Changes.Fire("Filters")
    env.World.RunTimers()
    tinsert(got, IsOnStartPage() and "page when the category is gone" or "achievements when the category is gone")
    return table.concat(got, ", ")
end

steps["start-earn"] = function(env)
    local achievement = FindUnearned(OpenAchievements())
    local page = OpenStartPage()
    local before = page.Total.NumOfCompAch
    env.Earn(achievement)
    local first, count = LatestIds(page.Latest)[1], page.Total.NumOfCompAch
    env.UndoEarn(achievement)
    return ("%s, %s"):format(first == achievement.Id and "first of the latest" or "not the first", count == before + 1 and "counted" or "not counted")
end

steps["start-earn-between"] = function(env)
    local achievement = FindUnearned(OpenAchievements())
    local page, summary = OpenStartPage()
    env.OpenToday()
    local today = addon.Windows.Today
    today:SelectCategory(summary)
    local function OpenToday() env.OpenToday() end
    local function CloseToday() env.Today.Close() end
    local function OpenModern() modernWindow.Open("Expansions") end
    local function CloseModern() Frame():Hide() end
    CloseToday()
    CloseModern()
    -- 3: as many as there are, so that the number is no reason to read them again
    return WithSettings({["summary.numAchievements"] = 3}, function()
        local got = {}
        local function Try(openOther, closeOther, open, close, frame, shownList, name)
            openOther() -- reads them
            closeOther()
            env.Earn(achievement)
            addon.Changes.SetSeen(frame) -- as one made only now
            open()
            tinsert(got, name .. (LatestIds(shownList)[1] == achievement.Id and " has it" or " misses it"))
            close()
            env.UndoEarn(achievement)
        end
        Try(OpenToday, CloseToday, OpenModern, CloseModern, page, page.Latest, "the modern one")
        Try(OpenModern, CloseModern, OpenToday, CloseToday, today.SummaryFrame, today.SummaryFrame.AchievementsFrame, "today's")
        env.OpenToday()
        return table.concat(got, ", ")
    end)
end

steps["start-reads-once"] = function(env)
    local achievement = FindUnearned(OpenAchievements())
    local page, summary = OpenStartPage()
    env.OpenToday()
    addon.Windows.Today:SelectCategory(summary)
    local achievements, reads = addon.SavedVariables.Achievements, 0
    local refresh = achievements.RefreshLastCompleted
    -- 3: as many as there are, so that the number is no reason to read them again
    return WithSettings({["summary.numAchievements"] = 3}, function()
        env.World.RunTimers()
        achievements.RefreshLastCompleted = function(...) reads = reads + 1 refresh(...) end
        local ok, problem = pcall(env.Earn, achievement)
        local first = reads
        page:OnChanged()
        addon.Windows.Today.SummaryFrame:OnChanged()
        achievements.RefreshLastCompleted = refresh
        env.UndoEarn(achievement)
        if not ok then
            error(problem, 0)
        end
        return ("%s, %s"):format(first == 1 and "once for both windows" or first .. " times", reads == first and "not again" or "again")
    end)
end

steps["start-tracking"] = function(env)
    local page = OpenStartPage()
    local _, achievement = FirstLatest(page)
    local slots = addon.Gui.TrackingSlots
    local canTrack = slots.CanTrack
    slots.CanTrack = function(id) return id == achievement.Id or canTrack(id) end
    local got = {}
    local ok, problem = pcall(function()
        local function Says(isTracked)
            local check = FirstLatest(page).Check
            return check:IsShown() and check.Icon:IsDesaturated() == not isTracked
        end
        local function Track(isTracked)
            slots[isTracked and "Track" or "Untrack"](achievement.Id)
            env.World.RunTimers()
        end
        FirstLatest(page):UpdateTracked(true)
        tinsert(got, Says(false) and "dimmed under the mouse" or "nothing under the mouse")
        Track(true)
        tinsert(got, Says(true) and "tracked" or "not tracked")
        Track(false)
        tinsert(got, not FirstLatest(page).Check:IsShown() and "no longer tracked" or "still tracked")
        Frame():Hide()
        local row = FirstLatest(page)
        local update, count = row.UpdateTracked, 0
        row.UpdateTracked = function(...) count = count + 1 update(...) end
        Track(true)
        local isDeaf = count == 0
        row.UpdateTracked = update
        modernWindow.Open()
        tinsert(got, Says(true) and "tracked while closed" or "not after closing")
        tinsert(got, isDeaf and "deaf when closed" or "heard when closed")
        Track(false)
    end)
    slots.CanTrack = canTrack
    if not ok then
        error(problem, 0)
    end
    return table.concat(got, ", ")
end

steps["start-nothing-earned"] = function()
    local latest = addon.Gui.SummaryContents.GetLatest
    addon.Gui.SummaryContents.GetLatest = function() return {} end
    local ok, page = pcall(OpenStartPage)
    addon.Gui.SummaryContents.GetLatest = latest
    if not ok then
        error(page, 0)
    end
    local got = ("%s, %s"):format(page.Text:IsShown() and "says so" or "says nothing", #ShownBars(page) > 0 and page.Latest:GetHeight() > 0 and "bars" or "no bars")
    OpenStartPage()
    return got .. (page.Text:IsShown() and ", still" or "")
end

local function RunScenario(env, scenario)
    local ok, got, reason = true, nil, nil
    if not (modernWindow and addon.Features.IsStarted("ModernWindow")) then
        reason = "the modern window is off"
    elseif scenario.Headless and not env.Headless then
        reason = "headless only"
    else
        -- a coroutine instead of a pcall, so that a long one can go on in the next frame (env.Pause)
        local step = coroutine.create(steps[scenario.Name])
        repeat
            ok, got, reason = coroutine.resume(step, env)
            local isPaused = coroutine.status(step) ~= "dead"
            if isPaused then
                env.NextFrame()
            end
        until not isPaused
        if not ok then
            got = "error " .. tostring(got)
        end
    end
    local status = not got and "SKIP" or got == scenario.Recorded and "PASS" or "FAIL"
    local targetMet
    if got then
        targetMet = got == scenario.Target
        reason = ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = scenario.GameOnly,
        Line = ("modern/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, reason)
    }
end

-- env: Pause() lets the game draw a frame in the middle of a step (not inside a pcall), NextFrame() between two; PressEscape(), HasLoadedBlizzards(), Both (the scenarios of that kind, else the others), OpenToday(tabName),
-- GetHeaderButton(), GetTodaysFilterButton(), OpenBlizzardsTab(name), GetBlizzardsTab(), Observations; headlessly also Headless, Statistics, Guild, MadeAtLogin, WithScreen(width, func), Drag(frame, x, y),
-- WithTodaysFrame(left, width, func)
function modern.Run(env)
    local results = {}
    for _, scenario in ipairs(modern.Scenarios) do
        if (scenario.Both or false) == (env.Both or false) and not (scenario.GameOnly and env.Headless) then
            tinsert(results, RunScenario(env, scenario))
            if Frame() then
                Frame():Hide()
            end
            env.NextFrame()
        end
    end
    return results
end

-- In game ------------------------------------------------------------------------------------------------------------

addon.Tests.Ready.modern = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Async.modern = true
local function RunInGame(done)
    local wasLoaded = C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI")
    local wasShown = Frame() and Frame():IsShown()
    local position = (savedData.Get("RememberLastPosition") or {})[positionKey]
    local observations = {"Blizzard_AchievementUI was " .. (wasLoaded and "loaded" or "not loaded") .. " before the run"}
    local env = {
        Observations = observations,
        Pause = coroutine.yield,
        NextFrame = coroutine.yield, -- the suite is a coroutine of its own
        PressEscape = addon.Tests.Escape.PressEscape,
        HasLoadedBlizzards = function() return not wasLoaded and C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") end,
        OpenToday = function(tabName) KrowiAF_ToggleAchievementFrame(addonName, tabName or "Expansions", nil, true) end,
        GetHeaderButton = function() return modernWindow.HeaderButton end, -- today's window made it when it loaded
        GetTodaysFilterButton = function() return KrowiAF_AchievementFrameFilterButton end,
        OpenBlizzardsTab = function(name) KrowiAF_ToggleAchievementFrame("Blizzard_AchievementUI", name or "Achievements", nil, true) end,
        GetBlizzardsTab = function()
            for name, button in next, addon.Gui.Tabs.Blizzard_AchievementUI do
                if AchievementFrame:IsShown() and AchievementFrame.selectedTab == button:GetID() then
                    return name
                end
            end
        end
    }
    local results = modern.Run(env)
    if not Frame() then
        done(results, observations)
        return
    end
    env.Both = true -- from here on today's window is loaded too
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    local todayWasShown = AchievementFrame:IsShown()
    for _, result in ipairs(modern.Run(env)) do
        tinsert(results, result)
    end
    modernWindow.Open()
    C_Timer.After(0.5, function()
        results[#results].Screenshot = {Time = date("%Y-%m-%d %H:%M:%S")}
        Screenshot()
        C_Timer.After(1, function()
            Frame():Hide()
            if not todayWasShown then
                AchievementFrame:Hide()
            end
            savedData.SetPosition(positionKey, position) -- nil: no place remembered, as before
            addon.Gui:SetFrameToLastPosition(Frame(), positionKey)
            if wasShown then
                modernWindow.Open()
            end
            done(results, observations)
        end)
    end)
end

-- In one go it would pass the game's limit on how long a script may run
addon.Tests.Suites.modern = function(done)
    local run = coroutine.create(RunInGame)
    local function Resume()
        local ok, problem = coroutine.resume(run, done)
        if not ok then
            CallErrorHandler(problem)
        elseif coroutine.status(run) ~= "dead" then
            C_Timer.After(0, Resume)
        end
    end
    Resume()
end