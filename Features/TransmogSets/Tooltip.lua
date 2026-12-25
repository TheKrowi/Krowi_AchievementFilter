local _, addon = ...
local feature = addon.TransmogSets

-- The tooltip's lines for an achievement that asks for sets: per item slot, which of the sets the character collected it
-- of. An entry of the core's slot (Slots.lua, TooltipObjectives): the core decides whether the tooltip shows objectives
-- and writes the header, these lines stand in place of the criteria.
local tooltip = {}
feature.Tooltip = tooltip

local co
local transmogCriteriaHelper -- made in Create, with the feature's Start

-- coroutine.resume returns an error instead of raising it, so the section hands it to the game's error handler itself,
-- with the coroutine's stack, and stops waiting for item data (docs/work/2026-12-06-error-isolation)
local function ResumeCriteria()
    local ok, err = coroutine.resume(co)
    if ok then
        return
    end
    local failed = co
    co = nil
    transmogCriteriaHelper:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
    CallErrorHandler(tostring(err) .. "\n" .. tostring(debugstack(failed)))
end

function tooltip.Create()
    transmogCriteriaHelper = CreateFrame("Frame")
    transmogCriteriaHelper:SetScript("OnEvent", function(_, event)
        if event == "GET_ITEM_INFO_RECEIVED" and co ~= nil then
            ResumeCriteria()
        end
    end)
end

function tooltip.Handles(achievement)
    return achievement.TransmogSetIds ~= nil
end

local transmogSetIds

-- What a slot line calls a set: its description ("Mythic"), or its name when the game gives it none; the id for a set the
-- game does not know
local function GetSetText(setInfo, transmogSetId)
    if not setInfo then
        return tostring(transmogSetId)
    end
    if setInfo.description and setInfo.description ~= "" then
        return setInfo.description
    end
    return setInfo.name
end

local function AnalyzeTransmogSets()
    local invTypes = {}
    local numCollectedPerSet = {}

    for i, transmogSetId in next, transmogSetIds do
        local numCollected = 0
        local setInfo = C_TransmogSets.GetSetInfo(transmogSetId)
        -- A set or source the client does not know returns nothing (docs/codebase-analysis.md row 30): it is skipped, and
        -- a skipped set counts as nothing collected, so the sets keep their places in numCollectedPerSet
        local primaryAppearances = C_TransmogSets.GetSetPrimaryAppearances(transmogSetId) or {}
        for _, primaryAppearance in ipairs(primaryAppearances) do
            local sourceId = primaryAppearance.appearanceID
            local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceId)
            if sourceInfo then
                local equipLoc = select(9, C_Item.GetItemInfo(sourceInfo.itemID))
                while equipLoc == nil do
                    coroutine.yield()
                    equipLoc = select(9, C_Item.GetItemInfo(sourceInfo.itemID))
                end

                if equipLoc ~= nil then
                    invTypes[equipLoc] = invTypes[equipLoc] or {
                        InvType = sourceInfo.invType,
                        Items = {}
                    }
                    invTypes[equipLoc].Items[i] = {
                        Description = GetSetText(setInfo, transmogSetId),
                        Collected = primaryAppearance.collected
                    }
                    if primaryAppearance.collected then
                        numCollected = numCollected + 1
                    end
                end
            end
        end
        tinsert(numCollectedPerSet, #primaryAppearances > 0 and numCollected / #primaryAppearances or 0)
    end

    return numCollectedPerSet, invTypes
end

local function AchievementHasChanged(prevAchievementId)
    local owner = Krowi_Tooltip:GetOwner()
    if not owner or not owner.Achievement or prevAchievementId ~= owner.Achievement.Id then -- Owner gone, changed, or non-KAF frame: stop the current lookup
        transmogCriteriaHelper:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
        co = nil
        return true
    end
end

local function AddMissingItems(invTypes)
    for i = 1, #transmogSetIds, 1 do
        for j, _ in next, invTypes do
            if invTypes[j].Items[i] == nil then
                invTypes[j].Items[i] = {
                    Description = addon.L["Not part of set"],
                    Collected = false
                }
            end
        end
    end
end

local function ConvertInvTypeHashSetToSortedList(invTypes)
    local list = {}
    for equipLoc, invType in next, invTypes do
        invType.EquipLoc = equipLoc
        tinsert(list, invType)
    end
    sort(list, function(a, b) return a.InvType < b.InvType; end)
    return list
end

local function GetTooltipText()
    local r, g, b
    local linesLeft, linesRight = {}, {}
    for i = 1, Krowi_Tooltip:NumLines() do
        r, g, b = _G["Krowi_TooltipTextLeft" .. i]:GetTextColor()
        tinsert(linesLeft, {
            Text = _G["Krowi_TooltipTextLeft" .. i]:GetText() or "",
            R = r,
            G = g,
            B = b
        })
        r, g, b = _G["Krowi_TooltipTextRight" .. i]:GetTextColor()
        tinsert(linesRight, {
            Text = _G["Krowi_TooltipTextRight" .. i]:GetText() or "",
            R = r,
            G = g,
            B = b
        })
    end
    return linesLeft, linesRight
end

local function CopyPrevTooltipLines(originalOwner)
    local linesLeft, linesRight = GetTooltipText()
    Krowi_Tooltip:SetOwner(originalOwner, "ANCHOR_BOTTOMRIGHT", 0, originalOwner:GetHeight())
    local lineLeft, lineRight
    for i = 1, #linesLeft - 1, 1 do
        lineLeft, lineRight = linesLeft[i], linesRight[i]
        if lineRight == "" then
            Krowi_Tooltip:AddLine(lineLeft.Text, lineLeft.R, lineLeft.G, lineLeft.B)
        else
            Krowi_Tooltip:AddDoubleLine(lineLeft.Text, lineRight.Text, lineLeft.R, lineLeft.G, lineLeft.B, lineRight.R, lineRight.G, lineRight.B)
        end
    end
end

local function GetMostCollectedSet(numCollectedPerSet)
    if #numCollectedPerSet == 0 then
        return nil, nil
    end
    local key, value = 1, numCollectedPerSet[1]
    for i = 2, #numCollectedPerSet do
        if numCollectedPerSet[i] > value then
            key, value = i, numCollectedPerSet[i]
        end
    end
    return key, value
end

local function AddCriteriaLine(numCollectedPerSet, invTypes)
    local headerSetCollected = GetMostCollectedSet(numCollectedPerSet)
    local icon, color
    for _, invType in next, invTypes do
        local text = ""
        local collected = false
        for j, item in next, invType.Items do
            if item.Collected then
                color = addon.Util.Colors.Green
                if headerSetCollected == j then
                    collected = true
                end
            else
                color = addon.Util.Colors.Grey
            end
            text = text .. (j ~= 1 and ", " or "") .. string.format(color, item.Description)
        end
        if collected then
            icon = "|T136814:0|t"
            color = addon.Util.Colors.Green
        else
            icon = "|T136815:0|t"
            color = addon.Util.Colors.Grey
        end
        text = icon .. "|T:1:8|t" .. string.format(color, _G[invType.EquipLoc] or invType.EquipLoc) .. ":" .. "|T:1:8|t" .. text
        Krowi_Tooltip:AddLine(text)
    end
end

local function AddCriteria()
    local originalOwner = Krowi_Tooltip:GetOwner()
    Krowi_Tooltip:AddLine(addon.L["Collecting data"])
    transmogCriteriaHelper:RegisterEvent("GET_ITEM_INFO_RECEIVED")

    local achievementId
    local owner = Krowi_Tooltip:GetOwner()
    if owner and owner.Achievement then -- a non-KAF owner stops the lookup below (AchievementHasChanged)
        achievementId = owner.Achievement.Id
    end

    local numCollectedPerSet, invTypes = AnalyzeTransmogSets()

    -- AnalyzeTransmogSets might take a while so check if we're still viewing the same achievement
    if AchievementHasChanged(achievementId) then
        return
    end

    AddMissingItems(invTypes)

    invTypes = ConvertInvTypeHashSetToSortedList(invTypes)

    CopyPrevTooltipLines(originalOwner)

    AddCriteriaLine(numCollectedPerSet, invTypes)

    Krowi_Tooltip:Show()

    transmogCriteriaHelper:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
    co = nil
end

local function AddTransmogCriteriaAsync()
    co = coroutine.create(AddCriteria)
    ResumeCriteria()
end

function tooltip.AddLines(achievement)
    transmogSetIds = feature.GetUsableSets(achievement.TransmogSetIds)
    if #transmogSetIds > 0 then
        AddTransmogCriteriaAsync()
        return
    end
    Krowi_Tooltip:AddLine(string.format(addon.Util.Colors.Red, addon.L["This achievement can't be earned by this character."]))
    Krowi_Tooltip:AddLine(string.format(addon.Util.Colors.Red, addon.L["This character's class has no transmog set that meet the requirements."]))
end