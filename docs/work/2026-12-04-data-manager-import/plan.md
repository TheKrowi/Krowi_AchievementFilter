# Plan: The Data Manager's import refuses what is not an export, asks before replacing a character, and keeps the export's earned achievements
Brief: [brief.md](brief.md). Status: done

Into 107.1 at Krowi's word (2026-12-04, "Put the datamanager in this build").

## Files that change
- `Gui/DataManager/DataManager.lua`: `ImportCharacter(text, replace)` decodes and checks the export's shape before writing anything; answers `true`, or `false` with `"notExport"`, `"ownCharacter"` or `"exists"` and the listed name; every earned achievement of the export is kept (`WasEarnedByMe = true`).
- `Gui/DataManager/Frame/FrameMixin.lua`: the import window's answers as popups, the way the character list asks before a delete (Blizzard's generic confirmation on Retail, a dialog of the addon's own on Classic).
- `Localization/*.lua` (11): "Import not an export", "Import own character", "Import replace character".
- Test: the headless `import` suite (`.claude/tools/headless/run-tests.lua`, `Tests/README.md`).
- `_Packaging/Changelog.md`: three Fixed lines under 107.1.

## Order of work
1. Test first: the `import` suite with `Recorded` as the import behaves today, committed.
2. The fix, the popups, the texts; `Recorded` set to `Target`.
3. Every headless suite, `Check-Repo.ps1`, code review, `krowi:taint-reviewer`.
4. Look gate on Retail: the three popups, a screenshot each for Krowi.
5. PR, merge; `datamanager` again in game with the release gate.

## Risks
- A notice has one button, Okay (Krowi at the look gate, 2026-12-04: "1 and 2 should only have close or ok, not both"): Blizzard's `StaticPopup_ShowNotification` on both clients, not the generic confirmation, which always has two.
- An export from another client with achievement ids this client does not know: those entries go through as before.

## Proof
The brief's Done when 1 to 4: the `import` suite, the game's `datamanager` suite, the look gate's screenshots, `Check-Repo.ps1` and the taint review.

## Departures
- The four scenarios run headless (the `import` suite), not in the game's `datamanager` suite: the import's logic needs no window, and in game a popup would show to the player during the run. The game suite's `import-roundtrip` still runs the real text window.
- The logged-in character is refused with a popup, like the other two answers, not with a line in the import window (the window has no place for one).

## Results
- Headless: `import` 4 passed on Retail and Classic (Recorded before the fix: every gap reproduced); every suite green; `Check-Repo.ps1` 0 errors.
- `krowi:taint-reviewer`: none found (the dialogs follow the character list's delete; the `UnitGUID` comparison is the one the window already makes).
- Look gate on Retail 12.1.7: the replace question approved; the notices changed to one button, Okay, and seen in game (2026-12-04).

## Follow-ups
Check after: 2026-12-05 | in game | `datamanager` green on Retail and Mists with this build, `Read-GameErrors.ps1` no new row; then brief and plan go to `done` | proven 2026-12-04: `datamanager` 3 passed on Retail 12.1.7 and 2 passed on Mists 5.5.4 with the final build, no addon error; shipped in 107.1 (PR #452)