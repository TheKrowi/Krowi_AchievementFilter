# Brief: Curse Surges that end early, in the Event Timeline
Asked by Krowi (maintainer), 2026-12-06. Source: idea, at the map pins' look ([#482](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/482)).
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "Sign")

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
- **The gate, answered** (Krowi, 2026-12-06, after the probe; `plan.md`, Results). The game shows no early end through the scheduler, the surge's time left or its quest, but on The Coiled Isle its boss's vignette is there while the boss lives and gone once it is defeated, and Krowi: "the vignette is shown from anywhere in the zone if you're in the zone". The scheduler also says, from anywhere, whether the player claimed a surge's rewards. Krowi chose "all 3":
  - (1) On the island, a surge going on whose boss's vignette is missing from 5 minutes after its scheduled start (the start countdown is about 3) is over: its bar ends where KAF saw that and the rest fades, its tooltip says so, the row's line and the name's Shift click move to the next surge; remembered for the session.
  - (2) Anywhere, a surge whose rewards the player claimed gets a check mark and counts as over for the line and the Shift click. Withdrawn the same day: the game sets that flag on every running occurrence of a surge whose reward the player already has, so it says nothing about whether this one is still on; Krowi: "it was never about the reward, it was about determining if the current occurance is still active or not" (`plan.md`, Results).
  - (3) Away from the island, a surge going on that KAF has not seen end keeps its 30 minutes, and its tooltip says it can end early, which only The Coiled Isle shows.
  The vignettes are read only while the timeline is shown, at its draw: no background job.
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