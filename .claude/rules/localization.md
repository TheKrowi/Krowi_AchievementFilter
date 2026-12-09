---
paths:
  - "Localization/**"
---
# Localization

- `Localization/enUS.lua` opens with a few lines of code, then the `AUTOGENTOKEN` comment, then the string list with its `-- [[ Exported at ... ]] --` line. Add new strings directly below that `Exported at` line, never above the marker (the `enus-autogen` rule and the kit's guard hook catch one above it). Every locale file has the same layout and the same rule.
- A string that is added or renamed is updated in **every** locale file, not only enUS: carry an existing translation over to a renamed key, and translate a new one.
- **Every feature's texts are in every language** (Krowi, 2026-11-11): each text a feature under `Features/` or the registry shows has a line in all 11 base locale files, its older strings too, never English left for some languages; the `feature-texts` lint rule fails otherwise. A phrase that puts a feature's title in a sentence names it through the language's word for "feature" ("la fonction {feature}", "die Funktion {feature}"), so the grammar agrees with that word and not with the title's gender.
- **A text nothing reads leaves every language** in the change that removes its last reader (`locale-unused` rule, Krowi, 2026-12-09). A key the code builds from parts (`"ElvUI " .. name`) needs its prefix in `.claude/tools/LocaleUnused.ps1`. After the merge the removed keys are deleted on CurseForge with `Sync-Localization.ps1 -Export -Delete`, which asks Krowi unless the brief's signature names them.
- **One file per language** (`Localization/<lang>.lua`, Krowi, 2026-12-09; docs/work/2026-12-09-locale-one-file): plugin and Classic-only texts go there too, among the others. The `.toc` loads `Locale.lua`, `enUS.lua`, the player's own language's file (`[AllowLoadTextLocale: deDE] Localization\deDE.lua`) and `Shared.lua`, in that order; `Locale.lua` is KAF's text table (`addon.L`, a missing key reads as itself), no AceLocale. A new language is a file with the same head and a line in the `.toc`.
- **Every literal key the code reads has a text** (`locale-missing` rule): `L["..."]` or `addon.L["..."]` needs an enUS line or a `Shared.lua` line, or players see the key. A file whose `L` is another table (`addon.Util.L`) is excepted in `Check-Repo.ignore` by key.
- The sync with CurseForge runs only through the kit's `krowi:localization` skill. Guide: `docs/how-to/update-localization.md`.