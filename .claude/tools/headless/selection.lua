---@diagnostic disable: lowercase-global, undefined-global, need-check-nil
-- The tests' way to what a tab has selected (Tests/Selection.lua), for the offline tools:
--   local loadSelection = assert(loadfile(dir .. "/selection.lua"))()
--   local selection = loadSelection(root, env, addon)
-- Taken from beside this script and not from <root>, so results-file.lua and bench-playtime.lua also run on a checkout from
-- before it. The window's state (Gui/Windows.lua) and what its lists hold (Gui/ListContents.lua) come from <root> when that has them and the caller's own load left them out.

local here = debug.getinfo(1, "S").source:gsub("^@", ""):gsub("\\", "/"):match("^(.*)/") or "."

local function Read(path)
    local file = io.open(path, "rb")
    local text = file and file:read("*a")
    if file then file:close() end
    return text
end

return function(root, env, addon)
    -- named by its path in the repo, as the runner does: coverage.lua leaves out a chunk with an absolute path
    local function Load(text, rel)
        local chunk = assert(loadstring(text, "@" .. rel))
        setfenv(chunk, env)
        chunk("Krowi_AchievementFilter", addon)
    end
    local state = not rawget(addon, "Windows") and Read(root .. "/Gui/Windows.lua") -- rawget: client-env.lua's addon answers any name
    if state then Load(state, "Gui/Windows.lua") end
    local gui = rawget(addon, "Gui")
    local contents = gui and not rawget(gui, "ListContents") and Read(root .. "/Gui/ListContents.lua")
    if contents then Load(contents, "Gui/ListContents.lua") end
    addon.Tests = addon.Tests or {}
    Load(assert(Read(here .. "/../../../Tests/Selection.lua")), "Tests/Selection.lua")
    return addon.Tests.Selection
end