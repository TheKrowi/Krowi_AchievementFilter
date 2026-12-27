local _, addon = ...

-- A task that raises is handed to the game's error handler with its stack, recorded in the load's diagnostics and
-- skipped, so one bad entry costs only itself and never stops the load (docs/work/337-handynotes-categories). The task
-- and its error go through file-level variables, so the protected call allocates nothing per task.
local currentTask, currentError
local function RunCurrentTask()
    if type(currentTask) == "function" then
        currentTask()
    elseif type(currentTask) == "table" then
        currentTask[1](unpack(currentTask, 2, #currentTask))
    end
end

local function OnTaskError(err)
    currentError = err
    return CallErrorHandler(err)
end

-- A task with CanPause runs as a coroutine: its function calls PauseLoad wherever it can stop, which goes on in the next
-- frame once this one's budget is spent. Its work keeps its order, so what it makes is the same
-- (docs/work/2026-12-27-data-load)
local pausable, sliceStarted, sliceBudget
function addon.PauseLoad()
    if pausable and coroutine.running() == pausable and debugprofilestop() - sliceStarted > sliceBudget then
        coroutine.yield()
    end
end

-- When the work of the load in this frame began
function addon.GetSliceStart()
    return sliceStarted
end

-- Whether the task is done, and whether without an error; coroutine.resume returns an error instead of raising it
local function RunPausable(task)
    local ok, err
    if pausable then
        ok, err = coroutine.resume(pausable)
    else
        pausable = coroutine.create(task[1])
        ok, err = coroutine.resume(pausable, unpack(task, 2, #task))
    end
    if ok and coroutine.status(pausable) ~= "dead" then
        return false
    end
    local thread = pausable
    pausable = nil
    if not ok then
        currentError = err
        pcall(CallErrorHandler, tostring(err) .. "\n" .. tostring(debugstack(thread))) -- one that raises costs nothing more, as under xpcall
    end
    return true, ok
end

-- Whether the task is done: not when it paused
local function RunTask(task)
    local isDone, ok = true, nil
    if type(task) == "table" and task.CanPause then
        isDone, ok = RunPausable(task)
    else
        currentTask = task
        ok = xpcall(RunCurrentTask, OnTaskError)
        currentTask = nil
    end
    if isDone and not ok then
        local diagnostics = addon.Data.LoadDiagnostics
        diagnostics:Report(diagnostics.Kind.TaskFailed, "task", tostring(currentError))
        currentError = nil
    end
    return isDone
end

local taskIndex = 1
local function GetNumOfTasksLeft(workloadTables, tasks)
    local numOfTasksLeft = tasks and #tasks or 0
    for _, wl in next, workloadTables do
        numOfTasksLeft = numOfTasksLeft + #wl
    end
    return numOfTasksLeft - taskIndex + 1
end

local function Delay(continue, startTime, maxDuration, onDelay, workloadTables, tasks)
    if (debugprofilestop() - startTime <= maxDuration) then
        return false
    end
    C_Timer.After(0, continue)
    if onDelay then
        onDelay(GetNumOfTasksLeft(workloadTables, tasks))
    end
    return true
end

local function GetNextTask(tasks, workloadTables)
    taskIndex = taskIndex + 1
    local task = tasks[taskIndex]
    if task then
        return tasks, task
    end
    tasks = tremove(workloadTables)
    if tasks then
        taskIndex = 1
        task = tasks[taskIndex]
    end
    return tasks, task
end

-- How long the load may work in one frame, in ms: half a frame at the player's target, or at the actual frame rate
-- without a usable target. 0 is a number to Lua and would allow a slice without end, the whole load in one frame (#568).
-- The frame rate is read once, while the loading screen ends, and can be far off (1000 at a first login on Mists): what
-- counts stays within the range of the game's own slider for the target
local lowestTargetFPS, highestTargetFPS = 8, 200
function addon.GetFrameBudget()
    local fps = tonumber(C_CVar.GetCVar("targetFPS")) or 0
    if fps <= 0 then
        fps = GetFramerate()
    end
    if fps <= 0 then
        fps = 60
    end
    return 500 / math.min(math.max(fps, lowestTargetFPS), highestTargetFPS)
end

-- While Event reminders' login pass reads the calendar in pieces (Data/EventData.lua), the load waits: a piece has its
-- frame to itself (docs/work/2026-12-27-data-load). Not in a frame that is long by itself, half as long again as the target:
-- right after a login the game draws slowly, and waiting there made the load a second longer
local held = false
function addon.HoldLoad(hold)
    held = hold
end

function addon.IsLoadHeld()
    return held and GetTickTime() * 1000 <= 3 * addon.GetFrameBudget() -- the budget is half a frame
end

-- A task with OwnSlice, a function, runs in a frame without other work of the load while that function answers true. One
-- that raises is reported and counts as no: outside the task's own protection it would stop the load for good
local function WantsOwnSlice(task)
    if type(task) ~= "table" or not task.OwnSlice then
        return false
    end
    local ok, wants = xpcall(task.OwnSlice, CallErrorHandler)
    return ok and wants
end

-- Runs the groups, the last one first. A run that is still going on takes the groups added to its table, so a second
-- start on the same table does nothing. sliceStart: when the work of this frame began, for a run started at the end of
-- other work of the load; nil starts a slice of its own
local running
function addon.StartTasksGroups(tasksGroups, onFinish, onDelay, sliceStart)
    if running == tasksGroups then
        return
    end
    running = tasksGroups
    taskIndex = 1
    local maxDuration = addon.GetFrameBudget()
    local tasks = tremove(tasksGroups)
    local function continue()
        if addon.IsLoadHeld() then
            C_Timer.After(0, continue)
            return false
        end
        if not tasks then -- the groups ran out in the frame before: take one added since, whose own start did nothing
            tasks, taskIndex = tremove(tasksGroups), 1
        end
        local startTime, hasWorked = sliceStart or debugprofilestop(), sliceStart ~= nil
        sliceStart = nil
        local task = tasks and tasks[taskIndex]
        while task do
            local ownSlice = WantsOwnSlice(task)
            if ownSlice and hasWorked and Delay(continue, startTime, 0, onDelay, tasksGroups, tasks) then
                return false
            end
            sliceStarted, sliceBudget = startTime, maxDuration
            local isDone = RunTask(task)
            hasWorked = true
            if not isDone then
                Delay(continue, startTime, -1, onDelay, tasksGroups, tasks)
                return false
            end
            tasks, task = GetNextTask(tasks, tasksGroups) -- Get the new task first so in case the task takes longer than a frame duration, the current tasks keeps looping
            if Delay(continue, startTime, ownSlice and 0 or maxDuration, onDelay, tasksGroups, tasks) then -- Really need to solve this in a different way!!!
                return false
            end
        end
        running = nil
        if onFinish then
            onFinish()
        end
        return true
    end
    return continue()
end