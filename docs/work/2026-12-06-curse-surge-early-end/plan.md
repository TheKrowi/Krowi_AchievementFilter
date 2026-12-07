# Plan: Curse Surges that end early, in the Event Timeline
Brief: [brief.md](brief.md). Status: done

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
- Check after: 2026-12-07 | Done when 4 | the phrase "Timeline Rewards Claimed" deleted from CurseForge with its 10 translations, approved by Krowi on 2026-12-06 ("Delete it"): from the main checkout once pulled, `Sync-Localization.ps1 -Export -Delete 'Timeline Rewards Claimed' -Namespace 'Base Namespace'`; until then the import holds back the base namespace. The session that removed the phrase works in a worktree and could not pull the main checkout (12 commits behind) | proven 2026-12-07 (from the main checkout at ce0e2f38: "0 added, 0 changed, 1 deleted"; the report after it shows nothing on CurseForge only and nothing held back)
- Check after: 2026-12-13 | Done when 3 | Krowi's look, on The Coiled Isle with the timeline open, at a surge whose boss another group defeats: its bar cut where the window saw it and the rest faded, before the next release

## Results
- **Probe runs** (2026-12-06, Retail 12.1.7, by Krowi). The first three runs (10:27, 10:31, 10:32) ran `main`'s probe without the new lines: a deploy from another checkout had replaced this branch's `Tests/Scheduler.lua` after its deploy; redeployed and checked in the AddOns folder.
  - Run 1, 10:35:01, on The Coiled Isle (2512), The Broodmother's Nest (8938) scheduled 10:30-11:00, its boss alive: `GetAreaPOISecondsLeft(8938)` 1527 (to the scheduled 11:00:28), the other four nil; `GetAreaPOIInfo(2512, id)` none for all five; `GetAreaPOIForMap(2512)` 1 id, no surge; `GetOngoingEvents` 4 events, none a surge (as in every run: Blizzard's list of events going on never holds the Curse Surges).
  - Run 3, 10:35:46, in Stormsong Valley (942), the same surge still scheduled: every surge's seconds left nil, no marker, no surge among the 4 going on. Away from the island the game says nothing about a surge.
  - Run 2, 10:43:32, on The Coiled Isle, right after Krowi defeated The Broodmother's Nest's boss: `GetAreaPOISecondsLeft(8938)` 1016, still running to the scheduled 11:00:28; no marker, no surge going on; the scheduler's entry for 8938 now `rewardsClaimed` true (false at 10:35:01 and, away from the island, at 10:35:46).
  - Findings: the game exposes no early end, on the island or away (the time left runs to the scheduled end after the kill). What it does expose, from anywhere through `GetScheduledEvents`, is whether the player claimed a surge's rewards, which flips at the player's own kill. So the gate's view (1) as written cannot be built; what can: a surge the player did is marked done, and a tooltip warning for the rest.
  - Krowi, 2026-12-06: inside the zone the surge shows on the map while its boss is alive and goes when it dies; a start countdown of about 3 minutes ("The Looming Mutagenitor Rises") runs from the half hour, so a surge cannot end in its first minutes. The probe then listed every marker and vignette on the island (`c5edf4ca`, `5a5c0f64`):
    - 10:54:24, on the island, The Broodmother's Nest killed, no surge up: no boss vignette; treasures only (7712, 7705, 7714, 7748); area POI 8927 alone.
    - 11:03:21, on the island, The Looming Mutagenitor up, its boss alive: vignette 7414 "Looming Mutagenitor" at 26.4,60.9 (the surge's place 26.7,64.8).
    - 11:12:48, on the island, right after its boss was killed: no 7414; treasures around its place; `GetAreaPOISecondsLeft(8936)` 1060, still to the scheduled 11:30; task quest 96995 "Turn Back the Surge" still on and in its area, so the quest says nothing about the boss.
  - The boss vignettes from the game database (`_lookup_name.ps1 -Table vignette`): 8936 Looming Mutagenitor 7414 (and 7686), 8937 Venom Lancer Ori'kassi 7415, 8938 Vassti, the Exalted Broodmother 7763, 8939 Ss'akrithos 7413, 8940 Malformed Leviathan 7412 (and 7453). The boss's vignette is the sign on the island: there while the boss lives, gone at its death.
  - Whether the boss's vignette is listed from anywhere on the island: Krowi, 2026-12-06: "the vignette is shown from anywhere in the zone if you're in the zone". The gate: Krowi chose "all 3" (brief, Decisions).
- **Build** (2026-12-06, `fb80a9bd`): the `early-end` scenario first recorded today's code ("line 8938, 8938 lit, pin 8938" at every step), then the code. Headless on Retail and Classic: timeline 23 and 9, events 33 and 14, schedules 42 and 1, features 65, memory 10 and 5 (Retail's two open targets are `main`'s), options 32, help 6, all passed; `load-data.lua Both` 0 problems; the snapshot's diff is the five vignette lists; `Check-Repo.ps1 -ChangedOnly` 0 errors. `krowi:taint-reviewer`: no taint, no background job, nothing in the 12.1.7 docs flags the map, vignette or `rewardsClaimed` reads secret; its two notes, a vignette id compared before its secret probe and the map walk and vignette table unprobed, fixed: every read is probed before it is compared.
- **Look** (2026-12-06 11:26, Retail 12.1.7, this branch deployed): The Looming Mutagenitor, 11:00-11:30, its boss killed by Krowi: the tooltip "Done: you claimed its rewards", the row's line on the next surge ("Mlurkkr Massacre: 11:30, in 3 Min"). Krowi: "ok". The cut and faded bar of a surge whose boss died without the player was not seen in game; the headless scenario covers it.
- **Follow-up, rewards claimed is no end** (2026-12-06): Krowi, back after more than 30 minutes away, saw Mlurkkr Massacre 14:00-14:30 shown "Done: you claimed its rewards". The probe (`3234ce5b`, per-event counts) at 16:36: of 29 occurrences per surge over three days, only the running Mlurkkr Massacre (16:30) said claimed, every later one and every other surge's not: the game sets the flag on the running occurrence of a surge whose reward the player already has (Krowi did Mlurkkr Massacre earlier that day), not on the half hour the player did. Krowi: "it was never about the reward, it was about determining if the current occurance is still active or not". The claimed signal is gone: no check mark, no "Done", never over; `early-end` re-recorded ("claimed: line 8938, 8938 lit, pin 8938"); the phrase "Timeline Rewards Claimed" removed from the 11 locale files.
- **Follow-up, confirmed end** (2026-12-06, after [#493](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/493)): arriving on the island with the window open, its draw could run before the game sent the island's vignettes, and one missing check ended a living surge for the session. Krowi: "change": a surge is over only when its boss is missing on two checks 30 s apart while on the island; the cut stays at the first, and a boss seen in between clears it. `early-end` recorded the old behaviour first (one check ended it, and it stayed ended after the boss showed), then the fix; timeline 23 and 9, events 33 and 14, memory 10 and 5 pass headless; `Check-Repo.ps1` 0 errors.