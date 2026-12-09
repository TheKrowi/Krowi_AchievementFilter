local _, addon = ...
local L = addon.L
print(L["Known"], addon.L['Known Single'], L["Shared Key"], L["Plugin Key"], L["Say \"hi\""])
-- print(L["Commented Out"])
--[[ print(L["Block Commented"]) ]]
print(other.L["Someone Else's"])