# Brief: Leave the tests out of what players download
Asked by Krowi (maintainer), 2026-12-29, as a proposal only: can the tests stay out of the download without weakening the check before a release?
Status: draft

**Nothing is built.** This changes how a release is packed and checked, so it waits for Krowi's yes.

## What you want and why
The scenario suites in `Tests/` ship with the addon and load in every player's game, though only the maintainer can run them. A player gains a little memory; nothing a player sees changes.

| | Now | Without the tests |
|---|---|---|
| memory after login | about 50 MB | about 0.24 MB less (241 KB, `Tests/` compiled by Lua 5.1 on 2026-12-29) |
| download | 9.2 MB (a dry run's zip in December 2026) | about 0.24 MB less |
| files on disk | | about 1298 KB less |

It is a tidy-up of half a percent, not a speed-up. The memory grows with every suite, though: the modern window alone brought the largest one.

## How it is now
- The last line of `Krowi_AchievementFilter.toc` loads `Tests\Files.xml`. No file outside `Tests/` and `.claude/` calls the tests; the others name them in comments only, and `SavedVariables/DebugTable.lua` in its list of who writes which key.
- What stays out of a release is the `ignore:` list of `_Packaging/.pkgmeta`. The kit's `Deploy.ps1` reads the same list for a test build (the kit's `docs/work/2026-11-06-pkgmeta-ignore`). So listing `Tests` there would also take the tests out of the build that is to be tested.
- The release check (`.claude/release-gate.ps1`) wants a green run in the game of every required suite, on Retail and Mists, on a build with this version. The game only runs what is installed.

## Decisions
### Does it happen, and how
**A. Only the zip leaves them out (advised).** Test builds stay whole, so every suite and the release check work as today. While packing, the addon manager leaves out `Tests/` and the one line in the `.toc`. What players get is then no longer exactly what was tested, so two checks are added: the packed zip must equal the tested build except for precisely those two things, and the packed addon is started once in each client, without errors.

**B. The tests become an addon of their own,** installed only here. Players' files are then exactly the tested ones. But the suites read the addon's private tables, which another addon cannot reach without opening them up to every addon: a large rebuild, and a new way in.

**C. Leave it as it is.** Costs nothing and takes no risk, for about half a percent of the addon's memory.

Advice: A, but not in a hurry. It is best done in a quiet moment, never in the same release as something large.

### If A: how it works (decided by the session)
- **The line in the `.toc`** stands between `#@debug@` and `#@end-debug@`, which is how the common addon packagers mark lines for test builds. For the game these are comments, so a test build loads the tests as now. The `.toc` still starts with `## Interface`, as Mists needs.
- **The folder** is named in `_Packaging/.pkgmeta` under a new key of our own, `ignore-in-release:`, with the same rules as `ignore:`. Only the packing reads it. `Deploy.ps1`, and whatever decides which build was tested, never do: a changed test still asks for a new run.
- **The two must agree.** A folder left out while the `.toc` still loads a file from it, or the other way round, stops the packing.
- **It is general:** any Krowi addon can use it, and one without the key or the marks is packed exactly as today.

### If A: why the release check does not get weaker
1. Every check of today stays, on the whole build: the same suites, both clients, the same rule for a green run. None is loosened or removed.
2. **New: the zip is held against the checkout that was tested,** file by file. It may differ only in the files under `ignore-in-release:` and in the marked lines of the `.toc`. Anything else stops the release.
3. **New: nothing left in the zip uses the tests.** A lint rule fails on a use of `addon.Tests` outside `Tests/`; and the headless load of the addon runs on the unpacked zip.
4. **New: the packed addon is started once** on Retail and on Mists: log in, open the window and the options, `/reload`, no error of the addon in BugGrabber. A few minutes per client. The kit puts the test build back after it.

What remains: a fault that shows only without the tests loaded and that neither 3 nor 4 finds. To be possible, code would have to lean on something `Tests/` does while it loads, which is what 3 looks for.

## Done when
1. A zip of the addon has no file under `Tests/`, and its `.toc` does not name it. Evidence: the dry run's zip.
2. A test build by `Deploy.ps1` holds the same files as before; only the `.toc` differs, by the two comment lines. On Retail and on Mists the game still shows its title and version, keeps its saved variables and has `/kaftest`. Evidence: a deploy before and after, and one start per client.
3. The zips of two other Krowi repos are the same as before. Evidence: a comparison of their dry runs.
4. The new comparison fails on purpose-made faults: an extra file, a missing one, a changed one, a marked line without its folder and the reverse. Evidence: the kit's tests.
5. The packed addon starts without errors on Retail and Mists, and the memory after login is lower by about the size of the tests. Evidence: a run in the game on the same saved file.
6. The release check still fails when a suite has no green run. Evidence: the gate run with one run missing.

## Rollout
Steps 1 and 2 are work items of their own in those two repos, each with its brief.

1. The addon manager: the two marks and the key in `zipper.py`, with its tests.
2. The kit: `ignore-in-release:` in the shared cases of both readers, the comparison of zip and checkout in the release preflight after the dry run, a deploy of a packed zip for the start in the game, and the release skill's text.
3. This repo: the marks in the `.toc`, the key in `_Packaging/.pkgmeta` (new here), the lint rule, `Tests/README.md` and `.claude/rules/release.md`.
4. A dry run and a start in the game on both clients. The next release that Krowi approves is the first without the tests; no release is part of this.

Steps 1 and 2 change nothing for any addon until step 3.

## Undo
Remove the marks and the key: the next zip has the tests again. A released version cannot be taken back from the hosts, only followed by another.

## Areas of concern
- **What players get differs from what was tested.** The whole cost of A; answered above.
- Anything irreversible: an upload. Hence the comparison and the start before it.
- Every Krowi addon and library is packed by the same code: point 3 of *Done when*.
- `/kaftest` no longer exists in a player's copy. It works only in debug mode; asking a player to run it for a bug report would no longer be possible.
- Data leaving the machine, money, saved variables, taint, texts: none.

### Rules nothing enforces
- That the start of the packed addon really was done for this zip, unless the preflight asks for its record as it does for a library's two-copy run. Proposed as part of step 2.

## Needs you
Whether to do A, and when. Advised: yes, in a quiet moment, and not together with a large release.

## Out of scope
Other files that only the maintainer uses (`Benchmark.lua`, the debug commands): small, and used in bug reports.