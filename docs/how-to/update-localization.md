# How To: Update Localization Strings

Use this guide when adding new UI strings, option labels, category names, or any other user-visible text.

**Commit type:** `locale(enUS): <description>` — e.g. `locale(enUS): add strings for new event filter option`

---

## The Golden Rule

**Update every locale, not only enUS.** A string that is added or renamed goes into `Localization/enUS.lua` and into every other locale file (`deDE.lua`, `frFR.lua`, `ruRU.lua`, etc.), in the same place. A renamed key keeps its existing translations; a new key gets a translation per locale.

---

## Adding a New String

### 1. Open `Localization/enUS.lua`

The file opens with a few lines of code, then the marker and the string list:

```lua
KrowiAF.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge ... AUTOGENTOKEN ]] --

-- [[ Exported at 2026-08-14 12-07-42 ]] --
L["My New Category"] = true   -- new strings go here
L["%c"] = true
```

**Add all new strings directly below the `Exported at` line.** Never add strings above the `AUTOGENTOKEN` marker; the `enus-autogen` lint rule fails on one.

### 2. Add the String Entry

For a string that has been translated (or is ready for translation), use `true` as the value:

```lua
L["My New Category"] = true
L["Filter by event"] = true
```

`true` signals to the locale system "use the key itself as the English value".

If you need the English string to differ from the key (rare), set the value explicitly:

```lua
L["SomeKey"] = "English display text"
```

### 3. Use the String in Code

Reference the string via `addon.L["My New Category"]` in Lua files:

```lua
local categoryName = addon.L["My New Category"]
```

---

## One File per Language

Every text of a language is in its one file, `Localization/<lang>.lua`: plugin texts and Classic-only texts too. The game loads only `enUS.lua` and the player's own language's file (`[AllowLoadTextLocale: deDE] Localization\deDE.lua` in the `.toc`), into KAF's own text table (`Localization/Locale.lua`): a text the player's language lacks shows in English, and a key no file has shows as the key itself. The `locale-missing` lint rule fails on a key the code reads that `enUS.lua` lacks.

---

## What NOT to Do

- **Do not** add or rename a string in enUS only; update every locale file with it.
- **Do not** add strings above the `AUTOGENTOKEN` marker in any enUS file.
- **Do not** rename or reorganize existing string keys — this breaks existing translations.

---

## After Adding Strings

A locale file that lacks a key falls back to the English text.
