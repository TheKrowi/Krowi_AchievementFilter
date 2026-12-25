# Plan: Transmog lines in their place when the items come late
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Features/TransmogSets/Tooltip.lua`: the lookup and what happens when the items come.
- `.claude/tools/headless/run-tests.lua`: four `isolation` scenarios; the tooltip model knows whether it is shown.
- `Tests/README.md`, `docs/backlog.md` (two entries this resolves), `docs/rebuild-suggestions.md` (S-032), `_Packaging/Changelog.md`.

## Order of work
1. The scenarios on the unfixed code, then the fix.
2. Affected suites, lint, reviews, the pull request.
3. The game test, then the merge.

## Risks
- **A tooltip built again over one that moved on:** `transmog-late-items-moved-on`.
- **A tooltip that is built again and again:** the second build finds the items, so it waits for nothing; if one is missing again it waits for the next item event, never in a loop of its own.

## Proof
- On the unfixed code: `transmog-late-items` got "Objectives progress,Collecting data,Head,Chest" with the later section gone, `transmog-late-items-id-button` kept "Collecting data", and `transmog-late-items-moved-on` got the lines in a hidden tooltip and in one with other text. After the fix all four meet their target, on both clients' models.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Brief check run after the build instead of before | the brief's text | none: the skill has the order |
| Taint review: no findings | - | none: nothing to learn from |
| Code review: no scenario holds the owner check and the text check of `IsStillWaitedFor` | `transmog-late-items-moved-on` leaves enough lines for each to decide | `.claude/tools/headless/run-tests.lua` |
| Code review: S-032 still Open | `docs/rebuild-suggestions.md` | none: listed in this plan and missed |
| Code review: the small buttons have headless evidence only | the game test | none: one check |
| Code review: a comment on the owner's achievement no longer true | `Tests/Tooltip.lua`, with the field it explained | none: corrected in place |