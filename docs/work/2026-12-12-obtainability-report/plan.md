# Plan: Players report whether an achievement can still be earned
Brief: [brief.md](brief.md). Status: draft

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Api/AchievementDataBuilder.lua`: `AchBuilder:Unconfirmed()` (D1 A), writing `IsUnconfirmed` into the builder's extras.
- `Api/AchievementDataApi.lua`: `KrowiAF.AddAchievementData` sets `IsUnconfirmed = true` on the achievement and on its `AutoFactionSplit` mirror.
- `Gui/AchievementTooltip/NotObtainable.lua`: one muted line "Not confirmed whether this can still be earned" under the record lines, behind the same `tooltips.temporarilyObtainable.show` switch; the section also shows for a marked achievement with no record.
- `DataAddons/Shared/04_Cataclysm/AchievementData.lua` (5285, 5286), `DataAddons/Retail/07_Legion/AchievementData.lua` (10561, 10679), `DataAddons/Retail/10_Dragonflight/AchievementData.lua` (16441), the files of 8793 and 10322: `:Unconfirmed()` (D4 A).
- `.claude/tools/headless/data-format.lua`: the snapshot line shows `unconfirmed`; the snapshots regenerated.
- `Features/ObtainabilityReport/` (D3 A), modelled on `Features/PopOut/`: `ObtainabilityReport.lua` (registration, switch `obtainabilityReport.enabled`, on by default), `Report.lua` (the facts, the GitHub link and the CurseForge text, pure functions), `Window.lua` (the window, an addon-owned `ButtonFrameTemplate` frame registered with `addon.Gui:RegisterFrameForClosing` for Escape, as the Event Timeline), `MenuEntry.lua` (the menu slot's entry, on every achievement, D2 A), `Options.lua` (the switch's section, window group, Order 95, between the right-click menu and Pop Out), `Help.lua` (a short page and a Show me that opens the window), `Files.xml`; `Features/Files.xml` includes it.
- `.github/ISSUE_TEMPLATE/obtainability.yml`: the issue form of D6 A, label `obtainability`, field ids `achievement`, `client`, `addon-version`, `addon-says`, `still-earnable`, `when`, `how`.
- `Localization/*.lua`: every new text in all 11 languages (D5).
- `Tests/Obtainable.lua`: a scenario on 5285 that reads the marker. `Tests/Menu.lua` and `.claude/tools/headless/run-tests.lua`: a report scenario. `Tests/Features.lua`: the feature in `Known`; the features suite's headless boot sets a switch that has no old path by its key.
- `_Packaging/Changelog.md`: a line under 108.0's Added.

## Order of work
1. This plan.
2. The `obtainable` scenario on 5285, recording today's "none; state=none" with the target "none; state=none; unconfirmed"; then the builder, the API, the scenario's reading, the snapshot field and the tooltip line.
3. The seven `:Unconfirmed()` lines; the scenario's Recorded set to its Target; load-data `Both`, the snapshots regenerated and their diff read.
4. The feature, the window and the report functions.
5. The issue form.
6. The texts in 11 languages.
7. The `menu` report scenario and the `features` entry; the suites `obtainable`, `menu`, `features` headless; `Check-Repo.ps1 -ChangedOnly`, then the whole tree once.
8. The changelog.
9. `krowi:taint-reviewer` (by the main session: the builder of this plan runs as a fork that starts no agent).
10. Main session: the look in Retail (gated, after 13:00 and scheduled with the other sessions' runs), then the suites in game on Retail and Mists, the matrix, the memory with the feature off and on; reviews, PR, merge; the label; the link opened on the real repository.

## Risks
- **The marker changes a state by accident:** the scenario and the snapshot diff show only `unconfirmed` added on seven lines.
- **The link breaks on non-ASCII names:** the encoder works on bytes; the report scenario uses a non-ASCII answer and checks it encoded.
- **A personal name in the report:** the facts take no unit, realm or account name; the scenario checks the character's name and realm are absent.
- **Escape:** the window goes through the addon's own closing list (`Gui/FramesForClosing.lua`), never `UISpecialFrames` itself.
- **Mists:** the window's pieces, `SettingsFrameTemplate` (its `NineSlice.Text`, `ClosePanelButton`), `WowStyle2DropdownTemplate`, `WowStyle2IconButtonMixin`, `DropdownWithSteppersMixin`, `InputScrollFrameTemplate`, the `Options_InnerFrame` atlas and `UIPanelButtonNoTooltipTemplate`, are all in `wow-ui-source/classic`, and Krowi_Options uses the same ones on Mists; the menu suite's arrows step opens the window and clicks its dropdowns there.

## Departures from the brief (Krowi, in game on Retail, 2026-12-12)
- **The look:** "i want the krowi options style": the game's Options frame, the achievement's name and id as the page title over the Options divider, section headers, names on the left and controls in a column on the right. The facts list no Achievement row, since the page title shows it; the report still carries it.
- **The answers:** dropdowns with arrows, as the options window's selects, instead of radio buttons; "make not sure default".
- **The boxes:** all are the game's rounded multi-line box in one font, "since or until when 3 lines, how do you know 5, curseforge link 2, text paste 10, github 10".
- **The arrows** follow the choice after an arrow click (Krowi's report that the right arrow stayed greyed); the lesson is in the kit's `WowAddons.md` (Krowi_ClaudeKit #61).

## Proof
- `run-tests.lua <repo> obtainable`, `menu`, `features`: every line PASS, the new targets met.
- `load-data.lua <repo> Both`: 0 problems; `snapshot-data.lua Both -write` diff: seven Retail lines and two Classic lines gain `unconfirmed`; `snapshot-categories.lua Both -check`: 0 mismatches.
- `Check-Repo.ps1`: 0 errors.
- In game (main session), what `Get-AffectedSuites.ps1` printed on 2026-12-13 after the rebase onto `main` (the menu suite's arrows step added to `Get-AffectedSuites.reach`): `Run-GameTests.ps1 help, features, menu, obtainable, options, filters, popups, special, timeline` on Retail and Mists, `-Matrix -Steps all-on, all-off, EventReminders-alone, ObtainabilityReport-alone, PopOut-alone, RewardPreview-alone, RightClickMenu-alone` with those suites on both (`Features/Files.xml` changed), `Read-GameErrors.ps1` 0 KAF errors, the memory with the feature off and on.
- What the tool left to the session:
  - decided: none beyond the list, because `Features/Files.xml` and the feature's `Files.xml` (the load order) are proven by every suite and matrix step loading the addon on both clients.
  - decided: none beyond the list, because the shared load of `Api/AchievementDataApi.lua` and `Api/AchievementDataBuilder.lua` (the `Unconfirmed()` marker) is proven by every suite loading the data, and the obtainable suite's `data-5285-unconfirmed` checks the marker.
  - decided: none beyond the list, because the feature's files' top levels (registration, options, help) run in every suite that loads them, and features, help and options check what they register.
  - decided: menu (its arrows step, now in the `.reach` file), because the window's functions run only when the window opens, which no headless suite does.
  - decided: none, because `Gui/AchievementTooltip/NotObtainable.lua`'s new line is one `AddLine` on the unconfirmed flag the obtainable suite checks.
  - decided: none, because `.github/ISSUE_TEMPLATE/obtainability.yml` is GitHub's, proven by opening the link after the merge (Done when 4).
- After the merge: the link from the window opened on the real repository shows the filled form.

### Results (2026-12-14)
- **Retail 12.1.7, the nine suites:** all green but `menu/obtainability-report`, whose personal-name check found "Krowi", the maintainer's character, in the repository's own address. A test fault: the check now looks only after the link's fixed start (commit "test: the report's personal-name check skips the link's fixed start"), PASS headless and in the matrix's menu runs on both clients. `menu/obtainability-report-arrows` PASS.
- **Retail matrix, seven steps:** 1052 passed, 0 failed, 542 skipped (steps the headless model runs).
- **Mists 5.5.4, the nine suites:** all green, the arrows step PASS. **Mists matrix:** 1023 passed, 0 failed, 464 skipped.
- **Read-GameErrors.ps1:** no KAF error on either client after each run.
- **After the combat fix** (what `Get-AffectedSuites.ps1 -Base HEAD` printed for it: menu, and the matrix steps all-on, all-off, ObtainabilityReport-alone with features and menu): menu green on both clients, `obtainability-report` and the arrows step PASS; matrix Retail 109 passed, 0 failed, Mists 109 passed, 0 failed; no KAF error. decided: none for `Help.lua`'s new early return, because it runs only when the first open is in combat, which no test enters.
- **Memory after a full collect** (the features suite, no threshold): Retail all off 66393 KB, Obtainability Report alone 66569 KB, all on 66753 KB; Mists all off 19115 KB, alone 19262 KB, all on 19379 KB.

## Review findings
| Pass | Finding | Outcome | Lesson |
|---|---|---|---|
| Intent | The plan described the first window (ButtonFrameTemplate, radios) and its Mists risk was stale; the departures Krowi chose were unrecorded | fixed: *Departures from the brief* and the Mists risk above | record each look change in the plan as it is made, not at review |
| Correctness | The "not confirmed" tooltip line hides with the setting that hides the temporarily-obtainable lines | kept: the line is part of what that setting shows, and a player who hid those lines asked for less obtainability text | none |
| Taint | (krowi:taint-reviewer, 2026-12-14) the first open in combat runs Retail's `DropdownWithSteppersMixin:OnLoad`, whose gamepad-navigation marks a secure helper refuses in combat, printing "Interface action failed because of an AddOn" | fixed: the first open in combat waits for `PLAYER_REGEN_ENABLED` (`Check-Repo.jobs` line); Krowi_Options' `build.Select` has the same exposure, in `docs/backlog.md` | a frame built from Blizzard's mixins is built out of combat |
| Proof | (in game) the report's personal-name check matched the character name inside the repository's address | fixed in the test | a check for personal names looks only at what the code adds |
| Proof | (after the merge, Done when 4) the link opened on the real repository filled every field but "Can it still be earned?": GitHub fills only text fields from a link, neither the option's text nor its position picks a dropdown option | fixed: that field is a text field with the same id, the four answers in its description; the addon always writes the English answer | a link fills only an issue form's text fields |

## Follow-ups
Done when 4 (2026-12-14): the link opened in the browser pane on the real repository after the form fix; every field filled.