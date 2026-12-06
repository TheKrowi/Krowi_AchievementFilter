local _, addon = ...
local shared = addon.Data.EventData.Shared
local type = KrowiAF.Enum.EventType
local source = KrowiAF.Enum.EventSource

-- The Curse Surges of The Coiled Isle: one area POI per variant, their times and names from Blizzard's event scheduler
-- (Features/EventReminders/Data/EventScheduler.lua; docs/work/2026-10-21-event-scheduler). Each variant comes every 2.5 hours and lasts 30
-- minutes, so a new surge starts every half hour. Each variant has its own place on The Coiled Isle (map 2512), where
-- the event timeline's Shift click puts a map pin (Krowi, 2026-12-06; docs/work/2026-12-06-timeline-map-pins). Its boss
-- shows as a vignette anywhere on the island while it lives and goes at its defeat, which is how the timeline sees a surge
-- end before its scheduled half hour (docs/work/2026-12-06-curse-surge-early-end); the ids from the game's Vignette table.
local function CurseSurge(areaPoiId, x, y, bossVignettes)
    return {
        areaPoiId, type.World,
        2571,
        5764921, -- Turn the Surge
        addon.L["Curse Surges"],
        addon.L["Curse Surges"],
        1,
        11,
        false,
        false, -- no map: false, not nil, keeps the row without holes for the loader's tinsert and the task runner's unpack
        source.Scheduler,
        {MapId = 2512, X = x, Y = y, BossVignettes = bossVignettes},
    }
end

KrowiAF.EventData.Midnight = {
    { -- Winds of Mysterious Fortune
        {1636, 1670, 1671, 1672, 1683}, type.Calendar,
        2570,
        6439633,
        addon.L["Winds of Mysterious Fortune"],
        addon.L["Holidays"],
        1
    },
    CurseSurge(8936, 26.7, 64.8, {7414, 7686}), -- Curse Surge: The Looming Mutagenitor; Looming Mutagenitor
    CurseSurge(8937, 67.6, 77.8, {7415}), -- Curse Surge: Siege at the Whispering Marsh; Venom Lancer Ori'kassi
    CurseSurge(8938, 45.2, 28.6, {7763}), -- Curse Surge: The Broodmother's Nest; Vassti, the Exalted Broodmother
    CurseSurge(8939, 71.2, 31.3, {7413}), -- Curse Surge: Mlurkkr Massacre; Ss'akrithos
    CurseSurge(8940, 46.9, 62.2, {7412, 7453}), -- Curse Surge: The Malformed Leviathan; Malformed Leviathan
}