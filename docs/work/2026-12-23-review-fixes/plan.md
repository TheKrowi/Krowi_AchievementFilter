# Plan: The arrow keys in the search box give no error before a search
Brief: [brief.md](brief.md). Status: done

## Files that change
`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua`, `.claude/tools/headless/run-tests.lua`, `_Packaging/Changelog.md`

## Order of work
The fixes were built and tested in game first; the test and this folder were added before the merge. A departure from test first, made good by running the test against `main` without the fixes.

## Risks
A guard that stops too early would sell, buy or show less than asked: the uninterrupted cases in the proof cover that.

## Proof
- `run-tests.lua "$PWD" loader`: 18 passed, 0 failed on both clients. With the fix taken out: `search-arrows-without-results` fails with `before=error,error` on both.
- In game: 2026-12-23, suites menu, navigation, filters and escape: Retail 77 passed, 0 failed; Mists 75 passed, 0 failed; the arrow keys by hand on both.

decided: the `loader` suite headless and the arrow keys by hand, because no in-game suite runs `OnKeyDown`.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None | - | none: correctness and taint were both clean |