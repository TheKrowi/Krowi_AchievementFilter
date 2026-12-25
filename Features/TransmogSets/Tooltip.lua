local _, addon = ...
local feature = addon.TransmogSets

-- The tooltip's lines for an achievement that asks for sets: per item slot, which of the sets the character collected it
-- of. An entry of the core's slot (Slots.lua, TooltipObjectives): the core decides whether the tooltip shows objectives
-- and writes the header, these lines stand in place of the criteria.
local tooltip = {}
feature.Tooltip = tooltip

-- The running lookup of the sets' items: Co, its coroutine; and while it waits for item data the tooltip it is for: Owner,
-- Achievement and Line, the number of its "Collecting data" line
local lookup
local itemDataFrame -- made in Create, with the feature's Start

local function StopLookup()
    lookup = nil
    itemDataFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
end

-- Runs the lookup on: true with its results once it is done, nothing while it waits for item data. coroutine.resume
-- returns an error instead of raising it, so an error is handed to the game's error handler here, with the coroutine's
-- stack, and the lookup stops (docs/work/2026-12-06-error-isolation)
local function ResumeLookup(...)
    local co = lookup.Co
    local ok, result, invTypes = coroutine.resume(co, ...)
    if ok and coroutine.status(co) ~= "dead" then
        return
    end
    StopLookup()
    if not ok then
        CallErrorHandler(tostring(result) .. "\n" .. tostring(debugstack(co)))
        return
    end
    return true, result, invTypes
end

-- Whether the tooltip still shows the "Collecting data" line of the waiting lookup: it may be hidden, another frame's, or
-- the same frame's with other lines by now
local function IsStillWaitedFor()
    if not Krowi_Tooltip:IsShown() or Krowi_Tooltip:GetOwner() ~= lookup.Owner or Krowi_Tooltip:NumLines() < lookup.Line then
        return false
    end
    return _G["Krowi_TooltipTextLeft" .. lookup.Line]:GetText() == addon.L["Collecting data"]
end

-- Once the last item is there the whole tooltip is built again, so the lines stand in their place among the other sections
-- (docs/work/2026-12-25-transmog-tooltip-place)
local function OnItemData()
    if not lookup then
        return
    end
    if not IsStillWaitedFor() then
        StopLookup()
        return
    end
    local owner, achievement = lookup.Owner, lookup.Achievement
    if ResumeLookup() then
        addon.Gui.AchievementTooltip:ShowTooltip(owner, achievement)
    end
end

function tooltip.Create()
    itemDataFrame = CreateFrame("Frame")
    itemDataFrame:SetScript("OnEvent", OnItemData)
end

function tooltip.Handles(achievement)
    return achievement.TransmogSetIds ~= nil
end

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

local function AnalyzeTransmogSets(transmogSetIds)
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

local function AddMissingItems(transmogSetIds, invTypes)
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

function tooltip.AddLines(achievement)
    local transmogSetIds = feature.GetUsableSets(achievement.TransmogSetIds)
    if #transmogSetIds == 0 then
        Krowi_Tooltip:AddLine(string.format(addon.Util.Colors.Red, addon.L["This achievement can't be earned by this character."]))
        Krowi_Tooltip:AddLine(string.format(addon.Util.Colors.Red, addon.L["This character's class has no transmog set that meet the requirements."]))
        return
    end
    lookup = {Co = coroutine.create(AnalyzeTransmogSets)}
    local isDone, numCollectedPerSet, invTypes = ResumeLookup(transmogSetIds)
    if isDone then
        AddMissingItems(transmogSetIds, invTypes)
        AddCriteriaLine(numCollectedPerSet, ConvertInvTypeHashSetToSortedList(invTypes))
    elseif lookup then -- it waits for item data; after an error there is no lookup
        Krowi_Tooltip:AddLine(addon.L["Collecting data"])
        lookup.Owner, lookup.Achievement, lookup.Line = Krowi_Tooltip:GetOwner(), achievement, Krowi_Tooltip:NumLines()
        itemDataFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    end
end