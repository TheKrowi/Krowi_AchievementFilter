---@diagnostic disable: lowercase-global, undefined-global
-- Prints the latest in-game run (/kaftest) of every suite stored in the addon's saved variables file
-- (KrowiAF_DebugTable.Tests.Runs, and LastRun for files written before Runs existed), one line per suite:
--   <suite>|<build>|<passed>|<failed>|<skipped>|<time>
-- Used by .claude/release-gate.ps1, which the kit's release preflight runs, to require a green run on the newest client.
--
-- Usage: lua.exe read-runs.lua <path to Krowi_AchievementFilter.lua> [<saved table, default KrowiAF_DebugTable>] [matrix] [version=<v>]
-- The second argument reads another addon's file the same way: KrowiOptionsTests_Debug for Krowi_Options' test addon
-- (/kotest keeps its runs under .Tests.Runs too; its full run is the suite "all").
-- With "matrix" it prints the /kaftest matrix state instead (Tests/Tests.lua, docs/work/2026-11-08-feature-split-poc):
--   pending|<step index>|<steps>                                         while a plan waits for a /reload
--   matrix|<build>|<passed>|<failed>|<skipped>|<time>|<complete 1 or 0>   the last finished whole plan
--   narrowed|<build>|<passed>|<failed>|<skipped>|<time>|<complete 1 or 0> the last finished narrowed plan (the gate skips it)
-- With version=<v> only runs of that addon version print (each run and the matrix record keep addon.Metadata.Version):
-- the release gate counts only runs of the version being released, so a hotfix's runs can never be main's build's (the
-- kit's docs/work/2026-11-08-hotfix-mode). A run without a version never matches. The pending line is the runner's
-- state, not a run, and always prints.
-- Exit code 0, or 2 when the file cannot be loaded.

local path, tableName = ...
tableName = tableName or "KrowiAF_DebugTable"
local mode, wanted
for i = 3, select("#", ...) do
    local arg = select(i, ...)
    local version = type(arg) == "string" and arg:match("^version=(.+)$")
    if version then
        wanted = version
    elseif arg == "matrix" then
        mode = arg
    end
end
local chunk, err = loadfile(path)
if not chunk then
    io.stderr:write("cannot load ", tostring(path), ": ", tostring(err), "\n")
    os.exit(2)
end
chunk()
local saved = _G[tableName]
local tests = type(saved) == "table" and type(saved.Tests) == "table" and saved.Tests or {}
if mode == "matrix" then
    local matrix = type(tests.Matrix) == "table" and tests.Matrix or {}
    local pending, last = matrix.Pending, matrix.Last
    if type(pending) == "table" then
        io.stdout:write(("pending|%d|%d\n"):format(pending.Index or 0, type(pending.Steps) == "table" and #pending.Steps or 0))
    end
    if type(last) == "table" and (not wanted or tostring(last.Version) == wanted) then
        io.stdout:write(("matrix|%s|%d|%d|%d|%s|%d\n"):format(tostring(last.Build), last.Passed or 0, last.Failed or 0, last.Skipped or 0, tostring(last.Time), last.Complete and 1 or 0))
    end
    -- a narrowed run's record (/kaftest matrix <steps> | <suites>, docs/work/2026-12-12-affected-suites): its own label,
    -- which the release gate never takes for a whole run; Run-GameTests.ps1 -Matrix -Steps reads it
    local narrowed = matrix.LastNarrowed
    if type(narrowed) == "table" and (not wanted or tostring(narrowed.Version) == wanted) then
        io.stdout:write(("narrowed|%s|%d|%d|%d|%s|%d\n"):format(tostring(narrowed.Build), narrowed.Passed or 0, narrowed.Failed or 0, narrowed.Skipped or 0, tostring(narrowed.Time), narrowed.Complete and 1 or 0))
    end
    os.exit(0)
end
local runs = {}
for suite, run in pairs(type(tests.Runs) == "table" and tests.Runs or {}) do
    runs[suite] = run
end
-- A run of some steps only (/kaftest options open) carries its Argument and is never a full run
local last = tests.LastRun
if type(last) == "table" and last.Suite and not last.Argument and not runs[last.Suite] then
    runs[last.Suite] = last
end
local suites = {}
for suite in pairs(runs) do suites[#suites + 1] = suite end
table.sort(suites)
for _, suite in ipairs(suites) do
    local run = runs[suite]
    if not wanted or tostring(run.Version) == wanted then
        io.stdout:write(("%s|%s|%d|%d|%d|%s\n"):format(suite, tostring(run.Build), run.Passed or 0, run.Failed or 0, run.Skipped or 0, tostring(run.Time)))
    end
end