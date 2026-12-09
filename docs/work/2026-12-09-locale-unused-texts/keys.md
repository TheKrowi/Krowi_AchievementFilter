# The 139 texts nothing reads

Found 2026-12-09 on `main` 9195aa9e: no code file outside `Localization/` quotes the key, except four quoted only in comments or commented-out code (`Enable Desc`, `Keybindings Desc`, `Show Other Faction Warband as Completed` and its `Desc`), and no key built at run time can produce it (`brief.md`, What you want). In `Libs/`, only Krowi_Util quotes `Loaded` and `Loaded Desc`, from its own table (`addon.Util.L`, `Libs/Krowi_Util/Options/InjectOptions.lua:96`), not KAF's. Translations held: deDE, frFR, ruRU, zhCN 139 each; zhTW 135; ptBR 91; koKR 38; esES, esMX, itIT none; 820 in all.

**Added (Krowi, 2026-12-09: "Yes, remove them"):** `Left` and `Right`, marked "(added)" below, which the `locale-unused` rule found on the same `main`. They were quoted only as XML `parentKey`s (`Gui/WindowFrames/AchievementButton/AchievementButton.xml:214`, `:221`), which the first count took for readers. Every one of the ten languages translated both: 20 translations. With them the list holds 141 keys (140 base, 1 Plugins) and 840 translations.

| Namespace | Key |
|---|---|
| base | `Academy Ascent` |
| base | `Aki the Chosen` |
| base | `Apex Canopy River Run` |
| base | `Archive Ambit` |
| base | `Assault on Azsuna` |
| base | `Assault on Highmountain` |
| base | `Assault on Stormheim` |
| base | `Assault on Val'sharah` |
| base | `Assault: Amathet` |
| base | `Assault: Aqir` |
| base | `Assault: Mantid` |
| base | `Assault: Mogu` |
| base | `Assault: N'Zoth (Uldum)` |
| base | `Assault: N'Zoth (Vale of Eternal Blossoms)` |
| base | `Awakening the Machine` |
| base | `Azsuna` |
| base | `Broken Isles Cup` |
| base | `Bur's Mount Collection` |
| base | `Cataclysm (pre-patch)` |
| base | `Caverns Criss-Cross` |
| base | `Central Circuit` |
| base | `Cliffside Circuit` |
| base | `Coldheart Interstitia` |
| base | `Collections Achievement Window` |
| base | `Collections Achievement Window Desc` |
| base | `Community Feast: Active` |
| base | `Community Feast: Cooking` |
| base | `Community Feast: Next` |
| base | `Community Feast: Ready` |
| base | `Community Feast: Soon` |
| base | `Community Feast: Starting Soon` |
| base | `Covenant` |
| base | `Curse of Ula'tek` |
| base | `Dragon Racing` |
| base | `Dragonblight` |
| base | `Drops` |
| base | `Dustwallow Marsh` |
| base | `Echoes of Doom` |
| base | `Emberflow Flight` |
| base | `Emerald Garden Ascent` |
| base | `Enable Desc` |
| base | `Error Tabs Order` |
| base | `Experimental` |
| base | `Fated Raids: Castle Nathria` |
| base | `Fated Raids: Castle Nathria (CN)` |
| base | `Fated Raids: Castle Nathria (EU)` |
| base | `Fated Raids: Castle Nathria (US)` |
| base | `Fated Raids: Sanctum of Domination` |
| base | `Fated Raids: Sanctum of Domination (CN)` |
| base | `Fated Raids: Sanctum of Domination (EU)` |
| base | `Fated Raids: Sanctum of Domination (US)` |
| base | `Fated Raids: Sepulcher of the First Ones` |
| base | `Fated Raids: Sepulcher of the First Ones (CN)` |
| base | `Fated Raids: Sepulcher of the First Ones (EU)` |
| base | `Fated Raids: Sepulcher of the First Ones (US)` |
| base | `Fen Flythrough` |
| base | `FixTabs` |
| base | `Flashfrost Flyover` |
| base | `for achievement` |
| base | `Fracture Chambers` |
| base | `Garden Gallivant` |
| base | `Gathering` |
| base | `Going away with` |
| base | `Grand Hunts: Ohn'ahran Plains` |
| base | `Grand Hunts: Thaldraszus` |
| base | `Grand Hunts: The Azure Span` |
| base | `Grand Hunts: The Waking Shore` |
| base | `Highmountain` |
| base | `Iskaara Flyover` |
| base | `Keybindings Desc` |
| base | `Left` (added) |
| base | `Loaded` |
| base | `Loaded Desc` |
| base | `Maruukai Dash` |
| base | `Mirror of the Sky Dash` |
| base | `Mists of Pandaria (pre-patch)` |
| base | `Mort'regar` |
| base | `Necrolord Assault` |
| base | `Next` |
| base | `Not loaded` |
| base | `Pandaria Cup` |
| base | `Passage Pathway` |
| base | `Radiant Echoes` |
| base | `Ravine River Run` |
| base | `Recruit-a-Friend` |
| base | `Refresh Events` |
| base | `Right` (added) |
| base | `River Rapids Route` |
| base | `Ruby Lifeshrine Loop` |
| base | `Searing Gorge` |
| base | `Secrets of Azeroth (EU)` |
| base | `Secrets of Azeroth (KR)` |
| base | `Secrets of Azeroth (US)` |
| base | `Show Date Completed Time` |
| base | `Show Date Completed Time Desc` |
| base | `Show Other Faction Warband as Completed` |
| base | `Show Other Faction Warband as Completed Desc` |
| base | `Siege on Dragonbane Keep: Active` |
| base | `Siege on Dragonbane Keep: Gathering` |
| base | `Skoldus Hall` |
| base | `Soon` |
| base | `Soulforges` |
| base | `Spreading the Light` |
| base | `Stormheim` |
| base | `Sundapple Copse Circuit` |
| base | `Superbloom: Active` |
| base | `Superbloom: Next` |
| base | `The Azure Span Slalom` |
| base | `The Azure Span Sprint` |
| base | `The Big Dig: Active` |
| base | `The Big Dig: Next` |
| base | `The Big Dig: Soon` |
| base | `the event name with run time` |
| base | `The Flowing Forest Flight` |
| base | `The Iron Tide` |
| base | `The Shattering` |
| base | `The Vakthros Ascent` |
| base | `Time Rift: Active` |
| base | `Time Rift: Next` |
| base | `Time Rift: Starting Soon` |
| base | `Titan Lockdown: Soon` |
| base | `Titan Lockdown: Starting Soon` |
| base | `Tutorial` |
| base | `Tutorial Desc` |
| base | `Uktulut Coaster` |
| base | `Upper Reaches` |
| base | `Val'sharah` |
| base | `Vaults of Atal'Utek` |
| base | `Vendor` |
| base | `View Tutorial` |
| base | `Waking Shores` |
| base | `Wild Preserve Circuit` |
| base | `Wild Preserve Slalom` |
| base | `Wingrest Roundabout` |
| base | `Worldsoul Memory` |
| base | `WoW's 18th Anniversary` |
| base | `WoW's 19th Anniversary` |
| base | `WoW's 21st Anniversary` |
| base | `Zaqali Ruin Investigation: Soon` |
| base | `Zaqali Ruin Investigation: Starting Soon` |
| Plugins | `Alert System Overwrite Desc` |