---
paths:
  - "Data/Event*.lua"
  - "Data/TemporaryObtainable.lua"
  - "DataAddons/**/Event*.lua"
  - "Features/EventReminders/**"
  - "Gui/Waypoint.lua"
  - "Features/AchievementGuides/**"
  - "Features/WorldMapButton/**"
  - "Tests/Event*.lua"
  - "Tests/Schedul*.lua"
---
# Event reminders: where an event's times come from

Krowi's policy (2026-10-21):
- **The current expansion's events** come from Blizzard's event scheduler, `C_EventScheduler` (rows with `KrowiAF.Enum.EventSource.Scheduler`, `Features/EventReminders/Data/EventScheduler.lua`), because Blizzard updates their times without an addon change.
- **Older expansions' events** run on KAF's fixed schedules: `KrowiAF.EventSchedules` in `DataAddons/Retail/<expansion>/EventSchedules.lua`, read by `Features/EventReminders/Data/EventSchedules.lua`, for rows with `EventSource.FixedSchedule`. A reminder on a fixed schedule makes no POI or widget read.
- **Families whose zone, show or storm order is not known yet** keep their POI and widget reads and are only watched.
- **When an expansion ends,** its scheduler events move to fixed schedules, from the times recorded while the scheduler still listed them (`/kaftest scheduler`).
- **The watcher** (`Features/EventReminders/Data/EventObserver.lua`) learns each region's starts and rotations from the POIs it sees, every 300 s, for every player. Debug mode prints its findings: new starts, disagreements with the shipped schedules, and the order of the watched families, which is how a family's rotation gets confirmed before it is made fixed.
- The work items: `docs/work/2026-10-21-event-scheduler` and `docs/work/2026-10-21-fixed-event-schedules`.

**Forget what was seen** (also for the map and guide code that reads the player's surroundings, which loads this file). State learned from what the game shows around the player (vignettes, POIs, widgets, the player's map) is forgotten when the player leaves that map, at `PLAYER_ENTERING_WORLD` and when the window that watches it hides; kept across those, it reads a world that is gone. A boss seen alive, a first miss waiting for its second check, a count of what is listed: each is reset at all three. The `timeline` suite's `fast-end` scenario proves it (its steps `left the island` and `after a loading screen`). Both builders of the surge end missed it and only review caught it (`docs/work/2026-12-07-surge-end-delay`, `docs/work/2026-12-12-cold-start-gaps`).

The event reminder files (`Features/EventReminders/`, `Data/Event*.lua`) and `Data/TemporaryObtainable.lua` judge times by the realm's clock, `GetServerTime()`, which the sources use, never `time()` (the `event-clock` rule). Adding an event: `docs/how-to/add-event.md`.