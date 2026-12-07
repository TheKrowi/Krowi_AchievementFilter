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
- **Test first** (`fd8b2ca5`): `fast-end` recorded today's code: the vignette update changed nothing, a kill showed only on the second draw 30 s after the first miss, an end stayed after the boss showed again.
- **Fix** (`54b6cc48`), then the review's findings (`fd77c6fa`): `/code-review` found that a boss seen alive stayed "seen" after leaving the island (a return then ended the surge at once, the arrival race again), that a miss found by a vignette update got no on-time second check, and that any vignette, not only the island's, counted as "the island's vignettes are in". Fixed: off the island, at a loading screen (`PLAYER_ENTERING_WORLD` while shown) and when the window hides the seen bosses are forgotten; the update schedules the second check; only a vignette with a position on the surge's map counts; the vignette list is probed with `canaccesstable`. `fast-end` gained the leave-and-return and loading-screen steps.
- `early-end`'s Target changed with (1): "boss gone, first check" and "missing again" (after "back") now end the surge at once; the brief's Done when 1 was corrected to match on 2026-12-07.
- Headless, Retail and Classic: timeline 24 and 9, events 33 and 14, memory 10 and 5 (Retail's two open targets are `main`'s), features 65 and 65, all passed; `Check-Repo.ps1 -ChangedOnly` 0 errors, one warning: no changelog line. The Event Timeline is new in the unreleased 107.2, whose Added line ("a Curse Surge whose boss is down shows as over while you are on The Coiled Isle") still describes it, so no line is added.
- Deployed to Retail on 2026-12-07 (2 files over `main`'s build).
- `krowi:taint-reviewer` on both commits: no taint or secret-value problem; its note that each vignette update while the window is shown makes a closure per surge id in `FromScheduler` is covered by the listener's `Check-Repo.jobs` line (only while the window is shown).
- **Krowi's look** (2026-12-07, Retail, The Coiled Isle): "Looks right". `Read-GameErrors.ps1` after the `/reload` (written 10:00): 0 rows for the addon.

## Follow-ups