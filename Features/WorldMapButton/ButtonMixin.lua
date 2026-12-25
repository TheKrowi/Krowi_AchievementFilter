local _, addon = ...

KrowiAF_WorldMapButtonMixin = {}

function KrowiAF_WorldMapButtonMixin:OnLoad()

end

function KrowiAF_WorldMapButtonMixin:OnMouseDown()
    if self:IsEnabled() then
		self.Icon:SetPoint("TOPLEFT", 8, -8)
		self.IconOverlay:Show()
	end
end

function KrowiAF_WorldMapButtonMixin:OnMouseUp()
    self.Icon:SetPoint("TOPLEFT", self, "TOPLEFT", 6, -6)
	self.IconOverlay:Hide()
end

function KrowiAF_WorldMapButtonMixin:OnClick()
    -- Selected Zone exists once the login load made the special categories (docs/work/2026-12-04-early-login-reads)
    if not addon.LoadState.AreSpecialCategoriesLoaded() then
        addon.LoadState.StillLoading(addon.L["Still loading try again"])
        return
    end
    local achievements = self.Achievements
    if achievements and #achievements > 0 then
        HideUIPanel(WorldMapFrame)
        for i = 1, #addon.SpecialCategories.SelectedZone do
            local category = addon.SpecialCategories.SelectedZone[i]
            category.Achievements = addon.Settings.GetEntry("categories.shownOnTab", "SelectedZone", i) and achievements or nil
            category.Name = addon.L["Selected Zone"] .. " (" .. self.Text .. ")"
            category.CountsDirty = true
        end
        for i = 1, #addon.SpecialCategories.SelectedZone do
            if addon.Settings.GetEntry("categories.shownOnTab", "SelectedZone", i) then
                KrowiAF_SelectCategory(addon.SpecialCategories.SelectedZone[i])
                return
            end
        end
    end
end

function KrowiAF_WorldMapButtonMixin:OnEnter()
    if self.NumOfAch > 0 then
        addon.Gui.ShowStatusBarTooltip(self, "ANCHOR_RIGHT", addon.Settings.Get("worldMap.addAddonName") and addon.Metadata.Title)
    else
        Krowi_Tooltip:SetOwner(self, "ANCHOR_RIGHT")
	    GameTooltip_SetTitle(Krowi_Tooltip, self.Text)
        GameTooltip_AddNormalLine(Krowi_Tooltip, addon.L["No achievements are available with the current set of filters"])
        if addon.Settings.Get("worldMap.addAddonName") then
            GameTooltip_AddBlankLineToTooltip(Krowi_Tooltip)
            GameTooltip_AddNormalLine(Krowi_Tooltip, addon.Metadata.Title)
        end
        Krowi_Tooltip:Show()
    end
end

function KrowiAF_WorldMapButtonMixin:OnLeave()
    if self.NumOfAch > 0 then
        addon.ProgressBarLib.GameTooltipWithProgressBar:Hide()
    else
        Krowi_Tooltip:Hide()
    end
end

function KrowiAF_WorldMapButtonMixin:OnHide()

end

-- Continent and world maps carry no zone data of their own (zone placement Rule 1, decision D2), so the button
-- shows the union of the zones below them. Linked maps share one table and the same meta sits on many zones,
-- so the union is de-duplicated on the achievement object. Every other map type stays the flat lookup that
-- the Current Zone category uses as well.
local function GetAchievementsForMap(mapID, mapInfo)
    local mapType = mapInfo and mapInfo.mapType
    if mapType ~= Enum.UIMapType.Continent and mapType ~= Enum.UIMapType.World then
        return addon.GetAchievementsInZone(mapID, true)
    end

    local achievements, seen = {}, {}
    local function Add(list)
        for _, achievement in next, list do
            if not seen[achievement] then
                seen[achievement] = true
                achievements[#achievements + 1] = achievement
            end
        end
    end

    Add(addon.GetAchievementsInZone(mapID, true))
    local children = C_Map.GetMapChildrenInfo(mapID, Enum.UIMapType.Zone, true) or {}
    for _, child in next, children do
        Add(addon.GetAchievementsInZone(child.mapID, true))
    end
    return achievements
end

function KrowiAF_WorldMapButtonMixin:Refresh()
    if not addon.Settings.Get("worldMap.showIcon") then
        self:Hide()
        return
    end
    self:Show()

    local mapID = WorldMapFrame:GetMapID()
    local mapInfo = C_Map.GetMapInfo(mapID)
    self.Achievements = GetAchievementsForMap(mapID, mapInfo)
    local numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = 0, 0, 0, 0
    for _, achievement in next, self.Achievements do
        numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch = addon.GetAchievementNumbers(addon.Settings.GetObject("filters").SelectedZone, achievement, numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch) -- , numOfIncompAch
    end

    self.Text = mapInfo and mapInfo.name or ""
    self.NumOfAch, self.NumOfCompAch, self.NumOfNotObtAch, self.NumOfFutureAch = numOfAch, numOfCompAch, numOfNotObtAch, numOfFutureAch
    if self.NumOfAch > 0 then
        self:Enable()
		self:DesaturateHierarchy(0)
	else
		self:Disable()
		self:DesaturateHierarchy(1)
    end
end