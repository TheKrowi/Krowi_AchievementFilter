local addonName, addon = ...
addon.Tests.Merged = {}
local merged = addon.Tests.Merged

-- What the achievement list shows of a category that small categories were merged into
-- (docs/work/2026-12-24-merged-category-headers): Data/Counts.lua's GetAchievementNumbers merges them, and
-- Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua puts each under a header with its name.
-- Fake categories and achievements, counted by the real GetAchievementNumbers and listed by the real
-- KrowiAF_AchievementsFrameMixin.Update on a stand-in for the frame that keeps the data provider it is given. The
-- addon's own lookups (filters, settings, the game's achievement info) are swapped for a step and put back.
-- Labels: the rows in order, a fake by its letter and a header as [its name]; "none" for an empty list. The counts
-- scenario gives the parent's, then the merged categories' own.
-- The same scenarios run in game (/kaftest merged) and headlessly (.claude/tools/headless/run-tests.lua) on the
-- whole-addon load of options-env.lua. The window-* steps are game only: the real window on a real merged category.
-- Before the headers (headless on both clients, 2026-12-24) every list was flat: groups gave "a b c d e".

local fakeBaseId = 999999400
local threshold = 3 -- a category with fewer shown achievements than this is merged

merged.Scenarios = {
    -- the parent's own first, then each merged category in category order; the third child is too big to be merged
    {Name = "groups", Recorded = "a b [First] c d [Second] e", Target = "a b [First] c d [Second] e"},
    {Name = "no-own", Recorded = "[First] c d [Second] e", Target = "[First] c d [Second] e"},
    -- by name: a = Delta, b = Alpha, c = Charlie, d = Bravo, e = Echo
    {Name = "sorted", Recorded = "b a [First] d c [Second] e", Target = "b a [First] d c [Second] e"},
    {Name = "sorted-reverse", Recorded = "a b [First] c d [Second] e", Target = "a b [First] c d [Second] e"},
    {Name = "default-reverse", Recorded = "b a [First] d c [Second] e", Target = "b a [First] d c [Second] e"},
    -- First's achievements are filtered out
    {Name = "empty-group", Recorded = "a b [Second] e", Target = "a b [Second] e"},
    {Name = "all-empty", Recorded = "none, text shown", Target = "none, text shown"},
    -- the filters hide a, c and d, and the category has an exception that shows them
    {Name = "ignore-filters", Recorded = "a b [First] c d [Second] e", Target = "a b [First] c d [Second] e"},
    -- counted twice, as every filter change does
    {Name = "recount", Recorded = "a b [First] c d [Second] e, 8", Target = "a b [First] c d [Second] e, 8"},
    {Name = "unmerged", Recorded = "a b", Target = "a b"},
    {Name = "merge-off", Recorded = "a b", Target = "a b"},
    -- a merged category that took in one of its own: parent a, Middle b, Inner c, Last d
    {Name = "nested-merge", Recorded = "a [Middle] b [Inner] c [Last] d", Target = "a [Middle] b [Inner] c [Last] d"},
    {Name = "nested-counts", Recorded = "parent 4, merged 0/0/0", Target = "parent 4, merged 0/0/0"},
    -- where "go to" looks for Inner's achievement
    {Name = "nested-go-to", Recorded = "Parent", Target = "Parent"},
    -- the real categories: each list holds what the merge handed it, a header only above rows
    {Name = "real-tree", Recorded = "same achievements yes, headers yes", Target = "same achievements yes, headers yes"},
    -- what the header styles make of the list: a space needs something above it, and two styles have no header
    {Name = "style-space", Recorded = "a b [First] c d [Second] e / c d [Second] e", Target = "a b [First] c d [Second] e / c d [Second] e"},
    {Name = "style-no-header", Recorded = "a b c d e / a b c d e", Target = "a b c d e / a b c d e"},
    -- a header keeps the height it was listed with: a hidden list still holds it after the style changed to one without headers
    {Name = "style-height", Recorded = "24 24 / 12 12", Target = "24 24 / 12 12"},
    -- the name in the tooltip of a row of the list, in the three styles that do not show it above the group; never in the
    -- tooltip of the same achievement elsewhere
    {Name = "style-tooltip", Recorded = "none none none none First First First, own none, elsewhere none",
        Target = "none none none none First First First, own none, elsewhere none"},
    -- the real window on a real category with merged ones
    {Name = "window-headers", GameOnly = true, Recorded = "headers shown, no mouse, no overlap", Target = "headers shown, no mouse, no overlap"},
    -- each header style, set as its option sets it, with the window open (docs/work/2026-12-25-category-header-styles)
    {Name = "look-large-bar", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-thin-lines-left", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-thin-lines-center", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-thin-lines-right", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-slim-bar-left", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-slim-bar-center", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-slim-bar-right", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-small-text-left", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-small-text-center", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-small-text-right", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-space-only", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-on-achievement", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    {Name = "look-tooltip-only", GameOnly = true, Recorded = "as asked", Target = "as asked"},
    -- On the achievement, in every category with merged ones: no name lies over another part of its row
    {Name = "look-row-names", GameOnly = true, Recorded = "no name touches another part", Target = "no name touches another part"},
    {Name = "window-wheel", GameOnly = true, Recorded = "one row a step", Target = "one row a step"},
    {Name = "window-select", GameOnly = true, Recorded = "achievement selected, in view, no header selected", Target = "achievement selected, in view, no header selected"},
    {Name = "window-refresh", GameOnly = true, Recorded = "still selected, in view, same rows", Target = "still selected, in view, same rows"},
    -- the longest list with headers: one step of the wheel, then its end
    {Name = "window-scroll", GameOnly = true, Recorded = "one step, end reached, no overlap", Target = "one step, end reached, no overlap"}
}

local steps = {}

-- [[ Fakes ]] --

local names = {a = "Delta", b = "Alpha", c = "Charlie", d = "Bravo", e = "Echo", f = "Foxtrot", g = "Golf", h = "Hotel"}
local fakes -- by letter, made anew for each step
local fakeOfId

local function Fakes(letters)
    local list = {}
    for letter in letters:gmatch("%a") do
        local fake = addon.Objects.Achievement:New(fakeBaseId + letter:byte())
        fake.Letter = letter
        fakes[letter] = fake
        fakeOfId[fake.Id] = fake
        tinsert(list, fake)
    end
    return list
end

-- A category named name with the fakes of letters ("" for none), under parent when given
local function Category(name, letters, parent, canMerge)
    local category = addon.Objects.Category:New(nil, name, canMerge)
    if parent then
        parent:AddCategory(category)
    end
    for _, fake in next, Fakes(letters) do
        category:AddAchievement(fake)
    end
    return category
end

-- Runs call() with each field of the swaps ({Object, Field, Value}) set, and puts them back, also when it raises
local function WithValues(swaps, call)
    local before = {}
    for index, swap in ipairs(swaps) do
        before[index] = rawget(swap.Object, swap.Field)
        swap.Object[swap.Field] = swap.Value
    end
    local ok, result = pcall(call)
    for index = #swaps, 1, -1 do
        swaps[index].Object[swaps[index].Field] = before[index]
    end
    if not ok then
        error(result, 0)
    end
    return result
end

-- Runs call() on fakes: hidden are the letters the filters reject; options: Criteria, Reverse, MergeOff
local function WithFakes(options, call)
    options = options or {}
    fakes, fakeOfId = {}, {}
    local filters, settings = addon.Filters, addon.Settings
    local getInfo, getName, get, getObject = addon.GetAchievementInfo, addon.GetAchievmentName, settings.Get, settings.GetObject
    local current = {SortBy = {Criteria = options.Criteria or "Default", ReverseSort = options.Reverse or false}}
    local filterSettings = {MergeSmallCategories = not options.MergeOff}
    return WithValues({
        {Object = filters, Field = "GetFilters", Value = function() return current end},
        {Object = filters, Field = "Validate", Value = function(_, achievement, ignoreFilters)
            local hidden = (options.Hidden or ""):find(achievement.Letter, 1, true) and not (ignoreFilters and ignoreFilters.FactionFilter)
            return hidden and -1 or 1, false
        end},
        {Object = settings, Field = "Get", Value = function(key, ...)
            if key == "categories.mergeSmallThreshold" then
                return threshold
            end
            return get(key, ...)
        end},
        {Object = settings, Field = "GetObject", Value = function(key, ...)
            return key == "filters" and filterSettings or getObject(key, ...)
        end},
        {Object = addon, Field = "GetAchievementInfo", Value = function(id, ...)
            if fakeOfId[id] then
                return id, names[fakeOfId[id].Letter], 10, false, nil, nil, nil, "", 0, 134400, "", false, false, "", false, true
            end
            return getInfo(id, ...)
        end},
        {Object = addon, Field = "GetAchievmentName", Value = function(id, ...)
            return fakeOfId[id] and names[fakeOfId[id].Letter] or getName(id, ...)
        end}
    }, call)
end

-- [[ The list ]] --

-- The elements the real list gets for the category, the text it shows instead of rows and the names of the merged categories by achievement. selectedTab: the tab the
-- list takes the category from, by default a bare one. style: the header style, by default one with headers, whatever
-- the player chose
local function ListElements(category, selectedTab, style)
    style = style or addon.Enum.CategoryHeaderStyle.SmallText
    local settings, get = addon.Settings, addon.Settings.Get
    local elements, shownText = {}, nil
    local text
    local frame = {
        ScrollBox = {SetDataProvider = function(_, dataProvider)
            dataProvider:ForEach(function(element) tinsert(elements, element) end)
        end},
        Text = {
            Hide = function() shownText = nil end,
            Show = function() shownText = text end,
            SetText = function(_, value) text = value end
        }
    }
    return WithValues({
        {Object = settings, Field = "Get", Value = function(key, ...)
            if key == "categories.mergedHeaderStyle" then
                return style
            end
            return get(key, ...)
        end}
    }, function()
        return addon.Tests.Selection.With(selectedTab or {SelectedCategory = category}, function()
            KrowiAF_AchievementsFrameMixin.Update(frame)
            return {Elements = elements, Text = shownText, MergedNames = frame.MergedNames}
        end)
    end)
end

local function RowsLabel(category, style)
    local list = ListElements(category, nil, style)
    local labels = {}
    for _, element in ipairs(list.Elements) do
        tinsert(labels, element.HeaderText and "[" .. element.HeaderText .. "]" or element.Letter)
    end
    return (#labels > 0 and table.concat(labels, " ") or "none") .. (list.Text and ", text shown" or "")
end

-- Parent with own (letters), then First with c and d, Big with f, g and h, which is not merged, and Second with e
local function Tree(own)
    local parent = Category("Parent", own)
    Category("First", "cd", parent, true)
    Category("Big", "fgh", parent, true)
    Category("Second", "e", parent, true)
    parent:GetAchievementNumbers()
    return parent
end

local function TreeStep(own, options)
    return function()
        return WithFakes(options, function()
            return RowsLabel(Tree(own))
        end)
    end
end

steps["groups"] = TreeStep("ab")
steps["no-own"] = TreeStep("")
steps["sorted"] = TreeStep("ab", {Criteria = "Name"})
steps["sorted-reverse"] = TreeStep("ab", {Criteria = "Name", Reverse = true})
steps["default-reverse"] = TreeStep("ab", {Reverse = true})
steps["empty-group"] = TreeStep("ab", {Hidden = "cd"})
steps["all-empty"] = TreeStep("ab", {Hidden = "abcdefgh"})
steps["merge-off"] = TreeStep("ab", {MergeOff = true})

-- The parent's exceptions hold for what merged into it: First's own ones, without them, hide c and d
steps["ignore-filters"] = function()
    return WithFakes({Hidden = "acd"}, function()
        local parent = Tree("ab")
        parent.IgnoreFilters = {FactionFilter = true}
        return RowsLabel(parent)
    end)
end

steps["style-space"] = function()
    return WithFakes(nil, function()
        local style = addon.Enum.CategoryHeaderStyle.SpaceOnly
        return RowsLabel(Tree("ab"), style) .. " / " .. RowsLabel(Tree(""), style)
    end)
end

steps["style-no-header"] = function()
    return WithFakes(nil, function()
        local styles = addon.Enum.CategoryHeaderStyle
        return RowsLabel(Tree("ab"), styles.OnAchievement) .. " / " .. RowsLabel(Tree("ab"), styles.TooltipOnly)
    end)
end

steps["style-height"] = function()
    return WithFakes(nil, function()
        local styles, labels = addon.Enum.CategoryHeaderStyle, {}
        for _, style in ipairs{styles.SmallText, styles.SpaceOnly} do
            local heights = {}
            for _, element in ipairs(ListElements(Tree("ab"), nil, style).Elements) do
                if element.HeaderText then
                    tinsert(heights, tostring(element.Height))
                end
            end
            tinsert(labels, table.concat(heights, " "))
        end
        return table.concat(labels, " / ")
    end)
end

steps["style-tooltip"] = function()
    return WithFakes(nil, function()
        local header, settings, get = addon.Gui.AchievementsFrameHeader, addon.Settings, addon.Settings.Get
        local parent, style = Tree("ab"), nil
        local names = ListElements(parent).MergedNames
        local merged, own, elsewhere = {MergedCategory = names[fakes.c]}, {MergedCategory = names[fakes.a]}, {}
        return WithValues({{Object = settings, Field = "Get", Value = function(key, ...)
            if key == "categories.mergedHeaderStyle" then
                return style
            end
            return get(key, ...)
        end}}, function()
            local names = {}
            for number = 1, 7 do
                style = number
                tinsert(names, header.GetTooltipName(merged) or "none")
            end
            return ("%s, own %s, elsewhere %s"):format(table.concat(names, " "), header.GetTooltipName(own) or "none",
                header.GetTooltipName(elsewhere) or "none")
        end)
    end)
end

steps["recount"] = function()
    return WithFakes(nil, function()
        local parent = Tree("ab")
        parent:GetAchievementNumbers()
        return ("%s, %d"):format(RowsLabel(parent), parent.NumOfAch)
    end)
end

steps["unmerged"] = function()
    return WithFakes(nil, function()
        local parent = Category("Parent", "ab")
        Category("First", "cd", parent)
        parent:GetAchievementNumbers()
        return RowsLabel(parent)
    end)
end

-- Inner merges into Middle, which is still small and merges into Parent
local function NestedTree()
    local parent = Category("Parent", "a")
    local middle = Category("Middle", "b", parent, true)
    local inner = Category("Inner", "c", middle, true)
    local last = Category("Last", "d", parent, true)
    parent:GetAchievementNumbers()
    return parent, middle, inner, last
end

steps["nested-merge"] = function()
    return WithFakes(nil, function()
        return RowsLabel((NestedTree()))
    end)
end

steps["nested-counts"] = function()
    return WithFakes(nil, function()
        local parent, middle, inner, last = NestedTree()
        return ("parent %d, merged %d/%d/%d"):format(parent.NumOfAch, middle.NumOfAch, inner.NumOfAch, last.NumOfAch)
    end)
end

steps["nested-go-to"] = function()
    return WithFakes(nil, function()
        NestedTree()
        return fakes.c:GetMergedCategory().Name
    end)
end

-- [[ Real categories ]] --

local realLists = 40 -- as many merged categories as real-tree lists, so no script in game runs too long

-- Each category of the tab that others were merged into, in tree order
local function MergedInto(tabName)
    local list = {}
    local function Walk(category)
        if category.MergedAchievements and not category.Merged then
            tinsert(list, category)
        end
        for _, child in next, category.Children or {} do
            Walk(child)
        end
    end
    for _, category in next, addon.Tabs[tabName].Categories do
        Walk(category)
    end
    return list
end

-- What the list of the category should hold, read from the tree and not from what the merge kept: its own achievements,
-- then each child that merged, followed by the children that merged into that one
local function ExpectedGroups(category)
    local groups = {{Achievements = category.Achievements or {}}}
    local function Add(parent)
        for _, child in next, parent.Children or {} do
            if child.Merged then
                tinsert(groups, {Name = child.Name, Achievements = child.Achievements})
                Add(child)
            end
        end
    end
    Add(category)
    return groups
end

-- Whether both hold the same achievements, each as often
local function SameAchievements(left, right)
    local counts = {}
    for _, achievement in next, left do
        counts[achievement] = (counts[achievement] or 0) + 1
    end
    for _, achievement in next, right do
        counts[achievement] = (counts[achievement] or 0) - 1
    end
    for _, count in next, counts do
        if count ~= 0 then
            return false
        end
    end
    return true
end

-- Whether the elements hold every group's achievements and no other, and whether they stand under their own header
local function CompareGroups(groups, elements)
    local all, rows, shown = {}, {}, {{Achievements = {}}}
    for _, element in ipairs(elements) do
        if element.HeaderText then
            tinsert(shown, {Name = element.HeaderText, Achievements = {}})
        else
            tinsert(rows, element)
            tinsert(shown[#shown].Achievements, element)
        end
    end
    local fit, at = true, 0
    for _, group in ipairs(groups) do
        for _, achievement in next, group.Achievements do
            tinsert(all, achievement)
        end
        if not group.Name or #group.Achievements > 0 then -- a merged category with nothing to show has no header
            at = at + 1
            fit = fit and shown[at] ~= nil and shown[at].Name == group.Name and SameAchievements(shown[at].Achievements, group.Achievements)
        end
    end
    return SameAchievements(all, rows), fit and at == #shown
end

steps["real-tree"] = function(env, observations)
    local filters = addon.Tabs.Expansions.Filters
    local filterSettings = addon.Settings.GetObject("filters")
    local mergeBefore = filterSettings.MergeSmallCategories
    local tab = {Filters = filters}
    filterSettings.MergeSmallCategories = true
    local ok, result = pcall(addon.Tests.Selection.With, tab, function() return WithValues({
        {Object = addon.Filters, Field = "Validate", Value = function() return 1, false end} -- every filter lets through
    }, function()
        for _, category in next, addon.Tabs.Expansions.Categories do
            if not category.HasFlexibleData then
                tab.SelectedCategory = category
                category:GetAchievementNumbers()
            end
        end
        local same, fit, lists, headers = true, true, 0, 0
        for _, category in ipairs(MergedInto("Expansions")) do
            if lists == realLists then
                break
            end
            lists = lists + 1
            tab.SelectedCategory = category
            local elements = ListElements(category, tab).Elements
            local sameHere, fitHere = CompareGroups(ExpectedGroups(category), elements)
            same = same and sameHere
            fit = fit and fitHere
            for _, element in ipairs(elements) do
                headers = headers + (element.HeaderText and 1 or 0)
            end
        end
        tinsert(observations, ("real-tree: %d lists with merged categories, %d headers"):format(lists, headers))
        if lists == 0 then
            return {nil, "no category of the Expansions tab has merged ones"}
        end
        return {("same achievements %s, headers %s"):format(same and "yes" or "no", fit and "yes" or "no")}
    end) end)
    filterSettings.MergeSmallCategories = mergeBefore
    for _, category in next, addon.Tabs.Expansions.Categories do
        category:MarkCountsDirty() -- recounted with the player's own setting at the next draw
    end
    if not ok then
        error(result, 0)
    end
    return result[1], result[2]
end

-- [[ Run ]] --

-- Result: Name, Status (PASS = behaves as Recorded, FAIL = differs, SKIP = could not run), TargetMet, Line, GameOnly
local function MakeResult(scenario, ok, got, skipped)
    if not ok then
        got = "error " .. tostring(got)
    end
    local status, targetMet, tail
    if got == nil then
        status, tail = "SKIP", skipped
    else
        status = got == scenario.Recorded and "PASS" or "FAIL"
        targetMet = got == scenario.Target
        tail = ("got=[%s] target=[%s] %s"):format(got, scenario.Target, targetMet and "met" or "open")
    end
    return {
        Name = scenario.Name,
        Status = status,
        TargetMet = targetMet,
        GameOnly = scenario.GameOnly,
        Got = got,
        Line = ("merged/%s: %s recorded=[%s] %s"):format(scenario.Name, status, scenario.Recorded, tostring(tail))
    }
end

-- The scenarios that need no window, in one go
function merged.Run(env, observations)
    local results = {}
    for _, scenario in ipairs(merged.Scenarios) do
        if not scenario.GameOnly then
            tinsert(results, MakeResult(scenario, pcall(steps[scenario.Name], env, observations)))
        end
    end
    return results
end


-- [[ In-game environment: the real window ]] --

local settle = 0.5 -- a draw -> its check; the list queues a full update for the next frame when a row changes size
local live -- the window run: Category (the real one it uses), Achievement (one below a header), and what to put back
local banner

local function List()
    return KrowiAF_AchievementsFrame
end

-- The list's rows and headers, in order
local function Shown()
    local elements = {}
    List().ScrollBox:GetDataProvider():ForEach(function(element) tinsert(elements, element) end)
    return elements
end

local function CountHeaders(elements)
    local headers = 0
    for _, element in ipairs(elements) do
        headers = headers + (element.HeaderText and 1 or 0)
    end
    return headers
end

-- The frames in view from top to bottom, each with the element it shows
local function FramesInView()
    local frames = {}
    for _, frame in ipairs(List().ScrollView:GetFrames()) do
        if frame:IsVisible() then
            tinsert(frames, frame)
        end
    end
    sort(frames, function(a, b) return a:GetTop() > b:GetTop() end)
    return frames
end

-- The first Expansions category with own achievements, at least two headers and an achievement the filters show below
-- the second; falls back to one without own achievements
local function PickCategory()
    local filters = addon.Tabs.Expansions.Filters
    local fallback
    for _, category in ipairs(MergedInto("Expansions")) do
        local elements = ListElements(category, {SelectedCategory = category, Filters = filters}).Elements
        if CountHeaders(elements) >= 2 then
            local headers, achievement = 0, nil
            for _, element in ipairs(elements) do
                if element.HeaderText then
                    headers = headers + 1
                elseif headers >= 2 and not achievement and element.Category and element.Category:GetMergedCategory() == category
                    and addon.Filters.GetHighestAchievementWhenCollapseSeries(filters, element) == element then
                    achievement = element
                end
            end
            if achievement and not elements[1].HeaderText then
                return category, achievement
            elseif achievement and not fallback then
                fallback = {category, achievement}
            end
        end
    end
    if fallback then
        return unpack(fallback)
    end
end

-- The Expansions category with at least two headers whose list is the longest
local function PickLongest()
    local filters = addon.Tabs.Expansions.Filters
    local longest, length = nil, 0
    for _, category in ipairs(MergedInto("Expansions")) do
        local elements = ListElements(category, {SelectedCategory = category, Filters = filters}).Elements
        if #elements > length and CountHeaders(elements) >= 2 then
            longest, length = category, #elements
        end
    end
    return longest
end

local windowSteps = {}

windowSteps["window-headers"] = {
    Act = function()
        KrowiAF_SelectCategory(live.Category)
        List():ClearFullSelection()
        List():ForceUpdate()
        List().ScrollBox:ScrollToBegin(ScrollBoxConstants.NoScrollInterpolation)
        -- the first header in view, whatever the parent's own achievements take
        for _, element in ipairs(Shown()) do
            if element.HeaderText then
                List().ScrollBox:ScrollToElementData(element, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
                break
            end
        end
    end,
    Check = function(observations)
        local headers, noMouse, noOverlap = 0, true, true
        local above
        for _, frame in ipairs(FramesInView()) do
            local element = frame:GetElementData()
            if element.HeaderText then
                if frame.Text:GetText() == element.HeaderText and frame.Text:IsVisible() then
                    headers = headers + 1
                end
                noMouse = noMouse and not frame:IsMouseEnabled()
            end
            if above and above:GetBottom() < frame:GetTop() - 1 then
                noOverlap = false
            end
            above = frame
        end
        tinsert(observations, ("window-headers: %s, %d headers in view of %d, %s rows"):format(live.Category:GetPath(), headers,
            CountHeaders(Shown()), addon.Settings.Get("achievements.compact") and "compact" or "normal"))
        return ("%s, %s, %s"):format(headers > 0 and "headers shown" or "no header shown", noMouse and "no mouse" or "mouse",
            noOverlap and "no overlap" or "overlap")
    end
}

-- [[ The header styles ]] --

local styleKey, alignmentKey = "categories.mergedHeaderStyle", "categories.mergedHeaderAlignment"

-- What a text covers: its own width in the box it is set in
local function TextRect(text)
    local left, right, width = text:GetLeft(), text:GetRight(), min(text:GetStringWidth(), text:GetWidth())
    local justify = text:GetJustifyH()
    if justify == "LEFT" then
        right = left + width
    elseif justify == "RIGHT" then
        left = right - width
    else
        left, right = (left + right - width) / 2, (left + right + width) / 2
    end
    local middle, half = (text:GetTop() + text:GetBottom()) / 2, min(text:GetStringHeight(), text:GetHeight()) / 2
    return left, right, middle + half, middle - half
end

local function Touches(label, part)
    local left, right, top, bottom
    if part.GetStringWidth then
        left, right, top, bottom = TextRect(part)
    else
        left, right, top, bottom = part:GetLeft(), part:GetRight(), part:GetTop(), part:GetBottom()
    end
    local l, r, t, b = TextRect(label)
    return l < right and r > left and b < top and t > bottom
end

-- The parts of the row the name on it lies over, by name
local function TouchedParts(row)
    local touched = {}
    local parts = {Header = row.Header, Description = row.Description, Reward = row.Reward, Date = row.DateCompleted, Icon = row.Icon,
        Plus = row.PlusMinus, Shield = row.Shield, Faction = row.FactionIcon, Check = row.Check, Menu = row.RightClickMenuButton}
    for i, icon in ipairs(row.ExtraIcons or {}) do
        parts["Extra" .. i] = icon
    end
    for name, part in next, parts do
        if part:IsShown() and Touches(row.MergedCategoryName, part) then
            tinsert(touched, name)
        end
    end
    return touched
end

-- nil, or what is wrong with a header in view. side: "Left", "Center" or "Right"
local function CheckHeader(frame, style, side)
    local text, styles = frame.Text, addon.Enum.CategoryHeaderStyle
    if text:IsShown() == (style == styles.SpaceOnly) then
        return "text shown or hidden wrongly"
    end
    if style == styles.SpaceOnly then
        return frame:GetHeight() > 13 and "not a small space" or nil
    end
    if text:GetLeft() < frame:GetLeft() or text:GetRight() > frame:GetRight() or text:GetTop() > frame:GetTop() or text:GetBottom() < frame:GetBottom() then
        return "name outside its header"
    end
    local place = (text:GetLeft() + text:GetRight()) / 2 - (frame:GetLeft() + frame:GetRight()) / 2
    if side == "Center" and math.abs(place) > 1 or side == "Left" and place > -1 or side == "Right" and place < 1 then
        return "name not " .. side
    end
    local _, size = text:GetFont()
    local _, small = GameFontNormalSmall:GetFont()
    if (size > small + 1) ~= (style == styles.LargeBar) then
        return "name of another size"
    end
    local lines = style == styles.ThinLines
    if frame.LineLeft:IsShown() ~= (lines and side ~= "Left") or frame.LineRight:IsShown() ~= (lines and side ~= "Right") then
        return "other lines"
    end
    if not frame.ArtHidden and (frame.Left:IsShown() ~= (style == styles.LargeBar) or frame.BarLeft:IsShown() ~= (style == styles.SlimBar)) then
        return "other bar"
    end
end

-- Whether the row's tooltip names the category
local function TooltipNames(row, name)
    row:ShowTooltip()
    local found = false
    for line = 2, Krowi_Tooltip:NumLines() do
        local text, above = _G["Krowi_TooltipTextLeft" .. line], _G["Krowi_TooltipTextLeft" .. line - 1]
        found = found or text:GetText() == name and above:GetText() == CATEGORY
    end
    Krowi_Tooltip:Hide()
    return found
end

-- nil, or what is wrong with the row of an achievement that came from a merged category
local function CheckRow(row, style, name)
    local styles, label = addon.Enum.CategoryHeaderStyle, row.MergedCategoryName
    local isOnRow = style == styles.OnAchievement
    if (label ~= nil and label:IsShown()) ~= isOnRow then
        return "name on the row shown or hidden wrongly"
    end
    if isOnRow then
        local touched = TouchedParts(row)
        -- and beside a tracking check, drawn on an achievement the player does not track
        local isTracked = row.Check:IsShown()
        row.Check:Show()
        addon.Gui.AchievementsFrameHeader.LayoutRowName(row)
        if label:GetAlpha() > 0 and tContains(TouchedParts(row), "Check") then
            tinsert(touched, "Check")
        end
        row.Check:SetShown(isTracked)
        addon.Gui.AchievementsFrameHeader.LayoutRowName(row)
        if label:GetText() ~= name then
            return "other name on the row"
        elseif label:GetAlpha() == 0 then
            return "name left out"
        elseif #touched > 0 then
            return "name over " .. table.concat(touched, ", ")
        elseif math.abs((label:GetTop() + label:GetBottom() - row.Header:GetTop() - row.Header:GetBottom()) / 2) > 6 then
            return "name not beside the title"
        end
    end
    if TooltipNames(row, name) ~= (style >= styles.SpaceOnly) then
        return "name in the tooltip wrongly shown or missing"
    end
end

local function ScrollToMerged()
    List().ScrollBox:ScrollToElementData(live.Achievement, ScrollBoxConstants.AlignCenter, nil, ScrollBoxConstants.NoScrollInterpolation)
end

-- Only the settings change, as the options change them: the open window has to follow by itself
local function LookStep(style, side)
    local number = addon.Enum.CategoryHeaderStyle[style]
    return {
        Act = function()
            addon.Tests.SetAtOnce(alignmentKey, addon.Enum.CategoryHeaderAlignment[side or "Left"])
            addon.Tests.SetAtOnce(styleKey, number)
            ScrollToMerged()
        end,
        Check = function()
            local headers, wrong = 0, nil
            for _, frame in ipairs(FramesInView()) do
                if frame.IsHeader then
                    headers = headers + 1
                    wrong = wrong or CheckHeader(frame, number, side or "Center")
                end
            end
            if (headers > 0) ~= (number <= addon.Enum.CategoryHeaderStyle.SpaceOnly) then
                return headers .. " headers"
            end
            local row = List().ScrollBox:FindFrame(live.Achievement)
            return wrong or not row and "no row" or CheckRow(row, number, live.Achievement.Category.Name) or "as asked"
        end
    }
end

windowSteps["look-large-bar"] = LookStep("LargeBar")
windowSteps["look-space-only"] = LookStep("SpaceOnly")
windowSteps["look-on-achievement"] = LookStep("OnAchievement")
windowSteps["look-tooltip-only"] = LookStep("TooltipOnly")
for name, style in next, {["thin-lines"] = "ThinLines", ["slim-bar"] = "SlimBar", ["small-text"] = "SmallText"} do
    for _, side in ipairs{"Left", "Center", "Right"} do
        windowSteps["look-" .. name .. "-" .. side:lower()] = LookStep(style, side)
    end
end

local function SelectCategory(category)
    KrowiAF_SelectCategory(category)
    List():ClearFullSelection()
    List():ForceUpdate()
end

windowSteps["look-row-names"] = {
    Act = function()
        addon.Settings.Set(styleKey, addon.Enum.CategoryHeaderStyle.OnAchievement)
    end,
    Check = function(observations)
        local names, cut, hidden, touching, categories = 0, 0, 0, 0, MergedInto("Expansions")
        for _, category in ipairs(categories) do
            SelectCategory(category)
            for _, row in ipairs(List().ScrollView:GetFrames()) do
                local label = row.MergedCategoryName
                if label and label:IsShown() then
                    names = names + 1
                    if label:GetAlpha() == 0 then
                        hidden = hidden + 1
                    else
                        cut = cut + (label:IsTruncated() and 1 or 0)
                        local touched = TouchedParts(row)
                        if #touched > 0 then
                            touching = touching + 1
                            if touching <= 5 then
                                tinsert(observations, ("look-row-names: %d lies over %s"):format(row.Achievement.Id, table.concat(touched, ", ")))
                            end
                        end
                    end
                end
            end
        end
        tinsert(observations, ("look-row-names: %d categories, %d names, %d cut off, %d left out for want of room, titles %s"):format(
            #categories, names, cut, hidden, addon.Settings.Get("achievements.centerHeader") and "centered" or "left"))
        addon.Settings.Set(styleKey, addon.Enum.CategoryHeaderStyle.SmallText) -- the steps after this one count on headers
        SelectCategory(live.Category)
        if hidden > names / 2 then
            return "most names left out"
        elseif names == 0 then
            return "no names"
        end
        return touching == 0 and "no name touches another part" or touching .. " names touch another part"
    end
}
-- What Blizzard's scroll code moves for one step of the wheel, on the list the step before drew
windowSteps["window-wheel"] = {
    Act = function() end,
    Check = function(observations)
        local step, row = List().ScrollView:GetPanExtent(), List().DummyFrame.CollapsedHeight
        tinsert(observations, ("window-wheel: a step of %.0f, a row of %.0f"):format(step, row))
        return step == row and "one row a step" or "another step"
    end
}

local function SelectedLabel()
    local selected = List().SelectionBehavior:GetSelectedElementData()
    local frame = List().ScrollBox:FindFrame(live.Achievement)
    return #selected == 1 and selected[1] == live.Achievement and addon.Tests.Selection.Tab().SelectedAchievement == live.Achievement,
        frame ~= nil and frame:IsVisible() and frame.Achievement == live.Achievement
end

windowSteps["window-select"] = {
    Act = function()
        KrowiAF_SelectAchievementFromID(live.Achievement.Id) -- "go to", as the search and the menus do
    end,
    Check = function(observations)
        local selected, inView = SelectedLabel()
        local headerSelected = false
        for _, element in ipairs(Shown()) do
            headerSelected = headerSelected or (element.HeaderText ~= nil and element.selected ~= nil and element.selected ~= false)
        end
        tinsert(observations, ("window-select: achievement %d below a header of %s"):format(live.Achievement.Id, live.Category.Name))
        return ("%s, %s, %s"):format(selected and "achievement selected" or "achievement not selected", inView and "in view" or "not in view",
            headerSelected and "header selected" or "no header selected")
    end
}

windowSteps["window-refresh"] = {
    Act = function()
        live.Before = Shown()
        List():ForceUpdate()
    end,
    Check = function()
        local selected, inView = SelectedLabel()
        local after = Shown()
        local same = #after == #live.Before
        for index, element in ipairs(after) do
            local before = live.Before[index]
            same = same and before ~= nil and (element == before or (element.HeaderText ~= nil and element.HeaderText == before.HeaderText))
        end
        return ("%s, %s, %s"):format(selected and "still selected" or "not selected", inView and "in view" or "not in view",
            same and "same rows" or "other rows")
    end
}

windowSteps["window-scroll"] = {
    Act = function()
        local scrollBox = List().ScrollBox
        KrowiAF_SelectCategory(PickLongest())
        List():ClearFullSelection()
        List():ForceUpdate()
        scrollBox:ScrollToBegin(ScrollBoxConstants.NoScrollInterpolation)
        scrollBox:OnMouseWheel(-1)
    end,
    Check = function(observations)
        local scrollBox = List().ScrollBox
        local range = scrollBox:GetDerivedScrollRange()
        local step = List().DummyFrame.CollapsedHeight * scrollBox.wheelPanScalar
        local moved = scrollBox:GetDerivedScrollOffset()
        scrollBox:ScrollToEnd(ScrollBoxConstants.NoScrollInterpolation)
        local elements, frames = Shown(), FramesInView()
        local noOverlap = true
        for index = 2, #frames do
            noOverlap = noOverlap and frames[index - 1]:GetBottom() >= frames[index]:GetTop() - 1
        end
        local last = frames[#frames]
        tinsert(observations, ("window-scroll: %s, %d rows and headers, moved %.0f of %.0f for a step of %.0f"):format(
            addon.Tests.Selection.Tab().SelectedCategory:GetPath(), #elements, moved, range, step))
        if range < step then
            return "the list is too short to scroll a step"
        end
        return ("%s, %s, %s"):format(math.abs(moved - step) <= 1 and "one step" or "another step",
            last and last:GetElementData() == elements[#elements] and "end reached" or "end not reached",
            noOverlap and "no overlap" or "overlap")
    end
}

local function SetBanner(text)
    if not banner then
        banner = CreateFrame("Frame", nil, UIParent)
        banner:SetFrameStrata("DIALOG")
        banner:SetSize(620, 26)
        banner:SetPoint("TOP", 0, -40)
        local background = banner:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        background:SetColorTexture(0, 0, 0, 0.85)
        banner.Text = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        banner.Text:SetPoint("CENTER")
    end
    banner.Text:SetText(text)
    banner:Show()
end

-- This addon's Lua errors in this session, also from before the run, as BugGrabber caught them
local function CheckErrors(observations, results)
    local function Add(status, text)
        tinsert(results, {Name = "lua-errors", Status = status, GameOnly = true, Line = "merged/lua-errors: " .. status .. " " .. text})
    end
    if not (BugGrabber and type(BugGrabber.GetDB) == "function" and type(BugGrabber.GetSessionId) == "function") then
        tinsert(observations, "no BugGrabber, so Lua errors are not checked")
        return
    end
    local session = BugGrabber:GetSessionId()
    local found = 0
    for _, err in ipairs(BugGrabber:GetDB()) do
        if err.session == session and ((type(err.message) == "string" and err.message:find(addonName, 1, true))
            or (type(err.stack) == "string" and err.stack:find(addonName, 1, true))) then
            found = found + 1
            Add("FAIL", ("Lua error x%d: %s"):format(err.counter or 1, tostring(err.message):sub(1, 300)))
        end
    end
    if found == 0 then
        Add("PASS", "no Lua error from this addon this session (BugGrabber)")
    end
end

-- The merge setting, the tab's selection and the window as they were, and every top-level category recounted
local function RestoreWindow()
    addon.Settings.GetObject("filters").MergeSmallCategories = live.Merge
    addon.Settings.Set(styleKey, live.Style)
    addon.Settings.Set(alignmentKey, live.Alignment)
    KrowiAF_CategoriesFrame:Update(true)
    if live.CategoryBefore then
        KrowiAF_SelectCategory(live.CategoryBefore)
    end
    List():ClearFullSelection()
    addon.Tests.Selection.Tab("Expansions").SelectedAchievement = live.AchievementBefore
    if not live.WasShown then
        AchievementFrame:Hide()
    elseif live.Tab then
        KrowiAF_ToggleAchievementFrame(live.Tab[1], live.Tab[2], nil, true)
    end
end

-- Sets the window up on a real category; nil, or why it could not
local function SetupWindow()
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    local tabs = addon.Gui.Tabs[addonName]
    local button = tabs and tabs.Expansions
    if not (KrowiAF_AchievementsFrame and button and button:IsShown()) then
        return "the Expansions tab is hidden (Options > Layout > Tabs)"
    end
    local filterSettings = addon.Settings.GetObject("filters")
    local tab
    local selectedButton = _G["AchievementFrameTab" .. tostring(PanelTemplates_GetSelectedTab(AchievementFrame))]
    for owner, ownerTabs in next, addon.Gui.Tabs do
        for tabName, tabButton in next, ownerTabs do
            if tabButton == selectedButton then
                tab = {owner, tabName}
            end
        end
    end
    live = {
        Tab = tab,
        Merge = filterSettings.MergeSmallCategories,
        Style = addon.Settings.Get(styleKey),
        Alignment = addon.Settings.Get(alignmentKey),
        CategoryBefore = addon.Tests.Selection.Tab("Expansions").SelectedCategory,
        AchievementBefore = addon.Tests.Selection.Tab("Expansions").SelectedAchievement,
        WasShown = AchievementFrame:IsShown()
    }
    filterSettings.MergeSmallCategories = true
    addon.Tests.SetAtOnce(styleKey, addon.Enum.CategoryHeaderStyle.SmallText)
    KrowiAF_ToggleAchievementFrame(addonName, "Expansions", nil, true)
    KrowiAF_CategoriesFrame:Update(true)
    live.Category, live.Achievement = PickCategory()
    if not live.Category then
        return "no category of the Expansions tab shows two headers with the filters in use"
    end
end

-- The window steps one after the other: act, wait, check, a screenshot with the step named in a banner
local function RunWindow(results, observations, done)
    local ok, problem = pcall(SetupWindow)
    local reason = not ok and "error " .. tostring(problem) or problem
    local index = 0
    local Next
    local function Finish()
        if banner then
            banner:Hide()
        end
        if live then
            local restored, err = pcall(RestoreWindow)
            if not restored then
                tinsert(results, {Name = "restore", Status = "FAIL", GameOnly = true, Line = "merged/restore: FAIL " .. tostring(err)})
            end
            live = nil
        end
        CheckErrors(observations, results)
        done(results, observations)
    end
    Next = function()
        index = index + 1
        local scenario = merged.Scenarios[index]
        if not scenario then
            Finish()
            return
        end
        local step = windowSteps[scenario.Name]
        if not step then
            Next()
            return
        end
        if reason then
            tinsert(results, MakeResult(scenario, ok, ok and nil or problem, reason))
            Next()
            return
        end
        SetBanner("merged/" .. scenario.Name)
        local acted, err = pcall(step.Act)
        C_Timer.After(settle, function()
            local result
            if acted then
                result = MakeResult(scenario, pcall(step.Check, observations))
            else
                result = MakeResult(scenario, false, err)
            end
            tinsert(results, result)
            result.Screenshot = {Time = date("%Y-%m-%d %H:%M:%S")}
            Screenshot()
            C_Timer.After(1, Next)
        end)
    end
    Next()
end

addon.Tests.Ready.merged = function()
    if not addon.LoadState.IsCacheBuilt() then
        return false, "the data load has not finished"
    end
    return true
end

addon.Tests.Async.merged = true
addon.Tests.Suites.merged = function(done)
    local observations = {}
    if not KrowiAF_AchievementsFrame then
        AchievementFrame_LoadUI()
    end
    local results = merged.Run({InGame = true}, observations)
    C_Timer.After(0, function()
        RunWindow(results, observations, done)
    end)
end