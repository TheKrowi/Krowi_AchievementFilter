# Plan: Curse Surges that end early, in the Event Timeline
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Tests/Scheduler.lua`: the probe's first lines, the player's map and the five surges' map markers and time left.
- After the gate: `Features/EventReminders/Timeline/Timeline.lua` (and, if the signal is read outside the window, `Features/EventReminders/Data/EventScheduler.lua`), `Tests/Timeline.lua`, the locale files, `_Packaging/Changelog.md`. Set at the gate.

## Order of work
1. The probe's lines; deploy to Retail.
2. Krowi's three runs; read them with `Read-GameTests.ps1`; the findings here.
3. The gate: Krowi chooses the view.
4. Test first: a `timeline` scenario on a model of the signals, `Recorded` today's 30 minutes, `Target` the view; then the code.
5. Headless suites, lint, taint review; deploy; Krowi's look.
6. PR, merge.

## Risks
- A probe run in combat or with the world map open: the suite's own `Ready` check refuses.
- Secret values on the map markers: each read in `pcall`, reported as text only.
- The runs' timing: run 3 needs a surge whose boss is down and whose scheduled half hour is not over.

## Proof
- Done when 1: the three runs' lines, quoted here.
- Done when 2: Krowi's choice, in the brief.
- Done when 3, 4: set at the gate.

## Follow-ups
None yet.

## Results
- **Probe runs** (2026-12-06, Retail 12.1.7, by Krowi). The first three runs (10:27, 10:31, 10:32) ran `main`'s probe without the new lines: a deploy from another checkout had replaced this branch's `Tests/Scheduler.lua` after its deploy; redeployed and checked in the AddOns folder.
  - Run 1, 10:35:01, on The Coiled Isle (2512), The Broodmother's Nest (8938) scheduled 10:30-11:00, its boss alive: `GetAreaPOISecondsLeft(8938)` 1527 (to the scheduled 11:00:28), the other four nil; `GetAreaPOIInfo(2512, id)` none for all five; `GetAreaPOIForMap(2512)` 1 id, no surge; `GetOngoingEvents` 4 events, none a surge (as in every run: Blizzard's list of events going on never holds the Curse Surges).
  - Run 3, 10:35:46, in Stormsong Valley (942), the same surge still scheduled: every surge's seconds left nil, no marker, no surge among the 4 going on. Away from the island the game says nothing about a surge.
  - Run 2, 10:43:32, on The Coiled Isle, right after Krowi defeated The Broodmother's Nest's boss: `GetAreaPOISecondsLeft(8938)` 1016, still running to the scheduled 11:00:28; no marker, no surge going on; the scheduler's entry for 8938 now `rewardsClaimed` true (false at 10:35:01 and, away from the island, at 10:35:46).
  - Findings: the game exposes no early end, on the island or away (the time left runs to the scheduled end after the kill). What it does expose, from anywhere through `GetScheduledEvents`, is whether the player claimed a surge's rewards, which flips at the player's own kill. So the gate's view (1) as written cannot be built; what can: a surge the player did is marked done, and a tooltip warning for the rest.