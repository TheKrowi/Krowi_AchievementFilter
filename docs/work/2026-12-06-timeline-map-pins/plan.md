# Plan: map pins for Curse Surges from the Event Timeline
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Api/EventDataApi.lua`, `Objects/Event.lua`: an event row's optional 12th field, its place `{MapId, X, Y}` (percent), kept as `event.Place`.
- `DataAddons/Retail/12_Midnight/EventData.lua`: the five Curse Surges' places on map 2512 (Krowi's coordinates).
- `Features/EventReminders/Timeline/Timeline.lua`: Shift + Left click on a bar or a lane's name places the pin through the guides' `Waypoint` (`Gui/Guide/Waypoint.lua`); the tooltip's line.
- `Localization/*.lua`: one phrase, "Timeline Shift Click Pin", in all 11 languages.
- `Tests/Timeline.lua`: scenarios for the point a bar and a lane's name give, and the click's actions.
- `_Packaging/Changelog.md`: the timeline's line.

## Order of work
1. The data field and the places.
2. The click, the point and the tooltip line.
3. The phrase in every language.
4. Headless `timeline`, `events`, `schedules`, `features`, `memory`; `load-data.lua Both`; `Check-Repo.ps1`; `krowi:taint-reviewer`.
5. Deploy to Retail; Krowi's look.
6. PR, merge.

## Risks
- A row's new field breaking the loader or a plugin's rows: it is the last positional field and optional; `load-data.lua Both` and the `events` suite.
- Map pins in combat or from addon code without a click: only the guides' `Waypoint` places them, which refuses in combat; only from the click.
- A surge going on vs. one to come: the point carries the area POI only for one going on, so a coming one gets a map pin.

## Proof
- Done when 1: Krowi's look in game.
- Done when 2, 3, 4: the new `timeline` scenarios headless on Retail (and Classic: no lane, no pin).
- Done when 5: `Check-Repo.ps1` 0 errors (`feature-texts` included); the taint review.

## Follow-ups
None: the full in-game suites run at the release gate.

## Results