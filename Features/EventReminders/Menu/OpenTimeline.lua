local _, addon = ...
local section = {}
tinsert(addon.Gui.EventReminderMenu.Sections, section)

-- The side buttons' menu opens the event timeline (Timeline/Timeline.lua; docs/work/2026-12-05-event-timeline). A
-- pop-up has no menu: its right click closes it, as Blizzard's alerts do.

function section:CheckAdd()
    return true
end

function section:Add(menu, _, menuBuilder)
    menuBuilder:CreateButtonAndAdd(menu, addon.L["Open Event Timeline"], addon.EventReminders.Timeline.Open)
end