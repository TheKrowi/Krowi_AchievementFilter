local _, addon = ...

-- Each line below gives exactly one finding, named in its comment (Test-BlizzardApi.ps1 lists them)
SetCVar("miniWorldMap", 1)                                    -- set-cvar 'miniWorldMap'
C_CVar.SetCVar("petJournalTab", 2)                            -- set-cvar 'petJournalTab'
C_KafProbe.Thing = function() end                             -- c-namespace-write 'C_KafProbe.Thing'
AchievementFrame.KafField = true                              -- blizzard-frames field 'AchievementFrame.KafField'
AchievementFrame.Header.KafField = true                       -- blizzard-frames field 'AchievementFrame.Header.KafField'
GameTooltip:HookScript("OnShow", function() end)              -- blizzard-frames hookscript 'GameTooltip:OnShow'
AchievementMicroButton:SetScript("OnClick", nil)              -- blizzard-frames setscript 'AchievementMicroButton:OnClick'
hooksecurefunc(AlertFrame, "UpdateAnchors", function() end)   -- blizzard-frames hook 'AlertFrame:UpdateAnchors'
hooksecurefunc("SetItemRef", function() end)                  -- blizzard-frames hook 'SetItemRef'
local value = C_Map.GetMissingThing(1)                        -- c-api 'C_Map.GetMissingThing'
local other = C_PtrOnly.Going()                               -- c-api warning 'C_PtrOnly.Going'
local unknown = C_KafUnknown.Anything()                       -- c-api 'C_KafUnknown.Anything' (namespace the list lacks)

function addon.Probe()
    hooksecurefunc(
        WorldMapFrame,
        "OnMapChanged",
        function() end
    )                                                         -- blizzard-frames hook 'WorldMapFrame:OnMapChanged', on its first line
    local frame = CalendarFrame
    frame.KafField = 1                                        -- blizzard-frames field 'CalendarFrame.KafField', through a local
end

AchievementFrame_KafProbe = function() end                    -- the addon replaces a Blizzard function (Check-Repo.globals)
hooksecurefunc("AchievementFrame_KafProbe", function() end)   -- blizzard-frames hook 'AchievementFrame_KafProbe': still Blizzard's
AchievementFrame.KafChoice = addon.A and addon.B              -- blizzard-frames field 'AchievementFrame.KafChoice': the value's branch joins again
local tooltip = GameTooltip
if addon.A then print(1) end
tooltip.KafAfterBranch = 1                                    -- blizzard-frames field 'GameTooltip.KafAfterBranch': no path changed the local