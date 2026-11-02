# Intent: Bleeding Bloodhoof shows as no longer obtainable although players still earn it
Author: t1redmonkey (player), on Discord 2026-10-31, with a screenshot; captured by Claude. Source: Discord report. Status: accepted

## Problem
On Retail, Bleeding Bloodhoof (611, Alliance: "Kill Baine Bloodhoof") has a red tooltip line: "This achievement was temporarily obtainable from the start of Wrath of the Lich King (pre-patch) (3.0.2) up until the start of Shadowlands (pre-patch) (9.0.1)." The reporter earned it on 2026-10-31, so it can be earned today. The addon counts it as Past obtainable, so a player who hides Past achievements never sees it, and one who sees it is told not to bother.

Krowi's note on Discord: the window was added because Baine was not in Thunder Bluff during Shadowlands. Hyphie asked whether Legacy achievements need an obtainable label of their own, since Blizzard keeps awarding some of them.

## Proposed outcome
Bleeding Bloodhoof shows as obtainable on Retail, as it is in the game.

## Affected users and systems
- Retail, Alliance characters; the Horde counterpart Overthrow the Council (616) has no window and is not affected.
- Mists Classic loads the same line (it is in `DataAddons/Shared/03_WrathOfTheLichKing/AchievementData.lua`); there the 9.0.1 end has not happened, so it shows as obtainable today and must stay so.
- The Past, Current and Future obtainability filters, the Time Limited summary category, the achievement tooltip.
- No saved variables, strings or code.

## Constraints
- Mists Classic keeps showing it as obtainable.
- Every `Obtainable()` anchor names what really happened: the copilot-instructions forbid rounding to a nearby patch.

## Open questions
- Keep the Shadowlands gap in the tooltip, or drop the window altogether. Decided 2026-11-02: keep it and add the return (spec.md, Decision).
- Hyphie's Legacy label: part of this fix or not. Decided 2026-11-02: not now.