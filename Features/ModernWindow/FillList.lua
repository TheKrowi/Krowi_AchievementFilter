local _, addon = ...
local modernWindow = addon.ModernWindow

-- The game needs up to 2 ms to find one achievement or statistic by its place in a category, so a long list read in one go
-- stands the game still (Blizzard's own Statistics tab: up to 3 seconds). Here a list fills over the frames, what stands
-- first first, and what was found is kept in the part it belongs to.
local sliceTime = 4 -- ms a frame

-- The rows from where the last call left off, and whether these were the last. At least one is read each time
local function ReadOn(state)
    local rows, start, hasRead = {}, debugprofilestop(), false
    while state.Parts[state.At] do
        local part = state.Parts[state.At]
        local index = state.Index or part.First
        if part.Name then
            tinsert(rows, {Name = part.Name})
            state.At = state.At + 1
        elseif index > part.Last then
            state.At, state.Index = state.At + 1, nil
        else
            local id = part.Ids[index]
            if id == nil then
                if hasRead and debugprofilestop() - start >= sliceTime then
                    return rows, false
                end
                hasRead = true
                id = part.Read(index)
                part.Ids[index] = id
            end
            if id then
                tinsert(rows, {Id = id})
            end
            state.Index = index + 1
        end
    end
    return rows, true
end

-- Shows the parts in the list, one after the other: {Name} for a header, or {First, Last, Ids, Read(index)}, where Read asks the
-- game for the id at a place (false for one to leave out, nil for one the game hides now) and Ids keeps the answers. A list drawn anew (isPlaceKept) changes only
-- once it is whole, so that it neither empties nor jumps in between.
function modernWindow.FillList(list, parts, isPlaceKept)
    local state = {Parts = parts, At = 1}
    local rows, isWhole = ReadOn(state)
    if isWhole or not isPlaceKept then
        list.ScrollBox:SetDataProvider(CreateDataProvider(rows), isPlaceKept)
    end
    list:SetScript("OnUpdate", not isWhole and function(self)
        local more, isWholeNow = ReadOn(state)
        if isPlaceKept then
            tAppendAll(rows, more)
            if isWholeNow then
                self.ScrollBox:SetDataProvider(CreateDataProvider(rows), true)
            end
        else
            self.ScrollBox:GetDataProvider():InsertTable(more)
        end
        if isWholeNow then
            self:SetScript("OnUpdate", nil)
        end
    end or nil)
end