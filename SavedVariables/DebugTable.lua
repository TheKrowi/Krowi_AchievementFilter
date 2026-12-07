local _, addon = ...

-- KrowiAF_DebugTable's owner (docs/work/2026-12-07-saved-data-owners): the maintainer's debug and test records. A player
-- has none unless a debug tool ran, so the load never makes the table; Table makes it when a tool first writes.
local debugTable = addon.SavedVariables.New({
    Name = "KrowiAF_DebugTable",
    Label = "debug table",
    FormatVersion = 1,
    Global = function() return KrowiAF_DebugTable end,
    Assign = function(t) KrowiAF_DebugTable = t end,
    Keys = {
        Where = "Globals.lua", -- /kafwhere's records, for writing guides
        TaintDiagnostics = "TaintDiagnostics.lua",
        Tests = "Tests/Tests.lua", -- the in-game runs, read by Read-GameTests.ps1 and the release gate
        TestRequest = "Tests/Tests.lua",
        Pictures = "Tests/Pictures.lua", -- the help pictures' rectangles, read by Make-HelpPictures.ps1
        PicturesRestore = "Tests/Pictures.lua",
        PicturesRestoreProfile = "Tests/Pictures.lua",
    },
    -- Left by older builds and spikes, read by nothing (the census of 2026-12-07)
    Retired = {
        Children = true, CustomObjectivesSpike = true, KeepShownOnClick = true, Text = true, WalkMem = true, jsonString = true,
    },
})
addon.SavedVariables.DebugTable = debugTable