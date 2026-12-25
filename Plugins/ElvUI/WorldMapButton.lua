local _, addon = ...

-- ElvUI's small world map of Wrath Classic covers the world map button (Features/WorldMapButton), so the button goes on
-- top of it: a part of the ElvUI plugin (Plugins/ElvUI.lua, AddPart). While the feature is off it hooks nothing.

KrowiAF.PluginsApi.Plugins.ElvUI.AddPart({
    Install = function(context)
        if not addon.Util.IsWrathClassic or not addon.Features.IsStarted("WorldMapButton") then
            return
        end
        hooksecurefunc(context.Engine:GetModule("WorldMap"), "SetSmallWorldMap", function()
            addon.WorldMapButton.Button:SetFrameStrata("TOOLTIP")
        end)
    end
})