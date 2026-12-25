# Brief: The end-of-turn check runs in sessions that start in the folder above the repo
Asked by Krowi. Source: the session logs of 2026-12-25, where the check failed 47 times.
Status: done (signed by the agent, 2026-12-25)

## What you want and why
The repo lint runs when Claude ends a turn. In a session that started in the folder above this repo and then moved into one of its worktrees, it never ran: every turn gave an error that does not stop the turn, so findings went unseen.

## Done when
1. The kit's Stop hook, with `$CLAUDE_PROJECT_DIR` on the folder above the repo (cloned as `Krowi_AchievementFilter`) and the session in a worktree, runs the hook, lints that worktree and hands its errors back. A session that is in no checkout of this repo at that moment is left alone: the main checkout's state is not its own. Evidence: a real session that moved, and the kit's `tests\Test-MovedSession.ps1`.
2. Sessions that start in the main checkout or in a worktree lint the checkout they work in, as before. Evidence: the same run.
3. From a start folder outside this repo its own command does nothing; from a folder inside it, it lints. Evidence: the same run.
4. After the merge: a turn in such a session, started after it and in a worktree that has `main`, ends without the "is not recognized" error. Evidence: that session's log.

## Root cause
`.claude/settings.json:19` runs `$CLAUDE_PROJECT_DIR/.claude/hooks/Check-RepoOnStop.ps1`. Claude Code keeps that variable on the folder the session started in, also after EnterWorktree (https://code.claude.com/docs/en/worktrees, "Hook paths don't follow the worktree"), and the folder above has no such file.

## Decisions
None for Krowi. Decided by the session:
- **The kit runs the hook for a session that started outside this repo; the command here runs only in a session that started in this repo** (changed later on 2026-12-25). At first the command also looked in `Krowi_AchievementFilter/` below the start folder, but Claude Code takes a repo's hooks into such a session only once it is picked up again, so right after a move nothing ran. With both, the lint would run twice. Without the kit such a session has no end-of-turn check.
- **In the folder-above case the hook from the main checkout runs,** and lints the checkout in the hook's `cwd`; the script already did that.

Brief check: 2026-12-25, Sonnet, 26 cases, 3 conflicts, 4 gaps: settled in Done when 1 and 4 and the second decision (reference/brief-tester.md)

## Rollout
Merge and pull. A worktree gets it when its branch takes `main`.

## Undo
Revert the merge commit and pull.

## Areas of concern
- **Data leaving the machine, money, irreversible steps, live devices:** none.
- **Addon concerns (taint, clients, plugins, saved variables, locales, data, background jobs):** none, no addon code.

### Rules nothing enforces
None.

## Needs you
None.

## Out of scope
The kit's own hooks, and the lint itself.