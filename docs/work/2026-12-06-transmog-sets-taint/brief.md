# Brief: The right-click menu's Transmog Sets entry stops tainting the game
Asked by Krowi (maintainer), through the rebuild plan's overnight run, 2026-12-06. Source: the deep dive's work item 6 ([docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md), item 6, "The Transmog Sets taint"), row 44 of [docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md); the deep dive is the Claude Doc [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe).
Status: draft

## What you want and why
Right-clicking an achievement that rewards or needs a transmog set shows a **Transmog Sets** submenu with one entry per set the character can wear. Clicking an entry opens Blizzard's Collections journal on the Sets tab at that set. It does so from the addon's own code, and on the way Blizzard's journal writes a CVar, so every `CVAR_UPDATE` handler in the game (Blizzard's and every addon's) runs tainted for the rest of the session, and the journal itself (Toy Box buttons included) is shown and laid out tainted. Nobody has reported an error from it yet; the risk is the usual one: an "action blocked" or a broken Blizzard panel later in the session that no one connects to this click.

Krowi wants the menu to keep helping the player find the set, without the addon opening Blizzard's journal itself.

### Where it shows, per client
- **Retail:** 71 achievements carry sets (Legion 45, Battle for Azeroth 8, Shadowlands 6, Dragonflight 6, The War Within 6, Midnight none yet; `DataAddons/Retail/*/TransmogSetData.lua`), most of them raid-tier and PvP sets with four difficulties each. The submenu lists only the sets the character's class and faction can use (`addon.GetUsableSets`, `Globals.lua:316-331`).
- **Mists:** never. There is no Classic transmog set data (`DataAddons/Shared/TransmogSetData.lua` is an empty table, `DataAddons/Classic` has none), so `section:CheckAdd` (`Features/RightClickMenu/TransmogSets.lua:5-7`) never adds the entry. Mists' own journal has a Sets tab (`wow-ui-source/classic` `Blizzard_Collections_Mists.toc:23-26`), so the shared code must still be safe there if data ever comes.
- **WoW Forever:** KAF does not load there (no 16001 in the `.toc`).

## Done when
1. **No addon code reaches Blizzard's journal.** `Features/RightClickMenu/TransmogSets.lua` calls none of `OpenTransmogLink`, `ToggleCollectionsJournal`, `SetCollectionsJournalShown`, `CollectionsJournal_SetTab`, `TransmogUtil.OpenCollection*` or `C_AddOns.LoadAddOn("Blizzard_Collections")`, and nothing assigns `WardrobeCollectionFrame.OpenTransmogLink` (decision 2). Evidence: the diff, and `krowi:taint-reviewer` finds nothing.
2. **A guard keeps it out.** A `Check-Repo` rule `collections-journal`, built like `settings-panel-close` (`.claude/tools/Check-Repo.ps1:531-557`), fails on any of those calls outside `Tests/`. Evidence: it fails on today's `TransmogSets.lua` (recorded in `plan.md` before the fix), then `Check-Repo.ps1` 0 errors; its row in `.claude/tools/README.md`.
3. **Test first.** A scenario `transmog-set-click` in the `menu` suite (`Tests/Menu.lua`) and its model in `.claude/tools/headless/run-tests.lua` clicks a set entry through a recording stub of Blizzard's journal. `Recorded`: "addon code opens Blizzard's journal (`OpenTransmogLink`)"; `Target`: the chosen behaviour (per option in Decisions). Recorded before the fix, equal to `Target` after it (`.claude/rules/tests.md`).
4. **The chosen behaviour works on Retail, untainted.** In game, the `menu` suite's step opens the submenu on an achievement with sets, clicks an entry and checks the result the chosen option names in Decisions. Where the option ends in Blizzard's journal opening on the player's own click, the step has the runner click (`Send-GameInput.ps1 -WaitForDone` serves left clicks in a kit-started client) and then checks that a field Blizzard's tab code writes in the journal is secure (`issecurevariable`, the field picked in `plan.md`); today's path leaves it insecure, which is the step's before-run. No new `Read-GameErrors.ps1` row. If the runner cannot click a chat link, Krowi's look is the evidence for the opening and the secure check runs after his click.
5. **Mists unchanged.** The `menu` suite green on Mists: no entry, no new error row.
6. **Texts.** A changelog line under `### Fixed`. Any new or changed text in all 11 languages (`feature-texts`); which texts depends on the option (Decisions).
7. **Reviews.** `krowi:taint-reviewer` and `/code-review` find nothing, or their findings are listed in the PR.

## Root cause
- The entry's click handler is addon code. It loads `Blizzard_Collections` and calls `WardrobeCollectionFrame:OpenTransmogLink("transmogset:" .. id)` (`Features/RightClickMenu/TransmogSets.lua:19-26`).
- Retail: `OpenTransmogLink` calls `ToggleCollectionsJournal(5)` whenever the journal or the wardrobe is not shown (`wow-ui-source/live/Interface/AddOns/Blizzard_Collections/Mainline/Blizzard_Wardrobe.lua:397-400`). That calls `SetCollectionsJournalShown`, which shows the journal (`ShowUIPanel`) and calls `CollectionsJournal_SetTab` (`Blizzard_Collections_Bootstrap.lua:14-40`), which calls `SetCVar("petJournalTab", tab)` (`Shared/Blizzard_Collections.lua:8-12`). Then `SetTab(WARDROBE_TAB_SETS)`, `SelectSet` and `ScrollToSet` run in the wardrobe (`Mainline/Blizzard_Wardrobe.lua:420-425`), all under the addon's taint.
- Mists has the same chain (`classic/.../Wrath/Blizzard_Wardrobe.lua:49-73`, `Blizzard_UIParent/Mists/UIParent.lua:468-495`, `Blizzard_Collections/Classic/Blizzard_Collections.lua:3-5`); it is not reached today (no data).
- A CVar set from addon code runs every `CVAR_UPDATE` handler tainted, and a Blizzard frame shown from addon code runs its code tainted: both are on the repo's list of things to leave to the player (`.claude/rules/taint.md:30, 32`).
- Blizzard's own route to a set is the chat link: clicking a `transmogset` link runs `TransmogUtil.OpenCollectionToSet` from Blizzard's hyperlink handler (`live/.../Blizzard_UIPanels_Game/Mainline/ItemRefHandlers.lua:131-134`, `Blizzard_TransmogShared/Blizzard_TransmogShared.lua:275-298`; Mists: `classic/.../Blizzard_UIPanels_Game/Classic/ItemRefHandlers.lua:136-143`). It reaches the same `SetCVar`, but from Blizzard's chat frame on the player's own click. That this path stays untainted when the line holding the link was printed by addon code is read from source and judged by the reviewer, not seen in game; Done when 4 proves it there.
- Nothing has been reproduced in game: the taint is inferred from the source, as for every row of the deep dive.

## Decisions
`krowi:taint-reviewer` judged five ways to show a set (2026-12-06, read against `wow-ui-source` live 12.1.7.71263 and classic 5.5.4.70631). Two are safe and go to you; it rejected the rest, and the session drops them (below the decisions).

**1. What a click on a set in the Transmog Sets submenu does.**
- **A. (Recommended) It prints the set's link in chat; your click on that link opens the set.**
  - *What you see, Retail:* the submenu looks as it does today. A click closes the menu and adds one line to the chat window: `Krowi's Achievement Filter: [Eternal Curator's Protectorate]` in Blizzard's pink transmog-link colour, the same link Blizzard writes when you shift-click a set in the journal. Clicking that link opens the Collections journal on the Sets tab at the set, exactly as a set link from another player does. **Shift**-click on the entry instead puts the link into the chat box when one is open (as shift-clicking an achievement row already does, `AchievementButtonMixin.lua:120`); with no box open, it prints.
  - *What you see, Mists:* nothing changes; the entry never shows there.
  - *Cost:* one extra click for the player. No new text (the set's name comes from the game). The click path is Blizzard's own: the chat frame gets the link fresh from the game on your click and opens the journal itself (`ChatFrame.lua:19-24` → `ItemRef.lua:6` → `LinkUtil.lua:218-235` → `ItemRefHandlers.lua:131` → `Blizzard_TransmogShared.lua:275-295`), so nothing of the addon is on it. The addon already prints this way (`Data/LoadState.lua:85`). `C_TransmogSets` returns no secret values (`TransmogSetsDocumentation.lua:170`). Still owed (Done when 4): the click proven untainted in game, and once inside an instance.
  - *`Target` of `transmog-set-click`:* "a `transmogset:<id>` link printed, Blizzard's journal not touched".
- **B. The entry goes; the tooltip stays.**
  - *What you see, Retail:* no Transmog Sets submenu and no Transmog Sets term on the menu's help page. The achievement tooltip still lists the sets' pieces and how many you have (`Gui/AchievementTooltip/TransmogObjectives.lua`); to see a set you open the journal yourself.
  - *What you see, Mists:* nothing changes.
  - *Cost:* the help term and its text go (`-Delete` on CurseForge, which asks you), and the feature loses a way to reach a set. The transmog set data stays, since the tooltip reads it.
  - *`Target`:* "no Transmog Sets entry".

Without a decision the taint stays. Recommendation: **A**. It keeps what the entry is for and puts the one step that has to be the player's, opening Blizzard's window, on a click the player makes anyway. With decision 1 still open in the morning, both run behind a temporary debug switch so you can try them in the client (rollout step 6).

Answer: (open)

**2. KAF's BetterWardrobe plugin** (found by the review). `Plugins/BetterWardrobe.lua:10-15` replaces `WardrobeCollectionFrame.OpenTransmogLink` with a function that opens BetterWardrobe's window instead. That writes a field onto a Blizzard frame (`.claude/rules/taint.md:29`), and its only caller on Retail is the entry this brief changes: Blizzard's own link click goes through `GoToSet`, never `OpenTransmogLink`. So after decision 1 it does nothing but leave that write.
- **A. (Recommended) Remove the plugin.**
  - *What you see:* with BetterWardrobe installed, its line on KAF's plugins page goes. A set's link opens Blizzard's journal, not BetterWardrobe's window, unless BetterWardrobe itself takes over set links (not checked: it is not installed here).
  - *Cost:* `L["Better Wardrobe"]` and `L["Better Wardrobe Desc"]` become unused; removing them from CurseForge is `-Delete`, which asks you. The `plugins` suite follows.
- **B. Keep it.**
  - *What you see:* nothing changes on the plugins page; the plugin does nothing any more.
  - *Cost:* a write onto Blizzard's frame left for no use, and a page line that promises compatibility the addon no longer gives.

Recommendation: **A**, for the same reason the entry changes. If you pick 1B, 2A follows anyway.

Answer: (open)

**Decided by the session** (the review's verdicts, with the reason):
- *A preview in Blizzard's dressing room* (`DressUpTransmogSet`): rejected. It is a `ShowUIPanel` from addon code, which taints the panel manager for the session (`UIParentPanelManager.lua:890-904`; the repo already records it in `Tests/Escape.lua:33` and `Tests/WorldMap.lua:29`), and the dressing room's state is then written tainted (`DressUpFrames.lua:346-384`). A preview in a model frame KAF owns would avoid Blizzard's panels; it is a new feature, not this fix (Out of scope).
- *A secure button over the menu entry:* rejected. No Blizzard secure button opens a particular set, a macro's `/run` runs as user script and stays insecure (`SlashCommands.lua:1235`), and Retail's open menus cannot be read to place an overlay.
- *Opening the journal without the tab CVar* (`ToggleCollectionsJournal()` then setting the tab and set from addon code): rejected. It is still a `ShowUIPanel` from addon code, and the wardrobe's `SetTab` and `GoToSet` write `selectedTab`, `activeFrame` and the class filter tainted (`Mainline/Blizzard_Wardrobe.lua:169-203, 441-449`) in a journal with secure buttons (`Shared/Blizzard_CollectionTemplates.xml:64`).
- *Opening a chat box to insert the link:* rejected. It writes `ACTIVE_CHAT_EDIT_BOX` and `LAST_ACTIVE_CHAT_EDIT_BOX` from addon code (`ChatFrameUtil.lua:21-22, 540-542`), which puts the player's next slash commands at risk. Shift-click inserts only into a box that is already open.
- *The guard* (Done when 2) covers the journal-opening calls only, not every `SetCVar` or `ShowUIPanel` in product code: the older ones are listed in `.claude/rules/taint.md:30` as left until a work item takes them up.

## Rollout
1. Branch `fix/2026-12-06-transmog-sets-taint` (exists, off `main` f35c4534; this brief is its first commit).
2. **Before-run** (`docs/sdlc-playbook.md`): `Run-GameTests.ps1 menu` on Retail, green on `main`, before the change.
3. Test first: `transmog-set-click` with `Recorded` today's behaviour, and the `collections-journal` rule failing on today's `TransmogSets.lua`, both recorded in `plan.md` and committed before the fix. The rule is a harness file (`Get-ChangeClass.ps1`); its plan in `plan.md` is covered by the signature (`WowPlaybook.md`, Stricter rules).
4. The change, any texts the option needs in 11 languages, the changelog line.
5. Headless checks: `Check-Repo.ps1`, the `menu` suite, and `help` and `plugins` where the option touches them.
6. Deploy to Retail; **Krowi's look** (gated: GUI work has Krowi's look in the real client before the merge). With decision 1 still open in the morning, the variants go behind a temporary debug switch so Krowi can try each in the client.
7. In game: the `menu` suite on Retail and Mists; `Read-GameErrors.ps1` after a `/reload`.
8. Reviews; PR with `Closes` none (no issue), linking this folder; the session merges it.
9. After the merge: if the option added or changed a text, the `krowi:localization` export (standing permission). A removed text (the BetterWardrobe plugin's two, decision 2) is `-Delete`, which asks you. Row 44 and backlog item 6 marked done.

## Undo
- Steps 3-5 and 8: revert the merge commit; nothing is saved, no migration, no setting.
- Step 6: the debug switch is removed before the merge; a deploy of `main` puts the old build back.
- Step 9: a CurseForge export cannot be undone through the API; a text changed again goes out with the next export. The recommended options add no text.

## Areas of concern
- **Data leaving the machine:** only a CurseForge export if the chosen options add or change a text (standing permission, 2026-12-04), or a `-Delete` of the plugin's two texts on your yes. The recommended options add none.
- **Money, live devices:** none.
- **Anything irreversible:** that export, if any (above).
- **Taint and secret values:** the subject of this work. The reviewer judged 1A and 1B safe from the source; 1A's click is still to be proven in game, once inside an instance too (Done when 4). Printing a line of our own reads no secret value, and `C_TransmogSets` returns none.
- **Retail, Mists and Forever:** Retail only in practice; Mists has no data and must stay without error; Forever does not load KAF.
- **Plugins and skins on the frames involved:** KAF's own BetterWardrobe plugin (decision 2). Chat addons (Prat, Chattynator, ElvUI chat) replace or hook the chat frame's hyperlink handling; a link printed to `DEFAULT_CHAT_FRAME` is handled by whatever owns it. Checked in the look only with the addons Krowi has on.
- **Saved variables and migrations:** none.
- **Every locale:** the help text `L["Help Right Click Transmog"]` ("When it asks for a set.", `Features/RightClickMenu/Help.lua:27`) says when the entry shows, not what a click does, so it stays true while the entry stays. 1A adds no text (the line is the addon's name prefix, `KAF_InjectAddonName` as in `Data/LoadState.lua:85`, and the set's own name from the game). 1B removes the help term and its text. 2A leaves `L["Better Wardrobe"]` and `L["Better Wardrobe Desc"]` unused in all 11 files.
- **Data snapshots and the headless pipeline:** none (no data change).
- **Background jobs that allocate:** none.
- **Blizzard API changes:** `LinkUtil.FormatLink` and `LinkTypes.TransmogSet` exist on Retail and Mists (`Blizzard_SharedXML/LinkUtil.lua:55` in both trees).
- **Embedded libraries:** none (Krowi_Menu is used as it is).
- **Player-facing text:** the changelog line, short and plain; with 1A no other text changes.
- **Overlap with open work:** PRs [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467), [#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468) and [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) touch none of this work's code (`Features/RightClickMenu/`, `Localization/`, the new lint rule). All three edit `docs/codebase-analysis.md`, `docs/backlog.md`, `_Packaging/Changelog.md` and `Tests/README.md`; this work's closing edits there are made after a rebase on `main`, so they merge cleanly.

### Rules nothing enforces
- Run only the suites the change can affect (`docs/sdlc-playbook.md`).
- The before-run on GUI work (step 2).
- Krowi's look before a GUI merge (step 6).
- The style of the help text and the changelog line.

## Needs you
- **Decisions 1 and 2**, in the morning.
- **The look** in the Retail client (step 6), with the variants behind the debug switch if decision 1 is still open.
- **A `-Delete` on CurseForge** of any text the chosen options remove (2A's two, 1B's one), after the merge.

The signature covers: the branch and its pushes; the files under `Features/RightClickMenu/`, `Plugins/BetterWardrobe.lua` and `Plugins/Files.xml` (decision 2), `Localization/*.lua` (only the texts the chosen options name), `_Packaging/Changelog.md`, `docs/architecture.md` (its plugin list), `Tests/Menu.lua` and its model in `.claude/tools/headless/run-tests.lua`, the `collections-journal` rule in `.claude/tools/Check-Repo.ps1` and its row in `.claude/tools/README.md` (a harness change: its plan in `plan.md` needs no separate approval), `docs/codebase-analysis.md` and `docs/backlog.md` (row 44, item 6); `Deploy.ps1`, `Start-Game.ps1`, `Send-GameInput.ps1`, `Run-GameTests.ps1` on Retail and Mists; the PR and its merge; the CurseForge export after it.

## Out of scope
- The achievement tooltip's transmog lines and their swallowed coroutine errors (rows 30 and 43; `Gui/AchievementTooltip/TransmogObjectives.lua`).
- Where transmog set data belongs once the menu is a feature that can be off (`docs/backlog.md`, "Transmog set data loads while the right-click menu is off").
- Transmog set data for Mists.
- A set preview in a model frame KAF owns (the review's untested third choice): a new feature, not this fix.
- Other places the addon shows or refreshes Blizzard frames (`.claude/rules/taint.md:30`, e.g. `HideUIPanel(WorldMapFrame)`).