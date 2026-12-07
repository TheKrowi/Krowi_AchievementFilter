# Plan: a Curse Surge shows over sooner
Brief: [brief.md](brief.md), signed by Krowi on 2026-12-07 with option (1).

## Files
- `Features/EventReminders/Timeline/Timeline.lua`: the boss check (`CheckOccurrence`, `CheckEnded`), the game source's `BossUp` (also says whether the game lists any vignette), the window's `OnShow`/`OnHide` (the vignette listener and the one-shot confirm timer).
- `Tests/Timeline.lua`: the `early-end` model gets `othersListed` and an event fire; a new scenario `fast-end` for the brief's cases.
- `.claude/tools/Check-Repo.jobs`: the listener and the timer, "only while the event timeline window is shown".
- `_Packaging/Changelog.md`: one line.

## Order
1. Test first: `fast-end` recorded on today's code.
2. The code: `BossUp` returns `up, listed`; a boss up marks the occurrence seen and takes back an end; a boss missing ends it at once when it was seen up or other vignettes are listed, else the 30 s second check, which a one-shot timer runs at its time; `VIGNETTES_UPDATED` while shown runs the check and redraws only when it changed something.
3. `Recorded` = `Target`; suites `timeline`, `events`, `memory`, `features` on Retail and Classic; `Check-Repo.ps1`; `krowi:taint-reviewer`; `/code-review`.
4. Deploy to Retail; Krowi's look on The Coiled Isle.
5. PR, merge.

## Decided by the session
- No throttle on the listener: `VIGNETTES_UPDATED` fires when the list of vignettes changes, not every frame, and with no surge going on on the player's map the check reads nothing from the game.
- The confirm timer waits `confirmAfter + 1` s: the realm's clock counts whole seconds, so a timer of exactly 30 s can read 29.

## Results

## Follow-ups