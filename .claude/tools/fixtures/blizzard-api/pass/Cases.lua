local _, addon = ...

-- None of these gives a finding (Test-BlizzardApi.ps1)
SlashCmdList.KAFPROBE = function() end                        -- Blizzard's table for addons to register into
StaticPopupDialogs["KrowiAF_Probe"] = {}                      -- same
KrowiAF_ProbeFrame.Field = 1                                  -- the addon's own frame
KrowiAF_ProbeFrame:SetScript("OnShow", nil)
KrowiAF_ProbeGlobal = {}                                      -- the addon's prefix
KrowiAF_ProbeGlobal.Field = 1
hooksecurefunc(KrowiAF_ProbeGlobal, "Method", function() end)
hooksecurefunc(addon, "Foo", function() end)                  -- a local table
hooksecurefunc(Krowi_ProgressBarMixin, "SetValue", function() end) -- a Krowi library's
hooksecurefunc("KrowiAF_ProbeFunction", function() end)
OtherAddonGlobal.Field = 1                                    -- listed as foreign in allow.txt
local info = C_Map.GetMapInfo(1)                              -- in c-api.txt
local text = string.format("%d", 1)
local owner = GameTooltip:GetOwner()                          -- a method call that is no hook
AchievementFrame.ResetPosition = function() end               -- allowlisted in allow.txt
GameTooltip:HookScript("OnHide", function() end)              -- allowlisted in allow.txt

function addon.Probe(condition)
    local frame = CreateFrame("Frame")
    frame.Field = 1                                           -- the addon's own frame
    frame:SetScript("OnShow", nil)
    local target = AchievementFrame
    if condition then
        target = addon.Frame
    end
    target.Field = 1                                          -- after a branch the tracker forgets what a register held
    local t = { AchievementFrame = 1 }
    t.AchievementFrame = 2                                    -- a key named like a frame is no frame
end

function addon.ProbeClosure()
    local frame = AchievementFrame                            -- register 0
    local other = addon.Frame
    local function Helper() end                               -- a closure without upvalues: nothing to skip after it
    frame = other                                             -- MOVE 0 1, a real write
    frame.Field = Helper                                      -- the addon's frame now
end