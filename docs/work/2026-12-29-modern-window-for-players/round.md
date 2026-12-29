# The round in the game for the modern window

One go through everything that waits for the game: Compare ([PR 610](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/610)), the player menu ([PR 611](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/611)) and steps 1 to 5 ([613](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/613), [614](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/614), [615](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/615), [616](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/616), [617](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/617)). What is asked of it is in the *Follow-ups* of [plan.md](plan.md) and of [the tabs' plan](../2026-12-28-modern-window-tabs/plan.md). Written before the round, which ran on 2026-12-29; what came out is in *The round in the game* of [plan.md](plan.md).

About three hours, an estimate: a full matrix took 53 minutes on Retail and 25 on Mists on 2026-12-28, and the parts by the kit's hand are guessed.

## Two builds
| Build | What it proves |
|---|---|
| **A**, the head of step 5's branch | the suites, the matrix, the memory, the checks by the kit's hand. Only this one counts for the merge |
| **B**, the local branch `spike/2026-12-29-modern-round` (A plus look switches, `/kaftest looks` and `/kafcombat`; never pushed, Retail only) | the checks in a fight, and the pictures for the look choices |

Each build adds files, so the client is closed before a deploy. A comes first: a fault it shows is fixed before B is worth running.

## Before the start
1. Retail has been open since 2026-12-28 22:31:03 (process 87868), at character select, without the kit's record, so `-Quit` refuses it. It is closed only on the maintainer's yes for this one. Right before: `Send-GameInput.ps1 -State` still shows that process, that start time and character select. Anything else: stop and ask again. It is closed the way its own close button does it (`CloseMainWindow` on that process, up to 45 seconds), never by ending the process; if it stays, stop and say so.
2. `-State`: idle for 5 minutes, no other client, nothing in full screen. The addons stay on or off as they are, Method Raid Tools included.
3. No script is stopped between `Start-Game.ps1` and the kit's record of the client.

In all commands: `$kit` is the kit's `tools` folder, `$a` step 5's worktree, `$b` the look branch's worktree; `Run-GameTests.ps1` starts the client itself, and closes it.

## 1. The memory of today's build, Retail (5 minutes)
The installed build is `e75e4f54`; `main` has changed only papers and tools since, so it stands for `main`. It is measured before the first deploy: after a login, one minute of rest, twice with a `/reload` between.
```powershell
& "$kit\Start-Game.ps1" -Wait; & "$kit\Send-GameInput.ps1" -EnterWorld
& "$kit\Send-GameInput.ps1" -Command '/run collectgarbage() UpdateAddOnMemoryUsage() print("KAF KB", GetAddOnMemoryUsage("Krowi_AchievementFilter"))'
& "$kit\Send-GameInput.ps1" -Capture
& "$kit\Send-GameInput.ps1" -Quit
```

## 2. Build A on Retail (about 70 minutes)
```powershell
Push-Location $a; & "$kit\Deploy.ps1" -WhatIf; & "$kit\Deploy.ps1"
& .claude\tools\Run-GameTests.ps1 -Matrix -Steps ModernWindow-alone -Suites modern
```
A `FAIL` stops the round here: fix it on the branch it belongs to, carry it up the stack, start this part again. Then the whole matrix, every step and suite this client has:
```powershell
& .claude\tools\Run-GameTests.ps1 -Matrix
```
`Get-AffectedSuites.ps1` names 14 steps and 19 suites, too many to type: a line in the game holds 255 characters, and the kit refuses a longer one. The whole matrix has them all.

**The switch on this build** has no command, only its rows in the options: `/run KrowiAF_OnAddonCompartmentClick("Krowi_AchievementFilter","RightButton")` opens them, then *General*, *Debug*: *Enable debug info*, *Modern Window* (after a `/reload`) and *Achievement Window*. A capture before the first click keeps how the three stood; the end of part 3 puts them back so, before build B notes its own.

Then the memory as in part 1, with the switch off, and with it on. The switch off may cost what the code weighs, and nothing that grows.

## 3. Build A by the kit's hand, Retail (about 25 minutes)
`-Click` on a `-Capture`, a capture after each; the switch on and *Classic* chosen, which the `modern` suite needs. Lines 4 and 5 come last, with *Modern* chosen.
1. The calendar's button in the modern window before today's was ever open in that session.
2. The arrows and the mouse's keys with both windows open, after a click on each. The title bar with long points.
3. The search options menu, in both windows.
4. *Modern* chosen: a toast, a tracked achievement in the tracker, `/achievements`, a guild achievement, the pet journal's button (then today's window: is the addon's tab right?), the micro button (not left pressed).
5. A mount or appearance tracked with a source on the zone's map: the map open and closed.
6. The entry in the menu of a player, for a player nearby and for yourself. A party member needs a second person and is skipped when nobody is there.
7. Compare, in a city: `/targetfriendplayer` takes a player who stands around, so nobody has to help. Your own character is refused by the game. `compare-game` in the `modern` suite runs with that player as the target: the target first (somebody who has not moved between two captures a minute apart, since the suite takes some four minutes), then `-Command '/kaftest run modern'` and `-WaitForDone`, so that no `/reload` comes between. It notes a skip when the player has walked off; then once more with another.
8. GW2_UI on, on the maintainer's own character with the client closed: the marks on a row. Then off again.
9. The three options back as the capture of part 2 shows them, a `/reload`, and a capture that says so.

## 4. Build A on Mists (about 30 minutes)
Retail closed. `Deploy.ps1 -Client Classic`, then `Run-GameTests.ps1 -Matrix -Client Classic`, without `-Steps`: `ModernWindow-alone` does not exist there, and the game refuses the whole line for one unknown name. The modern window is not on Mists; what counts is today's window, whose history, calendar, points and Summary code moved.

## 5. Build B on Retail: the checks in a fight (about 30 minutes)
Mists closed. From `$b`: `Deploy.ps1 -WhatIf`, `Deploy.ps1`, start, enter the world. `/kafcombat begin` keeps the settings it changes and turns the window on; then `/reload`.

A fight with nobody's help: `/kafcombat toys` names a training dummy toy that is ready; `/use <toy>`, a click on the ground (about 1050,560 on the capture), `/target <toy>`, `/startattack`, two seconds, `/kafcombat state`. Every step notes the time, whether it was in combat, what the game blocked and the errors; a step that needs a fight notes SKIPPED without one and is typed again. **Passed** is `combat=yes`, `blocked=0`, `errors=0`, no `FAILED`.

| Fight | Before it | In it, in this order | After it |
|---|---|---|---|
| 1, right after a `/reload` | `/targetfriendplayer`, `/focus`; the window stays closed | `first`, `start`, `tabs`, `search`, `criteria`, `filter`, `searchoptions`, `use`, `menu`, `opened`, `tick`, `marks`, `guidefight`, `history`, `points`; `comparefocus`, `compared` after 3 and 11 seconds, `compareend` | `state` |
| 2 | `openbefore` | `state`, `listening` | `state`, `listening` |
| 3 | `guidebefore`, `guide` | `guide`: no pin buttons where the game refuses them | `guide`: they are back |
| 4 | `modern` | `ways`; by the kit's hand a toast (`toast`), the tracker, the micro button, the player's menu and in it Blizzard's own marker, focus, whisper and inspect | `classic` |
| 5, last, as it loads Blizzard's part | | `today`, `back`, `headerbuttons`, then the calendar's button by hand | `state` |

- `search` and `criteria` need 5 seconds each, `history` 2.
- `first` is the one to look at: the first opening counts a whole tab and reads the latest achievements in one go. `/reload` and `firsttoday` out of combat give today's time to hold it against.
- A blocked action in step `tick` or `toast` is tried once more with *Classic* chosen: when today's window has it too, it gets a work item of its own.

## 6. Build B on Retail: the pictures (about 10 minutes)
`/kaftest looks` takes 16 pictures by itself and puts the window and the looks back. No `-WaitForDone` after it. The calm one, which the branches have now, comes first in each pair:

| Choice | Calm | The other |
|---|---|---|
| An opened achievement | in the list | a panel below the list |
| The marks on a row | always there | under the mouse |
| The start page | the latest above the bars | side by side |
| Compare | two dates in a row | two halves |

Each pair has a second one with much to show. Compare is shown with a made-up player, so nobody's name is in a picture.

## 7. Putting back
1. `/kafcombat finish`, then `-Quit`.
2. `main`'s build back on Retail and on Mists: `Deploy.ps1` from the main checkout, for each client.
3. `-State`: no client runs. Say that the game is free.
4. The results go into both plans; the pictures on the private page.

## After it
Everything passed: 610, 611, 613, 614, 615 and 616 merge in that order, each onto `main`. 617 waits for the choice of the start page as well. Anything that failed holds its own pull request and those after it.