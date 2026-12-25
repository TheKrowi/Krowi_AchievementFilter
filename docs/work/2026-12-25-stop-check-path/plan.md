# Plan: The end-of-turn check runs in sessions that start in the folder above the repo
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `.claude/settings.json`: the Stop hook's command.
- `.claude/hooks/Check-RepoOnStop.ps1`: started from the folder above, it skips a session that is in no checkout of this repo.
- `CLAUDE.md`: the Stop hook line.

## Order of work
1. The scratch run with the old command.
2. The new command and the skip, then the same run again.
3. `CLAUDE.md`, review, merge.

## Risks
- A command that breaks for sessions started in the repo would switch the check off there: both start folders are in the run below.

## Proof
This table is of the first version, whose fallback path is gone again (brief, Decisions). The exact command from `settings.json`, run with Git Bash on a scratch repo with a stub lint that fails and prints its folder, 2026-12-25:

| `$CLAUDE_PROJECT_DIR` | Session in | Before | After |
|---|---|---|---|
| the folder above | a worktree | exit 64, script not found | exit 2, linted the worktree |
| the main checkout | the main checkout | as after | exit 2, linted the main checkout |
| the main checkout | a worktree | as after | exit 2, linted the worktree |
| a worktree | that worktree | as after | exit 2, linted the worktree |
| the folder above | that folder, or another repo | exit 64 | exit 0, nothing linted |
| the main checkout | another repo | as after | exit 2, linted the main checkout |
| another repo | that repo | exit 64 | exit 64 |
| the folder above | a submodule of the worktree | exit 64 | exit 2, linted the worktree |
| the folder above, `stop_hook_active` | the main checkout | exit 64 | exit 0 |

## Follow-ups
- Check after: 2026-12-26 | Done when 4 | no "is not recognized" from the Stop hook in the log of a session started in the folder above | failed 2026-12-25: right after a move the hook did not run at all, so the kit runs it now ([docs/work/2026-12-25-repo-rules-after-move](https://github.com/TheKrowi/Krowi_ClaudeKit/tree/main/docs/work/2026-12-25-repo-rules-after-move), in the private kit) | proven 2026-12-25 in a session that started above and moved: a deliberate finding came back once, and the next turn ended clean

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Second pass: a shell inside one of the repo's `Libs/` submodules counted as outside the repo, so nothing was linted | the hook climbs to the checkout that embeds the submodule; now also for sessions started in the repo | none: one place |
| A session started in the folder above whose shell had left the repo was sent back over the main checkout's changes, which are not its own | `Check-RepoOnStop.ps1` skips it | none: only this hook has a fallback checkout |
| The later command was silent for a session started inside a `Libs/` submodule | it climbs to the checkout that embeds the submodule | none: one command |