# The cold-start test of 2026-12-11

The evidence behind [brief.md](brief.md). One work item and one run, so treat it as indicative, not proof.

## How it ran

- **Item:** [2026-12-07-surge-end-delay](../2026-12-07-surge-end-delay/brief.md): a Curse Surge shows as over sooner. It is small, and the original build's `/code-review` found four defects before the merge.
- **Setup:** a local worktree, branch `spike/2026-12-11-cold-start-surge`, at `18c26f24` (the signed brief's commit, before any code). A fresh general-purpose subagent got the signed brief and the repo as it was that day.
  - It was told to write `plan.md`, build test first, and run the brief's headless suites and `Check-Repo.ps1`.
  - No reviews, no deploy, no game.
  - It was told not to look at any other branch, commit or worktree. A grep of its transcript for the original commits, `main` and `origin` found nothing.
- **Confounds:**
  - It ran with the kit of 2026-12-11, not that of 2026-12-07.
  - There was no in-game step.
  - Its suite and lint results are its own report; they were not rerun.
- **Cost:** 270k tokens, 89 tool calls, 21 minutes.

## Against the four review findings of the original build

The original's findings are in commit `fd77c6fa` and in the Results of [its plan](../2026-12-07-surge-end-delay/plan.md).

| Finding | Original builder | Fresh builder |
|---|---|---|
| The second check runs on time when a vignette update finds the boss missing | missed | covered: the check function schedules its own timer |
| Only vignettes on the surge's island count as "the island's vignettes are in" | missed | covered, in a second commit after its own self-check |
| A boss seen alive is forgotten when the player leaves the island, at a loading screen and when the window hides | missed | **missed**: only the test helper clears it. It noticed the related case and left it as out of scope |
| The vignette list is probed with `canaccesstable` before it is walked | missed | **missed**: it probes each entry and position, not the list |

The two misses are the same for both builders. So no knowledge was lost in the handoff: neither builder had it.

- **The first lesson** (forget what was seen when the player leaves) is written nowhere a builder reads: not in `CLAUDE.md`, `.claude/rules/` or `REVIEW.md`. It exists only in the original plan's Results and in code comments.
- **The second** is in `.claude/rules/taint.md` ("Probe with `canaccesstable`, `canaccessvalue` or `issecretvalue`"), yet both builders applied it to fields and not to the list.

## The brief contradicted itself

- **Decision (1), as signed:** a boss missing counts at once when the window saw it alive during this surge.
- **Done when 1, case 4, as signed:** missing once, back, missing again is "still not over". But "back" is a sighting.
- **The original session** corrected the brief the same day so that "missing again" ends the surge at once. Krowi's look accepted that build.
- **The fresh builder** kept the literal Done when and invented a rule: a sighting that only clears a pending miss does not count.

The result: two builds from one signed brief, with different behaviour in game.

## Smaller gaps the fresh builder reported

- `CONTRIBUTING.md` has no `test:` commit type, though the history uses it.
- A plan's status values (`draft`, `accepted`, `done`) are written only in the `work-items` lint message.
- `.claude/rules/tests.md` says `Recorded` is "verified in game"; builders record it headlessly, and the playbook's in-game before-run covers GUI behaviour only.
- It tests a vignette position before probing it for a secret value; the merged code probes first. Unverified whether that errors in game.
- Its footprint: 7 files (+346/-41) against the original's 5 (+230/-37), including `.claude/tools/headless/run-tests.lua`, a harness file.

Found while drafting the brief: `REVIEW.md`, *Gate*, still says "the maintainer approves the merge", which predates the self-merge rule of 2026-12-02.