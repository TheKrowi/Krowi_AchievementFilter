# Plan: One loader for every kind of data
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Data/DataLoader.lua` (new, in `Data/Files.xml` after `LoadDiagnostics.lua`): the nine descriptions (`Kinds`), `GetOrder`, `PrepareEntries`, `QueueTasks`.
- `Data/Data.lua`: the nine `Register...DataTasks` functions go; `LoadOnPlayerLogin` calls `QueueTasks("Login")` in their place.
- `DataAddons/Loaders/`: the six files for single kinds go; `PrepareEntries.lua` (new) calls the loader at the same place in the load order.
- `.claude/tools/headless/client-env.lua`, `options-env.lua`: call the loader; `run-tests.lua`: three `loader` scenarios.
- `docs/architecture.md`, `docs/codebase-analysis.md`, `docs/backlog.md`, `.claude/rules/data.md`, `.claude/skills/add-zone-data/SKILL.md`, `Tests/README.md`: say how it loads now.

## Order of work
1. A dump of the whole load on the old code, both clients, with and without tracing.
2. The loader; the same dump on the new code, compared.
3. The scenarios, the docs, lint with the snapshots, the review, the pull request.
4. The game turn, once given.

## Risks
- **An order or an argument that shifts unnoticed:** the dump lists every group and task, with the function's name and all its arguments, and every entry of the load diagnostics.
- **What reads the data before login** (`Features/EventReminders/EventOptions.lua`): the entries are prepared while the files load, as before; the dump holds the tables at that moment too.
- **Another session's transmog data and category changes:** no data file is touched, so both merge in either order.

## Proof
- Points 2 and 3, 2026-12-24: the dump on `main` (e606062e, with the Midnight transmog sets) and on this branch, byte for byte the same on Retail and Classic, with and without tracing. It ran `client-env.lua`'s `LoadFiles` and `RunPipeline` of each checkout; per client it held each registry's tables before login, each group with its tasks, the task count, the trace lines and the diagnostics.
- Points 1 and 5: `run-tests.lua "$PWD" loader`.
- Point 4: `Check-Repo.ps1` (the `data-snapshot` and `category-snapshot` rules).
- Point 6, 2026-12-25, in game on `main` with the merged category headers (82d87de5) plus this branch: Retail 12.1.7 `special` 27, `options` 44, `features` 34, `tooltip` 6, `events` 29, `worldmap` 1, `menu` 15, `merged` 21 passed; Mists 5.5.4 `special` 27, `options` 44, `features` 34, `tooltip` 2, `events` 12, `worldmap` 5, `menu` 11, `merged` 21 passed; 0 failed. No error from the addon's own code in BugGrabber. `Get-AffectedSuites.ps1` selects none and leaves the shared load to the session. decided: special, options, features, tooltip, events, worldmap, because each reads another kind of data the loader built (categories, event toggles, a feature's data, tooltip data, events, zones); no matrix.
- No changelog line: a player notices nothing.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| `EventData` was described as Event Reminders' own, but the core's obtainable state reads the events; a later step that skips a feature's data would have broken tooltips | `Data/DataLoader.lua`, brief (*Owner*) | none: `kinds-described` cannot see who reads the data, the comment at the field names the reader |
| Guides, comments and the zone snapshots' header still named `Data.lua` or a removed file | the files named; the two zone snapshots differ in that header line only | none: a one-time move |
| The dump script was not in this plan | below | none: added |
| Older than this change: `load-data.lua` alone reports no problem when nothing loads | not fixed: the snapshot checks and the `loader` and `options` suites fail on it | none: other checks catch it |
| Taint: nothing found, no frame, hook, event or Blizzard call is touched | - | none: no finding |

## The dump of points 2 and 3
Run with the kit's Lua as `dump.lua <checkout> <Retail|Classic> <plain|trace>` on each checkout; the outputs are compared with `cmp`.

```lua
local root, client, trace = ...
local ce = assert(loadfile(root.."/.claude/tools/headless/client-env.lua"))()
local ctx = ce.New(root, client)
local out = {}
local function p(...) out[#out+1] = table.concat({...}, " ") end
ctx:LoadFiles{ParseError=function(r,e) p("PARSE",r,e) end, RuntimeError=function(r,e) p("RUNTIME",r,tostring(e.msg)) end}
local K = ctx:KrowiAF()
local fn = {}
for k,v in pairs(K) do if type(v)=="function" then fn[v]="KrowiAF."..k end end
for _,n in ipairs{"SetSource"} do fn[ctx.addon.Data.LoadDiagnostics[n]]=n end
fn[ctx.addon.LoadState.TriggerOnCategoriesLoaded]="Trigger"
local function ser(v, d)
  local t=type(v)
  if t=="function" then return fn[v] or "fn?" end
  if t~="table" then return t..":"..tostring(v) end
  if d>9 then return "deep" end
  local s = {}
  local ks = {}
  for k in next, v do ks[#ks+1]=k end
  table.sort(ks,function(a,b) return type(a)..tostring(a)<type(b)..tostring(b) end)
  for _,k in ipairs(ks) do s[#s+1]=tostring(k).."="..ser(v[k],d+1) end
  return "{"..table.concat(s,",").."}#"..#v
end
for _,r in ipairs{"AchievementData","CustomCriteriaData","EventData","TooltipData","PetBattleLinkData","TransmogSetData","GuideData","ZoneData"} do
  for k,g in next,K[r] do p("PRE",r,tostring(k),ser(g,0)) end
end
if trace == "trace" then ctx.addon.Diagnostics.TraceEnabled=function() return true end ctx.addon.Diagnostics.Trace=function(m) p("TRACE",m) end end
local n=0
ctx:RunPipeline{StepError=function(l,_,e) p("STEPERR",l,tostring(e)) end,
 BeforeGroup=function(t) n=n+1 p("GROUP",n,ser(t,0)) end, TaskError=function(_,e) p("TASKERR",tostring(e)) end}
for _,e in ipairs(ctx.addon.Data.LoadDiagnostics.Entries) do p("DIAG",ser(e,0)) end
p("TASKS",ctx.TasksRun)
io.write(table.concat(out,"\n"))
```