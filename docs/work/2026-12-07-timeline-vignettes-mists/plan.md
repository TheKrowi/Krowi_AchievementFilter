# Plan: no Lua error on Mists when the Event Timeline closes

From the signed [brief](brief.md).

## Reproduction (before the fix)
- In game, Mists: `Read-GameErrors.ps1 -Client Classic -Hours 0 -All`, entry 1: `KrowiAF_EventTimeline:UnregisterEvent(): Attempt to unregister unknown event "VIGNETTES_UPDATED"` at `Features/EventReminders/Timeline/Timeline.lua:1846`, x26, session 798, 2026-12-07 17:03, from `Tests/Timeline.lua:388` (`Prepare`'s toggle).
- Headless: the `show-hide-classic` scenario, `Recorded` the error (step 1 below).

## Files that change
- `.claude/tools/headless/run-tests.lua`: `TimelineFrameModel` takes the client; `RegisterEvent`/`UnregisterEvent` raise the game's message for an event the client lacks (`VIGNETTES_UPDATED` off Retail); `Show`/`Hide` run their script protected, as the game sends a script's error to the error handler.
- `Tests/Timeline.lua`: kind `ShowHide`, scenarios `show-hide` (RetailOnly) and `show-hide-classic` (ClassicOnly).
- `Features/EventReminders/Timeline/Timeline.lua`: the hide handler unregisters under `IsMainline`.

## Order
1. Model and scenarios; `Recorded` on Classic the error; headless `timeline` Retail and Classic: only the new scenarios added, nothing else changed. Commit.
2. The fix; `Recorded` = `Target`; headless `timeline`, `Check-Repo.ps1 -ChangedOnly`. Commit.
3. In game (brief, Rollout 3).
4. `krowi:taint-reviewer`, `/code-review`, PR, merge.

## Risks
- The scenario calls `OnHide` while the window shows, then `OnShow`: the ticker is cancelled and made again, the hold lifted and set again; the next `Prepare` or the suite's `Restore` hides it the normal way.
- The model's protected `Show`/`Hide` could hide a script error another scenario used to surface as a FAIL: the model keeps the errors and the suite reports any left over as a failing line.

## Results
- Headless (`be145a3b`): `timeline`, `tracking`, `events`, `memory`, `popups` on Retail and Classic, no FAIL; `show-hide-classic` recorded the error at `82814197` and passes with no error after the fix.
- `Check-Repo.ps1 -ChangedOnly`: 0 errors, 1 warning (no changelog line, as the brief decided). `krowi:taint-reviewer`: no findings. `/code-review`: three minor notes, listed in the PR.
- In game, Mists 5.5.4, before-run (2026-12-07 17:56, `82814197` deployed): `timeline` 17 passed, 1 failed, 2 skipped; `tracking` 15 passed, 1 failed; the two FAILs are `live-lua-errors` (the error x53); `show-hide-classic` gave the recorded error, same as headless. A first try at 17:55 ran on the older build left in the client (the deploy had been cut off) and failed the same two lines.
- In game, Mists, the fix (17:58, `be145a3b`): `timeline` 18 passed, 0 failed, 2 skipped; `tracking` 16 passed, 0 failed; `show-hide-classic` "hide: ok; show: ok"; no Lua error of this session; BugGrabber's only KAF row is the before-run's (session 802), not bumped.
- In game, Retail 12.1.7, the fix (18:01): `tracking` 17 passed, 0 failed; `timeline` 33 passed, 1 failed, 2 skipped: the failure is `live-untracked-click` ("the kit's click landed and changed nothing"), which failed the same way on 2026-12-06 before this change (`docs/work/2026-12-06-foreground-cost/plan.md`, the saved-data owners matrix); `show-hide` passes; no Lua error.
- Krowi's KAF saved files and `AddOns.txt` restored on both clients after the runs; both clients hold this branch.

## Follow-ups
none (the Retail `live-untracked-click` FAIL predates this work and is not part of it)