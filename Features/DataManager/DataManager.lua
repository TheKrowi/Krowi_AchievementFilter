local _, addon = ...
addon.DataManager = {}
local dataManager = addon.DataManager

-- The Data Manager (docs/work/2026-12-05-data-manager): the characters the addon has seen, where each one shows and what
-- is saved for it, in a section of the options window (Options.lua) with its help page (Help.lua). A feature without a
-- switch (Krowi, 2026-11-13): it is always on.

-- The section the header's points open
dataManager.SectionId = "datamanager"

-- A click on the achievement points in the window's header opens the section; the button is the core's
-- (Gui/WindowFrames/AchievementFrameHeader.lua) and exists once Blizzard's achievement window has loaded
local function AfterAchievementUI()
    local button = KrowiAF_AchievementFrameHeaderButton
    if button then
        button:SetScript("OnClick", function()
            addon.Options.Open(nil, dataManager.SectionId)
        end)
    end
end

addon.Features.Register({
    Name = "DataManager",
    Title = addon.L["Data Manager"],
    AfterAchievementUI = AfterAchievementUI,
})