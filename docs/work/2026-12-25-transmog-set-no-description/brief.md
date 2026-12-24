# Brief: Transmog sets without a description in the menu and the tooltip
Asked by Krowi. Source: the transmog data work of 2026-12-24 ([#548](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/548)), which left Never Bothered, Anyway (18557) out because of this.
Status: done, signed (agent, 2026-12-25)

## What you want and why
Never Bothered, Anyway asks for one of the four sets made from Sapphiron's old frost resistance gear. The game gives those sets a name and no description. The achievement should show its sets like every other transmog achievement does: an entry per usable set in the right-click menu's Transmog Sets, and the collected pieces in the tooltip.

## Done when
1. A usable set without a description gets a menu entry that is its name alone, with no brackets. Evidence: the `menu` scenarios `transmog-set-no-description` and `transmog-set-empty-description`, headless; the first also in game on Retail.
2. A slot line in the tooltip names such a set by its name, never by a bare number and never empty. Evidence: the `tooltip` scenarios of the same names, headless; the first also in game on Retail.
3. A set with a description looks as before: "Name (Description)" in the menu, the description in the tooltip. Evidence: the `menu` scenario `transmog-set-description` and the `tooltip` scenario `transmog-set-description`, headless and in game.
4. The data of 18557 holds 3058 Icebane Plate, 3057 Icy Scale Mail, 3056 Polar Leather and 3055 Glacial Cloth. Evidence: `Check-TransmogSets.ps1`, the headless data load, the snapshot diff, and the real tooltip and menu of 18557 in game, which show the one set the character's class can use.
5. No Lua error of the addon's in game on the finished build. Evidence: `Read-GameErrors.ps1` after its run; the before-run catches the old error itself and does not count.

## Root cause
- `Features/RightClickMenu/TransmogSets.lua:44` joins `setInfo.description` into the text; the field is nilable (`TransmogSetInfo` in Blizzard's `TransmogSetsDocumentation.lua:527`), and joining nil is a Lua error, so the menu does not open.
- `Gui/AchievementTooltip/TransmogObjectives.lua:70` falls back to the set's id when there is no description, so each slot line reads "Head: 3058".
- Read in the live Retail client on 2026-12-24: `C_TransmogSets.GetSetInfo` gives no description for 3055 to 3058.

## Decisions
None for Krowi. Decided by the session:
- The tooltip shows the set's name where the description is missing; the name is never missing in the game's data (`name`, `Nilable = false`, same source). The code keeps the id behind it only as a guard for a set the game does not know, which never reaches a line (next point but one). The name is what the menu and the game's own journal show.
- An empty description counts as a missing one, in both places. Nothing is trimmed, and a name is shown as the game gives it.
- A set the character cannot use still gets no entry and no line, as today (`addon.GetUsableSets`); a set the game does not know is dropped there too.
- The printed chat link takes the entry's text, so it follows the menu without a change of its own.

Brief check: 2026-12-25, Sonnet, 30 cases, 2 conflicts, 2 gaps: each fixed in the text. Run again on the revised text: 25 cases, 0 conflicts, 2 gaps: both answered in the second decision

## Rollout
1. A pull request into `main`, merged by the session once the checks, the in-game run and the reviews are clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old build back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no new hook, global or Blizzard call; both texts read fields the code already had. `krowi:taint-reviewer` checks it.
- Retail, Mists and Forever: only Retail has transmog set data; the code is shared and does the same on the others.
- Blizzard API changes: none.
- Plugins and skins: BetterWardrobe takes the click, not the text; no frame changes.
- Saved variables and migrations, every locale, embedded libraries: none; no new text of the addon's.
- Data snapshots and the headless pipeline: the snapshot gains the four sets, reviewed with the diff.
- Background jobs that allocate: none; both run only for a menu or tooltip the player opened.

### Rules nothing enforces
The in-game before-run ahead of the fix, and the suites the session decides on.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- Empty Transmog Sets submenus when no set is usable (S-061 in `docs/rebuild-suggestions.md`).
- Venomous Warmonger and Worldly Attire, whose sets are not settled.