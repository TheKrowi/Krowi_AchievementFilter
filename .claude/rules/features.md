---
paths:
  - "Features/**"
  - "Features.lua"
  - "Slots.lua"
---
# Features that switch off

Since 106 (`docs/work/2026-11-08-feature-split-poc`) a feature lives in `Features/<Name>/` and registers with the registry (`Features.lua`) while its files load; loading them makes nothing (no frame, hook, script, event, timer or slash command). The registry starts it at `ADDON_LOADED` only while its switch is on in the profile, and a switch takes effect after a reload. A feature registered without `Switch` always starts and has no switch row (the Data Manager, `docs/work/2026-12-05-data-manager`); the `features` suite checks it in the on state only.

A feature reaches the core through the slots (`Slots.lua`: achievement data fields, row icons, row parts, row modifiers, achievement menu entries, the Data Manager's debug logs (`DataManagerTabs`); the right-click menu hosts the menu slot, which the core opens through `Slots.AchievementMenu.Open`) and the registry's parts: options (built in one step at `ADDON_LOADED`, `BuildOptions`; rows put into a core group, `Into`; rows built after the rest, `Late`; several sections, `Sections`), a help page per `AddHelp` call, after the data load (`AfterDataLoad`) and after Blizzard's achievement window loads (`AfterAchievementUI`). A plugin's skin of a feature is a part of that plugin in `Plugins/<Plugin>/<Feature>.lua` (`AddPart`), which installs only for a started feature; the core never names a feature and a feature never names another (`feature-boundary` lint rule; Tests exempt).

Every feature PR proves: the `features` suite headless, the boundary rule, every text of the feature in all 11 languages (`feature-texts` rule, `.claude/rules/localization.md`), a `/kaftest matrix` run on Retail and Mists (`.claude/tools/Run-GameTests.ps1 -Matrix`), and the memory after login with the feature off and on.

The registry, the slots and the first feature in detail: `docs/architecture.md`, Features.