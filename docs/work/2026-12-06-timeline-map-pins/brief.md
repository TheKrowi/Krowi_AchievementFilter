# Brief: map pins for Curse Surges from the Event Timeline
Asked by Krowi (maintainer), 2026-12-06. Source: idea.
Status: draft

## What you want and why
Curse Surges move around The Coiled Isle: each of the five comes back every 2.5 hours at its own place, and the timeline shows when, but not where. From the timeline a player should put a map pin on a surge, as the achievement guides do: on one surge's bar for that surge, on the lane's name for the next one to start.

## Done when
1. On Retail, a surge's bar offers a map pin for that surge; the lane's name offers one for the next surge to start. The pin lands on the surge's place on its map and the game navigates to it. Evidence: Krowi's look in game.
2. The pin follows the guides' waypoint option (Map pin, TomTom or both): the same actions, texts and limits (no map pin in combat, TomTom only when loaded). Evidence: the `timeline` suite headless, a scenario per case.
3. A surge already going on is navigated to through its own map marker, as Blizzard's event list does; one still to come gets a map pin at its place. Evidence: the `timeline` suite headless.
4. Lanes without a known place offer no pin. Evidence: the `timeline` suite headless.
5. `Check-Repo.ps1` 0 errors; the texts exist in all 11 languages; `krowi:taint-reviewer` finds no new taint.

## Decisions
- **How the player asks for the pin** (Krowi's call, open): a left click opens the surge's achievements and a right click the tracking menu today.
  - (a) Recommended: a "Map pin" line in the right-click menu, on a bar for that surge, on the lane's name for the next one. Every click keeps what it does; the menu already holds the lane's actions, and the guides offer their pins as menu lines too.
  - (b) Shift + Left click sets the pin at once. Faster, but a hidden gesture; the tooltip would name it.
  - (c) A left click sets the pin instead of opening the achievements. Closest to "click one", but the Curse Surges category is then only a menu line away, and every other lane's left click differs.
- **Where the places come from** (decided by the session): the five places as map coordinates in the event data, as the guides keep theirs, read from the game database (each surge's area POI) and checked against the game while one is going on. Blizzard cannot point at a surge before it starts: its own event list allows a focus only once the surge is on (`EventScheduler.lua`).
- **Which provider** (decided by the session): the guides' own waypoint option, so a player sets it once for both; its texts too, so no new translation for the pin lines.
- **"The next one" on the lane's name** (decided by the session): the next surge to start, since the one going on has its own bar.

## Rollout
1. The places in `DataAddons/Retail/12_Midnight/EventData.lua`; the menu lines through the guides' `Waypoint` (`Gui/Guide/Waypoint.lua`).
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
- The first decision, then the signature.
- The look in game on Retail.
The signature covers: the branch `feature/2026-12-06-timeline-map-pins`, the files above, game database lookups, headless suites and lint, a deploy to Retail, the push, the PR and its merge.

## Out of scope
- Pins for other events (Community Feast, Siege on Dragonbane Keep, Time Rifts, ...): their places would need data of their own; a separate change once this one is liked.
- Mists: it has no world events.