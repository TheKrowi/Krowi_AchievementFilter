# Brief: a key binding for the Event Timeline
Asked by Krowi (maintainer), 2026-12-06. Source: idea, after the Event Timeline shipped to `main` ([#470](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/470)).
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "Sign")

## What you want and why
Players open the Event Timeline with a button, a menu, the minimap icon or `/kaftimeline`, but cannot put it on a key. A key binding opens and closes it from anywhere, on Retail and Mists, set in Blizzard's Key Bindings window or in KAF's own options, as the Current Zone binding is.

## Done when
1. Blizzard's Key Bindings window lists "Event Timeline" under Krowi's Achievement Filter on Retail and Mists; a key bound there opens the window and closes it again. Evidence: one key press in game on Retail (Krowi, or the kit once the PC is free).
2. KAF's options list it under Keybindings, Custom, after Current Zone: a label and two key boxes; a key set there is the same binding as Blizzard's window shows. Evidence: the `options` suite headless on both clients, re-recorded (new rows and hash), and the same in-game look as 1.
3. With Event reminders switched off the binding still has its name (a static `Bindings.xml` cannot drop it), a press does nothing, and KAF's rows grey out. Evidence: the `features` suite headless; the code path.
4. `Check-Repo.ps1` 0 errors, the `feature-boundary` rule included: `Bindings.xml` and the core name no feature.
5. The timeline's line in the unreleased changelog names the key binding.

## Decisions
- **Where it shows** (Krowi, 2026-12-06: "also in kaf options, we keep the test suite for the release"): Blizzard's Key Bindings window and KAF's options. The in-game suites run at the release gate, not for this change.
- **How the core reaches the feature** (decided by the session): a registry part `AddBinding(name, {Command, Name, Run})` in `Features.lua`. `Bindings.xml` calls one core function with the command, and the core runs what the started feature registered; the registry sets the binding's name whether the feature is on or off. The other way, `Bindings.xml` calling the slash command's handler, passes the lint but ties the core to the feature behind its back, which the boundary exists to prevent.
- **Its name** (decided by the session): "Event Timeline", a phrase already in all 11 languages, so no new translation.
- **A press while the feature is off** (decided by the session): nothing, as the greyed rows show; no chat line.

## Rollout
1. `Features.lua` (`AddBinding`), `Bindings.xml`, the core function, the timeline's registration, the options rows through `Into`.
2. Headless `options`, `features`, `help` on both clients; `Check-Repo.ps1`; `krowi:taint-reviewer` (key bindings and options).
3. Deploy to Retail; one key press (done when 1, 2).
4. PR, merge. The full in-game suites run at the release gate.

## Undo
Revert the PR. A key a player bound stays in their bindings file under the command's name and does nothing until the binding returns.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint: KAF's key boxes call `SetBinding` and `SaveBindings`, which fire `UPDATE_BINDINGS` tainted; the existing key boxes do the same through `options.SetKeyBinding`, a cost the repo accepts (`.claude/rules/taint.md`). Nothing new is called.
- Saved variables: none; key bindings live in the game's bindings file.

### Rules nothing enforces
- The in-game suites skipped for this change run at the release gate (Krowi's words above).

## Needs you
- The signature.
- One key press in game on Retail, unless the PC is free for the kit.
The signature covers: the branch `feature/2026-12-06-timeline-keybinding`, the files above, the headless suites and lint, a deploy to Retail, the push, the PR and its merge.

## Out of scope
- Key bindings for the timeline's other actions (Show untracked, Hide completed, edit mode).
- The full in-game suites (release gate).