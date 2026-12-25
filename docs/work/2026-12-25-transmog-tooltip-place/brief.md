# Brief: Transmog lines in their place when the items come late
Asked by Krowi. Source: found in the game test of docs/work/2026-12-25-transmog-feature; proposal S-032 in docs/rebuild-suggestions.md.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The tooltip of an achievement that asks for a transmog set lists the sets' pieces under Objectives progress. The first time in a session the game still has to load the items. The tooltip then says "Collecting data", and once the items are there it keeps that line, drops its own last line and adds the pieces at the very bottom, in a long tooltip off the screen. Only a second hover is right. Wanted: the pieces in the place of "Collecting data", every other line as it is.

## Done when
1. Items that come late: "Collecting data" stays until the last one is there, then the pieces stand under Objectives progress, "Collecting data" is gone, and the sections below stay complete. Evidence: `isolation` `transmog-late-items`, `transmog-late-items-in-turn`; in game, the first hover after a client start.
2. The small achievement buttons inside another achievement show the pieces too instead of keeping "Collecting data". Evidence: `isolation` `transmog-late-items-id-button`; in game, a first hover on such a button.
3. A tooltip that has moved on (hidden, another frame's, or no longer with "Collecting data" on its line) is left alone, and the wait stops at the next item the game loads. Evidence: `isolation` `transmog-late-items-moved-on`.
4. Items that are there at once: the tooltip reads as before. Evidence: the `tooltip` suite with unchanged `Recorded` values.

## Root cause
`Features/TransmogSets/Tooltip.lua` at b0b921b0. `CopyPrevTooltipLines` copied every line but the last, taking the last for "Collecting data"; by the time the items came, the later sections stood below it. `AchievementHasChanged` compared the achievement through the owner's `Achievement` field, which the small buttons (`Gui/WindowFrames/AchievementsObjectives/AchievementsObjectivesMixin.lua`) do not have, so the lookup always counted as outdated there.

## Decisions
- **How the lines get into place.** Decided by the session: the whole tooltip is built again through `AchievementTooltip:ShowTooltip`, now with the items there. Copying the lines around a remembered index would keep a second way to draw a tooltip, which loses line formats. The place on the screen is the first draw's. A line another addon adds itself after the draw is not kept; every section of this addon is.
- **When the lines still belong to the tooltip.** Decided by the session: the tooltip is shown, has the same owner, and still has "Collecting data" on the line it was written on. That needs no field on the owner. A new hover, on the same button too, starts a lookup of its own that takes the old one's place.
- **An item that never loads,** and an error after the wait began, leave "Collecting data" until the tooltip closes, as before. A set without pieces lists nothing.

Brief check: 2026-12-25, Sonnet, 19 cases, 3 conflicts, 6 gaps: all settled in the text above; run after the build, whose behaviour already was what is written here

## Rollout
Merge; ships with 108.2. The release stays Krowi's.

## Undo
Revert the pull request.

## Areas of concern
Data leaving the machine, money, live devices, anything irreversible: none. Taint: the addon's own tooltip and buttons only; the taint review runs. Saved data: none.

### Rules nothing enforces
None.

## Needs you
None.

## Out of scope
How long the game takes to load the items: the lookup asks for them one after the other, as before.