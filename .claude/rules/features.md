---
paths:
  - "Features/**"
  - "Features.lua"
  - "Slots.lua"
---
# Features that switch off

Since 106 (`docs/work/2026-11-08-feature-split-poc`) a feature lives in `Features/<Name>/` and registers with the registry (`Features.lua`) while its files load; loading them makes nothing (no frame, hook, script, event, timer or slash command). The registry starts it at `ADDON_LOADED` only while its switch is on in the profile, and a switch takes effect after a reload. A feature registered without `Switch` always starts and has no switch row (the Data Manager, `docs/work/2026-12-05-data-manager`); the `features` suite checks it in the on state only.

A feature reaches the core through the slots (`Slots.lua`: achievement data fields, row icons, row blocks under the selected row's objectives, row parts, row modifiers, the tooltip's sections and objectives lines, achievement menu entries, the Data Manager's debug logs (`DataManagerTabs`); the right-click menu hosts the menu slot, which the core opens through `Slots.AchievementMenu.Open`) and the registry's parts: options (built in one step at `ADDON_LOADED`, `BuildOptions`; rows put into a core group, `Into`; rows built after the rest, `Late`; several sections, `Sections`; rows on top of a core section, `Section.Joins`), a help page per `AddHelp` call (`Attach` for a Show me of its own kind), a kind of data only it reads (`AddDataKind`, left out of the login load while it is not started), after the data load (`AfterDataLoad`) and after Blizzard's achievement window loads (`AfterAchievementUI`). A plugin's skin of a feature is a part of that plugin in `Plugins/<Plugin>/<Feature>.lua` (`AddPart`), which installs only for a started feature; the core never names a feature and a feature never names another (`feature-boundary` lint rule; Tests exempt).

**A start that fails costs only its feature** (`docs/work/2026-12-06-error-isolation`). The registry runs each feature's switch read, `Start` and data fields under one `xpcall`; one that raises is reported, counts as not started, loses every slot entry it added (`Slots.Drop`), and its help pages say it could not start. Frames and Blizzard hooks it made before the error stay, since `hooksecurefunc` cannot be undone. So a `Start` adds its slot entries, frames and hooks first and starts last what acts on its own: event listeners, timers and tickers (Event reminders' listener, the Pop Out's logout log). The core calls the row slots' entries protected and keeps one that raises. Not linted; a review checks it.

Every feature PR proves: the `features` suite headless, the boundary rule, every text of the feature in all 11 languages (`feature-texts` rule, `.claude/rules/localization.md`), the matrix steps and suites `.claude/tools/Get-AffectedSuites.ps1` prints, on each client it names (`.claude/tools/Run-GameTests.ps1 -Matrix -Steps ... -Suites ...`; docs/work/2026-12-12-affected-suites), and the memory after login with the feature off and on. The whole `/kaftest matrix` runs before a release, where the release gate asks for it.

The registry, the slots and the first feature in detail: `docs/architecture.md`, Features.