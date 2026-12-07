# Brief: a Curse Surge shows over sooner after its boss dies, without reopening the timeline
Asked by Krowi (maintainer), 2026-12-07. Source: idea, playing with [2026-12-06-curse-surge-early-end](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-06-curse-surge-early-end/brief.md).
Status: done (2026-12-07; signed by Krowi, 2026-12-07: "Sign")

## What you want and why
Krowi killed a surge's last boss on The Coiled Isle and the Event Timeline kept showing the surge as going on. Two complaints: the 30 s KAF waits before it calls a surge over is long when you killed the boss yourself, and the window seemed not to update until it was closed and opened again. The outcome: right after the boss dies, the open timeline shows the surge over (its bar cut and faded, the row's line and the Shift click on the next surge) on its own.

## Done when
1. A `timeline` scenario records today's timing first (`Recorded`), then the fix (`Target`), for each case below; after the fix `Recorded` equals `Target`. Evidence: `run-tests.lua timeline` headless, Retail and Classic.
   - Window open while the boss lived, then the boss is gone: over at the next re-check (the vignette update), not 30-60 s later.
   - Window opened after the kill, the island's vignettes already in: over at that first draw.
   - Arriving on the island with the window open, vignettes not yet sent (the race of 2026-12-06): still not over on one missing check; over 30 s later only if the boss is still missing.
   - A boss missing once and then back (`missing once`, `back` of `early-end`): still not over. Once seen back, a later miss (`missing again`) ends it at once, as (1) says; this line read "still not over" for all three steps at the signature, corrected the same day to match the chosen option.
2. In game on Retail, at Krowi's look: with the timeline open on the island when a surge's boss dies, the surge shows over within a few seconds without closing the window. Evidence: Krowi's word, `Read-GameErrors.ps1` after the `/reload` with no new or bumped row.
3. `Check-Repo.ps1` 0 errors; `krowi:taint-reviewer` finds no new taint; the vignette listener runs only while the timeline is shown, and allocates nothing on an update that cannot change a surge (a `memory` scenario or a `Check-Repo.jobs` line with its reason).

## Root cause
- The timeline checks the boss only when it draws, and while it is shown it draws every 30 s (`Features/EventReminders/Timeline/Timeline.lua:1767`, `C_Timer.NewTicker(30, Render)`). Nothing redraws it when the island's vignettes change.
- A surge ends only after a second check at least 30 s after the first miss (`Timeline.lua:521-565`, `confirmAfter = 30`, Krowi's call on 2026-12-06 against the arrival race). With the ticker, the first miss lands 0-30 s after the boss dies and the confirm one tick later: **30 to 60 s** with the window open, not 30.
- A reopen draws at once (`OnShow`, `Timeline.lua:1766`): once 30 s have passed since the first miss, that draw confirms. So a reopen ends the surge sooner than waiting does, which reads as "it only updates on reopen". BugGrabber holds no error from the timeline's draw (log written 2026-12-06 22:00), so the ticker itself does not stop.

## Decisions
- **How soon a surge shows over** (Krowi's call: it changes the 30 s you chose on 2026-12-06).
  - **(1) Recommended: at once, when KAF can trust the miss.** While the timeline is shown it re-checks when the game updates the island's vignettes. A boss missing counts at once when the window saw it alive during this surge, or when the game already lists other vignettes on the island (treasures and the like, so the island's vignettes are in). Only when neither holds, on arriving, does the 30 s second check stay, and that check runs at its 30 s, not at the next 30 s tick. A surge KAF ended is taken back if its boss shows again during the surge. You see: kill the boss with the window open, the bar cuts within a second or two; open it after the kill, it is cut on opening. Cost: more logic in the check, and the "other vignettes listed" sign is unproven until your look on the island.
  - **(2) The smallest: keep the 30 s rule, drop the extra wait.** The window re-checks on the vignette update and runs the second check at exactly 30 s. You see: the surge shows over 30 s after the kill, never 60, and without reopening. Cost: the 30 s you call long stays.
  - Without a decision the timeline keeps showing a finished surge for 30-60 s.
  - **Answer** (Krowi, 2026-12-07): "(1) At once".
- **Where the vignette updates are heard** (decided by the session): the game's vignette update event, registered when the timeline shows and unregistered when it hides, and read only when a surge on the player's map is past its first 5 minutes and not yet over; no new ticker, nothing heard with the window closed. The 2026-12-06 rule "read only while the window draws" becomes "only while the window is shown".

## Rollout
1. Test first: the `early-end` scenario's model gets the vignette update and a clock; `Recorded` today's timings.
2. The fix in `Timeline.lua`; headless suites (`timeline`, `events`, `memory`, `features`), lint, `krowi:taint-reviewer`, `/code-review`.
3. Deploy to Retail; Krowi's look on the island (the gated step for GUI work).
4. PR, merge. The full in-game suites run at the release gate.

## Undo
Revert the PR. Nothing is saved: KAF remembers ended surges for the session only.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: a new event listener on an addon frame, no Blizzard frame touched; every vignette read keeps its secret probes (`Timeline.lua:61-85`).
- Every client the TOCs claim: Retail only (the surges are Retail's); Mists has no world events; KAF does not load on Forever.
- Blizzard API changes: `VIGNETTES_UPDATED` is in the 12.x docs (`wow-ui-source/live`, `VignetteInfoDocumentation.lua:117`).
- Other addons on the same frames, plugins and skins: none, the timeline's own window.
- Saved variables and migrations: none.
- Every locale, player-facing text: no new text (the tooltip's "Ended early" stays); a changelog line.
- Embedded libraries, data snapshots, headless pipeline: none.
- Background jobs that allocate: the listener is one, only while the window is shown; covered by Done when 3.

### Rules nothing enforces
- Run only the suites the change can affect.
- Krowi's look before a GUI merge.

## Needs you
- The decision above, then the signature.
- The look in game on Retail: the timeline open on The Coiled Isle when a surge's boss dies (the session says when the build is in).

The signature covers: the branch `fix/2026-12-07-surge-end-delay`, deploys to Retail, headless suites and lint, the push, the PR and its merge.

## Out of scope
- Hearing a kill with the timeline closed (a background listener).
- Other events that end early.