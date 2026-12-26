-- [[ https://legacy.curseforge.com/wow/addons/krowi-achievement-filter/localization ]] --

local _, addon = ...
local L = addon.L

local covenantNames = {}
function addon.GetCovenantName(covenantID)
    if covenantNames[covenantID] then
        return covenantNames[covenantID]
    end
    local covenantData = C_Covenants and C_Covenants.GetCovenantData(covenantID)
    if covenantData and covenantData.name then
        if covenantID ~= nil then
            covenantNames[covenantID] = covenantData.name
        end
        return covenantData.name
    end
    return tostring(covenantID)
end

local instanceInfoNames = {}
function addon.GetInstanceInfoName(journalInstanceId)
    if instanceInfoNames[journalInstanceId] then
        return instanceInfoNames[journalInstanceId]
    end
    local name = EJ_GetInstanceInfo and (EJ_GetInstanceInfo(journalInstanceId)) or nil
    if name then
        instanceInfoNames[journalInstanceId] = name
        return name
    end
    name = addon.L["EJ_GetInstanceInfo" .. journalInstanceId]
    if name then
        instanceInfoNames[journalInstanceId] = name
        return name
    end
    return tostring(journalInstanceId)
end

local categoryInfoTitles = {}
-- fallback: the title while the client does not have the category yet (a PTR category before its patch, another
-- client); not cached, so Blizzard's own title wins once the client has it
function addon.GetCategoryInfoTitle(categoryId, fallback)
    if categoryInfoTitles[categoryId] then
        return categoryInfoTitles[categoryId]
    end
    local title = (GetCategoryInfo(categoryId))
    if title and title ~= "" then
        categoryInfoTitles[categoryId] = title
        return title
    end
    if fallback then
        return fallback
    end
    title = addon.L["GetCategoryInfo" .. categoryId]
    if title then
        categoryInfoTitles[categoryId] = title
        return title
    end
    return tostring(categoryId)
end
KrowiAF_GetCategoryInfoTitle = addon.GetCategoryInfoTitle

-- A currency's name as the game writes it in the player's language, or the fallback while the client lacks it
function addon.GetCurrencyName(currencyId, fallback)
    local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(currencyId)
    if info and info.name and info.name ~= "" then
        return info.name
    end
    return fallback or tostring(currencyId)
end

-- A reward type's name for the filter and the tooltip; Bound Silver (12.1.7) is the game's currency 3361
function addon.GetRewardTypeName(rewardType, typeName)
    if rewardType == KrowiAF.Enum.RewardType.TaleboundSilver then
        return addon.GetCurrencyName(3361, addon.L["Bound Silver"])
    end
    return addon.L[typeName]
end

function addon.GetLFGDungeonInfo(dungeonId)
    return GetLFGDungeonInfo and GetLFGDungeonInfo(dungeonId) or tostring(dungeonId)
end

local mapNames = {}
function addon.GetMapName(uiMapId)
    if mapNames[uiMapId] then
        return mapNames[uiMapId]
    end
    local mapInfo = C_Map.GetMapInfo(uiMapId)
    if mapInfo and mapInfo.name then
        if uiMapId ~= nil then
            mapNames[uiMapId] = mapInfo.name
        end
        return mapInfo.name
    end
    return tostring(uiMapId)
end

local areaPoiNames = {}
function addon.GetAreaPoiNameName(areaPoiId)
    if areaPoiNames[areaPoiId] then
        return areaPoiNames[areaPoiId]
    end
    local areaPoiInfo = C_AreaPoiInfo.GetAreaPOIInfo(nil, areaPoiId)
    if areaPoiInfo and areaPoiInfo.name then
        if areaPoiId ~= nil then
            areaPoiNames[areaPoiId] = areaPoiInfo.name
        end
        return areaPoiInfo.name
    end
    return tostring(areaPoiId)
end

function addon.GetLFGActivityFullName(activityId)
    local activityInfo = C_LFGList.GetActivityInfoTable(activityId)
    return activityInfo and activityInfo.fullName or tostring(activityId)
end

function addon.GetLFGActivityShortName(activityId)
    local activityInfo = C_LFGList.GetActivityInfoTable(activityId)
    return activityInfo and activityInfo.shortName or tostring(activityId)
end

if not addon.Util.IsClassicWithAchievements then -- Wrath Classic does not have these and no fallback exists
    L["Completed"] = CRITERIA_COMPLETED
    L["Not Completed"] = CRITERIA_NOT_COMPLETED
end

L["Classic"] = EXPANSION_NAME0
L["The Burning Crusade"] = EXPANSION_NAME1
L["Wrath of the Lich King"] = EXPANSION_NAME2
L["Cataclysm"] = EXPANSION_NAME3
L["Mists of Pandaria"] = EXPANSION_NAME4
L["Warlords of Draenor"] = EXPANSION_NAME5
L["Legion"] = EXPANSION_NAME6
L["Battle for Azeroth"] = EXPANSION_NAME7
L["Shadowlands"] = EXPANSION_NAME8
L["Dragonflight"] = EXPANSION_NAME9
L["The War Within"] = EXPANSION_NAME10
L["Midnight"] = EXPANSION_NAME11
L["Scenarios"] = SCENARIOS
L["Garrison"] = GARRISON_LOCATION_TOOLTIP
L["Cities"] = BUG_CATEGORY4
L["Mythic"] = PLAYER_DIFFICULTY6
L["Heroic"] = PLAYER_DIFFICULTY2
L["Faction"] = FACTION
L["Neutral"] = FACTION_NEUTRAL or FACTION_STANDING_LABEL4 -- Wrath Classic fallback FACTION_STANDING_LABEL4
L["Alliance"] = FACTION_ALLIANCE
L["Horde"] = FACTION_HORDE
L["Kyrian"] = addon.GetCovenantName(1)
L["Venthyr"] = addon.GetCovenantName(2)
L["Night Fae"] = addon.GetCovenantName(3)
L["Necrolord"] = addon.GetCovenantName(4)
L["Sort By"] = RAID_FRAME_SORT_LABEL
L["Default"] = CHAT_DEFAULT
L["Name"] = NAME
L["Achievements"] = ACHIEVEMENTS
L["Guild"] = ACHIEVEMENTS_GUILD_TAB
L["Statistics"] = STATISTICS
L["Categories"] = CATEGORIES
L["Missing"] = ADDON_MISSING
L["Key Binding"] = KEY_BINDING
L["Achievement Points"] = ACHIEVEMENT_POINTS
L["Enabled"] = PVP_WAR_MODE_ENABLED or VIDEO_OPTIONS_ENABLED
L["Disabled"] = ADDON_DISABLED
L["Miscellaneous"] = AUCTION_CATEGORY_MISCELLANEOUS
L["Close"] = CLOSE
L["Summary"] = ACHIEVEMENT_SUMMARY_CATEGORY
L["Achievements Earned"] = ACHIEVEMENTS_COMPLETED
L["Key Bindings"] = KEY_BINDINGS
L["Keybindings"] = SETTINGS_KEYBINDINGS_LABEL or KEY_BINDINGS -- Wrath Classic fallback KEY_BINDINGS
L["Bindings"] = KEY_BINDINGS_MAC
L["January"] = MONTH_JANUARY
L["February"] = MONTH_FEBRUARY
L["March"] = MONTH_MARCH
L["April"] = MONTH_APRIL
L["May"] = MONTH_MAY
L["June"] = MONTH_JUNE
L["July"] = MONTH_JULY
L["August"] = MONTH_AUGUST
L["September"] = MONTH_SEPTEMBER
L["October"] = MONTH_OCTOBER
L["November"] = MONTH_NOVEMBER
L["December"] = MONTH_DECEMBER
L["Class"] = CLASS
L["Category"] = CATEGORY
L["World Map"] = WORLDMAP_BUTTON
L["Delete"] = DELETE
L["Sunday"] = WEEKDAY_SUNDAY
L["Monday"] = WEEKDAY_MONDAY
L["Tuesday"] = WEEKDAY_TUESDAY
L["Wednesday"] = WEEKDAY_WEDNESDAY
L["Thursday"] = WEEKDAY_THURSDAY
L["Friday"] = WEEKDAY_FRIDAY
L["Saturday"] = WEEKDAY_SATURDAY
L["Warband"] = REPUTATION_SORT_TYPE_ACCOUNT or ""
L["Yes"] = YES
L["No"] = NO
L["Mount"] = MOUNT
L["Pet"] = PET
L["Tabard"] = TABARDSLOT
L["Toy"] = TOY
L["Transmog"] = PERKS_VENDOR_CATEGORY_TRANSMOG
L["Player vs. Player"] = PLAYER_V_PLAYER
L["Quests"] = QUESTS_LABEL
L["Battlegrounds"] = BATTLEGROUNDS
L["Arena"] = ARENA
L["Dungeons & Raids"] = GROUP_FINDER
L["Professions"] = TRADE_SKILLS
L["Cooking"] = PROFESSIONS_COOKING
L["Fishing"] = PROFESSIONS_FISHING
L["Reputation"] = REPUTATION
L["Archaeology"] = PROFESSIONS_ARCHAEOLOGY
L["Level"] = LEVEL
L["Honor"] = HONOR
L["Raids"] = RAIDS
L["Dungeons"] = DUNGEONS
L["World"] = WORLD
L["Proving Grounds"] = TRACKER_HEADER_PROVINGGROUNDS
L["Inscription"] = INSCRIPTION
L["Timewalking"] = PLAYER_DIFFICULTY_TIMEWALKER
L["Legacy"] = LFG_LIST_LEGACY

L["Not earned by:"] = L["Not earned by:"]:SetColorRed() .. " %s"