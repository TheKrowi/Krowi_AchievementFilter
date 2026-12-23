# Brief: The arrow keys in the search box give no error before a search
Asked by Krowi. Source: a review of the addons on 2026-12-23, asked for together with its fixes.
Status: done, signed (agent, 2026-12-23)

## What you want and why
Up or Down in the search box before anything was searched gave a Lua error.

## Done when
1. Up and Down without results do nothing. Evidence: the `loader` scenario `search-arrows-without-results` on Retail and Mists; in game on both.
2. With results shown they still walk the results. Evidence: the same scenario; in game, 3 Down and 1 Up select result 3.

## Root cause
`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua`, `OnKeyDown`: `#self.Results` while `self.Results` is nil until the first search.

## Decisions
None for Krowi: each fix makes the addon do what its own text already says. Decided by the session, because each keeps the change small or does what the game already does:
- A fix merges when it ran in game; a part of it that could not be reached there is proven by its test alone, and *Done when* says so.
- Results of an earlier search that are no longer shown: the arrows do nothing until the preview shows again.

Brief check: 2026-12-23, Sonnet, 9 cases, 0 conflicts, 1 gaps: each fixed in the text or answered under *Decisions*. Run again on the revised text: 11 cases, 0 conflicts, 0 gaps

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout.
- None beyond the kit's list: the change is an early return in the addon's own frame, read from a frame of its own.
- Every client the TOC claims, other addons on the same frames, saved variables, locales, data snapshots: checked, no change beyond what is named above; no text shown in game changes.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- The release.