local _, addon = ...

-- Spike only (spike/2026-12-09-locale-toc): the first locale file the .toc loads. Times the locale files and records
-- which of them ran; SpikeEnd.lua saves one record per load into KrowiAF_LocaleSpike.
addon.LocaleSpike = {
    Variant = "A-main",
    Start = debugprofilestop(),
    MemoryStart = collectgarbage("count"),
    Files = {},
    Probes = {},
}