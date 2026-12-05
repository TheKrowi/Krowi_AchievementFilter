local _, addon = ...
addon.Gui.TextFrame = {}
local textFrame = addon.Gui.TextFrame

-- The text window (KrowiAF_TextFrame): a box to copy text out of or paste text into, with an optional button. The core's
-- debug exports, Map Verifier and the Data Manager's export and import share it; the skins hook Get to style it once it
-- exists (Plugins/ElvUI.lua, Plugins/EllesmereUI.lua). It lived in the Data Manager's folder until the Data Manager became
-- a feature (docs/work/2026-12-05-data-manager).

-- The window, made on the first call, set up with a title and, when given, a button that hands onClick the box's text
function textFrame:Get(title, buttonText, onClick)
	local frame = KrowiAF_TextFrame or CreateFrame("Frame", "KrowiAF_TextFrame", UIParent, "KrowiAF_TextFrame_Template")
	frame:Init(title, buttonText, onClick)
	return frame
end

-- The window showing text that can be selected and copied but not changed: any change, typed or an Enter, is undone
-- (the Data Manager's logs, which its own window showed on a tab until it became a section of the options window)
function textFrame:ShowReadOnly(title, text)
	local frame = self:Get(title)
	frame.ReadOnlyText = text
	frame.Input:SetText(text)
	frame:Show()
	return frame
end

-- [[ The text boxes ]] --
-- The text window's multi-line box (and the Data Manager window's log until that window went): the game's scrolling
-- text box and its minimal scroll bar, linked as Blizzard links them (MailFrame.lua's MailEditBox), inside AceGUI's
-- black backdrop and grey border, which replaced AceGUI's MultiLineEditBox (docs/work/2026-11-25-leave-acegui; Krowi
-- chose the border, without which the text ran to the window's inset). The frame answers SetText and GetText, as the
-- AceGUI widget did, and GetEditBox.
local backdrop = {
	bgFile = [[Interface\Tooltips\UI-Tooltip-Background]],
	edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]], edgeSize = 16,
	insets = { left = 4, right = 3, top = 4, bottom = 3 }
}

local textBox = {}

function textBox:SetText(text)
	self.Box:SetText(text)
end

function textBox:GetText()
	return self.Box:GetText()
end

function textBox:GetEditBox()
	return self.Box:GetEditBox()
end

-- A box on parent over the inset; onTextChanged(frame), when given, runs on every change of its text. Not only on typing:
-- the template's Enter adds a line through Insert, which reports itself as not typed (code review, 2026-11-25)
function textFrame.NewTextBox(parent, inset, onTextChanged)
	local frame = Mixin(CreateFrame("Frame", nil, parent, "BackdropTemplate"), textBox)
	frame:SetBackdrop(backdrop)
	frame:SetBackdropColor(0, 0, 0)
	frame:SetBackdropBorderColor(0.4, 0.4, 0.4)
	frame:SetPoint("TOPLEFT", inset, "TOPLEFT", 0, 4)
	frame:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -3, -5)

	local box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
	box:SetPoint("TOPLEFT", 8, -8)
	box:SetPoint("BOTTOMRIGHT", -22, 8)
	local scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", box, "TOPRIGHT", 6, 0)
	scrollBar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", 6, 0)
	ScrollUtil.RegisterScrollBoxWithScrollBar(box.ScrollBox, scrollBar)
	frame.Box, frame.ScrollBar = box, scrollBar

	if onTextChanged then
		box:RegisterCallback("OnTextChanged", function()
			onTextChanged(frame)
		end, frame)
	end
	return frame
end