# Brief: Less work per filter toggle, sort and search
Asked by Krowi (maintainer), 2026-12-06, from a comment on row 14 of the [deep dive's findings](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe), there marked "Fold into rebuild". Source: idea; [docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md) row 55.
Status: draft

## What you want and why
The deep dive found three places where the window does more work than it needs while the player waits: a filter change recounts the whole tab, fetching each achievement twice and making about 10 MB of garbage; a sort by Completion or Points asks the game once per comparison; search scans every achievement on every keystroke. The player feels a stutter on a filter click on the big tabs, on some sorts and while typing in the search box. Krowi wants it looked at on its own, not left for the [rebuild](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P): is it worth fixing now, and what is the smallest fix that takes the stutter away?

## Today, measured again on `main` (c34d311a, 2026-12-06)
Headless, on the whole-addon load the `filters` suite uses (`options-env.lua`), with the game's answers precomputed, so the numbers are the addon's own work. The obtainable state was switched off for this, since the model has no seasons or calendar. Milliseconds are the desktop Lua's, not the game's: only the calls and the garbage carry over.

| Path | Retail | Mists |
|---|---|---|
| Filter toggle, Expansions tab recounted | 8,543 listings, 16,216 game calls, 11.9 MB garbage | 2,555 listings, 4,692 calls, 3.6 MB |
| Filter toggle, Events / PvP / Specials | 1,164 / 919 / 1,182 listings, 1.2 to 1.6 MB each | 213 / 403 / 388 listings, 0.3 to 0.5 MB |
| Sort 500 rows by Completion | 8,780 calls, 1.9 MB | 8,498 calls, 1.9 MB |
| Sort 500 rows by Points | 7,992 calls, 1.7 MB | the same |
| Sort 500 rows by Name | 9,194 calls, 20 KB | 9,262 calls, 20 KB |
| Search keystroke (3 letters or more) | 8,789 achievements scanned, 0.7 to 1.3 MB | 2,752 scanned, 0.2 to 0.3 MB |
| Search keystroke with criteria search on | 2.9 MB; the first one builds the criteria table, 26,367 calls and 6.4 MB | 0.8 MB; the first one 1.7 MB |

The search rows are worst cases: in the model every name matches, so they include building and sorting every result.

In game only one figure exists, from before the filter fixes: a whole-tab recount took 164 ms for 10,343 rows on Retail ([toast work](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-10-25-toast-script-too-long/plan.md), 2026-10-25), about 16 µs a row. By that rate a toggle on Expansions is about 135 ms on Retail (8 frames at 60 fps) and about 40 ms on Mists. These are estimates; the before-run (Rollout 2) measures them.

**Where the calls and the garbage come from.** Of the Expansions recount's 16,216 calls on Retail, 8,543 are `Filters.Validate`'s fetch (one per listing) and 7,673 the count's second fetch of every listing that passes the filters (`Globals.lua:72`); nothing else asks. The same run with the two halves of the fix patched into the scratch script, each alone and both (no repo code changed):

| Path, Retail | Today | One flags object per value | Validate's info table not built | Both |
|---|---|---|---|---|
| Expansions recount | 11.9 MB | 8.4 MB | 4.2 MB | 0.6 MB |
| Sort 500 by Completion / Points | 1.9 / 1.7 MB | 0 / 0 | unchanged | 0 / 0 |
| Search keystroke | 0.7 to 1.3 MB | unchanged | unchanged | unchanged (lower-cased names and descriptions) |

On Mists both together take the Expansions recount from 3.6 MB to 0.3 MB.

## Root cause
- `addon.GetAchievementInfo` builds a new flags object on every call (`Globals.lua:110`, `Objects/Flags.lua:13`), so every caller pays for one whether it reads the flags or not. Nothing writes to a flags object after it is made: its three fields are read only (`Data/AchievementCache.lua:72, 92`, `Data/SavedData/AchievementData.lua:61-81`).
- The count path fetches each listed achievement twice: `Filters.Validate` builds a table of 17 fields plus a date table through `addon.GetAchievementInfoTable` (`Filters.lua:314`, `Globals.lua:127`) and reads three of them; then `addon.GetAchievementNumbers` asks the game again for the same achievement's earned state (`Globals.lua:72`).
- A filter toggle marks every tab for a recount (`Gui/WindowFrames/FilterButton/FilterButtonMixin.lua:75-83`), and the categories frame then recounts every top-level category of the shown tab (`Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua:81-95`). The Summary reuses those counts on a toggle; it recounts only categories that have none (`Gui/WindowFrames/SummaryFrame/SummaryFrameMixin.lua:269`).
- The sort comparators ask the game for both rows on every comparison (`Filters.lua:433-490`), about 2 n log n calls.
- The search box searches on every text change past the minimum length (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:293`), lower-casing each name and description again (`:110-111`).

## Decisions
**1. Fix now, or keep it for the rebuild?**
- **(a) Fix now, the smallest fix (recommended).** One shared flags object per flags value, and one fetch per listing in the count path. What a player notices: on Retail, a filter click on Expansions asks the game half as often (8,543 calls instead of 16,216) and makes about 0.6 MB of the addon's own garbage instead of 12 MB (headless), so the window should stall noticeably less; the in-game before and after runs say how much. Every other caller of `addon.GetAchievementInfo` gets cheaper as well: a sort by Completion or Points makes no garbage, and so do the earn refresh and the world map button's counts. On Mists, the same change at about 30 % of Retail's work, where today's stall is short. Nothing looks different. Cost: three files of shared code, one PR, and about 45 minutes of client time (before and after, on Retail and Mists).
- **(b) Keep it for the rebuild.** Nothing changes for players until then. The rebuild plan starts with the window shell and keeps the data layer "from today"; no phase lists the count path, and the plan ends between late summer and autumn 2027.
- Recommendation: (a). The fix sits in code the rebuild keeps, so it is not thrown away, and it is small.

**2. The wider fix: sort keys and a search pause.** Only if 1 is (a).
- **(a) Not in this item; decide on in-game numbers (recommended).** The before and after runs also time a sort by Completion and by Points on the biggest category and one search keystroke, on Retail and Mists. If one of them takes longer than a frame (17 ms) after this fix, it comes back as its own brief with those numbers.
- **(b) Include them now.** Sorting asks the game once per row instead of per comparison: 500 calls for 500 rows instead of 8,800, and it looks the same. Search waits until typing pauses before it runs: results come after a short pause instead of on every letter. That is a feel change, so it needs Krowi's look in the client, with two pauses to toggle (0.15 s and 0.3 s) behind a debug switch, and Enter must run a pending search first. Cost: about twice the work, and a look session.
- Recommendation: (a). After the smallest fix the sort makes no garbage, and only the game measures what its calls cost. Krowi usually prefers the smallest fix first.

**Decided by the session**
- **One flags object per value** in `Objects/Flags.lua` (a table keyed by the game's flags number). The objects stay read only; a scenario checks that two achievements with the same flags share the object, and the review checks that nothing writes to one.
- **One fetch in the count path.** `Filters.Validate` reads the game's answer into values of its own instead of a new table, and gives the earned state back as a second return value; `addon.GetAchievementNumbers` uses it, and asks the game only when `Validate` returned before fetching (the Watch List's ignored filters). The first return value and `addon.GetAchievementNumbers`' signature stay as they are, so the world map button and the `earned` suite's wrapper (`Tests/Earned.lua:104-115`) need no change. `addon.GetAchievementInfoTable` stays for the cache walk and the Data Manager.
- **The tests:** scenarios in the `filters` suite. Headless they count game calls and garbage of a whole-tab recount and of the sorts; in game they report garbage and milliseconds, read with `Read-GameTests.ps1`. `Recorded` holds today's numbers and `Target` the wanted ones. They replace the scratch script behind the tables above.
- **The obtainable state is left as it is.** It is read once per counted listing and up to three times more by the Current, Past and Future filters, uncached (deep dive, row draw). The in-game runs time it on its own, so if the toggle still stalls after this fix, the next brief has the number.

## Done when
1. The `filters` suite's new scenarios pass headless on Retail and Classic, stated per listing or per row so a data patch does not move them: the Expansions recount asks the game once per listing (about 1.9 times today) and makes under 0.1 KB of the addon's own garbage per listing (about 1.4 KB today); a sort by Completion or Points makes no flags object (about 3.8 KB per row today); two achievements with the same flags share one flags object. Evidence: `run-tests.lua "$PWD" filters` on both clients, `Recorded` equal to `Target`.
2. In game, Retail then Mists, before (on `main`) and after (on the branch): the milliseconds and garbage of a filter toggle on Expansions, of the obtainable states it reads, of a sort by Completion and by Points on the biggest category, and of one search keystroke, written in `plan.md`. The toggle's garbage and time are lower than before on both clients (in game the game's own strings and other addons add garbage too, so the absolute limits are headless only). Evidence: `Run-GameTests.ps1 filters`, `Read-GameTests.ps1`.
3. The suites the change reaches pass headless on both clients and in game on Retail and Mists: `filters`, `earned`, `progress`, `special`, `worldmap`, `navigation`, `memory`; `Read-GameErrors.ps1` shows no new or bumped row.
4. `Check-Repo.ps1 -ChangedOnly` 0 errors; `/code-review` and `krowi:taint-reviewer` findings fixed or listed in the PR; a changelog line under `### Changed`.

## Rollout
1. The signature.
2. The before-run on `main`: deploy, `Run-GameTests.ps1` on Retail, then Mists, with the measuring scenarios (they exist only on the branch, so the session runs the branch's test files against `main`'s code, as the filters suite's before-run did). Only when the PC has been idle for 5 minutes and no other session holds the client (the batch queue in the shared notes).
3. Build, test first: the scenarios with `Recorded` at today's numbers, then the two fixes.
4. Headless suites, lint, `/code-review`, `krowi:taint-reviewer`.
5. The after-run on the branch, Retail then Mists.
6. PR, merge.

## Undo
Revert the PR. Nothing is saved or migrated; the client runs leave each client's AddOns folder on the last deployed build, which the next deploy of `main` replaces.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: the game client on Krowi's PC, only after 5 idle minutes and one client at a time.
- Taint and secret values: none. No Blizzard function, frame, hook or event changes; the achievement info the count reads is not a secret value.
- Retail, Mists and Forever: both clients get the same change and both are measured; KAF does not load on Forever.
- Plugins and skins: none. Flags objects and `addon.GetAchievementInfo` are not part of `KrowiAF.*`; no frame changes.
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged; only the `filters` suite and its model grow.
- Background jobs: none added. The earn refresh and the world map button's counts run the same path and allocate less.
- Embedded libraries: none.
- Player-facing text: one changelog line.
- Shared code: `Filters.Validate` gains a second return value and `Objects/Flags.lua` shares its objects (decided above, with the scenario and the review as the checks).

### Rules nothing enforces
- Only the suites the change can reach run, listed in Done when 3.
- Krowi is asked before a client start when there was input in the last 5 minutes.
- Nothing writes to a flags object: the scenario shows sharing, not that no future code writes one; the review checks it.

## Needs you
- The signature, with the answers to decisions 1 and 2.
- Only if the after-run shows the toggle no faster on a client: the numbers, and what to do next.
- If the PC is never idle when the runs are due: when the client may be used.

The signature covers: the branch `fix/2026-12-06-foreground-cost` and its worktree, the changes to `Objects/Flags.lua`, `Filters.lua`, `Globals.lua`, `Tests/Filters.lua`, `.claude/tools/headless/run-tests.lua` and the changelog, deploys to Retail and Mists, client starts by the kit when the PC is idle, the in-game runs, the push, the PR and its merge.

## Out of scope
- Caching the obtainable state (the row draw's 3 to 4 reads, and those in the count): measured here, fixed in a later item if the numbers ask for it.
- Sort keys and the search pause, unless decision 2 is (b).
- The criteria search table kept for the session, and the world map button's garbage per map change ([backlog](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md)).
- Anything of the rebuild.