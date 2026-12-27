# Brief: The change signal, earning first
Asked by Krowi (maintainer). Source: step 2 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-26)

## What you want and why
When an achievement is earned, four places react on their own: the core marks the counts and sets two "refresh at the next show" marks, and the category list, the achievement list and the Summary each listen to the game's event with a timer of their own. The Summary also redraws the category list to get fresh counts. The first frame that reads a mark wipes it, so a second window would stay old.

Wanted: one signal. Whoever changes something says what kind of change it was, and each frame of the window looks after itself.

## Done when
1. **Same results.** The results file is equal before and after on both clients, and no sequence reads more. Evidence: `results-file.lua -compare`, `-numbers`.
2. **One path for an earn.** The three frames no longer listen to `ACHIEVEMENT_EARNED`, and `AchievementEarnedUpdate...OnNextShow` is gone and refused by the lint. Evidence: `Check-Repo.dropped-layers`.
3. **Shown frames follow a second later, once,** however many earns fell in that second; a hidden frame is not redrawn and catches up at its next show. Evidence: `window` `earn-*`, `earned` `earn-two-windows`.
4. **Two windows both follow,** once there is a second one: a listener that has seen a change takes nothing from another. Evidence: `earned` `earn-two-windows`.
5. **One frame that errors leaves the others theirs,** and is redrawn at the next change or its next show. Evidence: the same scenario.
6. **Nothing is counted during the event,** and with the window closed no timer starts. Evidence: `earned`, `window` (rows), and the review.
7. **No slower.** In game the times of an earn with its redraws (the suites tell the window of one and wait no second), of opening the window after one and of selecting the earned achievement are not above the spread of the build before.
8. **The Summary follows** in the game too: its total and its latest achievements, after an earn with the window open and closed. Evidence: `earned` `earn-select-summary`, `window` `earn-summary`; the game cannot earn for a test, so there the suites show that it is drawn again, and the headless run that it is right.

## Decisions
Decided by the session:
- **A revision here too.** Each change takes the next number and is remembered per kind; a frame remembers the number it was last drawn at.
- **A frame listens once, in its OnLoad,** which gives the order: category list, achievement list, Summary, as `Gui/Gui.lua` makes them. A frame counts as shown when it is visible on the screen.
- **One timer, and the frames in their order in it.** The achievement list reads what the category list counts, and nothing says in which order the game runs two timers of the same length. The three redraws together took 21 ms at most in game, against the hundreds at which the game stops a script in combat. Each runs guarded, so an error reaches the error handler and stops only its own frame. The wait is written once, as `addon.Changes.Wait`, which the suites replace.
- **A frame that caught up by showing within that second** is redrawn when the wait ends only if something changed after it showed.
- **The achievement list asks for the count itself** before it reads which categories are merged, so it is right whichever of the two is drawn first. Added at the review.
- **A frame starts at the number of its OnLoad:** what came before it was never drawn, so its first show is a plain draw.
- **A mark that stays and a missed change together** are one draw.
- **The Summary counts what it shows itself** (`addon.Counts.Refresh`), and no longer redraws the category list, which gets the signal on its own. A category the list never counted stays out of the Summary, as before.
- **The filter profile switch with the window closed** fires the kind "Filters", since it used the two marks; all three frames catch up at their next show. With it open the redraw stays the filter menu's. The rest of the filters is step 3.
- **`updateOnNextShow` in the achievement list and the Summary's own mark** stay until step 5.
- **The rows, the popout and the calendar** keep their own event: they need the earned achievement itself.
- **`Update` of the Summary** takes whether something was earned, not the event's name.

Brief check: 2026-12-26, Sonnet, 42 cases, 1 conflict, 9 gaps: answered in Done when 4, 5 and 7 and in *Decisions*.

Differences a player could notice: none.

## Rollout
1. One pull request into `main`, after the one of step 1 and its in-game runs on Retail and Mists. Not part of 108.2 or 109.0; it ships with 109.1, and the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: one listener to the event less per frame, no hook, no write on a Blizzard frame. The taint review reads it.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: they hook `OnShow`, `Update` and `ForceUpdate` of the three frames, which stay. Nobody uses their `OnEvent`, `OnHide` or `OnAchievementEarned` (searched 2026-12-26).
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged; the headless runs load the new file.
- Background jobs that allocate: with the window closed an earn writes two numbers.
- Combat's script time limit: the signal counts nothing; the redraws share one script (*Decisions*).

### Rules nothing enforces
- "A frame that shows achievements listens to the signal" is held by review until step 5's lint rule.

## Needs you
None.

## Out of scope
- Filter clicks, lists and looks: steps 3 to 5.