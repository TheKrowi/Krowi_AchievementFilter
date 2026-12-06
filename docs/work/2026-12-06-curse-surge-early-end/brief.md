# Brief: Curse Surges that end early, in the Event Timeline
Asked by Krowi (maintainer), 2026-12-06. Source: idea, at the map pins' look ([#482](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/482)).
Status: signed (Krowi, 2026-12-06: "Sign")

## What you want and why
Blizzard's event scheduler gives every Curse Surge 30 minutes, but a surge is over once its boss is defeated, often well before. The timeline then shows a surge as going on that is done: its bar, the row's line ("The Malformed Leviathan until 10:30") and the name's Shift click all point at a surge that is gone. Krowi: this can only be checked inside the zone. The timeline should make clear when a surge is over, or may be.

## Done when
1. The in-game check has answered, on Retail, from inside The Coiled Isle and from away from it, while a surge's boss is alive and after it was defeated: which of the game's signals tell that a surge is over (the scheduler's list of running events, the surge's map marker, its time left, its rewards claimed), and which of them work away from the zone. Evidence: `/kaftest scheduler` runs, read with `Read-GameTests.ps1`, written in `plan.md`.
2. Krowi has chosen the view from what the check found (Decisions, the gate).
3. The chosen view works headlessly through the `timeline` suite's model of those signals, and in game at Krowi's look.
4. `Check-Repo.ps1` 0 errors; every new text in all 11 languages; `krowi:taint-reviewer` finds no new taint; no background job allocates when nothing changed (`memory` suite, `Check-Repo.jobs`).

## Decisions
- **The check comes first** (Krowi, 2026-12-06: "brief with the in-game check first"). The game-only `scheduler` probe (`Tests/Scheduler.lua`) records the scheduler's running events with their rewards claimed, each surge's map marker and time left; the session adds the player's map to its lines if they lack it. Three runs: in the zone with a surge's boss alive, in the zone right after it is defeated, and away from the zone while a surge whose boss is down still has scheduler time left.
- **The gate: the view** (Krowi's call, once the check has answered). The options the session will put, each only where the check shows it can work:
  - (1) A surge KAF knows is over: its bar ends where KAF saw it end and the rest fades, its tooltip says "Ended early", the row's line and the name's Shift click move to the next surge.
  - (2) A surge KAF cannot know about: the bar keeps its 30 minutes and its tooltip says it ends early once its boss is defeated, which KAF sees only on The Coiled Isle.
  - (3) A check mark on a surge whose rewards the player claimed.
  If the scheduler's running events say it from anywhere, (1) covers every case and (2) is not needed; if only the zone can tell, (1) holds only for what KAF saw while there.
- **Where KAF remembers a surge it saw end** (decided by the session, if (1) is chosen): in memory for the session only, nothing saved: a surge's next start is 2.5 hours later, so nothing older matters.

## Rollout
1. The probe's runs (Krowi plays them; the session reads them).
2. The gate: Krowi chooses.
3. Build, test first: a `timeline` scenario on a model of the signals records today's full 30 minutes as `Recorded` and the chosen view as `Target`.
4. Headless suites, lint, taint review; deploy to Retail; Krowi's look.
5. PR, merge. The full in-game suites run at the release gate.

## Undo
Revert the PR; the probe's runs change nothing in the game.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint: the scheduler probe already records whether reading the scheduler fires Blizzard's reminder code tainted (`docs/work/2026-10-21-event-scheduler`); any new read in the feature goes the scheduler reader's existing way.
- Secret values: map markers and their time left can turn secret under map restrictions; each read is probed with `canaccesstable`/`canaccessvalue` and skipped cleanly.
- Background work: a new read of the signals runs only while the timeline is shown, or inside the reminders' existing 300 s watcher, never a new ticker.

### Rules nothing enforces
- The full in-game suites run at the release gate, not for this change.

## Needs you
- The signature.
- Three `/kaftest scheduler` runs in game at the moments above (the session says when it is ready and what to do), then the choice of view.
- The look in game on Retail.
The signature covers: the branch `feature/2026-12-06-curse-surge-early-end`, the probe's change, deploys to Retail, headless suites and lint, the push, the PR and its merge.

## Out of scope
- Other events that can end early (Siege on Dragonbane Keep and the like): the same signals may serve them later.
- Mists: it has no world events.