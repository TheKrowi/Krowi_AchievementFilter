local _, addon = ...

-- Spike only (spike/2026-12-09-locale-toc): the last locale file the .toc loads. Saves one record per load into
-- KrowiAF_LocaleSpike once the loading screen is gone, then tells the kit's marker it is done.
local spike = addon.LocaleSpike
spike.Ms = debugprofilestop() - spike.Start
spike.MemoryKb = collectgarbage("count") - spike.MemoryStart

local function Sample(key)
    local value = rawget(addon.L, key)
    return value == nil and "<missing>" or tostring(value)
end

local function CountTexts()
    local n = 0
    for _ in next, addon.L do
        n = n + 1
    end
    return n
end

local kind
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("LOADING_SCREEN_DISABLED")
frame:SetScript("OnEvent", function(self, event, isInitialLogin, isReloadingUi)
    if event == "PLAYER_ENTERING_WORLD" then
        kind = isInitialLogin and "login" or (isReloadingUi and "reload" or "other")
        return
    end
    self:UnregisterAllEvents()
    local probes = {}
    for name in next, spike.Probes do
        probes[#probes + 1] = name
    end
    sort(probes)
    local all = {} -- every text, before the Missing sample below adds one
    for key, value in next, addon.L do
        all[key] = value
    end
    KrowiAF_LocaleSpike = KrowiAF_LocaleSpike or {}
    tinsert(KrowiAF_LocaleSpike, {
        Variant = spike.Variant,
        Kind = kind,
        Time = date("%Y-%m-%d %H:%M:%S"),
        Build = (select(4, GetBuildInfo())),
        Project = WOW_PROJECT_ID,
        Locale = GetLocale(),
        Ms = floor(spike.Ms * 100 + 0.5) / 100,
        MemoryKb = floor(spike.MemoryKb + 0.5),
        Files = table.concat(spike.Files, ","),
        Probes = table.concat(probes, ","),
        Texts = CountTexts(),
        NotEarnedBy = Sample("Not earned by:"),
        Achievements = Sample("Achievements"),
        Completed = Sample("Completed"),
        Instance230 = Sample("EJ_GetInstanceInfo230"),
        BetterWardrobe = Sample("Better Wardrobe"),
        SavedDataConversionFailed = Sample("Saved Data Conversion Failed"),
        Missing = tostring(addon.L["No such text in any locale file"]),
        AllTexts = all,
    })
    C_Timer.After(1, function()
        if KrowiGameInput and KrowiGameInput.Done then
            KrowiGameInput.Done()
        end
    end)
end)