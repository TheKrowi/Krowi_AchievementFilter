---@diagnostic disable: invisible
local _, addon = ...

KrowiAF_DataManagerFrameImportMixin = {}

local textFrame

-- The import's answers as popups (docs/work/2026-12-04-data-manager-import), the way the character list asks before a
-- delete (CharacterListEntryMixin.lua): Blizzard's generic confirmation on Retail, a dialog of the addon's own on Classic.
-- Retail has no generic dialog with one button, so a notice there has OK and Close, which both close it
local function ShowNotice(text)
	text = text:gsub("%%", "%%%%") -- both dialogs format their text
	if addon.Util.IsClassicWithAchievements then
		StaticPopupDialogs["KrowiAF_DataManagerImportNotice"] = {
			text = text,
			button1 = OKAY,
			hideOnEscape = 1,
			timeout = 0,
			whileDead = 1,
		}
		StaticPopup_Show("KrowiAF_DataManagerImportNotice")
		return
	end
	StaticPopup_ShowCustomGenericConfirmation{
		text = text,
		callback = function() end,
		acceptText = OKAY,
		cancelText = CLOSE,
		referenceKey = "KrowiAF_DataManagerImportNotice"
	}
end

local function Confirm(text, callback)
	text = text:gsub("%%", "%%%%")
	if addon.Util.IsClassicWithAchievements then
		StaticPopupDialogs["KrowiAF_DataManagerImportReplace"] = {
			text = text,
			button1 = YES,
			button2 = NO,
			OnAccept = callback,
			hideOnEscape = 1,
			timeout = 0,
			whileDead = 1,
		}
		StaticPopup_Show("KrowiAF_DataManagerImportReplace")
		return
	end
	StaticPopup_ShowCustomGenericConfirmation{
		text = text,
		callback = callback,
		referenceKey = "KrowiAF_DataManagerImportReplace"
	}
end

local function Imported()
	textFrame:Hide()
	if KrowiAF_DataManagerFrame.CharacterList:IsShown() then
		KrowiAF_DataManagerFrame.CharacterList:Refresh()
	end
end

local function Import(input)
	local imported, reason, name = addon.Gui.DataManager.ImportCharacter(input)
	if imported then
		Imported()
	elseif reason == "exists" then
		Confirm(addon.L["Import replace character"]:K_ReplaceVars({ character = tostring(name):SetColorYellow() }), function()
			if addon.Gui.DataManager.ImportCharacter(input, true) then
				Imported()
			end
		end)
	elseif reason == "ownCharacter" then
		ShowNotice(addon.L["Import own character"]:KAF_InjectAddonName())
	else
		ShowNotice(addon.L["Import not an export"]:KAF_InjectAddonName())
	end
end

function KrowiAF_DataManagerFrameImportMixin:OnClick()
	textFrame = addon.Gui.DataManager:GetTextFrame(addon.L["Import"], addon.L["Import"], Import)
    textFrame.Input:SetText("")
	textFrame:Show()
end

KrowiAF_DataManagerFrameMixin = {}

-- The tabs after the first, Retail only: what the features put in the core's slot (Slots.lua, DataManagerTabs), such as
-- the log of what the event schedules' watcher saw and learned (docs/work/2026-10-21-fixed-event-schedules). Read-only
-- and selectable, so it can be copied; shown in debug mode. Without an entry there are no tabs, only the characters.
local function CreateTabs(self)
	local entries = addon.Slots.DataManagerTabs.Entries
	if #entries == 0 then
		return
	end
	self.Tabs = {}
	local names = {addon.L["Characters"]}
	for _, entry in ipairs(entries) do
		names[#names + 1] = entry.Name
	end
	for id, text in ipairs(names) do
		local tab = CreateFrame("Button", nil, self, "PanelTabButtonTemplate")
		-- The template's OnEnter and OnLeave hide GameTooltip whoever owns it, tainted on a tab of ours: the #300 path. The
		-- tooltip they would show is for a truncated label, which TabResize without a maximum never makes.
		tab:SetScript("OnEnter", nil)
		tab:SetScript("OnLeave", nil)
		tab:SetID(id)
		tab:SetText(text)
		tab:SetScript("OnClick", function(button)
			PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
			self:SelectTab(button:GetID())
		end)
		PanelTemplates_TabResize(tab, 0)
		self.Tabs[id] = tab
	end
	self.Tabs[1]:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 11, 2)
	PanelTemplates_SetNumTabs(self, #self.Tabs)

	-- Read-only: any change to the text, typed or an Enter, is undone; putting it back changes it to what it is, which stops
	self.Log = addon.Gui.DataManager.NewTextBox(self, self.Inset, function(log)
		if self.LogText and log:GetText() ~= self.LogText then
			log:SetText(self.LogText)
		end
	end)
	self.Log:Hide()
	PanelTemplates_SetTab(self, 1)
end

function KrowiAF_DataManagerFrameMixin:OnLoad()
    addon.Gui:RegisterFrameForClosing(self)

	self.CloseButton:SetScript("OnClick", function(selfFunc)
		selfFunc:GetParent():Hide()
	end)

	if addon.Util.IsClassicWithAchievements then
		self.TitleText:SetText(addon.L["Data Manager"])
	else
    	self:SetTitle(addon.L["Data Manager"])
	end
	self.Import:SetText(addon.L["Import"])

	ButtonFrameTemplate_HidePortrait(self)

	if addon.Util.IsMainline then
		CreateTabs(self)
	end
end

-- 1 the characters, then each slot entry's text, read again each time it is shown
function KrowiAF_DataManagerFrameMixin:SelectTab(id)
	PanelTemplates_SetTab(self, id)
	local characters = id == 1
	self.CharacterList:SetShown(characters)
	self.Import:SetShown(characters)
	if characters then
		self.Log:Hide()
		return
	end
	self.LogText = addon.Slots.DataManagerTabs.Entries[id - 1].GetText()
	self.Log:SetText(self.LogText)
	self.Log:Show()
end

function KrowiAF_DataManagerFrameMixin:OnShow()
	PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
	if self.Tabs then -- the log's tab is a debug view: without debug mode the frame shows only the characters
		local debug = addon.Diagnostics.DebugEnabled()
		for _, tab in ipairs(self.Tabs) do
			tab:SetShown(debug)
		end
		self:SelectTab(debug and PanelTemplates_GetSelectedTab(self) or 1)
	end
end

function KrowiAF_DataManagerFrameMixin:OnHide()
	PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
end

function KrowiAF_DataManagerFrameMixin:ResetPosition()
    KrowiAF_SavedData.RememberLastPosition = KrowiAF_SavedData.RememberLastPosition or {}
    KrowiAF_SavedData.RememberLastPosition["DataManager"] = {
        X = 150,
        Y = -80
    }
	addon.Gui:SetFrameToLastPosition(self, "DataManager")
end