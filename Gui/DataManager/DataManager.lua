local _, addon = ...
addon.Gui.DataManager = {}
local dataManager = addon.Gui.DataManager

function dataManager:Load()
	local frame = CreateFrame("Frame", "KrowiAF_DataManagerFrame", UIParent, "KrowiAF_DataManagerFrame_Template")
	addon.Gui:SetFrameToLastPosition(frame, "DataManager")
end

-- A character's export and import, shared by the Data Manager's buttons and the datamanager suite (Tests/DataManager.lua),
-- so the suite checks the text a player gets and pastes (docs/work/2026-11-25-leave-acegui)

-- What an export of a saved character holds: its list entry, the achievements it earned with their dates and the progress
-- of those it has not
function dataManager.GatherCharacter(guid)
	local completed = {}
	for achievementId, achievement in next, KrowiAF_Achievements.Completed do
		if achievement.EarnedBy and achievement.EarnedBy[guid] then
			tinsert(completed, {
				Id = achievementId,
				Date = achievement.EarnedBy[guid]
			})
		end
	end

	local notCompleted = {}
	for achievementId, achievement in next, KrowiAF_Achievements.NotCompleted do
		if achievement[guid] then
			tinsert(notCompleted, {
				Id = achievementId,
				Progress = achievement[guid]
			})
		end
	end

	return {
		Guid = guid,
		Character = KrowiAF_SavedData.CharacterList[guid],
		Completed = completed,
		NotCompleted = notCompleted
	}
end

-- The text of an export: serialized, compressed and made printable
function dataManager.EncodeCharacter(data)
	local LibSerialize = LibStub("LibSerialize")
	local LibDeflate = LibStub("LibDeflate")
	local serialized = LibSerialize:Serialize(data)
	local compressed = LibDeflate:CompressDeflate(serialized)
	return LibDeflate:EncodeForPrint(compressed)
end

-- Whether data has the shape GatherCharacter gives: checked before anything is written, so a text that is no export
-- never leaves half a character in the saved data (docs/work/2026-12-04-data-manager-import)
local function IsCharacterExport(data)
	if type(data) ~= "table" or type(data.Guid) ~= "string" or type(data.Character) ~= "table"
		or type(data.Completed) ~= "table" or type(data.NotCompleted) ~= "table" then
		return false
	end
	for _, achievement in next, data.Completed do
		if type(achievement) ~= "table" or type(achievement.Id) ~= "number" or type(achievement.Date) ~= "number" then
			return false
		end
	end
	for _, achievement in next, data.NotCompleted do
		if type(achievement) ~= "table" or type(achievement.Id) ~= "number" or type(achievement.Progress) ~= "table" then
			return false
		end
	end
	return true
end

-- An export's text, decoded, or nil when it is no character export
local function DecodeCharacter(text)
	local LibSerialize = LibStub("LibSerialize")
	local LibDeflate = LibStub("LibDeflate")

	local decoded = LibDeflate:DecodeForPrint(text)
	if not decoded then
		return
	end
	local decompressed = LibDeflate:DecompressDeflate(decoded)
	if not decompressed then
		return
	end
	local success, data = LibSerialize:Deserialize(decompressed)
	if not success or not IsCharacterExport(data) then
		return
	end
	return data
end

-- An export's text read back into the saved data (docs/work/2026-12-04-data-manager-import, Krowi's decisions): true when
-- imported; else false and why: "notExport" (nothing written), "ownCharacter" (the logged-in character, whose data the
-- addon keeps itself) or "exists" (a character already in the list, with its name: import again with replace once the
-- player said yes)
function dataManager.ImportCharacter(text, replace)
	local data = DecodeCharacter(text)
	if not data then
		return false, "notExport"
	end
	if data.Guid == UnitGUID("player") then
		return false, "ownCharacter"
	end
	local existing = KrowiAF_SavedData.CharacterList[data.Guid]
	if existing and not replace then
		return false, "exists", existing.Name or data.Character.Name
	end

	KrowiAF_SavedData.CharacterList[data.Guid] = data.Character
	-- A character without a name or realm gets them from its GUID (Player-<server id>-<hex id>), as the saved-data check
	-- did at every load until the settings store's migration took its place (docs/work/2026-11-25-settings-store)
	if type(data.Character) == "table" and type(data.Guid) == "string" then
		local _, realm, name = strsplit("-", data.Guid)
		data.Character.Name = data.Character.Name or name
		data.Character.Realm = data.Character.Realm or realm
	end
	for _, achievement in next, data.Completed do
		local achievementInfo = addon.GetAchievementInfoTable(achievement.Id)
		-- The export says this character earned it; the game's info is the importing character's (Krowi's decision 2)
		achievementInfo.WasEarnedByMe = true
		local dateTable = date("*t", achievement.Date)
		achievementInfo.DateTime = {
			Year = dateTable.year - 2000,
			Month = dateTable.month,
			Day = dateTable.day
		}
		addon.Data.SavedData.AchievementData.SetEarnedBy(data.Guid, achievementInfo)
	end
	for _, achievement in next, data.NotCompleted do
		local achievementInfo = addon.GetAchievementInfoTable(achievement.Id)
		achievementInfo.WasEarnedByMe = false
		addon.Data.SavedData.AchievementData.SetNotEarnedBy(data.Guid, achievementInfo)
		for criteriaIndex, criteriaValue in next, achievement.Progress do
			addon.Data.SavedData.AchievementData.SetCriteriaProgress(data.Guid, achievementInfo, criteriaIndex, criteriaValue)
		end
	end
	return true
end