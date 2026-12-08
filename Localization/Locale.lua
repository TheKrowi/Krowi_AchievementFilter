local _, addon = ...

-- KAF's texts without AceLocale: the .toc loads enUS and the player's language only, enUS first, so a text that
-- language lacks keeps its English one. A key no file has reads as itself.
local texts = setmetatable({}, {__index = function(_, key) return key end})
addon.L = texts

-- Each locale file writes through this; true is CurseForge's "the same as the key"
local writer = setmetatable({}, {__newindex = function(_, key, value)
    rawset(texts, key, value == true and key or value)
end})

function addon.NewLocaleWriter(name)
    local spike = addon.LocaleSpike -- spike only: records which files ran
    if spike then
        spike.Files[#spike.Files + 1] = name
    end
    return writer
end