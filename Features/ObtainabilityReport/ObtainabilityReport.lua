local _, addon = ...

-- Obtainability Report (docs/work/2026-12-12-obtainability-report): from an achievement's right-click menu, a window
-- where the player says whether it can still be earned and copies a link to a filled GitHub issue form or a text for a
-- CurseForge comment. Its files, in load order (Files.xml): this registration, the report's contents and links
-- (Report.lua, which makes addon.Gui.ObtainabilityReport), the window, the menu entry, the switch (Options.lua) and the
-- help page (Help.lua). The tooltip line of an achievement marked :Unconfirmed() is the core's, and names no feature.

local function Start()
    addon.Slots.AchievementMenu.Add(addon.Gui.ObtainabilityReport.MenuEntry)
end

addon.Features.Register({
    Name = "ObtainabilityReport",
    Title = addon.L["Obtainability Report"],
    Switch = "obtainabilityReport.enabled",
    Start = Start
})