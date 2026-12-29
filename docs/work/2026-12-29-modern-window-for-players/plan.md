# Plan: What the modern window still needs before players get it
Brief: [brief.md](brief.md), with every row of today's window in [inventory.md](inventory.md). Status: accepted

## Files that change
Step 1 (the opened achievement):
- `Features/ModernWindow/Objectives.lua` (new): reads what an achievement has to show and draws it in one block of frames; in `Files.xml` before `Achievements.lua`.
- `Features/ModernWindow/Achievements.lua`: which achievement is open, the height of its row, the place of the list, and what is heard while one is open.
- `Tests/Modern.lua`: the `open-*` scenarios. `.claude/tools/headless/modern-model.lua`: lists that know the heights of their rows, and the size of a text. `.claude/tools/Check-Repo.jobs`.

The files of the later steps are listed when each starts.

## Order of work
1. Step 1 on `feature/2026-12-29-modern-players-1-objectives`, which stands on the player menu's branch ([PR 611](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/611)), as that one changes the same file.
2. Step 2: first the check to click, the marks and the scenarios with real clicks, then the contract for the slots, which changes the guide's block in today's window and so runs on Mists too.
3. Step 3, step 4, step 5, step 6, step 7 as the brief's *Rollout* says.

The reader of the objectives is the feature's own. Today's mixin draws while it reads and stays as it is; sharing one reader is a change to today's window with nothing to gain for the player.

## Risks
- **A row in view keeps its height:** Blizzard's list sizes a row only when it takes it (`ScrollBoxListView.lua`), so the row sets its own before the list is laid out again. The model raises when it did not.
- **The width of a text is not known headless** beyond six points a letter: `open-fits` in the game holds every part of every achievement of a category against its row.
- **The list jumps** when the open row above the clicked one closes: the scroll offset moves along; `open-stays-in-place`.
- **`SetFocusedAchievement`** is called from the addon's code, as today's window does.

## Proof
- Headless: `run-tests.lua "$PWD" modern -client Retail`, every suite with `-check`, the whole-tree lint.
- In the game: `Run-GameTests.ps1 -Matrix -Steps ModernWindow-alone -Suites modern` with today's suites after it, and pictures of an achievement of each kind.

## Follow-ups
- In the game, step 1: `open-fits`, `open-as-todays` and `open-most-objectives` have never run; opening one in a fight; memory with the switch off.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|