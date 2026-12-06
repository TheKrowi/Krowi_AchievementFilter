# Brief: map pins for Curse Surges from the Event Timeline
Asked by Krowi (maintainer), 2026-12-06. Source: idea.
Status: done (2026-12-06; signed by Krowi, 2026-12-06: "signed")

## What you want and why
Curse Surges move around The Coiled Isle: each of the five comes back every 2.5 hours at its own place, and the timeline shows when, but not where. From the timeline a player should put a map pin on a surge, as the achievement guides do: on one surge's bar for that surge, on the lane's name for the next one to start.

## Done when
1. On Retail, Shift + Left click on a surge's bar pins that surge; on the lane's name, the next surge to start. The tooltip names it. The pin lands on the surge's place on its map and the game navigates to it. Evidence: Krowi's look in game.
2. The pin follows the guides' waypoint option (Map pin, TomTom or both, where Both places each that can): the same limits (no map pin in combat, TomTom only when loaded), and the tooltip's line says what the click does or why it cannot. Evidence: the `timeline` suite headless, a scenario per case.
3. A surge already going on is navigated to through its own map marker, as Blizzard's event list does; one still to come gets a map pin at its place. Evidence: the `timeline` suite headless.
4. Lanes without a known place offer no pin. Evidence: the `timeline` suite headless.
5. `Check-Repo.ps1` 0 errors; the texts exist in all 11 languages; `krowi:taint-reviewer` finds no new taint.

## Decisions
- **How the player asks for the pin**: a left click opens the surge's achievements and a right click the tracking menu today. The options were (a) a "Map pin" line in the right-click menu (the session's recommendation), (b) Shift + Left click, at once, named in the tooltip, (c) a left click instead of opening the achievements. Krowi, 2026-12-06: "Shift + Left click sets the pin at once. the tooltip would name it". In edit mode Shift + Left click does what a left click does there.
- **The tooltip's line** (decided by the session): "Shift + Left click: " and the guides' own action text ("Map pin: Curse Surge: The Broodmother's Nest", "(not in combat)" while in combat); one new phrase for the lead, in all 11 languages.
- **Where the places come from**: the five places as map coordinates in the event data, as the guides keep theirs, from Krowi (2026-12-06), on map 2512: The Looming Mutagenitor 26.7 64.8, Mlurkkr Massacre 71.2 31.3, The Malformed Leviathan 46.9 62.2, The Broodmother's Nest 45.2 28.6, Siege at the Whispering Marsh 67.6 77.8. Blizzard cannot point at a surge before it starts: its own event list allows a focus only once the surge is on (`EventScheduler.lua`).
- **The pin's name** (decided by the session): the surge's name as the timeline shows it, which comes from the game in the player's language; not the boss names of Krowi's `/way` lines, which would be English in every language.
- **Which provider** (decided by the session): the guides' own waypoint option, so a player sets it once for both; its action texts too.
- **"The next one" on the lane's name**: first decided by the session as the next surge to start, since the one going on has its own bar. At the look the row's second line named the surge going on while the click pinned the next; Krowi, 2026-12-06: "name pin what its line shows": the one going on, else the next to start.

## Rollout
1. The places in `DataAddons/Retail/12_Midnight/EventData.lua`; the Shift click and its tooltip line through the guides' `Waypoint` (`Gui/Guide/Waypoint.lua`).
2. The `timeline` suite headless with the new scenarios; `Check-Repo.ps1`; `krowi:taint-reviewer`.
3. Deploy to Retail; Krowi's look: a pin from a bar and from the lane's name.
4. PR, merge. The full in-game suites run at the release gate.

## Undo
Revert the PR. A pin already placed stays until the player clears it, as any map pin.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint: `C_Map.SetUserWaypoint` and super-tracking run Blizzard's map handlers in KAF's taint; the guides' `Waypoint` already guards them (nothing in combat, only from the player's click). This reuses it.
- Data: five coordinates; a wrong one puts the pin in the wrong spot, which the in-game check catches.

### Rules nothing enforces
- The full in-game suites run at the release gate, not for this change.

## Needs you
- The signature.
- The look in game on Retail.
The signature covers: the branch `feature/2026-12-06-timeline-map-pins`, the files above, headless suites and lint, a deploy to Retail, the push, the PR and its merge.

## Out of scope
- Pins for other events (Community Feast, Siege on Dragonbane Keep, Time Rifts, ...): their places would need data of their own; a separate change once this one is liked.
- Mists: it has no world events.