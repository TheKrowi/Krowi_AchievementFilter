### Changed
- The addon no longer loads three Ace3 libraries it stopped using (AceTimer, AceSerializer and AceEvent)
- The Data Manager's export, import and log boxes use the game's own text box, and the addon no longer loads AceGUI
- The addon no longer loads AceConfig and AceDBOptions
- Your settings move to the addon's own new format the first time you log in with this version; they carry over on their own, and the old saved settings are removed once the move is checked
- The Advanced settings (debug info, trace info, taint diagnostics, map info and the placeholders filter) are now the same on every character and no longer change with the profile
- The search options now follow the filter profile
- The addon no longer loads AceDB

### Added (107.1)
- The Giant of Greenthistle Wood in Talebound's Bosses, added to the game when 12.1.7 went live

### Changed (107.1)
- Krowi_PopupDialog library updated to 2.1
- Traveling Raven in Talebound now uses the game's own name in Spanish (Spain), Italian, Korean and Chinese
- The achievement window opened right after logging in no longer asks to be reopened; it fills itself once loading is done

### Fixed (107.1)
- Bleeding Bloodhoof shows as obtainable again on Retail
- An error in one piece of the addon's data no longer leaves the achievement window without categories; the rest loads
- Watching or excluding an achievement, the world map button and Show all results no longer give an error right after logging in; a chat line says the addon is still loading
- The Data Manager's import no longer gives an error on text that is not an export; a popup says so
- Importing a character that is already in the Data Manager's list now asks before replacing it, and the character you are logged in with can no longer be imported over itself
- An imported character now keeps every achievement it earned, not only those the importing character also earned