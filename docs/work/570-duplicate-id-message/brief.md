# Brief: The login load builds a duplicate-id message for every achievement
Asked by Krowi (maintainer). Source: [issue #570](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/570), from `docs/backlog.md` (the load-time benchmark of 2026-12-07).
Status: done (signed by the agent, 2026-12-26)

## What you want and why
At login the addon joins the text "Achievement ... is already registered" for every achievement, about 8,800 on Retail, and throws it away, since no id is a duplicate. The benchmark put that at about 10 ms. Wanted: the text is built only for a real duplicate, and the check and its message stay the same.

## Done when
1. **Registering an achievement that is no duplicate builds no message.** Evidence: the `duplicate-id` check in `.claude/tools/headless/load-data.lua`, which fails on the old code and passes after, on Retail and Classic.
2. **A duplicate is still refused, with the same text,** registered directly or through an AutoFactionSplit's mirror. Evidence: the same check, which passes on this point before and after.
3. **The loaded data is the same.** Evidence: the category and data snapshots unchanged, every headless suite as before.
4. **The addon loads in the game without an error.** Evidence: a login on Retail and on Mists with this build, no new row in `Read-GameErrors.ps1`. Before the merge, after the release of 109.0.

## Root cause
`AddAchievementData` (`Api/AchievementDataApi.lua:38`) passes the joined message as an argument to `assert`, and Lua works out a call's arguments before the call.

## Decisions
Decided by the session:
- **`error(message)` inside an `if`.** Lua 5.1's `assert` puts the file and line in front of its message, and plain `error` does the same, so what a developer reads does not change. `error(message, 0)` would drop them.
- **The check lives in the data pipeline** (`load-data.lua`), which runs the real registration for both clients on every lint, not in an in-game suite: a suite would register false achievements in a player's session.
- **Only this assert.** It runs once per achievement and is the one the benchmark measured. Other asserts in `Api/` join their message too, per patch, anchor or category; their cost was not measured.
- **A missing id** (nil) errors one step later with Lua's own text instead of at the join. The pipeline already refuses an entry whose id is no number.
- **The changelog line stays modest:** about 10 ms is saved, which a player hardly notices.

Brief check: not run; a change of three lines whose cases are the checks above.

## Rollout
One pull request into `main`, merged after 109.0 (planned as 108.2) was released, so this change stayed out of it. It ships in 109.1.

## Undo
Revert the merge commit. Nothing is saved.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: none; no frame, hook or event.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: `KrowiAF.AddAchievementData` keeps its arguments, its result and its error.
- Saved variables and migrations, every locale: none.
- The data snapshots and the headless pipeline: snapshots unchanged; the pipeline gains one check.
- Background jobs that allocate: none; this runs once, at login.

### Rules nothing enforces
- The merge waited for the release of 109.0: nothing but this brief and the pull request said so.

## Needs you
None.

## Out of scope
- The other login costs in `docs/backlog.md` and issues [#568](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/568) and [#569](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/569).