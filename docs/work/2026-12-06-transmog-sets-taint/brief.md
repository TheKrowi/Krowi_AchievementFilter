# Brief: The right-click menu's Transmog Sets entry stops tainting the game
Asked by Krowi (maintainer), through the rebuild plan's overnight run, 2026-12-06. Source: the deep dive's work item 6 ([docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md), item 6, "The Transmog Sets taint"), row 44 of [docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md); the deep dive is the Claude Doc [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe).
Status: done (Krowi signed 2026-12-06; Done when 5 on Mists and 8 are follow-ups in `plan.md`)

## What you want and why
Right-clicking an achievement that rewards or needs a transmog set shows a **Transmog Sets** submenu with one entry per set the character can wear. Clicking an entry opens Blizzard's Collections journal on the Sets tab at that set. It does so from the addon's own code, and on the way Blizzard's journal writes a CVar, so every `CVAR_UPDATE` handler in the game (Blizzard's and every addon's) runs tainted for the rest of the session, and the journal itself (Toy Box buttons included) is shown and laid out tainted. Nobody has reported an error from it yet; the risk is the usual one: an "action blocked" or a broken Blizzard panel later in the session that no one connects to this click.

Krowi wants the click to keep opening the window by default, and players to have a way around the taint they can switch on themselves, the day it starts to break something, without waiting for an addon update (decision 1).

### Where it shows, per client
- **Retail:** 71 achievements carry sets (Legion 45, Battle for Azeroth 8, Shadowlands 6, Dragonflight 6, The War Within 6, Midnight none yet; `DataAddons/Retail/*/TransmogSetData.lua`), most of them raid-tier and PvP sets with four difficulties each. The submenu lists only the sets the character's class and faction can use (`addon.GetUsableSets`, `Globals.lua:316-331`).
- **Mists:** never. There is no Classic transmog set data (`DataAddons/Shared/TransmogSetData.lua` is an empty table, `DataAddons/Classic` has none), so `section:CheckAdd` (`Features/RightClickMenu/TransmogSets.lua:5-7`) never adds the entry. Mists' own journal has a Sets tab (`wow-ui-source/classic` `Blizzard_Collections_Mists.toc:23-26`), so the shared code must still be safe there if data ever comes.
- **WoW Forever:** KAF does not load there (no 16001 in the `.toc`).

## Done when
1. **A setting chooses the path.** The setting `rightClickMenu.transmogSets.openJournal` (decision 1), default on, declared in `Features/RightClickMenu/Options.lua`. With it off, a click reaches none of `OpenTransmogLink`, `ToggleCollectionsJournal`, `SetCollectionsJournalShown`, `CollectionsJournal_SetTab`, `TransmogUtil.OpenCollection*` or `C_AddOns.LoadAddOn("Blizzard_Collections")`; with it on, it opens the window as today, from one function in `Features/RightClickMenu/TransmogSets.lua` and nowhere else. Decision 2 decides whether anything still assigns `WardrobeCollectionFrame.OpenTransmogLink`. Evidence: the diff, and `krowi:taint-reviewer` finds nothing new on the setting-off path.
2. **A guard keeps it in one place.** A `Check-Repo` rule `collections-journal`, built like `settings-panel-close` (`.claude/tools/Check-Repo.ps1:531-557`), fails on any of those calls outside `Tests/`; the one deliberate call site is listed in `.claude/tools/Check-Repo.ignore` with a comment naming this work folder. Evidence: it fails on today's `TransmogSets.lua` (recorded in `plan.md` before the fix), then `Check-Repo.ps1` 0 errors; its row in `.claude/tools/README.md`.
3. **Test first, headless.** Two scenarios in the `menu` suite (`Tests/Menu.lua`), modelled in `.claude/tools/headless/run-tests.lua`, click a set entry through a recording stub of Blizzard's journal (`.claude/rules/tests.md`):
   - `transmog-set-click-link`, setting off. `Recorded`: "addon code opens Blizzard's journal (`OpenTransmogLink`); no setting avoids it"; `Target`: "a `transmogset:<id>` link printed, Blizzard's journal not touched". Recorded before the fix, equal to `Target` after it.
   - `transmog-set-click-journal`, setting at its default. `Recorded` = `Target` = "the journal stub is asked for this set's link": the default keeps today's behaviour.
   In game, `transmog-set-click-journal` always SKIPs, as the `special` suite does for the calendar (`Tests/README.md`): its click sets the CVar from test code, which an in-game routine never does (`.claude/rules/taint.md:32`). So does `transmog-set-click-link` while the code is as recorded.
4. **The link path works on Retail, untainted.** In game, after the fix, the `menu` suite's step switches the setting off through `addon.Settings` (put back at the end), opens the submenu on an achievement with sets, clicks an entry and checks that the chat frame's newest line holds the `transmogset:<id>` link. The test never opens Blizzard's journal, since test code could not close it again without tainting. At the look (rollout step 6) Krowi clicks the entry once with the setting on (the journal opens at the set, as today) and once with it off, then the printed link; after that link click the session reads, without writing, whether the tab field Blizzard sets on it is secure (`issecurevariable(CollectionsJournal.TabContainer, "selectedTab")`; `PanelTemplates_SetTab` writes it, `Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua:308-311`). No new `Read-GameErrors.ps1` row.
5. **Mists.** The `menu` suite green on Mists: no entry, no new error row. The `plugins` suite green on both clients after decision 2's change, and the `options` suite with the new setting.
6. **Texts.** A changelog line under `### Added` (the setting). The setting's name and description in all 11 languages (`feature-texts`); the description says when to turn it off and what happens then (decision 1).
7. **Reviews.** `krowi:taint-reviewer` and `/code-review` find nothing, or their findings are listed in the PR.
8. **After the merge (follow-up):** a set link printed by the addon still opens the journal when clicked inside a dungeon or raid, where 12.x restricts chat. Evidence: Krowi's click at his next instance visit, with the setting off, then `Read-GameErrors.ps1` shows no new row. It goes into `plan.md` as a `Check after:` line.

## Root cause
- The entry's click handler is addon code. It loads `Blizzard_Collections` and calls `WardrobeCollectionFrame:OpenTransmogLink("transmogset:" .. id)` (`Features/RightClickMenu/TransmogSets.lua:19-26`).
- Retail: `OpenTransmogLink` calls `ToggleCollectionsJournal(5)` whenever the journal or the wardrobe is not shown (`wow-ui-source/live/Interface/AddOns/Blizzard_Collections/Mainline/Blizzard_Wardrobe.lua:397-400`). That calls `SetCollectionsJournalShown`, which shows the journal (`ShowUIPanel`) and calls `CollectionsJournal_SetTab` (`Blizzard_Collections_Bootstrap.lua:14-40`), which calls `SetCVar("petJournalTab", tab)` (`Shared/Blizzard_Collections.lua:8-12`). Then `SetTab(WARDROBE_TAB_SETS)`, `SelectSet` and `ScrollToSet` run in the wardrobe (`Mainline/Blizzard_Wardrobe.lua:420-425`), all under the addon's taint.
- Mists has the same chain (`classic/.../Wrath/Blizzard_Wardrobe.lua:49-73`, `Blizzard_UIParent/Mists/UIParent.lua:468-495`, `Blizzard_Collections/Classic/Blizzard_Collections.lua:3-5`); it is not reached today (no data).
- A CVar set from addon code runs every `CVAR_UPDATE` handler tainted, and a Blizzard frame shown from addon code runs its code tainted: both are on the repo's list of things to leave to the player (`.claude/rules/taint.md:30, 32`).
- Blizzard's own route to a set is the chat link: clicking a `transmogset` link runs `TransmogUtil.OpenCollectionToSet` from Blizzard's hyperlink handler (`live/.../Blizzard_UIPanels_Game/Mainline/ItemRefHandlers.lua:131-134`, `Blizzard_TransmogShared/Blizzard_TransmogShared.lua:275-298`; Mists: `classic/.../Blizzard_UIPanels_Game/Classic/ItemRefHandlers.lua:136-143`). It reaches the same `SetCVar`, but from Blizzard's chat frame on the player's own click. That this path stays untainted when the line holding the link was printed by addon code is read from source and judged by the reviewer, not seen in game; Done when 4 proves it there.
- Nothing has been reproduced in game: the taint is inferred from the source, as for every row of the deep dive.

## Decisions
`krowi:taint-reviewer` judged five ways to show a set (2026-12-06, read against `wow-ui-source` live 12.1.7.71263 and classic 5.5.4.70631). It found two safe (the chat link, or no entry) and rejected the rest, which the session drops (below the decisions). Krowi chose a setting between today's click and the chat link (decision 1).

**1. What a click on a set in the Transmog Sets submenu does.** The draft offered (A) always print the set's link in chat, or (B) drop the entry.

Answer (Krowi, 2026-12-06): "make it an option. default we open the window but when it would start tainting, users can turn this off and show a chat link they can click avoiding the taint without us having to update the addon. the tooltip in the settings should mention this". The session pointed out the cost of the default (below); Krowi's answer stands.

What that means:
- *The setting:* a checkbox **Open Collections Journal** under a **Transmog Sets** header on the Right-click menu page (`Features/RightClickMenu/Options.lua`), key `rightClickMenu.transmogSets.openJournal`, default on. Its description, English draft for the look: "Opens the set in Blizzard's Collections window when you click it. Turn this off if errors show up after using it: the set's link is then printed in chat, and clicking that link opens the set without them." plus the default-value line every setting gets (`KAF_AddDefaultValueText`). The `Transmog Sets` header reuses the existing `L["Transmog Sets"]`.
- *What you see, Retail, setting on (default):* nothing changes. A click opens the Collections journal on the Sets tab at the set, and the taint described above stays for players who leave it on.
- *What you see, Retail, setting off:* the submenu looks the same. A click closes the menu and adds one line to the chat window: `Krowi's Achievement Filter: [Eternal Curator's Protectorate (Mythic)]`, the link text being the entry's own text (name and description), so a set's four difficulties stay apart, in the pink the game gives every `transmogset` link (`Blizzard_UIPanels_Game/Mainline/ItemRef.lua:66`). Clicking the link opens the journal at the set through the game's own handler, untainted: the chat frame gets the link fresh from the game on the player's click (`Blizzard_ChatFrameBase/Shared/ChatFrame.lua:19-24` → `Blizzard_UIPanels_Game/Mainline/ItemRef.lua:6` → `Blizzard_SharedXML/LinkUtil.lua:218-235` → `Blizzard_UIPanels_Game/Mainline/ItemRefHandlers.lua:131` → `Blizzard_TransmogShared/Blizzard_TransmogShared.lua:275-295`, all under `wow-ui-source/live/Interface/AddOns`). The addon already prints this way (`Data/LoadState.lua:85`). Blizzard's own windows never write a set link in Lua, so whether the game opens one an addon built is checked at the look (Done when 4).
- *Optional extra, your call at the look (on a debug switch):* with the setting off, **shift**-click on the entry puts the link into the chat box when one is already open, as shift-clicking an achievement row does (`AchievementButtonMixin.lua:120`); with no box open, it prints.
- *What you see, Mists:* the setting shows on the page, and nothing else changes; the entry never shows there (no data).
- *Cost:* two texts (name, description) in 11 languages, exported to CurseForge after the merge (standing permission). One saved setting, no migration: a new key reads its default. The cost of the default: a player hit by this taint gets an error later in the session, from another window, and will rarely connect it to this click; the setting helps once someone (Krowi, in a support thread) points them to it.
- *Decided by the session:* a checkbox, not a dropdown: two states, and the text reads as "turn this off". The setting-off path is the one the reviewer judged safe; the default path is today's code, moved behind the setting unchanged.

**2. KAF's BetterWardrobe plugin** (found by the review). When BetterWardrobe is loaded, `Plugins/BetterWardrobe.lua:10-15` replaces `WardrobeCollectionFrame.OpenTransmogLink` with a function that opens BetterWardrobe's window instead. That writes a field onto a Blizzard frame (`.claude/rules/taint.md:29`). Who calls it, per client:
- *Retail:* only the Transmog Sets entry. Blizzard's own link click goes through `GoToSet` (`ItemRefHandlers.lua:131-134`), never `OpenTransmogLink`.
- *Mists:* Blizzard's own handlers for appearance and set links call it (`classic/.../Blizzard_UIPanels_Game/Classic/ItemRefHandlers.lua:131, 141`). So today, on Mists with BetterWardrobe loaded, every transmog link a player clicks in chat runs KAF's replacement from inside Blizzard's handler, which then runs tainted, whether or not the player ever used KAF's menu.

- **A. (Recommended) Stop replacing Blizzard's function; the entry opens BetterWardrobe's window itself.**
  - *What you see, Retail:* with BetterWardrobe installed and the setting on, the entry opens BetterWardrobe's window at the set, as today. With the setting off, the printed link opens what the game opens for set links (Blizzard's journal, unless BetterWardrobe takes over set links itself; not checked, it is not installed here). The plugin's line on KAF's plugins page stays.
  - *What you see, Mists:* transmog links clicked in chat open Blizzard's journal, untainted, instead of BetterWardrobe's window (again unless BetterWardrobe handles links itself).
  - *Cost:* none in texts. The entry calls `BetterWardrobeCollectionFrame:OpenTransmogLink` directly when the plugin is on; that is BetterWardrobe's own frame, an addon's. If BetterWardrobe opens Blizzard's journal from it (it fixes the wardrobe inside that journal), the call taints as the default does for everyone; the setting off avoids it for BetterWardrobe users too (corrected by the session at stage 3, `plan.md`, Risks).
- **B. Remove the plugin.**
  - *What you see:* its line on the plugins page goes; with the setting on, the entry opens Blizzard's journal even with BetterWardrobe installed. Mists as in A.
  - *Cost:* `L["Better Wardrobe"]` and `L["Better Wardrobe Desc"]` become unused; removing them from CurseForge is `-Delete`, which asks you.
- **C. Keep it as it is.**
  - *Cost:* the write onto Blizzard's frame stays, and on Mists the taint inside Blizzard's link handler stays.

Recommendation: **A**. It ends the Mists taint, which has nothing to do with the menu, and BetterWardrobe users keep their window from the entry.

Answer (Krowi, 2026-12-06): "Yes, 2A".

**Decided by the session** (the review's verdicts, with the reason):
- *A preview in Blizzard's dressing room* (`DressUpTransmogSet`): rejected. It is a `ShowUIPanel` from addon code, which taints the panel manager for the session (`UIParentPanelManager.lua:890-904`; the repo already records it in `Tests/Escape.lua:33` and `Tests/WorldMap.lua:29`), and the dressing room's state is then written tainted (`DressUpFrames.lua:346-384`). A preview in a model frame KAF owns would avoid Blizzard's panels; it is a new feature, not this fix (Out of scope).
- *A secure button over the menu entry:* rejected. No Blizzard secure button opens a particular set, a macro's `/run` runs as user script and stays insecure (`SlashCommands.lua:1235`), and Retail's open menus cannot be read to place an overlay.
- *Opening the journal without the tab CVar* (`ToggleCollectionsJournal()` then setting the tab and set from addon code): rejected. It is still a `ShowUIPanel` from addon code, and the wardrobe's `SetTab` and `GoToSet` write `selectedTab`, `activeFrame` and the class filter tainted (`Mainline/Blizzard_Wardrobe.lua:169-203, 441-449`) in a journal with secure buttons (`Shared/Blizzard_CollectionTemplates.xml:64`).
- *Opening a chat box to insert the link:* rejected. It writes `ACTIVE_CHAT_EDIT_BOX` and `LAST_ACTIVE_CHAT_EDIT_BOX` from addon code (`ChatFrameUtil.lua:21-22, 540-542`), which puts the player's next slash commands at risk. Shift-click inserts only into a box that is already open.
- *The guard* (Done when 2) covers the journal-opening calls only, not every `SetCVar` or `ShowUIPanel` in product code: the older ones are listed in `.claude/rules/taint.md:30` as left until a work item takes them up.

## Rollout
1. Branch `fix/2026-12-06-transmog-sets-taint` (exists, off `main` f35c4534; this brief is its first commit).
2. **Before-run** (`docs/sdlc-playbook.md`): `Run-GameTests.ps1 menu` on Retail, green on `main`, before the change.
3. Test first: the two scenarios of Done when 3 with `Recorded` today's behaviour, and the `collections-journal` rule failing on today's `TransmogSets.lua`, both recorded in `plan.md` and committed before the fix. The rule is a harness file (`Get-ChangeClass.ps1`); its plan in `plan.md` is covered by the signature (`WowPlaybook.md`, Stricter rules).
4. The change: the setting, the link path, decision 2's change, the two texts in 11 languages, the changelog line.
5. Headless checks: `Check-Repo.ps1`, the `menu`, `options` and `plugins` suites.
6. Deploy to Retail; **Krowi's look** (gated: GUI work has Krowi's look in the real client before the merge): the setting and its description on the Right-click menu page, a click with it on, a click with it off and then on the printed link, and the shift-click extra behind a temporary debug switch, removed before the merge.
7. In game: the `menu` and `options` suites on Retail and Mists, `plugins` where decision 2 changes it; `Read-GameErrors.ps1` after a `/reload`.
8. Reviews; PR with `Closes` none (no issue), linking this folder; the session merges it.
9. After the merge: the `krowi:localization` export of the two new texts (standing permission). A text decision 2 removes (only with 2B) is `-Delete`, which asks you. Row 44 and backlog item 6 marked done.

## Undo
- Steps 3-5 and 8: revert the merge commit. No migration runs; a player who changed the setting keeps the key `rightClickMenu.transmogSets.openJournal` in `KrowiAF_Settings`, which nothing reads any more and which does no harm.
- Step 6: the debug switch is removed before the merge; a deploy of `main` puts the old build back.
- Step 9: a CurseForge export cannot be undone through the API; a text changed again goes out with the next export.

## Areas of concern
- **Data leaving the machine:** the CurseForge export of the setting's two texts after the merge (standing permission, 2026-12-04); a `-Delete` only with 2B, on your yes.
- **Money, live devices:** none.
- **Anything irreversible:** that export (above).
- **Taint and secret values:** the subject of this work. With the setting on (the default), today's taint stays, by Krowi's choice (decision 1). The reviewer judged the setting-off path safe from the source; it is still to be proven in game, once inside an instance too (Done when 4, 8). Printing a line of our own reads no secret value, and `C_TransmogSets` returns none. Reading a setting in a click handler touches nothing of Blizzard's.
- **Retail, Mists and Forever:** the entry is Retail only; Mists has no data and must stay without error, shows the setting on its options page, and the BetterWardrobe plugin acts on Mists' own link clicks (decision 2); Forever does not load KAF.
- **Plugins and skins on the frames involved:** KAF's own BetterWardrobe plugin (decision 2). Chat addons (Prat, Chattynator, ElvUI chat) replace or hook the chat frame's hyperlink handling; a link printed to `DEFAULT_CHAT_FRAME` is handled by whatever owns it. Checked in the look only with the addons Krowi has on.
- **Saved variables and migrations:** one new setting in the settings store, default on; no migration, since a new key reads its default (`.claude/rules/settings.md`).
- **Every locale:** the setting's name and description, new in all 11 files. The help text `L["Help Right Click Transmog"]` ("When it asks for a set.", `Features/RightClickMenu/Help.lua:27`) says when the entry shows, not what a click does, so it stays. The printed line needs no text (the addon's name prefix, `KAF_InjectAddonName` as in `Data/LoadState.lua:85`, and the set's own name from the game). 2B would leave `L["Better Wardrobe"]` and `L["Better Wardrobe Desc"]` unused.
- **Data snapshots and the headless pipeline:** none (no data change).
- **Background jobs that allocate:** none.
- **Blizzard API changes:** `LinkUtil.FormatLink` and `LinkTypes.TransmogSet` exist on Retail and Mists (`Blizzard_SharedXML/LinkUtil.lua:55` in both trees).
- **Embedded libraries:** none (Krowi_Menu is used as it is).
- **Player-facing text:** the setting's name (Title Case) and description (starts with a verb, says when to turn it off), and the changelog line, short and plain.
- **Overlap with open work:** PRs [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467), [#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468) and [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) touch none of this work's code (`Features/RightClickMenu/`, `Localization/`, the new lint rule). All three edit `docs/codebase-analysis.md`, `docs/backlog.md`, `_Packaging/Changelog.md` and `Tests/README.md`; this work's closing edits there are made after a rebase on `main`, so they merge cleanly.

### Rules nothing enforces
- Run only the suites the change can affect (`docs/sdlc-playbook.md`).
- The before-run on GUI work (step 2).
- Krowi's look before a GUI merge (step 6).
- The style of the help text and the changelog line.

## Needs you
- **The signature** (both decisions answered).
- **The look** in the Retail client (step 6): the setting's page, and a click on the entry with the setting on and with it off, including one click of yours on a printed set link (Done when 4).
- **One click inside an instance**, at your next dungeon or raid after the merge, with the setting off (Done when 8, a follow-up).
- **A `-Delete` on CurseForge** of the plugin's two texts, only with 2B, after the merge.

The signature covers: the branch and its pushes; the files under `Features/RightClickMenu/` (the setting in `Options.lua`), `Plugins/BetterWardrobe.lua` and `Plugins/Files.xml` (decision 2), `Localization/*.lua` (the setting's two texts; with 2B, the plugin's two removed), `_Packaging/Changelog.md`, `docs/architecture.md` (its plugin list), `Tests/Menu.lua` and its model in `.claude/tools/headless/run-tests.lua`, the `options` suite's files where the new setting needs them, the `collections-journal` rule in `.claude/tools/Check-Repo.ps1`, its exception in `.claude/tools/Check-Repo.ignore` and its row in `.claude/tools/README.md` (a harness change: its plan in `plan.md` needs no separate approval), `docs/codebase-analysis.md` and `docs/backlog.md` (row 44, item 6); `Deploy.ps1`, `Start-Game.ps1`, `Send-GameInput.ps1`, `Run-GameTests.ps1` on Retail and Mists; the PR and its merge; the CurseForge export after it.

## Out of scope
- The achievement tooltip's transmog lines and their swallowed coroutine errors (rows 30 and 43; `Gui/AchievementTooltip/TransmogObjectives.lua`).
- Where transmog set data belongs once the menu is a feature that can be off (`docs/backlog.md`, "Transmog set data loads while the right-click menu is off").
- Transmog set data for Mists.
- A set preview in a model frame KAF owns (the review's untested third choice): a new feature, not this fix.
- Other places the addon shows or refreshes Blizzard frames (`.claude/rules/taint.md:30`, e.g. `HideUIPanel(WorldMapFrame)`).