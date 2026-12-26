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

local function RunTask(task)
    currentTask = task
    local ok = xpcall(RunCurrentTask, OnTaskError)
    currentTask = nil
    if not ok then
        local diagnostics = addon.Data.LoadDiagnostics
        diagnostics:Report(diagnostics.Kind.TaskFailed, "task", tostring(currentError))
        currentError = nil
    end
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

local function GetFrameBudget()
    local fps = tonumber(C_CVar.GetCVar("targetFPS"))
    if not fps or fps <= 0 then
        fps = GetFrameRate()
    end
    if not fps or fps <= 0 then
        fps = 60
    end
    local budget = 500 / fps
    return budget > 50 and 50 or budget
end

function addon.StartTasksGroups(tasksGroups, onFinish, onDelay)
    local maxDuration = GetFrameBudget()
    local tasks = tremove(tasksGroups)
    local function continue()
        local startTime = debugprofilestop()
        local task = tasks and tasks[taskIndex]
        while task do
            RunTask(task)
            tasks, task = GetNextTask(tasks, tasksGroups) -- Get the new task first so in case the task takes longer than a frame duration, the current tasks keeps looping
            if Delay(continue, startTime, maxDuration, onDelay, tasksGroups, tasks) then -- Really need to solve this in a different way!!!
                return false
            end
        end
        if onFinish then
            onFinish()
        end
        return true
    end
    return continue()
end