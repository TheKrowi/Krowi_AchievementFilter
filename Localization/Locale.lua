local _, addon = ...

-- KAF's texts, without AceLocale: the .toc loads enUS.lua and the player's own language's file only, English first, so
-- a text that language lacks keeps its English one. A key no file has reads as itself.
local texts = setmetatable({}, { __index = function(_, key) return key end })
addon.L = texts

-- Every language file writes through this one table; true is CurseForge's "the same as the key"
local writer = setmetatable({}, { __newindex = function(_, key, value)
    rawset(texts, key, value == true and key or value)
end })

function addon.NewLocaleWriter()
    return writer
end