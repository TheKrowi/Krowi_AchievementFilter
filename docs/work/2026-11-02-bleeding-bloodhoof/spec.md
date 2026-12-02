# Spec: Bleeding Bloodhoof shows as no longer obtainable although players still earn it
Intent: [intent.md](intent.md). Status: accepted

## Requirements
1. On Retail, Bleeding Bloodhoof (611) is Current: the Past obtainability filter does not hide it, and its tooltip keeps the 3.0.2 to 9.0.1 line and adds that it can be earned again since Baine came back.
2. On Mists Classic, 611 keeps the state it has today (none: simply obtainable).
3. Any anchor left on 611 names when Baine left and came back, not a nearby patch.
4. A scenario in the `obtainable` suite reads 611's records and state on both clients.

## Root cause
Data only. `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua:242` gives 611 one record, `Obtainable("Before", "Version", {9, 0, 1})`. The last record decides the state (`Data/TemporaryObtainable.lua:107`), and on Retail its end has passed, so the state is Past (`:157-159`). Nothing records that Baine came back.

The facts, from Warcraft Wiki's Baine Bloodhoof page, Patch changes: "Patch 9.0.1 (2020-10-13): Removed from Thunder Bluff." and "Hotfix (2021-12-17): Returned to Thunder Bluff." The return was a hotfix in the middle of 9.1.5 (live 2021-11-02), not a patch. The reporter earned 611 on 2026-10-31.

On Mists Classic the same record ends at 9.0.1, which has no entry in `DataAddons/Classic/ContentTimeline.lua`, so the end is Unscheduled and the state is none (`Data/TemporaryObtainable.lua:162-163`). Classic is right today.

Reproduction: the reporter's screenshot (the red line above, "Earned by your Warband", 31/10/26), and the snapshot line `ACH 611 | ... | obtainable=[From Version 3.0.2 (own patch) .. Before Version 9.0.1]` in `.claude/tools/headless/snapshots/Achievements.Retail.txt:277`.

## Design
Option B with the date anchor (see Decision). 611 leaves `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua` and goes into the same patch block of each client's Wrath file:
- Retail: `Ach(611):IsPvP():FactionSplit(faction.Alliance, 616):Obtainable("Before", "Version", {9, 0, 1}):Obtainable("From", "Date", {2021, 12, 17}), -- Bleeding Bloodhoof`. The last record decides, so the state is Current; the tooltip lists both records.
- Classic: `Ach(611):IsPvP():FactionSplit(faction.Alliance, 616), -- Bleeding Bloodhoof`. The 9.0.1 cutoff only ever meant "none" there, so dropping it changes nothing a Mists player sees; the scenario's Classic line records that.

Its Horde counterpart 616 stays in Shared; `FactionSplit` names an id, which both clients still register.

## Options considered
- **A. Drop the window (recommended at the gate, not chosen).** Retail: no tooltip line, not hidden by any obtainability filter, not under Time Limited; it reads like any other achievement you can earn. Mists: unchanged. One line in Shared. The 14 months without Baine (2020-10-13 to 2021-12-17) are no longer shown; they tell a player nothing about earning it today.
- **B. Keep the window and add the return (chosen)**, `:Obtainable("From", "Date", {2021, 12, 17})`, the pattern of 7944, 13194 and 11567. Retail: the red 3.0.2 to 9.0.1 line plus a green "This achievement is temporarily obtainable from the start of 17/12/2021 until the end of 01/01/2100.", state Current, so it is listed under Time Limited for good (`docs/obtainability.md`, an open start never ends). The line has to leave Shared for the Retail and Classic Wrath files: in Shared the date has passed on Mists too, which would make it Current and Time Limited there. `Version {9, 1, 5}` instead of the date rounds the hotfix to a patch (forbidden) and in Shared would make Mists Future, as 9.1.5 has no Classic entry.
- **C. A Legacy label** (Hyphie's idea): not part of this fix. Legacy is Blizzard's category placement, not an obtainability state; the achievement window already shows the category, and which Legacy achievements are still awarded is per achievement, which A or B already expresses. Offered separately if wanted.

## Areas of concern
- Taint and secret values: none, data only.
- Clients: Retail changes; Mists Classic must not (requirement 2), checked by the scenario's Classic line and the Classic snapshot. Wrath and Cata Classic are not in the TOC.
- Blizzard API changes: none.
- Other addons, plugins and skins: none; the plugin API does not read obtainability.
- Saved variables and migrations: none.
- Localization: none, no strings.
- Embedded libraries: none.
- Data snapshots: line 277 of `Achievements.Retail.txt` gains the second record, of `Achievements.Classic.txt` loses the `obtainable=` field; the Registries snapshots may show 611 under another source file. Regenerated with `-write` and committed with the change.
- Shared rule: a line moves out of Shared because the clients now differ, which the copilot-instructions allow (client-specific entries go in the client files).
- Player-facing text: a changelog line under the next version's Fixed.

## Verification
- `obtainable` suite, scenario `data-611` (Id 611): Recorded `From Version 3.0.2 own .. Before Version 9.0.1; state=Past` (Retail) and `From Version 3.0.2 own .. Before Version 9.0.1; state=none` (Classic); Target `From Version 3.0.2 own .. Before Version 9.0.1 | From Date 2021-12-17 .. Until Date 2100-1-1; state=Current` (Retail) and `none; state=none` (Classic). Run headless before the fix (open against target), after it (met).
- Headless data load (`load-data.lua Both`), snapshots regenerated and read, `Check-Repo.ps1 -ChangedOnly`, `data-verifier` on 611.
- In game on Retail: `/kaftest obtainable` after deploy, and 611's tooltip with both lines. Mists: `/kaftest obtainable` shows the Classic line.

## Decision
2026-11-02, Krowi: option B, anchored on the date of Baine's return, `"From", "Date", {2021, 12, 17}` (asked whether a patch could be used; chose the date over 9.1.5 once told 9.1.5 is six weeks early). 611 moves out of Shared so Mists stays as it is. Option C (a Legacy label): no, not now.