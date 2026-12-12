local _, addon = ...
local L = addon.L

-- Obtainability Report's section of the options window: only its switch, which the registry puts on top (Features.lua);
-- in the Achievement window group, after the Right-click menu, before Pop Out (Options/Window/Map.lua)
addon.Features.AddOptions("ObtainabilityReport", {
    Section = {Id = "obtainability", Name = L["Obtainability Report"], Card = L["Card Obtainability Report"], NavGroup = "window", Order = 95}
})