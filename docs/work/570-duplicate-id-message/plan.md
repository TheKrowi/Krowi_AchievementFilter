# Plan: The login load builds a duplicate-id message for every achievement
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Api/AchievementDataApi.lua`: `AddAchievementData` tests for a duplicate first and joins the message only for one.
- `.claude/tools/headless/load-data.lua`: the `duplicate-id` check.
- `.claude/tools/README.md`, `.claude/rules/data.md`: the check named, "an `assert`" no longer said.
- `docs/backlog.md`: the entry leaves the list.

## Order of work
1. The check first: on the old code it fails on the message built for nothing, and passes on the refusal and its text.
2. The fix; the check passes.
3. Review and pull request.
4. After 108.2 is decided: a login in the game on Retail and Mists, then the merge.

decided: no in-game suite for the shared load (`AddAchievementData`), because the headless suites and the pipeline run it on both clients and the snapshots hold its result; the login of step 4 shows it in the game.

## Risks
- **The message changes.** Held by the check, which compares the whole text and wants a file and line in front of it.
- **The change slips into 108.2.** The merge waits.

## Proof
- `load-data.lua "$PWD" Both`: 2 problems on the old code (one per client), 0 after. With the duplicate test taken out: 4 problems.
- `Check-Repo.ps1`, whole tree: snapshots and headless suites clean. Its one error, `locale-unused` on `Report Achievement`, is on `main` too.
- In the game: open, step 4.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| The new check crashed when no achievement was registered at all, and the errors the pipeline had collected were lost | `load-data.lua`: it reports that and stops there; tried by breaking the registration | none: one guard in one tool |

## Follow-ups
None after the merge; the game check comes before it.