local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)
local savedData, achievements = addon.SavedVariables.SavedData, addon.SavedVariables.Achievements

function section:CheckAdd()
    return true
end

local function GetFactionName(faction)
	if faction == KrowiAF.Enum.Faction.Alliance then
		return addon.L["Alliance"]
	elseif faction == KrowiAF.Enum.Faction.Horde then
		return addon.L["Horde"]
	else -- Neutral
		return addon.L["Neutral"]
	end
end

local function AddName(achievement, thisRealm, numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy, character)
	if character.ExcludeFromEarnedByAchievementTooltip then
		return numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy
	end
	local _, _, _, argbHex = GetClassColor(character.Class)
	local name = "|c" .. argbHex .. character.Name
	if achievement.OtherFactionAchievementId and character.Faction and character.Faction ~= achievement.Faction then
		name = name .. " (" .. GetFactionName(character.Faction) .. ")"
	end
	if addon.Settings.Get("tooltips.earnedBy.alwaysShowRealm") or character.Realm ~= thisRealm then
		name = name .. " - " .. character.Realm
	end
	name = name .. "|r"
	if achievements.IsEarnedById(character.Id, achievement) or (achievement.OtherFactionAchievementId and achievements.IsEarnedById(character.Id, addon.Data.Achievements[achievement.OtherFactionAchievementId])) then
		if numEarnedBy < addon.Settings.Get("tooltips.earnedBy.characters") then
			earnedBy = earnedBy == "" and name or earnedBy .. ", " .. name
			numEarnedBy = numEarnedBy + 1
		end
	elseif achievement.Faction == character.Faction or achievement.Faction == nil or achievement.OtherFactionAchievementId ~= nil then
		if numNotEarnedBy < addon.Settings.Get("tooltips.earnedBy.notCharacters") then
			notEarnedBy = notEarnedBy == "" and name or notEarnedBy .. ", " .. name
			numNotEarnedBy = numNotEarnedBy + 1
		end
	end
	return numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy
end

local function EvaluateCharacters(achievement)
	local numEarnedBy, numNotEarnedBy = 0, 0
	local earnedBy, notEarnedBy = "", ""
	local thisGuid = UnitGUID("player")
	local thisCharacter = savedData.Get("CharacterList")[thisGuid]
	local thisRealm = thisCharacter.Realm
	local numEarnedByChar = addon.Settings.Get("tooltips.earnedBy.characters")
	local numNotEarnedByChar = addon.Settings.Get("tooltips.earnedBy.notCharacters")
	numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy = AddName(achievement, thisRealm, numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy, thisCharacter)
	for guid, character in next, savedData.Get("CharacterList") do
		if guid ~= thisGuid and (numEarnedBy < numEarnedByChar or numNotEarnedBy < numNotEarnedByChar) then
			numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy = AddName(achievement, thisRealm, numEarnedBy, earnedBy, numNotEarnedBy, notEarnedBy, character)
		end
	end
	return earnedBy, notEarnedBy
end

function section:Add(achievement)
	local isEarned, isAccountWide = achievement:GetEarnedState()
	if isAccountWide then
		if isEarned then
			Krowi_Tooltip:AddLine(ACCOUNT_WIDE_ACHIEVEMENT_COMPLETED)
			return
		end
		Krowi_Tooltip:AddLine(ACCOUNT_WIDE_ACHIEVEMENT)
		return
	end

	local earnedByThisCharacter = achievements.IsEarnedByCharacter(UnitGUID("player"), achievement)
	local earnedBy, notEarnedBy = EvaluateCharacters(achievement)
	if earnedBy ~= "" then
		Krowi_Tooltip:AddLine(format(ACHIEVEMENT_EARNED_BY, earnedBy), nil, nil, nil, true)
	end
	if notEarnedBy ~= "" and not (addon.Settings.Get("tooltips.earnedBy.hideNotEarnedByIfEarnedByCurrentCharacter") and earnedByThisCharacter) then
		Krowi_Tooltip:AddLine(format(addon.L["Not earned by:"], notEarnedBy), nil, nil, nil, true)
	end
end