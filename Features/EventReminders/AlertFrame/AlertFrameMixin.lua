local _, addon = ...

KrowiAF_EventReminderAlertFrameMixin = {}

function KrowiAF_EventReminderAlertFrameMixin:OnUpdate(elapsed)
    self.TimeSinceLastUpdate = self.TimeSinceLastUpdate + elapsed
    if self.TimeSinceLastUpdate > 1 then
        self:UpdateEventRuntime()
        self.TimeSinceLastUpdate = 0
    end
end

function KrowiAF_EventReminderAlertFrameMixin:OnEnter()
    self:ShowGameTooltip()
end

function KrowiAF_EventReminderAlertFrameMixin:OnLeave()
    self:HideGameTooltip()
end

-- An event's category in KAF's window, shown even where the filters would hide it: the left click of a pop-up, a side
-- button and a bar of the event timeline (Timeline/Timeline.lua); name is the event's, for the note over an empty category
function addon.EventReminders.ShowCategory(category, name)
    if not category then
        return
    end
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    if not C_AddOns.IsAddOnLoaded("Blizzard_AchievementUI") then
        C_AddOns.LoadAddOn("Blizzard_AchievementUI")
    end

    local shown = KrowiAF_SelectCategory(category)
    if shown.NumOfAch == 0 then
        KrowiAF_AchievementsFrame.Text:Show()
        KrowiAF_AchievementsFrame.Text:SetText(addon.L["Category shown temporarily"]:K_ReplaceVars(name or ""))
    end
end

function KrowiAF_EventReminderAlertFrameMixin:HandleLeftClick()
    local eventDetails = self.Event.EventDetails or self.Event.UpcomingEventDetails
    addon.EventReminders.ShowCategory(self.Event.Category, eventDetails and eventDetails.Name or self.Event.Name)
end

function KrowiAF_EventReminderAlertFrameMixin:OnClick(button, down)
    if AlertFrame_OnClick(self, button, down) then
		return -- Handle right-click and close the alert
	end

    self:HandleLeftClick()
end

function KrowiAF_EventReminderAlertFrameMixin:SetEvent(event)
    self.Event = event
	self.Icon.Texture:SetTexture(event.Icon)
    if event.EventDetails then
        self.Name:SetText(event.EventDetails.Name)
    elseif event.UpcomingEventDetails then
        self.Name:SetText(addon.L["Upcoming"] .. ": " .. event.UpcomingEventDetails.Name)
    else
        self.Name:SetText(addon.L["Collecting data"])
    end
    self:UpdateEventRuntime()
    self.TimeSinceLastUpdate = 0
end

function KrowiAF_EventReminderAlertFrameMixin:UpdateEventRuntime()
    local runtime
    if self.Event.EventDetails then
        runtime = addon.Gui.EventReminderAlertSystem:GetRuntimeText(self.Event)
    elseif self.Event.UpcomingEventDetails then
        runtime = addon.L["In"] .. " " .. addon.Gui.EventReminderAlertSystem:GetUpcomingText(self.Event)
    end
    self.Unlocked:SetText(runtime)
end

function KrowiAF_EventReminderAlertFrameMixin:ShowGameTooltip()
    if self.Name:IsTruncated() then
        Krowi_Tooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 0, self:GetHeight())
        Krowi_Tooltip:SetText(self.Name:GetText())
        Krowi_Tooltip:Show()
    end
end

function KrowiAF_EventReminderAlertFrameMixin:HideGameTooltip()
    Krowi_Tooltip:Hide()
end