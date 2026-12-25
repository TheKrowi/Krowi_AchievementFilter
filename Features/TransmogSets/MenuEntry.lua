local _, addon = ...
local feature = addon.TransmogSets

-- Transmog Sets in the right-click menu of an achievement that asks for sets, an entry of the core's menu slot
-- (Slots.lua, AchievementMenu), added in the feature's Start (TransmogSets.lua)
local section = {Order = 60}
feature.MenuEntry = section -- the menu suite swaps OpenJournal and Print for a click (Tests/Menu.lua)

-- A click on a set opens it in a window from addon code while the player keeps "Open Collections Journal" on, its
-- default; off, it prints the set's link in chat, and the player's own click on that link opens the journal through
-- Blizzard's link handler, untainted (docs/work/2026-12-06-transmog-sets-taint)

-- BetterWardrobe's window when its plugin serves it (Plugins/BetterWardrobe.lua), else Blizzard's journal. Blizzard's
-- switches the journal's tab, which sets a CVar, so every CVAR_UPDATE handler runs tainted: the cost of the setting,
-- which its description names (the collections-journal rule's one exception, Check-Repo.ignore)
function section.OpenJournal(transmogSetId)
    local link = "transmogset:" .. transmogSetId
    if not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then -- first, as BetterWardrobe builds its window with it
        C_AddOns.LoadAddOn("Blizzard_Collections")
    end
    local betterWardrobe = KrowiAF.PluginsApi.Plugins.BetterWardrobe
    if betterWardrobe and betterWardrobe.OpenTransmogLink(link) then
        return
    end
    WardrobeCollectionFrame:OpenTransmogLink(link)
end

function section.Print(text)
    DEFAULT_CHAT_FRAME:AddMessage(text)
end

-- The link in the pink Blizzard gives transmogset links (Blizzard_UIPanels_Game/Mainline/ItemRef.lua, GetFixedLink)
local function SetLink(transmogSetId, text)
    return "|cffff80ff" .. LinkUtil.FormatLink(LinkTypes.TransmogSet, "[" .. text .. "]", transmogSetId) .. "|r"
end

function section:CheckAdd(achievement)
    return achievement.TransmogSetIds ~= nil
end

function section:Add(menu, achievement, menuBuilder)
	local transmogSets = menuBuilder:CreateSubmenuButton(menu, addon.L["Transmog Sets"])

	local transmogSetIds = feature.GetUsableSets(achievement.TransmogSetIds)
	for _, transmogSetId in next, transmogSetIds do
		local setInfo = C_TransmogSets.GetSetInfo(transmogSetId)
		local text = setInfo.name
		if setInfo.description and setInfo.description ~= "" then -- not every set has one
			text = text .. " (" .. setInfo.description .. ")"
		end
		menuBuilder:CreateButtonAndAdd(
			transmogSets,
			text,
			function()
				if addon.Settings.Get("rightClickMenu.transmogSets.openJournal") then
					section.OpenJournal(transmogSetId)
				else
					section.Print(("{addonName}: "):KAF_InjectAddonName() .. SetLink(transmogSetId, text))
				end
				if menu.Close then -- Modern wow does not have the Close function
					menu:Close()
				end
			end
		)
	end

    menuBuilder:AddChildMenu(menu, transmogSets)
end