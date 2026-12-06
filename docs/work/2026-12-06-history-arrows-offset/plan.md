# Plan: the history arrows stay clear of a wider categories list
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Tests/Navigation.lua`: `LayoutScenarios`, five offsets (50, 157, 250, -125, 157 before the window opens), measuring the gap from the list's right edge to the back arrow's left edge on Retail, and on Classic whether the arrows still hang on the header's points border; the game env's `Get/SetCategoriesWidthOffset`, `ArrowGap`, `ArrowsInHeader`.
- `.claude/tools/headless/run-tests.lua`: the navigation model gets Blizzard's categories frame, HeaderDetails' anchors, KAF's list with `SetRightPoint`, an edge resolver and the same env functions.
- `Gui/BrowsingHistory/BrowsingHistory.lua`: the Retail branch anchors the sub frame's left on `KrowiAF_CategoriesFrame`'s right and its top and bottom on HeaderDetails; the back arrow hangs off the sub frame at x 3.
- `_Packaging/Changelog.md`: a Fixed line.

## Order of work
1. Scenarios and model, `Recorded` = today's gaps (3, -104, -197, 178, -104), `Target` = 3; headless both clients green. Commit.
2. Before-run: deploy to Retail; Krowi types `/reload` and `/kaftest navigation`; `Read-GameTests.ps1` confirms the recorded gaps in game.
3. Fix; `Recorded` = 3; changelog line. Commit.
4. Headless `navigation` both clients, `Check-Repo.ps1 -ChangedOnly`, `krowi:taint-reviewer`, `/code-review`.
5. Deploy; Krowi runs `/kaftest navigation` and looks at offset 157; `Read-GameTests.ps1`, `Read-GameErrors.ps1`.
6. PR, merge.

## Risks
- The headless edge resolver is a model; the in-game run (`GetLeft`/`GetRight`) is the proof, before and after.
- An anchor loop: the sub frame hangs on KAF's list and HeaderDetails, neither of which hangs on it.
- Skins: ElvUI re-anchors the buttons themselves, which still wins over the sub frame's place.

## Proof
- Headless: `run-tests.lua <checkout> navigation`: Retail 16 passed, 0 open; Classic 16 passed.
- In game, Retail: `Read-GameTests.ps1` shows the five layout scenarios PASS at 3 after the fix, the strip-height observation unchanged.

## Results
- Before-run, Retail 12.1.7, 2026-12-06 09:40: the layout scenarios matched headless (3, -104, -197, 178, -104); the one difference is blizzard-achievements-tab SKIP, a tab Krowi keeps hidden.
- After the fix, headless navigation 16/16 on Retail and Classic, 0 open; in game on Retail, 09:50: all five layout scenarios 3, the arrows 0.0 px from the strip's middle at every offset, no new Read-GameErrors.ps1 row; Krowi's look: "Looks good".
- Reviews: krowi:taint-reviewer none; /code-review three nits, two fixed (changelog wording, the offset put back when a scenario raises), one left (the sub frame's top follows the list's top, which shares the strip's top on every layout today).

## Follow-ups
None.