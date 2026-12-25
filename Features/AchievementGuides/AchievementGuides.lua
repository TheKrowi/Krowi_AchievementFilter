local _, addon = ...
addon.AchievementGuides = {}
local feature = addon.AchievementGuides

-- Achievement guides (docs/work/2026-10-11-achievement-guides; a feature since docs/work/2026-12-25-guides-feature):
-- numbered steps for an achievement, shown by an icon on its row, a panel beside the row, a block under the selected
-- row's objectives, its tooltip and its right-click menu. Its files, in load order (Files.xml): this registration, the
-- public API and the data kind (Api.lua), the steps as lines for every surface (Steps.lua), their layout in a frame and
-- the block (Content.lua), the panel (Panel.lua), the row icon (RowIcon.lua), the tooltip's lines (Tooltip.lua), the menu
-- entry (MenuEntry.lua), the settings (Options.lua) and the help page (Help.lua). Placing a waypoint is the core's
-- (Gui/Waypoint.lua). Only Retail has guides.

local function Start()
    local guide = addon.Gui.Guide
    addon.Slots.RowIcons.Add({Order = 900, Set = feature.SetRowIcon}) -- before the reward preview's, which vary in number
    addon.Slots.RowBlocks.Add({Order = 10, Display = guide.Content.DisplayUnderObjectives})
    addon.Slots.TooltipSections.Add(guide.TooltipSection)
    addon.Slots.AchievementMenu.Add(guide.MenuEntry)
    feature.FollowSettings()
end

addon.Features.Register({
    Name = "AchievementGuides",
    Title = addon.L["Achievement guides"],
    Switch = "guides.enabled",
    Start = Start,
    -- The client caches the guide NPCs' names before a guide shows them
    AfterDataLoad = function() addon.Gui.Guide.RequestNpcNames(addon.Data.Achievements) end
})