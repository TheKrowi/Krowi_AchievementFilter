# Brief: KAF's Achievements tab on every options profile
Asked by Krowi (maintainer), 2026-12-09, from [rebuild suggestion S-002](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/rebuild-suggestions.md#s-002-the-first-run-tab-swap-and-y-key-for-every-profile) ("S-002 now, S-001 later"). Source: idea.
Status: done (2026-12-11; signed by Krowi, 2026-12-11: "Signed")

## What you want and why

On a new install KAF swaps its own Achievements tab with Blizzard's: KAF's becomes the first tab and the micro button opens it. That swap is written into the options profile that is active at that moment only, and a flag for the whole account marks it done (`Gui/Gui.lua:357-394`). Every profile made later, and every profile reset with Reset Profile, falls back to the declared defaults, which are Blizzard's order (`Settings/Declarations.lua:104`, `Api/TabDataApi.lua:48-50`):
- the micro button opens Blizzard's Achievements tab;
- Blizzard's Achievements tab is the first tab at the bottom of the window, and KAF's sits after Blizzard's Guild and Statistics tabs;
- the options' Defaults for "Micro Button" picks Blizzard's tab.

Players who keep the one "Default" profile, shared by every character, never see it. A player who makes a second profile or resets one does.

The outcome: every profile made or reset from now on starts from what a new install gets: KAF's Achievements tab first and opened by the micro button. Existing profiles stay as they are (D1). The Y key needs nothing: it is moved once in the account's key bindings, not in a profile (#197), so it is already the same on every profile.

## Done when

1. **A new and a reset profile get KAF's tab.** On a profile made after the first-run setup, and on a profile after Reset Profile, the micro button opens KAF's Achievements tab, KAF's Achievements tab is first in the tab order and Blizzard's sits where KAF's sat. Evidence: a whole-addon scenario in the headless `settings` suite (`.claude/tools/headless/run-tests.lua`), written first with `Recorded` the behaviour today; in game, a step of the `options` suite (`Tests/Options.lua`) that makes a temporary profile, reads the micro button's tab and the first tab, resets it and reads again, then switches back and deletes it, on Retail and Mists.
2. **A new install looks as it does today.** First tab, micro button and Y key on a new install are unchanged. Evidence: the `first-install-boot` scenario (its saved file then holds no tab entries, since they equal the defaults) and the options suite's Y scenarios, unchanged. `defaults-unchanged` (every default equals the old code's) then lists the micro button's default as the one intended difference.
3. **Existing profiles stay as they are** (D1 B). A migration writes today's defaults into every options profile that holds no value of its own for them: the micro button, and the order of Blizzard's and KAF's Achievements tabs, found by name in the saved tab list. Evidence: a scenario on a saved file from before the change with three profiles: one that got the first-run swap keeps KAF's tab, one that never touched the tabs keeps Blizzard's, one where the player set another tab keeps it; a new install has nothing to migrate.
4. **The options' Defaults agree.** "Micro Button" and the tab order show KAF's Achievements tab as the default value. Evidence: the scenario of 1 reads the defaults the options window shows.
5. **Every client.** The tabs are found by name, never by a position written in the code, so Retail and Mists (whose tab lists differ) both work. Evidence: the in-game runs of 1 on Retail and Mists, 0 KAF errors in `Read-GameErrors.ps1`.
6. **The suggestions page.** `docs/rebuild-suggestions.md`: S-002 Done with a **Now in the legacy addon** line; S-001's note says it waits for the rebuild (Krowi, 2026-12-09).
7. **The changelog** has a line under 107.2's Fixed.

## Decisions

### D1. Existing profiles that never got the first-run swap

The store saves only what differs from a default. A profile made before this change, on which nobody touched the micro button or the tab order, holds nothing for them, so it follows whatever the defaults are. The same holds for a player who picked Blizzard's tab by hand there: that choice equals today's default, so it was never saved either.

- **A. They switch to KAF's tab (recommended).** At the first login with the new version, a second profile or a reset one shows KAF's Achievements tab first and opens it from the micro button, as a new install does. A player who chose Blizzard's tab by hand on a profile, or put Blizzard's Achievements tab back in first place, gets KAF's once and picks again; from then on the choice is saved. No migration: the new defaults do it.
- **B. They stay as they are.** Only profiles made or reset after the update get KAF's tab. Players whose second profile opens Blizzard's tab today keep that until they change it. Costs a migration that writes today's defaults into every existing profile before the defaults change.

Without a decision the code does A, since a change of defaults reaches every profile that holds no value. Recommended: A. KAF's own tab first is what the addon sets up on purpose, and the players who chose Blizzard's tab on a profile are the few who already know where to change it; B keeps the reported problem for everyone who has it today.

Answer: B (Krowi, 2026-12-11: "D1 B: leave them").

### Decided by the session

- The swap at first run goes: the defaults themselves put KAF's Achievements tab where the swap puts it, found by name among the registered tabs. The account flag `FirstTimeSetUp.AchievementTabsSwitched` is no longer written or read; the owner lists it as retired, and nothing removes it from saved files (a migration for one boolean costs more than it saves).
- The tab priority's default (`window.tabPriority.tab`, a position as well) is S-001's and stays as it is.

## Rollout

1. Branch `feature/2026-12-09-tabs-every-profile`, this folder.
2. The in-game before-run of the options suite on Retail, then the scenario of Done when 1 and 3 with today's behaviour as `Recorded`; then the fix.
3. Headless suites, `Check-Repo.ps1`, the in-game runs on Retail and Mists.
4. The review passes (`/code-review`; `krowi:taint-reviewer` is not needed: no Blizzard frame, hook or protected API is touched), the suggestions page and the changelog; PR, merged by the session.
5. Release: only through `krowi:release`, on Krowi's go (gated).

## Undo

- Revert the PR. The migration runs once, one way; the values it wrote stay after a revert, and since they are today's defaults nothing changes for the player on those profiles.
- A profile that got the first-run swap has its two tab entries and its micro button dropped from the saved file once they equal the new defaults. After a revert it shows Blizzard's tab first again until the player changes it; the account flag stays set, so the swap does not run again by itself. The store drops a value equal to its default at every save, so this cannot be prevented ahead; a revert would come with a migration that writes KAF's tab back into the profiles that hold nothing.

## Areas of concern

- Data leaving the machine, money, live devices: none.
- Irreversible: none; a player's choice is one click in the options.
- Taint and secret values: none; settings only, no Blizzard frame, hook, CVar or protected API.
- Retail, Mists and Forever: the tab lists differ per client (KAF's Achievements tab is the fourth on Retail, the third on Mists), which is why the tabs are found by name; KAF does not load on Forever.
- Plugins and skins: none; skins style the tab buttons, not their order.
- Saved variables and migrations: no saved shape changes; one migration in `Settings/Migrations.lua` (D1 B) that only adds values, with its undo above.
- Every locale: no new text; the changelog only.
- The data snapshots and the headless pipeline: none.
- Background jobs that allocate: none.

### Rules nothing enforces

- Run only the suites the change can affect: `settings` and `store` (headless only) and `options` (headless and in game).
- The in-game before-run on GUI work.

## Needs you

- D1, then the signature.
- After that, nothing until the merge is reported, unless the PC is in use when the in-game runs are due (the workspace rule: input in the last 5 minutes means asking first).

The signature covers: the branch, the files above, the headless and in-game runs (deploys to Retail and Mists), pushes of this branch, the PR and its merge.

## Out of scope

- S-001: tab choices stored by name, labels built at display time, the tab priority's default (Krowi, 2026-12-09: later, in the rebuild).
- The Y key on a character with its own key binding set (#197 leaves it alone on purpose).
- A release.