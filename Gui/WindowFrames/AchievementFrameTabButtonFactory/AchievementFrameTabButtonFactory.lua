local _, addon = ...
addon.Gui.AchievementFrameTabButtonFactory = {}
local achievementFrameTabButtonFactory = addon.Gui.AchievementFrameTabButtonFactory

local ourTabs = {}
local onClick
local hooksInstalled

-- Classic's AchievementFrame_ToggleView is no refresh: it flips the guild and personal look. It was called here while the
-- hooks went in four times, so the flips cancelled out; Classic's Statistics tab keeps the look it has
local function RefreshAchievementView()
    if type(AchievementFrame_RefreshView) == "function" then
        AchievementFrame_RefreshView()
    end
end

local function Base_OnClick(tabId)
    local tab = ourTabs[tabId]
    if not tab then
        return
    end

    local state = addon.Windows.Today:GetTab(tab.Index)
    local categories = state:GetCategories()
    if categories and not state.SelectedCategory then
        state.SelectedCategory = categories[1]
    end

    if addon.Util.IsWrathClassic then
        PanelTemplates_Tab_OnClick(_G["AchievementFrameTab" .. tabId], AchievementFrame)
    else
        if addon.InGuildView() then
            AchievementFrameBaseTab_OnClick(1)
        end
	    AchievementFrame_UpdateTabs(tabId)
    end

    tab:ShowSubFrames()
end

local function Comparison_OnClick(tabId)
    -- No comparison support. Just open up the non-comparison achievement tab.
	AchievementFrameTab_OnClick = AchievementFrameBaseTab_OnClick -- Also set the other tabs back to their default OnClick like Blizzard does
    onClick = Base_OnClick
    onClick(tabId)
end

function achievementFrameTabButtonFactory:GetNew(index, text, framesToShow, categories, waterMark)
    local tabId = AchievementFrame.numTabs + 1
    local button = CreateFrame("Button", "AchievementFrameTab" .. tabId, AchievementFrame, "KrowiAF_AchievementFrameTab_Template") -- Blizzard naming
    button:SetID(tabId)
    button:SetText(text)
    button.FramesToShow = framesToShow
	button.Categories = categories
    button.WaterMark = waterMark or "Interface/AchievementFrame/UI-Achievement-AchievementWatermark"
    button.Index = index
    addon.Windows.Today:GetTab(index) -- the tab starts at its first category
    ourTabs[tabId] = button

    PanelTemplates_SetNumTabs(AchievementFrame, tabId)

    if not hooksInstalled then -- ourTabs is keyed from the first id after Blizzard's tabs, so its length says nothing
        hooksInstalled = true
        onClick = Base_OnClick
        hooksecurefunc("AchievementFrame_DisplayComparison", function()
            onClick = Comparison_OnClick
        end)
        if addon.Util.IsWrathClassic then
            hooksecurefunc("PanelTemplates_SetTab", function(frame, clickedTabId) -- Issue #1: Broken
                if frame ~= AchievementFrame then -- every tabbed window calls it (docs/work/2026-12-06-client-fixes)
                    return
                end
                self:AchievementFrame_UpdateTabs(clickedTabId)
            end)
        else
            hooksecurefunc("AchievementFrame_UpdateTabs", function(clickedTabId) -- Issue #1: Broken
                self:AchievementFrame_UpdateTabs(clickedTabId)
            end)
            hooksecurefunc("AchievementFrameBaseTab_OnClick", function(tabIndex)
                if tabIndex == 3 then -- Statistics tab does not refresh the guild/personal look
                    RefreshAchievementView()
                end
            end)
        end
    end

    return button
end

function achievementFrameTabButtonFactory:Call_OnClick(tabId)
    onClick(tabId)
end

function achievementFrameTabButtonFactory:AchievementFrame_UpdateTabs(clickedTabId) -- Public for skinning
    local gui = addon.Gui
    local ourTabClicked = ourTabs[clickedTabId] ~= nil
    if ourTabClicked then -- One of our tabs was clicked
        gui:SetAchievementFrameWidth()
        gui:SetAchievementFrameHeight()
    else -- Not one of our tabs was clicked and size is not yet reset
        gui:ResetAchievementFrameWidth()
        gui:ResetAchievementFrameHeight()
        gui.SelectedTab = nil
        addon.Windows.Today:OpenTab(nil)
    end

    for id, tab in next, ourTabs do
		local y = id == clickedTabId and -5 or -3
		tab.Text:SetPoint("CENTER", 0, y)
        if clickedTabId == id then
            gui.SelectedTab = tab
            addon.Windows.Today:OpenTab(tab.Index)
        end
	end

    if addon.Util.IsWrathClassic then -- We have to set this manually because this is normally done in the OnClick of each tab
        AchievementFrameTab1.text:SetPoint("CENTER", AchievementFrameTab1, "CENTER", 0, -3)
        AchievementFrameTab2.text:SetPoint("CENTER", AchievementFrameTab2, "CENTER", 0, -3)
    end
end

function achievementFrameTabButtonFactory:GetTabs() -- Needed for skinning
    return ourTabs
end