---
paths:
  - "*.lua"
  - "*.xml"
  - "Gui/**"
  - "Features/**"
  - "Options/**"
  - "Settings/**"
  - "Plugins/**"
  - "Data/**"
  - "Tests/**"
---
# Taint and secret values

Most fixes (the changelog's dev notes, the root causes in `docs/work/*/brief.md`, and in `spec.md` in older folders) are taint or secret-value errors; the workspace rules hold the general ones.

## This addon
- Never override Blizzard API functions (`GetAchievementCriteriaInfo`, `GetAchievementNumCriteria` and the like); that approach was removed years ago and its leftovers still cause bugs.
- The only globals the addon writes on purpose are the FrameXML UI functions it replaces in `addon.OverwriteFunctions` and the polyfills for removed API in `addon.LoadBlizzardApiChanges` (both in `Gui/BlizzardOverrides.lua`). They are listed in `.claude/tools/Check-Repo.globals`, and the `globals` rule fails on any other write to the global environment. A new global is allowlisted there with a reason, and needing one is a design smell.
- Do not compare or do arithmetic on values from `C_Calendar`, aura or objective-tracker APIs without considering `SecretInChatMessagingLockdown`.
- `TaintDiagnostics.lua` and `Diagnostics.lua` exist for probing this; `addon.Diagnostics.DebugEnabled()` gates debug paths.
- `krowi:taint-reviewer` reviews every change to GUI code, hooks, event handlers or lockdown-protected APIs.
- The known taint left in Blizzard's own achievement tabs and the fixes waiting for it: `docs/backlog.md` (the #300 section) and `docs/codebase-analysis.md`.

## The general rules
For contributors without Krowi's workspace kit, which holds these for every Krowi addon. Older code breaks some of them; it is not changed in passing, only by a work item. The cases that existed when the lint rules came are listed with their reasons in `.claude/blizzard-api.allow` (the rules are the kit's: its edit hook checks each edited file, `Check-Repo.ps1` the tree); a new exception needs `krowi:taint-reviewer`, a reason in the brief and a line there.
- Hook Blizzard functions with `hooksecurefunc` only, and never `SetScript` a Blizzard frame's handler. This addon also post-hooks Blizzard frames with `HookScript` (in `Gui/`, `Options/`, `Plugins/`); that still runs addon code inside Blizzard's, so a new one needs the review (repo rule; `docs/codebase-analysis.md` row 22 keeps `addon.TooltipData.Load` off for that reason). The `blizzard-frames` rule fails on any of the three on a Blizzard frame or function that the allowlist does not name.
- The functions in `addon.OverwriteFunctions` are existing replacements with known taint (`docs/backlog.md`, the #300 section). Add no new replacement there, or anywhere, without a work item and the review.
- Never add or replace fields on Blizzard frames, and never assign into a `C_*` namespace: shim a missing API into a file-local function (`blizzard-frames`, `c-namespace-write`). A `C_X.Y` Retail no longer has fails `c-api`.
- Do not make Blizzard frames refresh (show, update or re-layout) from addon code: their code then runs tainted. Calls that already do, such as `HideUIPanel(WorldMapFrame)` in `Gui/WorldMapButton/WorldMapButtonMixin.lua`, are left as they are unless a work item takes them up; a new one needs the review. `securecall` does not launder taint.
- `SetBinding` and `SaveBindings` fire `UPDATE_BINDINGS` at once, which runs Blizzard's binding displays tainted for the session. The addon calls them on purpose, with that cost accepted: from the key binding options (`Options/Options.lua`, `Options/General.lua`) and for the Y key move of #197 (`Gui/Gui.lua`). Bindings are read or moved at `PLAYER_LOGIN`, never at `ADDON_LOADED`.
- Setting a CVar runs every `CVAR_UPDATE` handler tainted, and closing Blizzard's Settings window from addon code runs its commit tainted: leave both to the player (`set-cvar`, `settings-panel-close`; a CVar set inside Blizzard code the addon calls is not seen, so calls that open Blizzard's panels have their own rules, such as `collections-journal`). An in-game test routine never sets a CVar (the `miniWorldMap` calls in `Tests/WorldMap.lua` predate the rule; `docs/backlog.md`).
- Secret values (12.x): fields from calendar, aura, tracker, chat and tooltip-data APIs turn secret under communication, encounter, Mythic+, PvP or map restrictions, and comparing or computing with them errors. Probe with `canaccesstable`, `canaccessvalue` or `issecretvalue` and stop cleanly.
- **Probe the list, not only its entries.** A table a `C_*` call returns can itself be secret: probe it with `canaccesstable` before it is walked, measured or indexed, then each value before it is tested. `C_VignetteInfo.GetVignettes` is the case (`Features/EventReminders/Timeline/Timeline.lua`, `BossUp`). A readable table whose fields turn secret, such as `C_Calendar.GetDayEvent`'s, takes a probe on the field instead (`Data/EventData.lua`). The kit's `secret-list` rule warns on an unprobed walk of the calls its hand list names (`tools/secret-list.txt` in Krowi_ClaudeKit); a call play shows to return a secret table goes on that list with its source.
- `C_UI.Reload` is protected: an addon cannot reload itself.