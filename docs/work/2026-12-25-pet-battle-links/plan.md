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

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|