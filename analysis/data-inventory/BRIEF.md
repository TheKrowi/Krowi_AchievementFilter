# Data and state inventory of Krowi_AchievementFilter: worker brief

Every worker reads this file in full before starting. Your own prompt names your slice code.

## Context

Krowi plans a clean-room rebuild of this addon (Krowi's Achievement Filter, KAF: WoW addon, Lua 5.1 and WoW XML, Retail and Classic from one tree). The legacy code is never refactored or changed; it is only the reference for behaviour. The rebuild keeps the same functionality and may differ slightly where that is more intuitive for the player.

Goal: a complete inventory of every piece of data and state the addon holds, so the rebuild can reproduce the behaviour. Describe WHAT exists, not how the code is structured.

- Baseline: commit `71729da4` (branch `analysis/2026-12-07-data-inventory`, worktree `E:\World of Warcraft Addon Development\Krowi_AchievementFilter\.claude\worktrees\analysis-2026-12-07-data-inventory`). Every `file:line` cites that tree. Use paths relative to the worktree root, forward slashes: `Settings/Store.lua:42` or `Settings/Store.lua:42-57`.
- Your files: `analysis/data-inventory/slices/<SLICE>.files.txt` (one path per line). You inventory objects **defined** in those files. To find writers and readers, grep the **whole** shipped tree (everything outside `.claude/`, `docs/`, `raw/`, `analysis/`).
- Load order is the `.toc` (`Krowi_AchievementFilter.toc`) and the `Files.xml` files. `Gui/FilesModern.xml` loads on Retail only, `Gui/FilesClassic.xml` on Wrath/Cata/Mists; `DataAddons/Retail` Retail only, `DataAddons/Classic` Classic only. Record which clients load each object.
- Saved variables (from the `.toc`): `KrowiAF_DebugTable, KrowiAF_Settings, KrowiAF_Options, KrowiAF_SavedData, KrowiAF_Filters, KrowiAF_SearchOptions, KrowiAF_Achievements, KrowiAF_MapVerifier`, all `## SavedVariables` (per account; any per-character, per-realm or per-profile split is inside the table and must be described). There is no `SavedVariablesPerCharacter` line.

## Rules

- **Read only.** Never edit, create or delete any file except your own output file. No git writes, no game client, no deploy, no network.
- Do not read anything under `analysis/` except this brief and your files list (older analysis there was built on an older tree and is out of scope).
- Describe the legacy addon EXACTLY as it is, odd or buggy behaviour included. Do not clean it up or idealise it.
- Cite `file:line` for every claim. No evidence: write `not found`. Never guess.
- A purpose you cannot establish: flag `UNCLEAR` and give your hypothesis, labelled `Hypothesis:`.
- Flag `LEAK`: runtime state that ends up saved by accident, or saved state that is never read (dead data); say which.
- Flag `DUPLICATE`: the same information stored in more than one place; name the other place(s) with `file:line`.
- Do not propose code changes to the legacy addon.
- Read every file in your list in full, except where your prompt allows skimming; list what you skimmed and why.
- Lines are cheap, guesses are expensive: when in doubt, open the file.

## Categories: exactly one per object

Codes: `STATIC`, `SETTING`, `PERSISTED`, `RUNTIME`, `UI`, `EXTERNAL`.

1. `STATIC`: hard-coded tables, constants, lookup lists, IDs (spells, items, zones, NPCs, achievements, maps), localization strings, default values.
2. `SETTING`: user-configurable options (options panel, slash commands, dropdowns, toggles, menu checkboxes), with their defaults.
3. `PERSISTED`: anything stored in a saved variable that is not a SETTING or UI object. State which saved variable and its scope inside it (account, character, realm, profile).
4. `RUNTIME`: session-only variables: caches, timers, tickers, flags, queues, counters, state machines, current mode.
5. `UI`: frames, positions, sizes, visibility, scale, selected tab, scroll position; whether persisted or not.
6. `EXTERNAL`: game events listened to, API calls whose results are stored, addon messages and comms, hooks into other addons or Blizzard functions (`hooksecurefunc`, `HookScript`, replaced functions), slash commands registered, key bindings, addon compartment, LibDataBroker/LibDBIcon objects.

Tie-break, in this order: player can change it → `SETTING` (note where it is stored); describes a frame or its placement → `UI`; lives in a saved variable → `PERSISTED`; else by nature.

Granularity: one entry per named object (a table, a variable, a frame, an event registration set, a hook). A table with many keys of the same kind is one entry with its full schema, not one entry per key; a settings declaration list is one entry per setting (each is a separate player-facing option). Group many identical registrations (for example the events one frame listens to) into one `EXTERNAL` entry per handler, listing each event with its line.

## Output file

Write exactly one file: `analysis/data-inventory/slices/<SLICE>.md`, UTF-8, in this exact structure (a script parses it; keep the headings and the bold field names verbatim):

```markdown
# Slice <SLICE>

## Entries

### <SLICE>-001 <name as in code>
- **Category:** RUNTIME
- **Location:** `Gui/Gui.lua:12-30`
- **Clients:** Retail, Classic (or: Retail only, because Gui/FilesModern.xml:7)
- **Shape:** prose, then a schema block where it is a table:
  ```
  {
    [achievementId: number] = {   -- example: [5313] =
      Earned: boolean,            -- example: true; nil when never seen
      Date: number?               -- optional; time() value
    }
  }
  ```
- **Default:** the initial value, with `file:line`
- **Lifetime:** static | session | saved (`KrowiAF_X`, scope) | rebuilt on <event/function> (`file:line`)
- **Writers:** `func` (`file:line`), ... or `not found`
- **Readers:** `func` (`file:line`), ... or `not found`
- **Flags:** none | UNCLEAR (Hypothesis: ...) | LEAK (...) | DUPLICATE (of ...)  (several allowed, separated by ` ; `)
- **Notes:** odd or buggy behaviour, client differences, nil handling. Optional.

## Migrations

### <SLICE>-M01 <short name>
- **Location:** `file:line`
- **Trigger:** version check, if-nil-then-set, rename, cleanup, "fix" of old data ...
- **What it does:** exact before → after, including what it deletes
- **Saved variable(s):** ...
- **Runs:** once / every load / every login / on event X

## Suggestion candidates

### <SLICE>-C01 <short title>
- **Current behaviour:** with entry id(s) and `file:line`
- **Proposed behaviour:** for the rebuild
- **Why more intuitive for the player:**
- **Impact on existing saved data:** does old data need converting?
- **Risk:** what could a player who relies on the current behaviour lose?

## Files read
- `path` full
- `path` skimmed: reason

## Notes
Anything cross-cutting you saw outside your slice that another worker should not miss (one line each, with `file:line`).
```

Suggestion candidates are user-facing only (what the player sees, sets or loses), never code style. They are proposals for Krowi to approve or reject; nothing is decided. Every "if nil then set default", version check, rename or clean-up of saved or settings data goes under Migrations, even a one-liner.

Number entries from 001 in file order. Use `none` rather than leaving a field out.

## What to return to the coordinator

Only this, under 200 words: the output path; entry counts per category; counts of migrations, suggestion candidates, UNCLEAR, LEAK, DUPLICATE flags; any file in your list you could not read in full; anything blocking. No entry content.