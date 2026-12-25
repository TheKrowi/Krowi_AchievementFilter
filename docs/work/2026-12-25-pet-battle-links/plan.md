# Plan: Pet battle links as a feature that switches off
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Features/PetBattleLinks/` (new): `PetBattleLinks.lua` (registration, `Start`), `Api.lua` (the data kind and the `KrowiAF` functions, from `Api/PetBattleLinkDataApi.lua`), `MenuEntry.lua` (was `Gui/PetBattleLinks/MenuEntry.lua`), `Options.lua`, `Help.lua`, `Files.xml`.
- `Data/DataLoader.lua`: the kind leaves the core's list. `Gui/FilesClassic.xml`, `Gui/FilesModern.xml`, `Features/Files.xml`.
- Four new texts in all 11 languages; the changelog.
- The suites `features`, `help`, `options`, `settings`, `loader`; `docs/architecture.md`, `Tests/README.md`.

## Order of work
1. The feature, then the new checks and the deliberate count changes: one option, one section, one help page, one setting, the kinds' order.
2. Documents, lint with the snapshots, the reviews, the pull request.
3. The game test, then the merge.

## Risks
- **A plugin that adds links while the feature is off:** the three functions return first (`links-from-a-plugin`).
- **The order of the task groups changes:** the snapshots hold the result.

## Proof
- Headless, both clients: every suite passes in the lint (`Check-Repo.ps1`, whole tree), and the data snapshots are unchanged. Its one error, the unused text "Report Achievement" (`Localization/enUS.lua`), is `main`'s own.
- New checks: `features` `PetBattleLinks-*` with every switch off, every switch on, and with only the right-click menu, only Transmog Sets or only Pet Battle Links off; `loader` `links-from-a-plugin`. `-menulinks` fails when a line opens another page, has no text or loses its parts, and names an achievement whose entry raises (each tried on a changed `MenuEntry.lua`).
- decided: the suites and matrix steps `Get-AffectedSuites.ps1` prints and no more, because what it leaves to the session is the load order and the shared load, which those suites run through, and the help page's Show me, which the look covers.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review: no findings | - | none: nothing to learn from |
| Code review: `menulinks` compared counts only and passed with wrong or empty lines | `DiffersFrom` | `Tests/Features.lua` |
| Code review: an entry that raises became a SKIP, which the in-game run accepts | counted as wrong, with the id | `Tests/Features.lua` |
| Code review: the help says every pet battle achievement has guides; many have none | `Help Pet Battle Links Intro` in 11 languages | none: one text |
| Code review: "руководство" beside "гайд" (ruRU) | the two texts | none: one language |
| Code review: "Guide" beside "Leitfaden" (deDE) | not changed | none: the menu entry's own name is English there |