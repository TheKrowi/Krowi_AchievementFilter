---
paths:
  - "Tests/**"
  - ".claude/tools/headless/**"
---
# Scenario suites and the headless model

- The suites in `Tests/` run headlessly through `.claude/tools/headless/run-tests.lua` and in game through `/kaftest <suite>` (debug mode on, out of combat). Each suite, the in-game runner, the matrix and adding a suite: `Tests/README.md`.
- A scenario carries `Recorded`, the behaviour of the current code, and `Target`, the desired behaviour. `Recorded` is what the headless run prints for today's code; for GUI behaviour it is also confirmed by the in-game before-run (`docs/sdlc-playbook.md`, *Feedback loop*) before it is committed. It passes while the code behaves as recorded, so a behaviour change is a reviewable diff and the open targets stay visible without failing anything.
- A bug fix is built test first: a scenario records the buggy behaviour as `Recorded` and the spec's behaviour as `Target`; then only the code is fixed, and `Recorded` is set to `Target`. Every fixed bug leaves its scenario behind. A data bug is reproduced by the headless data pipeline or a `data-verifier` finding instead.
- When an in-game run differs from the headless model, update the model in `.claude/tools/headless/run-tests.lua` before releasing.
- The headless data pipeline (`load-data.lua`) stubs the WoW globals: extend the stubs in `runClient` when a new WoW global is used at load time.
- `scheduler` and `sources` are game-only probes and `pictures` makes the help pictures; the release gate leaves those three out.
- **Code that moves takes its checks along.** A stand-in that counts the old call keeps passing once the code goes another way, and a scenario that calls a slot itself never sees the core stop calling it. After a move, count the effect (a frame's state, a saved value), run through the real caller, and break the code once to see the check fail (docs/work/2026-12-25-calendar-feature, docs/work/2026-12-25-browsing-history-feature).
- **Check what the player sees of a text** (docs/work/2026-12-25-category-header-styles): `IsShown` is true for a text with alpha 0, so read the alpha too; and a skin's `SetFont` outlives a later `SetFontObject`, so read the size under each skin.
- **A look is judged in both row sizes, with titles centered and on the left, and at each alignment**, under each skin: a page's edges are darker than its middle, and every flaw the pictures showed was outside the first layout looked at (docs/work/2026-12-25-category-header-styles).