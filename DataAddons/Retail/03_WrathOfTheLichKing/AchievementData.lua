local Ach = KrowiAF.Ach
local faction = KrowiAF.Enum.Faction

KrowiAF.AchievementData["03_00_02"] = {
	Ach(158):HousingDecor(3894):IsPvP(), -- Me and the Cappin' Makin' it Happen
	Ach(167):HousingDecor(3887):IsPvP(), -- Warsong Gulch Veteran
	Ach(200):HousingDecor(3886):IsPvP(), -- Persistent Defender
	Ach(212):HousingDecor(3898):IsPvP(), -- Storm Capper
	Ach(213):HousingDecor(3899):IsPvP(), -- Stormtrooper
	Ach(221):HousingDecor(3895):IsPvP(), -- Alterac Grave Robber
	Ach(222):HousingDecor(3897):IsPvP(), -- Tower Defense
	Ach(229):HousingDecor(3885):IsPvP(), -- The Grim Reaper
	Ach(231):HousingDecor(3884):IsPvP(), -- Wrecking Ball
	Ach(411), -- Murky
	Ach(412), -- Murloc Costume
	Ach(414), -- Tyrael's Hilt
	Ach(415), -- Big Blizzard Bear
	Ach(418):PvP(2), -- Merciless Gladiator
	Ach(419):PvP(3), -- Vengeful Gladiator
	Ach(420):PvP(4), -- Brutal Gladiator
	Ach(546), -- Safe Deposit
	Ach(611):IsPvP():FactionSplit(faction.Alliance, 616):Obtainable("Before", "Version", {9, 0, 1}):Obtainable("From", "Date", {2021, 12, 17}), -- Bleeding Bloodhoof
	Ach(662), -- Collector's Edition: Mini-Diablo
	Ach(663), -- Collector's Edition: Panda
	Ach(664), -- Collector's Edition: Zergling
	Ach(665), -- Collector's Edition: Netherwhelp
	Ach(683), -- Collector's Edition: Frost Wyrm Whelp
	Ach(714):Title():IsPvP():AutoFactionSplit(faction.Horde, 907), -- The Conqueror / Justicar
	Ach(762):Title():AutoFactionSplit(faction.Horde, 948), -- Ambassador of the Horde / Alliance
	Ach(938):HousingDecor(4839), -- The Snows of Northrend
	Ach(940):HousingDecor(4841), -- The Green Hills of Stranglethorn
	Ach(957):Obtainable("Before", "Version", {4, 0, 1}):Anniv20(), -- Hero of the Zandalar Tribe
	Ach(1153):HousingDecor(3896):IsPvP(), -- Overly Defensive
	Ach(1157):HousingDecor(3893):IsPvP(), -- Duel-icious
	Ach(1436):Obtainable("Before", "Date", {2019, 6, 11}), -- Friends In High Places
	Ach(2398):Obtainable("From", "Date", {2008, 11, 23}, "Until", "Date", {2008, 12, 7}), -- WoW's 4th Anniversary
	Ach(2456):Obtainable("From", "Date", {2008, 10, 22}, "Until", "Date", {2008, 11, 4}), -- Vampire Hunter
}

KrowiAF.AchievementData["03_02_00"] = {
	Ach(3536), -- The Marine Marine
	Ach(3618):IsPvP():Obtainable("From", "Date", {2013, 8, 21}, "Until", "Date", {2013, 8, 25}), -- Murkimus the Gladiator
	Ach(3636):Obtainable("From", "Date", {2009, 10, 19}, "Until", "Date", {2009, 11, 24}), -- Jade Tiger
	Ach(3896):Obtainable("From", "Date", {2009, 10, 1}, "Until", "Date", {2010, 2, 28}), -- Onyx Panther
}

KrowiAF.AchievementData["03_02_02"] = {
	Ach(4400):Obtainable("From", "Date", {2009, 11, 22}, "Until", "Date", {2009, 12, 6}), -- WoW's 5th Anniversary
	Ach(4405):HousingDecor(1674), -- More Dots! (25 player)
}

KrowiAF.AchievementData["03_03_05"] = {
	Ach(4824), -- Collector's Edition: Mini Thor
}