# Brief: Progress has one writer
Asked by Krowi (maintainer). Source: step 6 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-27)

## What you want and why
Drawing a row writes three things on the achievement: whether it counts as earned, whether it is account-wide and whether it is tracked. The tooltips and the Track button read them back. So a tooltip says what the last drawn row showed, not what is true: an achievement that no row has shown yet has no account-wide line, lists criteria that the settings hide for an earned one, and keeps the old answer after Earned By changes.

Wanted: a row draws and writes nothing. Tooltips and the Track button ask the game when they are used, by the same rule as the rows.

## Done when
1. **A tooltip is the same for a drawn and an undrawn achievement,** whether it is earned by this character, by another one only, or by none, under each Earned By choice, account-wide and not (18 cases). Evidence: `tooltip` `earned-state-*`.
2. **Rows look as they did.** For every pair of answers the game can give (completed or not, earned by me or not) and each Earned By choice, 12 cases, the row is earned, half colored or not earned as today. Evidence: `tooltip` `earned-rule-*`, recorded on the code before the change; the results file equal.
3. **Track and untrack follow the game:** a click on an achievement the game tracks untracks it, on any other it asks to track it, as far as the game allows, whatever the row was drawn with. The check mark is then set as today: on after tracking, off after untracking, and the game's own event corrects it. Evidence: `tracking` `toggle-asks-game-*`; the suite's existing scenarios.
4. **The three fields are gone.** No code reads or writes `IsCompleted`, `IsTracked` or `IsAccountWide` on an achievement, under whatever name the achievement goes there; the unused `GetPartOfAChainIDs` is gone too. Evidence: the lint rule `progress-writer`, which fails on a planted read and on a planted write, and `dropped-layers`.
5. **In addon code `IsWatched` is written only in `SavedVariables/Achievements.lua` and `IsExcluded` only in `Objects/Achievement.lua`.** Evidence: the same rule, with a planted write of each.
6. **No slower** in game, by the rule of step 4's brief: opening the window, switching tabs, scrolling to a new page, and a tooltip of an earned, an unearned and an account-wide achievement that a row shows. Evidence: the timing runs of step 5 with those tooltips added, on the code before the change and after it.

## Decisions
Decided by the session:
- **One rule, one place:** `Filters.lua`, which has `filters.IsEarned` for the lists and counts. The rows' answer goes next to it and uses it: earned when this character earned it or `IsEarned` says so; half colored with Character / Account when only another character did. Rows hand it what they already read; `achievement:GetEarnedState()` reads the game for everyone else.
- **Half colored counts as earned** in the tooltip and for the help page's example, as today.
- **Not completed but earned by me:** the row shows it as earned, as today. The game is not known to answer so.
- **An id the game does not know** counts as not earned and not account-wide, as a row shows it today.
- **An open tooltip is not redrawn** when something changes; the next hover shows it, as today.
- **Whether an achievement may be tracked does not change,** nor what happens at the limit or when the game refuses: `TrackingSlots.lua` keeps its own check. It answers another question, and its tests swap the game out.
- **Tracked is `IsTrackedAchievement`,** which the row's own check mark asks on every client.
- **The Warband icon** reads the row's own `accountWide`, which the skins read too and which stays.
- **`IsWatched` is taken off by a function of its owner** where the Watch List loads for another character.
- **The lint matches the field after any name** (`x.IsCompleted`, not `x["IsCompleted"]` or a table being made, which the review looks at) and lists the few saved records that have an `IsAccountWide` of their own. Tests may still set `IsWatched` and `IsExcluded` on their stand-ins.
- **The help page of Transmog Sets** with no achievement that fits shows what it shows now.
Brief check: first run 2026-12-27, Sonnet, 72 cases, 2 conflicts, 10 gaps; second run 2026-12-27, Sonnet, 75 cases, 2 conflicts, 3 gaps: all answered above.

Differences a player could notice, all for an achievement no row has shown yet (a part of a meta achievement, one in the calendar's day list):
- An account-wide one shows its account-wide line in place of the names of who earned it.
- An earned or account-wide one no longer lists Most progress.
- An earned one leaves out its criteria when that setting is off.
- **Show me on the Transmog Sets help page** no longer picks an earned one as its example while "show when achievement completed" is off, where its tooltip had no set lines to show. With no other achievement that fits, it opens nothing, as it already did without any (found in review).

And for all: after a change of Earned By the next tooltip is right, also before the row is drawn again.

## Rollout
One pull request into `main` after its own runs in game on Retail and Mists. Krowi decided on 27 December 2026 that 109.1 waits for this step, so it ships with 109.1. The release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no new hook. The Track button calls one more reader of the game, which rows call already.
- Retail, Mists and Forever: one code path; the first two are run.
- Plugins, skins and other addons: no addon installed on Retail or Mists that uses this one reads the three fields or `GetPartOfAChainIDs` (searched 2026-12-27); the skins read `accountWide` and `Completed` on the row, which stay.
- Saved variables and migrations: none.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none added.

## Needs you
None.

## Out of scope
- Steps 7 to 9 of the plan.
- Which characters the Earned By section names.