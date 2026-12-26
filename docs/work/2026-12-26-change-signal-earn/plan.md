# Plan: The change signal, earning first
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/Changes.lua` (new), `Data/Files.xml`.
- `Data/AchievementCache.lua`: an earn marks the counts and fires. `Gui/Gui.lua`: the profile switch fires.
- The three frames, their mixins and XML: listen in OnLoad, `OnChanged`, no event.
- Tests and harness: `Tests/Earned.lua`, `Tests/Window.lua`, the window model, `run-tests.lua`, `results-file.lua`, `bench-playtime.lua`.

## Order of work
1. The signal and the three frames; the test helpers follow, the scenarios stay.
2. Results file against the build of step 1.
3. The scenario with two windows.
4. Documents, lint names, reviews, the game.

## Risks
- **The order.** The achievement list reads the merges the category list counts. The order of redraw is the order the frames are made in.
- **A frame that never hears of it.** `HasMissed` at every show catches a change that came while it was hidden.

## Proof
**Outside the game (2026-12-26).** Results file, step 1's branch against this one: 226 sections, all equal; every number of reads the same. `earned` 14, `window` 37, all as recorded on both clients.

**In the game.** To be filled in.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|