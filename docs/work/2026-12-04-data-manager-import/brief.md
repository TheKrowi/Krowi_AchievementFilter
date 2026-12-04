# Brief: The Data Manager's import refuses what is not an export, asks before replacing a character, and keeps the export's earned achievements
Asked by Krowi (maintainer). Source: backlog, "From leaving AceGUI" (code review of [docs/work/2026-11-25-leave-acegui](../2026-11-25-leave-acegui/)); picked up for 107.2 on 2026-12-04.
Status: signed (Krowi, 2026-12-04)

## What you want and why
The Data Manager's Import takes another character's export (from the same player on another account or PC) and adds that character to the list, so the tooltips can show what it earned and how far it got. The import has three gaps, all older than 107 and none reported:
1. **Text that decodes but is no character export gives a Lua error**, and can leave the saved data half written (a character in the list without achievements, or achievements without a character).
2. **Importing a character already in the list replaces it without asking.** An older export of a character, the logged-in one included, rolls that character's progress back to the export.
3. **The import keeps an earned achievement only when the importing character earned it too.** So an alt's export shows as "not earned" for every achievement the alt earned and this character did not, which is most of what the import is for.

The outcome: an import never gives an error or writes half a character, never replaces one without the player's yes, and brings in everything the export says.

## Done when
1. Test first: scenarios in the `datamanager` suite (`Tests/DataManager.lua`), each on a made-up character and putting back every entry it touched, as `import-roundtrip` does:
   - `import-not-an-export`: a string that decodes to a table without `Guid`, `Character`, `Completed`, `NotCompleted` (and one to a number): `Recorded` is `error`, `Target` is "refused, nothing written".
   - `import-existing-character`: importing a character already in the list: `Recorded` "replaced", `Target` per the decision below.
   - `import-own-character`: importing the logged-in character's own export: `Recorded` "replaced", `Target` "refused".
   - `import-earned-elsewhere`: an export with an achievement this character has not earned: `Recorded` "not kept", `Target` per the decision below.
   Headless if the suite's model can run `ImportCharacter` (settled in the plan), else in game on Retail and Mists (`/kaftest datamanager`).
2. `import-roundtrip` and `export-roundtrip` stay as they are.
3. In game, Retail and Mists: `/kaftest datamanager` green, `Read-GameErrors.ps1` no new row; the replace question seen by Krowi (the look gate, one screenshot).
4. `Check-Repo.ps1 -ChangedOnly` 0 errors (every new text in all 11 languages); `krowi:taint-reviewer` finds nothing.

## Root cause
All three are in `addon.Gui.DataManager.ImportCharacter` (`Gui/DataManager/DataManager.lua:112-156`), called by the import window's button (`Gui/DataManager/Frame/FrameMixin.lua:7-15`, which closes the window only when it returns true):
1. It checks only that decoding, decompressing and deserializing worked (`:116-127`), then writes `CharacterList[data.Guid]` (`:129`) and loops over `data.Completed` and `data.NotCompleted` (`:137`, `:147`). A string that deserializes to anything else errors in those loops, after the character is written; `SetNotEarnedBy` and `SetCriteriaProgress` also read `CharacterList[guid].Ignore` (`Data/SavedData/AchievementData.lua:72`, `:81`) and error when the export had no `Character`.
2. `:129` overwrites the list entry with no look at what is there, and `SetNotEarnedBy` resets that character's progress on each achievement before the export's is written (`AchievementData.lua:76-77`).
3. Each entry goes through `addon.GetAchievementInfoTable(id)` (`:138`), which reads the **logged-in** character; `SetEarnedBy` keeps an entry only if `WasEarnedByMe` (`AchievementData.lua:65-67`), so only what the importer also earned is kept. The `NotCompleted` loop already sets `WasEarnedByMe = false` itself (`:149`); the `Completed` loop does not set it to true. The `import-roundtrip` scenario picks an achievement the player earned for that reason (`Tests/DataManager.lua:60-61`).

## Decisions
**1. A character that is already in the list.**
- **A. (Recommended) Ask first, and refuse the logged-in character.** Importing a listed character opens a question, "Replace <name>'s achievements with this export?", Yes or No, like the list's own delete question (`CharacterListEntryMixin.lua`). Importing yourself is refused with a line in the import window ("This is the character you are logged in with"): the addon keeps your own data current from the game. Cost: one question and one line, each in 11 languages, and a look gate.
- **B. Refuse the logged-in character only; others are replaced as today.** No question; one line in 11 languages. An older export of an alt still rolls that alt back without warning.
- **C. Merge instead of replace:** keep each achievement's newest state from either side. No question needed, never loses progress; but "newest" needs dates the export does not carry for progress, so it is guesswork for criteria. Not recommended.

**2. Earned achievements this character has not earned.**
- **A. (Recommended) Keep every achievement the export says was earned**, with its date. The imported alt then shows in "earned by" tooltips for everything it earned, which is what an import is for. Cost: one line in `ImportCharacter`; an older import does not change until it is imported again.
- **B. Keep today's behaviour** (only what both earned). Nothing to do; imported alts keep showing as "not earned" for their own achievements.

Without a decision the import keeps all three gaps. Recommendation: 1A and 2A.

Answered by Krowi, 2026-12-04: **1A and 2A** ("Both questions as recommended").

**3. Text that cannot be imported** (any refused text: one that does not decode, decompress or deserialize, and one that is no character export). Krowi, 2026-12-04, at the signature: "If bad text then give user a popup telling them." This replaces the session's silent refusal below: the import shows a popup (Krowi_PopupDialog, as the replace question), "This is not a character export of {addonName}.", with OK; nothing is written and the import window stays open with the text, so it can be fixed or replaced. One more text in all 11 languages; `import-not-an-export`'s `Target` is "refused, nothing written, popup shown".

Decided by the session, then changed by Krowi's decision 3 (a popup instead of a silent refusal): a string that is no export (gap 1) is refused like every other bad string: nothing written, the window stays open, no error. Checked before anything is written: `data` is a table, `Guid` a string, `Character`, `Completed` and `NotCompleted` tables.

## Rollout
1. Branch `fix/2026-12-04-data-manager-import`, this folder, the brief signed.
2. Test first (Done when 1), then the fix, then `Recorded` set to `Target`.
3. The texts in all 11 languages; their CurseForge export (asked first, as always).
4. Look gate: the replace question on Retail, a screenshot for Krowi.
5. Headless suites, lint, taint review, `/code-review`; PR into `main`, merged by the session; `### Fixed` lines under the next version.
6. In game with the next release gate (the release is Krowi's go).

## Undo
Revert the merge commit. Imports made with the fix stay valid saved data (same shape); nothing to migrate back.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none. An import still replaces a character when the player says Yes, as today without asking.
- Taint and secret values: none expected; addon frames and saved data only. The question uses Krowi_PopupDialog like the list's delete. Reviewed by `krowi:taint-reviewer`.
- Retail, Mists and Forever: the Data Manager is the same on Retail and Mists; tested on both. Forever does not load KAF.
- Plugins and skins: none on these frames.
- Saved variables and migrations: same shape; no migration. Earlier imports keep what they had.
- Every locale: three new texts (1A's question and refusal, 3's popup), all 11 languages in the same change, exported to CurseForge with Krowi's go.
- The data snapshots and the headless pipeline: unchanged.
- Background jobs that allocate: none.

### Rules nothing enforces
- The scenarios write saved data and must put every entry back, also when a check fails (`Tests/DataManager.lua` header); the review checks it.

## Needs you
- Decisions 1 and 2, then the signature.
- The look gate (the question, a screenshot), and the CurseForge export of the new texts.
- After that, only the release.

The signature covers: this branch and worktree, the edits in the files above, `Tests/DataManager.lua` and the locale files, the headless and in-game test runs, pushing this branch, the PR and its merge.

## Out of scope
- The export side, the character list's other buttons and the Map Verifier tab.
- Dates for criteria progress in the export format.