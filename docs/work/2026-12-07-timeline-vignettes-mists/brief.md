# Brief: no Lua error on Mists when the Event Timeline closes
Asked by Krowi (maintainer), 2026-12-07, through the saved-data owners session, whose in-game matrix on Mists found it. Source: `Read-GameErrors.ps1` on Mists after the [2026-12-07-saved-data-owners](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-07-saved-data-owners) runs; a regression of [#510](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/510) ([2026-12-07-surge-end-delay](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-07-surge-end-delay)), on `main`, not released.
Status: done (2026-12-07; signed by Krowi, 2026-12-07: "Sign")

## What you want and why
On Mists every close of the Event Timeline window gives a Lua error, `Attempt to unregister unknown event "VIGNETTES_UPDATED"` (BugGrabber counted 26 during the matrix run), and the in-game `timeline` and `tracking` suites fail on their `live-lua-errors` step for it. The outcome: on Mists the window opens and closes without an error; Retail behaves as today.

## Done when
1. A `timeline` scenario shows and hides the window through its own scripts on each client: `Recorded` today's behaviour first (the error on Mists), then the fix (`Target`, no error); after the fix `Recorded` equals `Target`. Evidence: `run-tests.lua timeline` headless, Retail and Classic; the headless model knows `VIGNETTES_UPDATED` only on Retail and raises the game's error elsewhere.
2. In game on Mists: `Run-GameTests.ps1 timeline, tracking` with no FAIL, and `Read-GameErrors.ps1` after the `/reload` with no new or bumped row. On Retail: the same two suites pass, so Retail is unchanged.
3. `Check-Repo.ps1` 0 errors; the `Check-Repo.jobs` lines for `Timeline.lua` stay true; `krowi:taint-reviewer` and `/code-review` find nothing new.

## Root cause
- The window's show handler registers `VIGNETTES_UPDATED` and `PLAYER_ENTERING_WORLD` only on Retail (`Features/EventReminders/Timeline/Timeline.lua:1831-1834`, `if addon.Util.IsMainline`), but its hide handler unregisters both on every client (`Timeline.lua:1846-1847`).
- Mists does not know `VIGNETTES_UPDATED`. The proof is the game: `Read-GameErrors.ps1 -Client Classic` holds `KrowiAF_EventTimeline:UnregisterEvent(): Attempt to unregister unknown event "VIGNETTES_UPDATED"` at `Timeline.lua:1846`, x26, session 798, 2026-12-07 17:03, from `Tests/Timeline.lua:388`'s toggle. The 5.5.x generated API docs agree (`wow-ui-source/classic/.../VignetteInfoDocumentation.lua` lists no event; `live`'s has it at `:117`). Blizzard's `VignetteDataProvider.lua`, loaded on Mists by `Blizzard_SharedMapDataProviders_Mists.toc`, does register it; whether Mists' maps ever add that provider was not checked, and does not change the game's answer above.
- `PLAYER_ENTERING_WORLD` exists on every client, so only the first line errors, but the error stops the rest of the hide handler: `seenUp` is not wiped and `HoldBack(false)` (`Timeline.lua:1849`) is not called. Derived from the handler, not seen in game: on Mists the event pop-ups' hold would then stay on after the window closes, until it opens and closes again.
- Why the earlier work missed it: its brief judged the change Retail only ("Mists has no world events"), and the headless frame model's `RegisterEvent`/`UnregisterEvent` do nothing on any client (`.claude/tools/headless/run-tests.lua`, `TimelineFrameModel`).

## Decisions
- **The fix** (decided by the session): the hide handler unregisters the two events under the same `IsMainline` test as the show handler registers them. No decision for Krowi: nothing a player sees changes except the error going away.
- **The scenario** (decided by the session): calls the window's hide and show scripts under `pcall`, since in the game an error in a script goes to the error handler, not to whoever hid the window; two scenarios with the suite's `RetailOnly`/`ClassicOnly`, one per client, as their `Recorded` differ. The headless model does as the game: `RegisterEvent`/`UnregisterEvent` raise the game's message for an event the client lacks, and `Show`/`Hide` run their scripts protected, so the error skips the rest of the handler but does not reach the caller, and the suite's other scenarios run on as in game.
- **The before-run** (decided by the session): the repo asks for the in-game suite green before a GUI fix; here the bug itself makes it red on Mists. The matrix run that found it cannot be re-read (Krowi's saved files were restored after it, so `Read-GameTests.ps1` shows 2026-12-06's runs), so the session runs `timeline, tracking` on Mists on `main` first: the only FAIL lines expected are the two `live-lua-errors`; any other FAIL is listed here before the fix goes in.

## Rollout
1. Test first: the scenario and the headless model's per-client events, `Recorded` the error on Classic; headless `timeline` on both clients shows only the new Classic scenario changed; commit.
2. The fix; `Recorded` set to `Target`; headless `timeline`, lint.
3. In game, after the other session frees the Battle.net account (`Send-GameInput.ps1 -State` first), with Krowi's KAF saved files and `AddOns.txt` backed up before and restored after: on Mists the before-run on `main`'s build (already deployed), then deploy the branch and `Run-GameTests.ps1 timeline, tracking`, `Read-GameErrors.ps1`; then Retail the same with the branch; `main` redeployed to both at the end.
4. `krowi:taint-reviewer`, `/code-review`, PR, merge.

## Undo
Revert the PR. Nothing is saved.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: event registration on KAF's own frame; no Blizzard frame touched.
- Every client the TOCs claim: the bug is Mists (and any Classic client with achievements); Retail keeps its listener; KAF does not load on Forever.
- Blizzard API changes: `VIGNETTES_UPDATED` is Retail's only (above).
- Other addons on the same frames, plugins and skins: none, the timeline's own window.
- Saved variables and migrations: none.
- Every locale, player-facing text: no text; no changelog line, since the error never shipped (the Event Timeline is in unreleased 107.2).
- Embedded libraries, data snapshots, headless pipeline: the headless frame model of the timeline suite learns which events exist per client; no data change.
- Background jobs that allocate: none new; the `Check-Repo.jobs` lines ("Retail, only while the event timeline window is shown") become exactly true.

### Rules nothing enforces
- Run only the suites the change can affect.
- Ask before a client start when there was input in the last 5 minutes; one client at a time across sessions.

## Needs you
- The signature. Nothing else: no look is needed, as nothing on screen changes.

The signature covers: the branch `fix/2026-12-07-timeline-vignettes-mists`, deploys to Mists and Retail, the in-game runs above, headless suites and lint, the push, the PR and its merge.

## Out of scope
- Other Retail-only events or API in the event reminder files; a lint rule for event names per client (a follow-up if this repeats).