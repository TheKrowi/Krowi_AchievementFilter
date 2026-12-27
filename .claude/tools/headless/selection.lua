---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- The tests' way to what a tab has selected (Tests/Selection.lua), for the offline tools:
--   local loadSelection = assert(loadfile(dir .. "/selection.lua"))()
--   local selection = loadSelection(root, env, addon)
-- Taken from beside this script and not from <root>, so results-file.lua and bench-playtime.lua also run on a checkout from
-- before it. The window's state (Gui/Windows.lua) comes from <root> when that has it and the caller's own load left it out.

local here = debug.getinfo(1, "S").source:gsub("^@", ""):gsub("\\", "/"):match("^(.*)/") or "."

return function(root, env, addon)
    local function Load(path)
        local chunk = assert(loadfile(path))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    local state = root .. "/Gui/Windows.lua"
    local file = not rawget(addon, "Windows") and io.open(state, "rb") -- rawget: client-env.lua's addon answers any name
    if file then
        file:close()
        Load(state)
    end
    addon.Tests = addon.Tests or {}
    Load(here .. "/../../../Tests/Selection.lua")
    return addon.Tests.Selection
end