# Plan: The filters on the change signal
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Filters.lua`: `Set`; the profile switch fires. `Gui/Gui.lua`: `RefreshFilterProfile` goes.
- `Data/Changes.lua`: a wait per kind, `ChangeKinds` per frame.
- `Gui/WindowFrames/FilterButton/`: the menu calls `Set`.
- `Tests/Filters.lua`, `Tests/Window.lua`, `Tests/Earned.lua`.

## Order of work
1. The kinds and their waits, then the writer, then its callers.
2. Results file against the build of step 2.
3. Documents, lint names, reviews, the game.

## Risks
- **A redraw on its way when a test starts** makes the test wait for it. The window suite puts the player's profile back inside its own waits.

## Proof
**Outside the game (2026-12-26).** Results file, step 2's branch against this one: 226 sections, all equal. `window` 37: the four `filter-*-closed` lines meet their target.

**In the game.** To be filled in.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|