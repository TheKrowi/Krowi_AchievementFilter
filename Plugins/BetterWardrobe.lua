local _, addon = ...
local bwr = {}
KrowiAF.PluginsApi:RegisterPlugin("BetterWardrobe", bwr)

local function IsLoaded()
    return C_AddOns.IsAddOnLoaded("BetterWardrobe")
end

-- BetterWardrobe breaks the way to a set in Blizzard's wardrobe, so the right-click menu's Transmog Sets entry opens
-- BetterWardrobe's own window through this; true when it did. The plugin used to replace
-- WardrobeCollectionFrame.OpenTransmogLink instead, a field on a Blizzard frame, which on Mists also ran inside
-- Blizzard's own transmog link handler, tainted (docs/work/2026-12-06-transmog-sets-taint). Called twice, as that
-- replacement always did.
function bwr.OpenTransmogLink(link)
    if not (IsLoaded() and BetterWardrobeCollectionFrame) then
        return false
    end
    BetterWardrobeCollectionFrame:OpenTransmogLink(link)
    BetterWardrobeCollectionFrame:OpenTransmogLink(link)
    return true
end

function bwr:InjectOptions()
    KrowiAF.UtilApi.InjectOptions:AddPluginTable(
        "BetterWardrobe",
        addon.L["Better Wardrobe"],
        addon.L["Better Wardrobe Desc"]:K_ReplaceVars(addon.L["Better Wardrobe"]),
        function()
            return IsLoaded()
        end
    )
end