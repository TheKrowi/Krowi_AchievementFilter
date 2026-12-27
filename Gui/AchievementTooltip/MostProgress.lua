local _, addon = ...
local section = {}
tinsert(addon.Gui.AchievementTooltip.Sections, section)
local savedData, achievements = addon.SavedVariables.SavedData, addon.SavedVariables.Achievements

local numCriteria
local noProgress = {} -- read only
function section:CheckAdd(achievement)
	if addon.Settings.Get("tooltips.mostProgress.characters") <= 0 then
		return
	end
	local isEarned, isAccountWide = achievement:GetEarnedState()
	if isEarned or isAccountWide then
		return
	end
	local state = achievement:GetObtainableState()
	if not addon.Settings.Get("tooltips.objectivesProgress.show") or state == "Past" then
		return
	end
	numCriteria = GetAchievementNumCriteria(achievement.Id)
	return numCriteria > 0
end

-- row: the achievement's progress by character id (KrowiAF_Achievements.NotCompleted[id]), read once per tooltip; a
-- slot true (not earned, no progress) scores 0
local function GetProgressScore(character, row)
	if character.ExcludeFromMostProgressAchievementTooltip then
		return
	end
	local achievementProgress = row[character.Id]
	if not achievementProgress then
		return
	end
	if achievementProgress == true then
		return 0
	end

	local score = 0
	for _, progress in next, achievementProgress do
		if type(progress) == "boolean" and progress then
			score = score + 1
		elseif type(progress) == "number" then
			score = score + progress
		end
	end
	return score
end

-- slot true: not earned, no criteria progress saved
local function GetAchievementData(guid, achievementId)
	local row = achievements.Get("NotCompleted")[achievementId]
	local achievementProgress = row and row[savedData.IdOf(guid)]
	if not achievementProgress then
		return
	end
	if achievementProgress == true then
		achievementProgress = noProgress
	end
	local achievementNumCriteria = GetAchievementNumCriteria(achievementId)
	local details = {}
	for i = 1, achievementNumCriteria do
		local criteriaString, _, completed, quantity, reqQuantity = GetAchievementCriteriaInfo(achievementId, i)
		local progress = achievementProgress[i]
		if type(progress) == "boolean" and progress then
			completed = true
			quantity = reqQuantity
		elseif type(progress) == "number" then
			completed = progress >= reqQuantity
			quantity = progress
		end
		tinsert(details, {criteriaString, completed, quantity, reqQuantity})
	end
	return details
end

local sortFuncs = {
    addon.Objects.CompareFunc:New("number", "Score"),
    addon.Objects.CompareFunc:New("string", "Name"),
    addon.Objects.CompareFunc:New("string", "Realm"),
    addon.Objects.CompareFunc:New("number", "Faction"),
    addon.Objects.CompareFunc:New("string", "Class"),
}

local function Sort(characters)
	sortFuncs[1].Reverse = true

    local sortFunc = sortFuncs[1]
    for i = 1, #sortFuncs - 1 do
        sortFuncs[i].Fallback = sortFuncs[i + 1]
    end
    sortFuncs[#sortFuncs]:SetDefaultFallback()

    table.sort(characters, function(a, b)
        return sortFunc:Compare(a, b)
    end)
end

local function BuildCharacterList(achievement)
	local characters = {}
	local row = achievements.Get("NotCompleted")[achievement.Id]
	if not row then -- no character has progress on it
		return characters
	end
	for guid, character in next, savedData.Get("CharacterList") do
		local score = GetProgressScore(character, row)
		if score then
			tinsert(characters, {
				Name = character.Name,
				Realm = character.Realm,
				Class = character.Class,
				Faction = character.Faction,
				Guid = guid,
				Score = score
			})
		end
	end
    Sort(characters)
	return characters
end

local function AddName(character, achievement, thisRealm, names, numberOfNames)
	local _, _, _, argbHex = GetClassColor(character.Class)
	local name = "|c" .. argbHex .. character.Name
	if achievement.OtherFactionAchievementId and character.Faction and character.Faction ~= achievement.Faction then
		name = name .. " (" .. addon.L[character.Faction] .. ")"
	end
	if addon.Settings.Get("tooltips.mostProgress.alwaysShowRealm") or character.Realm ~= thisRealm then
		name = name .. " - " .. character.Realm
	end
	name = name .. "|r"
	name = name .. " (" .. character.Score .. ")"
	names = names == "" and name or names .. ", " .. name
	numberOfNames = numberOfNames + 1
	return names, numberOfNames
end

local function GetNames(characters, achievement)
	local thisGuid = UnitGUID("player")
	local thisCharacter = savedData.Get("CharacterList")[thisGuid]
	local thisRealm = thisCharacter.Realm
	local names = ""
	local numberOfNames = 0
	for _, character in next, characters do
		if numberOfNames >= addon.Settings.Get("tooltips.mostProgress.characters") then
			return names
		end
		names, numberOfNames = AddName(character, achievement, thisRealm, names, numberOfNames)
	end
	return names
end

function section:Add(achievement)
	Krowi_Tooltip:AddLine(addon.L["Most progress"])

	local characters = BuildCharacterList(achievement)
	if not characters or #characters == 0 then
		Krowi_Tooltip:AddLine(addon.L["No characters found"]:SetColorRed())
		return
	end

	local achievementData = GetAchievementData(characters[1].Guid, achievement.Id)
	if not achievementData then
		Krowi_Tooltip:AddLine(addon.L["No data found"]:SetColorRed())
		return
	end

	local names = GetNames(characters, achievement)
	Krowi_Tooltip:AddLine(names)
	addon.Gui.AchievementTooltip:AddCriteria(achievement.Id, achievementData, numCriteria)
end