# Plan: a key binding for the Event Timeline
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features.lua`: `AddBinding`, `KrowiAF_RunBinding`, the bindings' names set in `BuildOptions`.
- `Bindings.xml`: `KrowiAF_TOGGLE_EVENT_TIMELINE`, calling `KrowiAF_RunBinding`.
- `Features/EventReminders/Options.lua`: the binding (`AddBinding`) and its label and two keys in Keybindings, Custom (`Into`).
- `Tests/Features.lua`: the `binding` check, off and on. `Tests/Options.lua`: the fingerprint re-recorded.
- `_Packaging/Changelog.md`: the timeline's line names the key binding.

## Order of work
1. The registry part, the binding and the rows.
2. Headless `features`, `options`, `help`, `settings`, `events` on both clients; `Check-Repo.ps1`; `krowi:taint-reviewer`.
3. Deploy to Retail; one key press, set in KAF's options and seen in Blizzard's Key Bindings window.
4. PR, merge.

## Risks
- The core naming the feature: the `feature-boundary` rule, and `Bindings.xml` reaching the feature only through the registry.
- A press while the feature is off: the `binding` check's off state.
- The option rows: the `options` fingerprint and `every-option-mapped-once`.

## Proof
- Done when 1, 2: the key press on Retail (Krowi).
- Done when 2, 3: headless `options` and `features`, all passed, the `binding` check "named, does nothing" off and "named, runs" on.
- Done when 4: `Check-Repo.ps1 -ChangedOnly` 0 errors.
- Done when 5: the changelog diff.

## Follow-ups
None: the full in-game suites run at the release gate (brief, Decisions).

## Results
- **Steps 1-2** (2026-12-06): headless on Retail and Classic: features 65 / 0 / 0 (`binding`: off "named, does nothing", on "named, runs"), options 32 / 0 / 0 (fingerprint 408 / `983bca08`, Classic 310 / `8160c9e7`: one row, a label and two keys), help 6 / 0 / 0, settings 23 / 0 / 0, events 33 and 14 / 0 / 0. `Check-Repo.ps1 -ChangedOnly` 0 errors, 0 warnings, `feature-boundary` included. "Event Timeline" is an existing phrase in all 11 languages; no new text. `krowi:taint-reviewer`: no taint, no secret values; the press only shows or hides KAF's own window (`SetShown`), the key rows use the existing `SetKeyBinding`.
- **Step 3** (2026-12-06, Retail 12.1.7, this branch deployed): a key bound in KAF's Keybindings, Custom; Krowi: "works". Done when 1 and 2 met.