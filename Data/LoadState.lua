local _, addon = ...
addon.LoadState = {}
local loadState = addon.LoadState

-- How far the login data load is (docs/work/2026-12-04-early-login-reads), in the style of Blizzard's EventUtil
-- (Blizzard_SharedXML/EventUtil.lua: IsLoggedIn with ContinueOnPlayerLogin, ContinueOnVariablesLoaded with
-- TriggerOnVariablesLoaded). Three moments, each with a question, a ContinueOn and a Trigger:
-- - categories: the category build has run (Data/DataLoader.lua, the category group's last task); a tab whose tree failed
--   has none then, and stays so (docs/work/337-handynotes-categories);
-- - special categories: Watch List, Excluded, Current Zone, Selected Zone, Search Results and the rest exist
--   (SpecialCategories:Load) and the started features' after-load runs (Features.lua);
-- - cache built: the first build of the achievement cache is done and the special categories are filled.
-- A ContinueOn runs its function at once when the moment has passed, else once at the Trigger. Only the login load calls
-- a Trigger; a second call does nothing. Each waiting function runs protected, so one that errors goes to the error
-- handler and the others still run. Internal for now; on KrowiAF.* once a plugin needs it (Krowi, 2026-12-04).

local function NewMoment()
    return { Done = false, Waiting = {} }
end

local categories, specialCategories, cacheBuilt = NewMoment(), NewMoment(), NewMoment()

local function ContinueOn(moment, func)
    if not moment.Waiting then -- triggered
        xpcall(func, CallErrorHandler)
        return
    end
    tinsert(moment.Waiting, func)
end

local function Trigger(moment)
    if not moment.Waiting then
        return
    end
    moment.Done = true
    local waiting = moment.Waiting
    moment.Waiting = nil
    for i = 1, #waiting do
        xpcall(waiting[i], CallErrorHandler)
    end
end

function loadState.AreCategoriesLoaded()
    return categories.Done
end

function loadState.ContinueOnCategoriesLoaded(func)
    ContinueOn(categories, func)
end

function loadState.TriggerOnCategoriesLoaded()
    Trigger(categories)
end

function loadState.AreSpecialCategoriesLoaded()
    return specialCategories.Done
end

function loadState.ContinueOnSpecialCategoriesLoaded(func)
    ContinueOn(specialCategories, func)
end

function loadState.TriggerOnSpecialCategoriesLoaded()
    Trigger(specialCategories)
end

function loadState.IsCacheBuilt()
    return cacheBuilt.Done
end

function loadState.ContinueOnCacheBuilt(func)
    ContinueOn(cacheBuilt, func)
end

function loadState.TriggerOnCacheBuilt()
    Trigger(cacheBuilt)
end

-- A player action refused, or kept for later, because the load has not got that far: one line in the chat frame. vars
-- fills the text's placeholders besides {addonName} (Krowi_Util's K_ReplaceVars). A field, so a test can listen
function loadState.StillLoading(text, vars)
    if vars then
        text = text:K_ReplaceVars(vars)
    end
    DEFAULT_CHAT_FRAME:AddMessage(text:KAF_InjectAddonName())
end

-- For the scenarios that run an action in the load's first seconds (Tests/Earned.lua): func(...) with the special
-- categories not loaded, put back afterwards, also when it raises. Returns pcall's results
function loadState.WithSpecialCategoriesNotLoaded(func, ...)
    local done = specialCategories.Done
    specialCategories.Done = false
    local results = { pcall(func, ...) }
    specialCategories.Done = done
    return unpack(results)
end