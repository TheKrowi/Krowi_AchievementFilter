# Plan: a key binding for the Event Timeline
Brief: [brief.md](brief.md). Status: building

## Steps
1. `Features.lua`: `AddBinding`, `KrowiAF_RunBinding`, the names set in `BuildOptions`. `Bindings.xml`: `KrowiAF_TOGGLE_EVENT_TIMELINE`. `Features/EventReminders/Options.lua`: the binding and its rows through `Into`.
2. Headless `features` (a new `binding` check, off and on), `options` (re-recorded), `help`, `settings`, `events` on both clients; `Check-Repo.ps1`; `krowi:taint-reviewer`.
3. Deploy to Retail; one key press, set in KAF's options and seen in Blizzard's Key Bindings window.
4. PR, merge.

## Follow-ups

## Results
- **Steps 1-2** (2026-12-06): headless on Retail and Classic: features 65 / 0 / 0 (`binding`: off "named, does nothing", on "named, runs"), options 32 / 0 / 0 (fingerprint 408 / `983bca08`, Classic 310 / `8160c9e7`: one row, a label and two keys), help 6 / 0 / 0, settings 23 / 0 / 0, events 33 and 14 / 0 / 0. `Check-Repo.ps1 -ChangedOnly` 0 errors, 0 warnings, `feature-boundary` included. "Event Timeline" is an existing phrase in all 11 languages; no new text.