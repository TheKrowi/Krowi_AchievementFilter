# Handoff: test and quality-gating workflow (phase 1 done)

Kept here from the agent's memory (2026-11-30) by this work item's Done when 3. It is a separate piece of work that has not started yet: when Krowi gives the go on phase 2, it gets a work folder and a brief of its own, built from this handoff. Nothing below has been built.

## The brief (Krowi's, paraphrased)

Set up a test and quality-gating workflow that Claude owns end to end, in phases. **Stop for Krowi's review after each phase.**
1. **Phase 1:** find weak points; report the top 10 risk areas, each with why it is risky and what test would catch a failure. No code changes. **Done and reported.**
2. **Phase 2:** say exactly what is needed to build, deploy and run tests end to end (one command preferred); flag what can't run autonomously and propose workarounds. **Waiting on Krowi's go.**
3. **Phase 3:** write and run tests for the risk areas from the top. A test that hasn't run doesn't count. Report real bugs with the failing test as proof; never fix them silently. No tests that mirror the code or cover only the happy path.
4. **Phase 4:** propose (don't enforce) gates with current baseline numbers: lint (rules, violation count); cyclomatic complexity (per function, a threshold for new or changed functions, a ratchet so the total never rises); tests (all pass, every skip has a reason in the code); performance (critical paths, budgets, a benchmark). After approval, wire the gates into one pre-merge check.

## What already exists

- `CLAUDE.md`, *Build and checks*: no CI by policy (no luacheck, busted, Makefile or GitHub Actions). The "pre-merge check" means `.claude/tools/Check-Repo.ps1`, plus the Stop hook and `.claude/release-gate.ps1`.
- `.claude/tools/README.md`: every lint rule; `unit-tests` runs the headless suites.
- `Tests/README.md`: the suites, the in-game runner (`Run-GameTests.ps1`, `/kaftest`) and the matrix.
- `.claude/rules/tests.md`: the `Recorded`/`Target` convention. Phase 3 proves bugs this way (Krowi accepted this).
- `docs/codebase-analysis.md` (its priority table; row 30 is the same swallowed-coroutine pattern in TransmogObjectives) and `docs/backlog.md` (the import-hardening items).

## Phase 1 result: the top 10 risks

Ranking: how many players hit it × how silently it fails. Complexity alone doesn't rank.

1. **Settings store and migrations** (`Settings/Store.lua`, `Settings/Migrations.lua`; `migrations.Run` has CC 35). Shipped in 107.0. Test: fuzz the shapes of saved files (old versions, partial, corrupt) headlessly.
2. **Cache build swallows coroutine errors** (`Data/AchievementCache.lua`). Already fixed on the unmerged branch `fix/337-loader-hardening` (commits `6104fd91` fix, `efc34ded` test; work folder `docs/work/337-handynotes-categories/`), parked while #337 waits for the reporter.
3. **`Filters.Validate`** (`Filters.lua`): 18 rules, first match returns `-i`; early returns for Ignore, AlwaysVisible and AlwaysShowCompleted; CharacterOnly swaps `IsCompleted` for `WasEarnedByMe`. Test: table-driven, one row per rule, plus which rule wins.
4. **Sort comparators** (`Filters.lua`): CompareName, CompareCompletion, CompareId, ComparePoints; the default reverse builds a new table. Test: property test for antisymmetry, transitivity and a stable reverse.
5. **Search. Suspected defect:** `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua` lines 113, 149 and 192 test `achievement.Excluded`, but objects carry `IsExcluded` (`Objects/Achievement.lua:141`); `excludeExcluded` defaults to true, so excluded achievements likely still show in search. Also untested: `#id` search and `onlySearchFiltered`.
6. **Multi-character data and the "Earned by" tooltip. Suspected defect:** `Data/SavedData/AchievementData.lua:91` `IsEarnedByCharacter` reads `IsAccountWide` from the saved record, which never has that field; `Gui/AchievementTooltip/BlizzardDefault.lua` relies on `IsAccountWide`, set only when a row is drawn (`AchievementButtonMixin.lua:541`). Known (in `docs/backlog.md`): `DataManager.ImportCharacter` has no shape check.
7. **Obtainability boundaries** (`Data/TemporaryObtainable.lua`: `GetObtainableState` CC 23, `GetNotObtainableText` CC 30). `Tests/Obtainable.lua` has 9 scenarios. Test: sweep a model clock across every boundary, checking text and colour.
8. **Event reminder timing**: DST, regions, weekly reset, observer noise. Test: headless clock sweep.
9. **Taint and secret values.** Game-only. Test: a taint-sweep suite with `issecurevariable`; `krowi:taint-reviewer` holds the case law.
10. **Plugins and skins**: third-party APIs absent, present or changed. Test: headless, plus an in-game run per skin.

Not ranked: the data records (covered by the snapshots) and the MapVerifier (a tool only Krowi uses).

## Baselines measured so far (rough)

- **Complexity:** `ccn.lua` next to this file, a token-based scanner: CC = 1 + if/elseif/for/while/repeat/and/or per function, nested functions counted separately. Run it with the kit's Lua 5.1 on the runtime files.
  - Scope on 2026-11-30: 205 runtime files (excluding Libs, DataAddons, Localization, Tests, .claude, raw, docs), 2530 functions, total CC 8064; 102 functions above 10, 43 above 15, 18 above 20, 4 above 30.
  - Highest: MapVerifier `UpdateDisplay` 46, `migrations.Run` 35, `model.Coverage` 32, `BuildFeatureOptions` 31, `GetNotObtainableText` 30, `BuildPreviewData` 28.
  - For phase 4 it becomes a tool with a committed baseline; if the ratchet should hold in every repo, it belongs in the kit.
- **Lint, tests, performance:** not measured yet. The `memory` suite counts allocations only; no timing budget exists.

## Decisions so far

- No TESTING.md: it would repeat `Tests/README.md` (Krowi agreed to drop it).
- Bug proofs are open `Target` scenarios.
- Open question to Krowi: what "paw" meant in the brief.

## Next steps

1. Krowi's go on phase 2, and the answer about "paw".
2. **Phase 2** is mostly a write-up of the existing single commands (`Check-Repo.ps1`, `run-tests.lua`, `Run-GameTests.ps1`, the kit's `Deploy.ps1` and `Start-Game.ps1`) and the gaps: the PC must be free before a client starts, one client at a time, game actions Claude can't do. Workaround: the headless model.
3. **Phase 3** through `krowi:process-issue`, one PR per risk area from #1; prove suspected defects 5 and 6 with open-`Target` scenarios first.
4. **Phase 4**: the complexity tool, ratchet and time budgets as `Check-Repo.ps1` rules, with the baselines above.