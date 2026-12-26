# Plan: The login load builds a duplicate-id message for every achievement
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Api/AchievementDataApi.lua`: `AddAchievementData` tests for a duplicate first and joins the message only for one.
- `.claude/tools/headless/load-data.lua`: the `duplicate-id` check.
- `.claude/tools/README.md`, `.claude/rules/data.md`: the check named, "an `assert`" no longer said.
- `docs/backlog.md`: the entry leaves the list.
- `_Packaging/Changelog.md`: one line under 109.1.

## Order of work
1. The check first: on the old code it fails on the message built for nothing, and passes on the refusal and its text.
2. The fix; the check passes.
3. Review and pull request.
4. After 109.0 (planned as 108.2) is released: update the branch, the changelog line, a login in the game on Retail and Mists, the merge.

decided: no in-game suite for the shared load (`AddAchievementData`), because the headless suites and the pipeline run it on both clients and the snapshots hold its result; the login of step 4 shows it in the game.

## Risks
- **The message changes.** Held by the check, which compares the whole text and wants a file and line in front of it.
- **The change slips into 109.0.** The merge waited for that release.

## Proof
- `load-data.lua "$PWD" Both`: 2 problems on the old code (one per client), 0 after. With the duplicate test taken out: 4 problems.
- `Check-Repo.ps1`, whole tree: snapshots and headless suites clean. Its one error, `locale-unused` on `Report Achievement`, is on `main` too.
- **In the game** (2026-12-26, this branch on `main` at fb835f42): one login on Retail 12.1.7 and one on Mists 5.5.4, the achievement window opened on each. No new row in `Read-GameErrors.ps1` on either (68 and 92 rows before and after). The load time was not measured.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| The new check crashed when no achievement was registered at all, and the errors the pipeline had collected were lost | `load-data.lua`: it reports that and stops there; tried by breaking the registration | none: one guard in one tool |

## Follow-ups
None.