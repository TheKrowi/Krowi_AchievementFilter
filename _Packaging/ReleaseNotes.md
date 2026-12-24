### Added
- Event Timeline, a window with the coming hours of every repeating event whose times the addon knows and the holidays on or near, with their achievements; open it with the clock button at the top of the achievement window, a side button's right-click menu, the options, Shift + Left click on the minimap icon, /kaftimeline or a key binding; Shift + Left click on a Curse Surge puts a map pin on its place; a Curse Surge whose boss is down shows as over while you are on The Coiled Isle
- Open Collections Journal setting for the right-click menu's Transmog Sets, to print the set's link in chat instead of opening the window
- Report Obtainability in the right-click menu, to tell us whether an achievement can still be earned through a filled-in GitHub issue or a CurseForge comment; achievements we are not sure about say so in their tooltip

### Changed
- Logging in now takes less time and the addon uses less memory, more so the more characters you have
- Your saved data is converted the first time you log in with this version, and older versions of the addon can no longer read it
- Deleting a character in the Data Manager now also removes it from the Watch List
- A filter change, a sort by Completion or Points and the data load after login now leave far less memory to clean up, so the addon's memory figure climbs less
- Event reminders no longer remind you before the Community Feast, Time Rifts, the Superbloom, the Big Dig and Siege on Dragonbane Keep start; the Event Timeline shows when they come
- With BetterWardrobe on Mists, transmog links in chat now work as they do without this addon
- Progress bars now show achievements you can earn later in orange, apart from those you can no longer earn in red; the category, Summary and world map tooltips say how many of each
- The Data Manager is now a section of the options window, under Achievement window, and clicking the achievement points still opens it; the help pane explains each column
- Ignoring a character in the Data Manager now deletes only its saved progress; its earned dates and points stay
- The Data Manager's own window is gone, and with it its Remember position, Reset position and scroll speed settings
- Krowi_Options library updated to 2.2
- Clear all on the Watch List and Include all on Excluded now ask first
- Copy From and Reset Profile now ask first, as Delete a Profile does
- The Watch List and Excluded options are now translated in Spanish, Italian, Portuguese and Korean
- Traditional Chinese is now complete, and old raids and dungeons go by the game's own names in Chinese
- Brazilian Portuguese is now complete, plugin options and old raid names on Mists included
- Spanish (Spain) and Spanish (Latin America) are now complete, plugin options and old raid names on Mists included
- Italian is now complete, plugin options and old raid names on Mists included
- Korean is now complete, plugin options and old raid names on Mists included
- Logging in and reloading now load only the English texts and those of your own language, which takes less time

### Fixed
- A new or reset options profile now starts with the addon's Achievements tab first and on the menu bar's achievement button, as a new install does
- In English, the "Not earned by:" line in the achievement tooltip shows the characters' names again
- The tooltip line of an achievement you could earn after the end of a patch is now translated
- On Mists, the PvP and Specials tabs now list the Mists of Pandaria achievements that showed in no category, such as Deepwind Gorge, Silvershard Mines, Temple of Kotmogu and Realm First! Level 90
- Include all on Excluded no longer reads "Clear all" in Chinese
- German, French and Russian texts that said something else now read right, such as Paste to Chat, the Warband header color and the week ranges of a season
- Old raid and dungeon names on Classic go by the game's own names in German and Russian, without a trailing space in German
- Several Chinese option texts say what the option does again, such as the calendar button's horizontal and vertical position in Traditional Chinese, which were swapped
- The Wowhead link in the right-click menu opens the Mists of Pandaria Classic page on Mists
- Achievements with meta criteria or progress bars on Blizzard's own Achievements tab no longer show extra empty space below them on Mists
- Switching tabs in the Character or Friends window no longer resizes the achievement window on Titan Reforged
- The Data Manager's list keeps its sort and no longer shows a character after it is deleted
- The character you are logged in with can no longer be deleted in the Data Manager
- The Export to CSV button on the Debug page now says what it does, instead of "Export to CSV Desc"
- Blizzard's calendar no longer jumps back to the current month when you leave an instance with it open
- Time Limited no longer misses the current holiday's achievements after logging in inside an instance
- Required for no longer stays missing from an achievement's tooltip and right-click menu until a reload when it was first hovered or right-clicked right after logging in
- Search leaves excluded achievements out again while Exclude Excluded achievements is on
- The back and forward arrows now move with the categories list instead of covering it when Categories width offset is set wider
- With Earned By set to Character only, the category bars, the Summary and the world map button count only what this character earned, and Sort By Completion follows it
- Changing Earned By now updates the category bars and the Summary right away
- With Search Criteria on, a search matches the whole text typed, and the results come sorted by name
- With Only search filtered achievements on, a search no longer gives an error for an achievement that is in no category
- Collapse Chain works again in categories that ignore the faction filter
- Picking a Sort By no longer leaves other tabs' category bars with old numbers
- Switching, copying or resetting the settings profile now applies the new profile to the achievement window at once: its size, whether it can be moved, the scroll speeds, the minimap and world map icons and the achievement row icons no longer wait for a reload
- Show Sub Categories, Ignore Filters and Show Excluded Category no longer give an error right after logging in; a chat line says the change shows once loading is done
- Switching, copying or resetting the settings profile right after logging in no longer gives an error
- The Open Current Zone key now says the addon is still loading when pressed right after logging in
- Points, Uncategorized, saved progress and Required for stay complete when one achievement gives an error at login
- A feature that gives an error at login now stays off completely, and its help page asks you to report it
- The transmog sets section of the achievement tooltip no longer stays on "Collecting data" for a set the game does not know
- Event reminders no longer remind you of the same event twice when you open the achievement window or the world map right after logging in
- Lil' Frostwing, the Aqir Invasions, past seasons' Hero achievements, Gladiator: Midnight Season 1, Safe Deposit, the Flightstone achievements, Plunderstorm and other achievements you can no longer earn now show as such

### Changed (108.1)
- The GW2_UI skin now needs GW2_UI 12.0.0 or later
- With GW2_UI 13.1.0 or later, event reminder pop-ups show GW2_UI's flare behind their icon
- Krowi_Menu library updated to 2.3

### Fixed (108.1)
- Pressing the up or down arrow key in the search box before searching no longer gives an error
- GW2_UI: the skin keeps working with GW2_UI 13.1.0
- GW2_UI: the progress bar in tooltips has its background and border again