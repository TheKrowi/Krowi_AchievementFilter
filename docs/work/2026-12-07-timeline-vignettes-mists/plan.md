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

## Follow-ups
none