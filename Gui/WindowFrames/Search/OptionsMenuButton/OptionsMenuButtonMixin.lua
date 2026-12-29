local _, addon = ...

KrowiAF_SearchOptionsMenuButtonMixin = {}

function KrowiAF_SearchOptionsMenuButtonMixin:OnLoad()
	local menuBuilder
	menuBuilder = addon.MenuBuilder:New{
		uniqueTag = "KAF_SEARCH_OPTIONS",
		modern = addon.Util.IsModern,
        callbacks = {
            OnCheckboxSelect = function(options, keys)
                addon.Util.WriteNestedKeys(options, keys, not menuBuilder:KeyIsTrue(options, keys))
                addon.SearchOptions.Changed = true
                if addon.Util.IsClassicWithAchievements then
                    self:GetParent():Focus()
                end
                if self.OnPicked then -- of the box it was made for
                    self.OnPicked()
                end
            end,
        }
    }
	self.menuBuilder = menuBuilder
end

local function CreateMenu(menuBuilder, menuObj)
    menuBuilder:CreateTitle(menuObj, addon.L["Search options"])

    local profile = addon.Settings.GetObject("search")
    menuBuilder:CreateCheckbox(menuObj, addon.L["Search Ids"] .. " (#)", profile, {"SearchIds"})
    menuBuilder:CreateCheckbox(menuObj, addon.L["Search Names"], profile, {"SearchNames"})
    menuBuilder:CreateCheckbox(menuObj, addon.L["Search Descriptions"], profile, {"SearchDescriptions"})
    menuBuilder:CreateCheckbox(menuObj, addon.L["Search Criteria"] .. " (@)", profile, {"SearchCriteria"})
    menuBuilder:CreateCheckbox(menuObj, addon.L["Search Rewards"], profile, {"SearchRewards"})
end

function KrowiAF_SearchOptionsMenuButtonMixin:OnMouseDown()
    if not addon.Util.IsModern then
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
	end
    UIMenuButtonStretchMixin.OnMouseDown(self)
    local menuBuilder = self.menuBuilder
    menuBuilder:ShowPopup(function()
		local menuObj = menuBuilder:GetMenu()
		CreateMenu(menuBuilder, menuObj)
	end)
end