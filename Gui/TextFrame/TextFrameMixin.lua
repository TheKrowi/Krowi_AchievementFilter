---@diagnostic disable: invisible
local _, addon = ...

KrowiAF_TextFrameButton1Mixin = {}

local button1OnClickFunc
function KrowiAF_TextFrameButton1Mixin:OnClick()
    button1OnClickFunc(self:GetParent().Input:GetText())
end

KrowiAF_TextFrameMixin = {}

function KrowiAF_TextFrameMixin:OnLoad()
    addon.Gui:RegisterFrameForClosing(self)

    addon.MakeMovable(self, "TextFrame", nil, "CENTER")
    self.CloseButton:SetScript("OnClick", function(selfFunc)
		selfFunc:GetParent():Hide()
	end)

    ButtonFrameTemplate_HideAttic(self)
    ButtonFrameTemplate_HidePortrait(self)

    -- Read-only while ReadOnlyText is set (addon.Gui.TextFrame:ShowReadOnly): any change to the text, typed or an Enter,
    -- is undone; putting it back changes it to what it is, which stops
    self.Input = addon.Gui.TextFrame.NewTextBox(self, self.Inset, function(input)
        if self.ReadOnlyText and input:GetText() ~= self.ReadOnlyText then
            input:SetText(self.ReadOnlyText)
        end
    end)
end

function KrowiAF_TextFrameMixin:OnShow()
    self:ResetPosition()
end

function KrowiAF_TextFrameMixin:Init(title, newButton1Text, newButton1OnClickFunc)
    self.ReadOnlyText = nil
    if addon.Util.IsClassicWithAchievements then
		self.TitleText:SetText(title)
	else
    	self:SetTitle(title)
	end
    if not newButton1OnClickFunc then
        self.Button1:Hide()
        return
    end
    self.Button1:Show()
    self.Button1:SetText(newButton1Text)
    button1OnClickFunc = newButton1OnClickFunc
end

function KrowiAF_TextFrameMixin:ResetPosition()
    KrowiAF_SavedData.RememberLastPosition = KrowiAF_SavedData.RememberLastPosition or {}
    KrowiAF_SavedData.RememberLastPosition["TextFrame"] = {
        X = 0,
        Y = 0,
        Point = "CENTER"
    }
	addon.Gui:SetFrameToLastPosition(self, "TextFrame")
end