local Ach = KrowiAF.Ach
local faction = KrowiAF.Enum.Faction

KrowiAF.AchievementData["12_00_00"] = {
	Ach(41287), -- Windrunner Spire
	Ach(41288), -- Heroic: Windrunner Spire
	Ach(41291), -- Mythic: Windrunner Spire
	Ach(41802), -- Eversong In Reprise
	Ach(41803):Other(), -- For Zul'Aman!
	Ach(41804), -- One Does Not Simply Walk Into Harandar
	Ach(41805), -- Arator's Journey
	Ach(41806), -- Breaching the Voidstorm
	Ach(41960), -- Murder Row
	Ach(41961), -- Heroic: Murder Row
	Ach(41962), -- Mythic: Murder Row
	Ach(42045), -- Midnight
	Ach(42117), -- The War of Light and Shadow
	Ach(42278), -- The Empty Cradle
	Ach(42283):Other(), -- Abundance: Azeroth Runs on Dundun
	Ach(42300):Mount(2608):Title():Obtainable("Before", "Version", {12, 0, 1}), -- Two Minutes to Midnight
	Ach(42328):Other(), -- One Warband Mentor: Midnight
	Ach(42329):Other(), -- Two Warband Mentors: Midnight
	Ach(42330):Other(), -- Three Warband Mentors: Midnight
	Ach(42331):Other(), -- Four Warband Mentors: Midnight
	Ach(42332):Other(), -- Five Warband Mentors: Midnight
	Ach(42528):RemixBronze():Obtainable("Event", 1640), -- Explore Highmountain
	Ach(42535):RemixBronze():Obtainable("Event", 1640), -- Explore Eredath
	Ach(42560):RemixBronze():Obtainable("Event", 1640), -- Explore Antoran Wastes
	Ach(42573):RemixBronze():Obtainable("Event", 1640), -- Explore Val'Sharah
	Ach(42575):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Antoran Wastes
	Ach(42577):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Suramar
	Ach(42579):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Highmountain
	Ach(42580):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Val'Sharah
	Ach(42588):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Krokuun
	Ach(42591):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Krokuun
	Ach(42606):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Stormheim
	Ach(42608):RemixBronze():Obtainable("Event", 1640), -- Explore Stormheim
	Ach(42620):RemixBronze():Obtainable("Event", 1640), -- Explore Krokuun
	Ach(42626):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Eredath
	Ach(42631):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Antoran Wastes
	Ach(42634):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Highmountain
	Ach(42640):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Stormheim
	Ach(42646):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Eredath
	Ach(42650):RemixBronze():Obtainable("Event", 1640), -- Elusive Foes: Suramar
	Ach(42665):RemixBronze():Obtainable("Event", 1640), -- Explore Suramar
	Ach(42668):RemixBronze():Obtainable("Event", 1640), -- Hidden Treasures: Val'Sharah
	Ach(42701), -- Prey: Normal Mode III
	Ach(42702), -- Prey: Hard Mode III
	Ach(42703):Mount(2771), -- Prey: Nightmare Mode III
	Ach(42767):Other():PvE(17), -- Veteran of the Dawn
	Ach(42768):Other():PvE(17), -- Champion of the Dawn
	Ach(42769):Other():PvE(17), -- Hero of the Dawn
	Ach(42770):PvE(17), -- Myth of the Dawn
	Ach(42786):HousingDecor(15411), -- Leatherworking at Midnight
	Ach(42787):HousingDecor(15405), -- Enchanting at Midnight
	Ach(42788):HousingDecor(15402), -- Alchemizing at Midnight
	Ach(42789):HousingDecor(15410), -- Jewelcrafting at Midnight
	Ach(42790):HousingDecor(15458), -- Skinning at Midnight
	Ach(42791):HousingDecor(15457), -- Mining at Midnight
	Ach(42792):HousingDecor(15403), -- Blacksmithing at Midnight
	Ach(42793):HousingDecor(15408), -- Herbalism at Midnight
	Ach(42794):HousingDecor(15459), -- Tailoring at Midnight
	Ach(42795):HousingDecor(15404), -- Cooking at Midnight
	Ach(42796):HousingDecor(15409), -- Inscribing at Midnight
	Ach(42797):HousingDecor(15407), -- Fishing at Midnight
	Ach(42798):HousingDecor(15406), -- Engineering at Midnight
	Ach(60888), -- Pushing My Buttons
	Ach(60891), -- The Crimson Rogue
	Ach(60942), -- Aquatic Battler of Northrend
	Ach(60943), -- Critter Battler of Northrend
	Ach(60944), -- Dragonkin Battler of Northrend
	Ach(60948), -- Elemental Battler of Northrend
	Ach(60949), -- Flying Battler of Northrend
	Ach(60950), -- Humanoid Battler of Northrend
	Ach(60951), -- Beast Battler of Northrend
	Ach(60952), -- Magic Battler of Northrend
	Ach(60953), -- Mechanical Battler of Northrend
	Ach(60954), -- Undead Battler of Northrend
	Ach(60956):Pet(4475), -- Family Battler of Northrend
	Ach(61028), -- Undead Battler of Eastern Kingdoms
	Ach(61029), -- Aquatic Battler of Eastern Kingdoms
	Ach(61030), -- Beast Battler of Eastern Kingdoms
	Ach(61031), -- Critter Battler of Eastern Kingdoms
	Ach(61032), -- Dragonkin Battler of Eastern Kingdoms
	Ach(61033), -- Elemental Battler of Eastern Kingdoms
	Ach(61034), -- Flying Battler of Eastern Kingdoms
	Ach(61035), -- Humanoid Battler of Eastern Kingdoms
	Ach(61036), -- Magic Battler of Eastern Kingdoms
	Ach(61037), -- Mechanical Battler of Eastern Kingdoms
	Ach(61040):Pet(3519), -- Family Battler of Eastern Kingdoms
	Ach(61041), -- Aquatic Battler of Kalimdor
	Ach(61042), -- Beast Battler of Kalimdor
	Ach(61043), -- Critter Battler of Kalimdor
	Ach(61044), -- Dragonkin Battler of Kalimdor
	Ach(61045), -- Elemental Battler of Kalimdor
	Ach(61046), -- Flying Battler of Kalimdor
	Ach(61047), -- Humanoid Battler of Kalimdor
	Ach(61048), -- Magic Battler of Kalimdor
	Ach(61049), -- Mechanical Battler of Kalimdor
	Ach(61050), -- Undead Battler of Kalimdor
	Ach(61051):Pet(4913), -- Family Battler of Kalimdor
	Ach(61052):Title(), -- Dust 'Em Off
	Ach(61081), -- Share a Drink
	Ach(61082), -- Old Soldiers
	Ach(61083), -- Highly Decorated
	Ach(61091):Pet(4910), -- Midnight Safari
	Ach(61094):Toy(), -- Old World Family Battler
	Ach(61177):AutoFactionSplit(faction.Alliance, 61178):Title():PvP(41), -- Galactic Marshal / Warlord: Midnight Season 1
	Ach(61179):Title():PvP(41), -- Galactic Legend: Midnight Season 1
	Ach(61180):Title():PvP(41), -- Galactic Gladiator: Midnight Season 1
	Ach(61181):Title():PvP(41), -- Combatant I: Midnight Season 1
	Ach(61182):PvP(41), -- Combatant II: Midnight Season 1
	Ach(61183):Title():PvP(41), -- Challenger I: Midnight Season 1
	Ach(61184):PvP(41), -- Challenger II: Midnight Season 1
	Ach(61185):Title():PvP(41), -- Rival I: Midnight Season 1
	Ach(61186):PvP(41), -- Rival II: Midnight Season 1
	Ach(61187):Title():PvP(41), -- Duelist: Midnight Season 1
	Ach(61188):Title():PvP(41), -- Gladiator: Midnight Season 1
	Ach(61190):Title():Toy():PvP(41), -- Legend: Midnight Season 1
	Ach(61194):Title():Toy():PvP(41), -- Strategist: Midnight Season 1
	Ach(61195):AutoFactionSplit(faction.Alliance, 61196):PvP(41), -- Hero of the Alliance / Horde: Galactic
	Ach(61197):Title():PvP(41), -- Elite: Midnight Season 1
	Ach(61198):Title():PvP(41), -- Battle Mender: Midnight Season 1
	Ach(61199):Toy():PvP(41), -- Solo Shuffle Medic: Midnight
	Ach(61200):Toy():PvP(41), -- Battleground Blitz Medic: Midnight
	Ach(61212), -- Magisters' Terrace
	Ach(61213), -- Heroic: Magisters' Terrace
	Ach(61214), -- Mythic: Magisters' Terrace
	Ach(61219), -- No Time to Paws
	Ach(61221):IsPvP(), -- Tour of Duty: Eversong Woods
	Ach(61222):IsPvP(), -- Tour of Duty: Zul'Aman
	Ach(61223):IsPvP(), -- Tour of Duty: Harandar
	Ach(61224):IsPvP(), -- Tour of Duty: Voidstorm
	Ach(61225):IsPvP(), -- Investigating the Rise
	Ach(61226):IsPvP(), -- Uprising
	Ach(61227):IsPvP(), -- Entering the Void
	Ach(61228):IsPvP(), -- Embracing the Void
	Ach(61229):IsPvP(), -- Dedication in the Void
	Ach(61230):IsPvP(), -- Remains in the Rise
	Ach(61231):IsPvP(), -- Midnight Loot
	Ach(61232):IsPvP(), -- Midnight Treasures
	Ach(61233):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 12
	Ach(61234):IsPvP(), -- Hunt in the Night
	Ach(61235):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 13
	Ach(61236):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 14
	Ach(61237):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 15
	Ach(61238):IsPvP(), -- Midnight Bounty
	Ach(61239):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 16
	Ach(61240):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 17
	Ach(61241):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 18
	Ach(61242):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 19
	Ach(61243):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 20
	Ach(61244):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 21
	Ach(61245):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 22
	Ach(61246):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 23
	Ach(61247):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 24
	Ach(61248):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 25
	Ach(61249):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 26
	Ach(61250):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 27
	Ach(61251):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 28
	Ach(61252):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 29
	Ach(61253):KeystoneResilience():PvE(17), -- Midnight Season 1: Resilient Keystone 30
	Ach(61254):PvE(17), -- Midnight Keystone Explorer: Season One
	Ach(61255):Title():PvE(17), -- Midnight Keystone Conqueror: Season One
	Ach(61256):Mount(2733):PvE(17), -- Midnight Keystone Master: Season One
	Ach(61257):PvE(17), -- Midnight Keystone Hero: Season One
	Ach(61258):Mount(2734):PvE(17), -- Midnight Keystone Legend: Season One
	Ach(61259):Title():PvE(17), -- Umbral Hero: Midnight Season One
	Ach(61262):Teleport():PvE(17), -- Keystone Hero: Windrunner Spire
	Ach(61263):Mount(2912), -- Treasures of Harandar
	Ach(61264):HousingDecor(15501), -- Leaf None Behind
	Ach(61265):IsPvP(), -- Spectral Capture
	Ach(61266):IsPvP(), -- Spectral Stocker
	Ach(61267):Teleport():PvE(17), -- Keystone Hero: Magisters' Terrace
	Ach(61268):Teleport():PvE(17), -- Keystone Hero: Nexus-Point Xenas
	Ach(61269):Teleport():PvE(17), -- Keystone Hero: Maisara Caverns
	Ach(61270):Teleport():PvE(17), -- Keystone Hero: Seat of the Triumvirate
	Ach(61271):Teleport():PvE(17), -- Keystone Hero: Pit of Saron
	Ach(61272):Teleport():PvE(17), -- Keystone Hero: Skyreach
	Ach(61344):Title(), -- Chronicler of the Haranir
	Ach(61346), -- We Will, In Fact, See It Again
	Ach(61366), -- The Voidspire
	Ach(61367), -- March on Quel'Danas
	Ach(61368), -- Heroic: The Voidspire
	Ach(61369), -- Heroic: March on Quel'Danas
	Ach(61370), -- Mythic: The Voidspire
	Ach(61371), -- Mythic: March on Quel'Danas
	Ach(61372), -- Mythic: Imperator Averzian
	Ach(61373), -- Mythic: Vorasius
	Ach(61374), -- Mythic: Fallen-King Salhadaar
	Ach(61375), -- Mythic: Vaelgor & Ezzorak
	Ach(61376), -- Mythic: Lightblinded Vanguard
	Ach(61377):Title(), -- Mythic: Crown of the Cosmos
	Ach(61378), -- Mythic: Belo'ren, Child of Al'ar
	Ach(61379):Title(), -- Mythic: Midnight Falls
	Ach(61380):Mount(2831), -- Glory of the Midnight Raider
	Ach(61381), -- Eggsistential Crisis
	Ach(61386), -- Prey: Normal Mode II
	Ach(61387), -- Prey: Normal Mode I
	Ach(61388), -- Prey: Hard Mode II
	Ach(61389), -- Prey: Hard Mode I
	Ach(61391), -- Prey: Nightmare Mode II
	Ach(61392), -- Prey: Nightmare Mode I
	Ach(61430):Obtainable("Before", "Version", {12, 0, 1}), -- Crunching for Cultists
	Ach(61438), -- Thalassian Profession Master
	Ach(61439), -- Thalassian Artisan
	Ach(61440):Transmog(), -- Thalassian Polymath
	Ach(61441), -- Working WAY Past Midnight
	Ach(61443):Transmog():PvP(41), -- Galactic Weapons of Conquest
	Ach(61446):Title():IsPvP(), -- Slayer's Mastery
	Ach(61447):IsPvP(), -- Partake in the Rise
	Ach(61448):IsPvP(), -- Frequent the Rise
	Ach(61449):IsPvP(), -- Customary Rise
	Ach(61450):PvP(41), -- Galactic Gladiator's Goredrake
	Ach(61452), -- Sojourner of Zul'Aman
	Ach(61453), -- Making an Amani Out of You
	Ach(61454), -- Falling Between The Quacks
	Ach(61455), -- Shadowpine Scattered
	Ach(61464):IsPvP(), -- Spark in the Night
	Ach(61465):IsPvP(), -- Spark in the Night
	Ach(61487), -- Chimaerus, the Undreamt God
	Ach(61488), -- Heroic: Chimaerus, the Undreamt God
	Ach(61489):Title(), -- Mythic: Chimaerus, the Undreamt God
	Ach(61490):Transmog():PvE(17), -- Midnight Season 1: Champion of the Dawn
	Ach(61491):PvE(17), -- Ahead of the Curve: Chimaerus, the Undreamt God
	Ach(61492):PvE(17), -- Cutting Edge: Chimaerus, the Undreamt God
	Ach(61506):AlliedRace(), -- Allied Race: Haranir
	Ach(61507):HousingDecor(11470), -- A Bloody Song
	Ach(61508), -- Voidscar Arena
	Ach(61509), -- Heroic: Voidscar Arena
	Ach(61510), -- Mythic: Voidscar Arena
	Ach(61514), -- It's Treason Then
	Ach(61519):Transmog():PvE(17), -- Midnight Season 1: Catalyst Unbound
	Ach(61520), -- Explore Harandar
	Ach(61565):Pet(4459), -- War Within Dungeon Hero
	Ach(61566), -- Glory of the War Within Hero
	Ach(61567):Pet(4803), -- Midnight Dungeon Hero
	Ach(61568), -- Glory of the Midnight Hero
	Ach(61574):HousingDecor(15494), -- Legends Never Die
	Ach(61576), -- Eversong Woods Glyph Hunter
	Ach(61581), -- Zul'Aman Glyph Hunter
	Ach(61582), -- Harandar Glyph Hunter
	Ach(61583), -- Voidstorm Glyph Hunter
	Ach(61584):Mount(2756), -- Midnight Glyph Hunter
	Ach(61585), -- You Conduit!
	Ach(61586):IsPvP(), -- Galactic Gala
	Ach(61587):PvE(17), -- Keystone Victor: Magisters' Terrace (Midnight)
	Ach(61588):PvE(17), -- Keystone Victor: Maisara Caverns
	Ach(61589):PvE(17), -- Keystone Victor: Nexus-Point Xenas
	Ach(61590):PvE(17), -- Keystone Victor: Windrunner Spire
	Ach(61591):PvE(17), -- Keystone Victor: Algeth'ar Academy
	Ach(61592):PvE(17), -- Keystone Victor: Pit of Saron
	Ach(61593):PvE(17), -- Keystone Victor: Seat of the Triumvirate
	Ach(61594):PvE(17), -- Keystone Victor: Skyreach
	Ach(61624):PvE(17), -- Ahead of the Curve: Crown of the Cosmos
	Ach(61625):PvE(17), -- Cutting Edge: Crown of the Cosmos
	Ach(61626):PvE(17), -- Ahead of the Curve: Midnight Falls
	Ach(61627):PvE(17), -- Cutting Edge: Midnight Falls
	Ach(61635), -- Voidspire: Weapons of the Void
	Ach(61636), -- Voidspire: Fanatics of the Light
	Ach(61637), -- Voidspire: Crown of the Cosmos
	Ach(61638), -- Den of Nalorakk
	Ach(61639), -- Maisara Caverns
	Ach(61640), -- Nexus-Point Xenas
	Ach(61641), -- The Blinding Vale
	Ach(61642), -- Heroic: Den of Nalorakk
	Ach(61643), -- Mythic: Den of Nalorakk
	Ach(61644), -- Heroic: Maisara Caverns
	Ach(61645), -- Mythic: Maisara Caverns
	Ach(61646), -- Heroic: Nexus-Point Xenas
	Ach(61647), -- Mythic: Nexus-Point Xenas
	Ach(61648), -- Heroic: The Blinding Vale
	Ach(61649), -- Mythic: The Blinding Vale
	Ach(61678), -- Midnight Superior
	Ach(61679), -- Midnight Epic
	Ach(61681):Other(), -- Abundance: You Should See Him in a Crown
	Ach(61706), -- Herald of the Goddess
	Ach(61707), -- Delver of the Depths: Midnight
	Ach(61708), -- Delver of the Depths II: Midnight
	Ach(61709), -- Delver of the Depths III: Midnight
	Ach(61710), -- Delver of the Depths IV: Midnight
	Ach(61711), -- Midnight Delver Damage Dealer
	Ach(61712), -- Midnight Delver Damage Dealer II
	Ach(61713), -- Midnight Delver Damage Dealer III
	Ach(61714), -- Midnight Delver Healer
	Ach(61715), -- Midnight Delver Healer II
	Ach(61716), -- Midnight Delver Healer III
	Ach(61717), -- Midnight Delver Tank
	Ach(61718), -- Midnight Delver Tank II
	Ach(61719), -- Midnight Delver Tank III
	Ach(61720), -- Midnight Delver
	Ach(61721):Transmog(), -- Midnight Delver II
	Ach(61722), -- Curio Enthusiast: Midnight
	Ach(61723), -- Curio Fanatic: Midnight
	Ach(61724), -- The Grudge Pit Stories
	Ach(61725), -- Parhelion Plaza Stories
	Ach(61726), -- Collegiate Calamity Stories
	Ach(61727), -- The Shadow Enclave Stories
	Ach(61728), -- The Darkway Stories
	Ach(61729), -- Atal'Aman Stories
	Ach(61730), -- Twilight Crypts Stories
	Ach(61731), -- The Gulf of Memory Stories
	Ach(61732), -- Sunkiller Sanctum Stories
	Ach(61733), -- Shadowguard Point Stories
	Ach(61734):Other(), -- Midnight Delves: Endgame
	Ach(61739), -- Sojourner of Harandar
	Ach(61741), -- Delve Loremaster: Midnight
	Ach(61796):PvE(17), -- Midnight: Journey's End (Season 1)
	Ach(61797):Transmog():PvE(17), -- My Shady Nemesis
	Ach(61798):Title():PvE(17), -- Lighting the Dark
	Ach(61799):Mount(2842):PvE(17), -- Let Me Solo Him: Nullaeus
	Ach(61800):Other():PvE(17), -- Midnight Delves: Tier 4 (Season 1)
	Ach(61801):Other():PvE(17), -- Midnight Delves: Tier 5 (Season 1)
	Ach(61802):Other():PvE(17), -- Midnight Delves: Tier 6 (Season 1)
	Ach(61803):Other():PvE(17), -- Midnight Delves: Tier 7 (Season 1)
	Ach(61804):Other():PvE(17), -- Midnight Delves: Tier 8 (Season 1)
	Ach(61805):Other():PvE(17), -- Midnight Delves: Tier 9 (Season 1)
	Ach(61806):Other():PvE(17), -- Midnight Delves: Tier 10 (Season 1)
	Ach(61807):Title():PvE(17), -- Midnight Delves: Tier 11 (Season 1)
	Ach(61808):Title():PvE(17), -- Fabled Let Me Solo Him: Nullaeus
	Ach(61809):Other():PvE(17), -- Adventurer of the Dawn
	Ach(61832):Other(), -- Midnight Delves: Tier 1
	Ach(61835):Other(), -- Midnight Delves: Tier 2
	Ach(61836), -- Midnight Delves: Tier 3
	Ach(61839):Transmog(), -- Midnight Pathfinder
	Ach(61843), -- Quel'Dressed
	Ach(61854), -- The Midnight Explorer
	Ach(61855), -- Explore Eversong Woods
	Ach(61856), -- Explore Zul'Aman
	Ach(61857), -- Explore Voidstorm
	Ach(61858):Transmog(), -- Light of the Party
	Ach(61859), -- Midnight Flight Master
	Ach(61860), -- From The Cradle to the Grave
	Ach(61861), -- Oh, No You Don't!
	Ach(61863), -- Atal'Aman Discoveries
	Ach(61864), -- Sojourner of Voidstorm
	Ach(61892), -- The Shadow Enclave Discoveries
	Ach(61893), -- Parhelion Plaza Discoveries
	Ach(61894), -- Collegiate Calamity Discoveries
	Ach(61895), -- The Darkway Discoveries
	Ach(61896), -- Twilight Crypts Discoveries
	Ach(61897), -- The Grudge Pit Discoveries
	Ach(61898), -- The Gulf of Memory Discoveries
	Ach(61899), -- Sunkiller Sanctum Discoveries
	Ach(61900), -- Shadowguard Point Discoveries
	Ach(61901):Title(), -- Midnight: Leave No Treasure Unfound
	Ach(61906):Mount(2773), -- Glory of the Midnight Delver
	Ach(61910):Title(), -- Mrglgrgl of Grglmrgl
	Ach(61911), -- Ready, Set, Snap!
	Ach(61912), -- Anchoring the Defense
	Ach(61913), -- A Singular Problem
	Ach(61916):Other(), -- Rage of the Ren'dorei
	Ach(61917), -- "Hold aggro, I got this"
	Ach(61922), -- Ninety Percent is Good Enough
	Ach(61936), -- Aura Farming
	Ach(61937), -- Abundance: Artisan of Mausoloa
	Ach(61938), -- Abundance: Artisan of Loaknit
	Ach(61939), -- Abundance: Artisan of Floaret
	Ach(61940), -- Abundance: Artisan of Loanite
	Ach(61941), -- Abundance: Acolyte of a Glorious Entity
	Ach(61942):Transmog(), -- Heritage of the Haranir
	Ach(61943), -- Abundance: Prosperous Plentitude!
	Ach(61953):IsPvP(), -- Putting in the Practice
	Ach(61954):IsPvP(), -- Putting in the Practice
	Ach(61955):IsPvP(), -- Putting in the Practice
	Ach(61956):IsPvP(), -- Putting in the Practice
	Ach(61957), -- Sojourner of Eversong Woods
	Ach(61958):AutoFactionSplit(faction.Alliance, 61959):IsPvP(), -- Focused Target
	Ach(61960):Pet(5012), -- Treasures of Eversong Woods
	Ach(61961), -- Runestone Rush
	Ach(62057), -- Midnight: The Highest Peaks
	Ach(62058), -- Hungry Hungry Hatchlings
	Ach(62096):AutoFactionSplit(faction.Horde, 62103):Mount(2917), -- Insurmountable Collection
	Ach(62104), -- Midnight Lore Hunter
	Ach(62105), -- Lysikas Would Be Proud
	Ach(62106), -- The Only Winning Move Is Not To Play
	Ach(62107):IsPvP(), -- Mandatory Training
	Ach(62108):IsPvP(), -- Training with Patience
	Ach(62109):IsPvP(), -- Training with Patience
	Ach(62110):Transmog(), -- Loremaster of Midnight
	Ach(62111):IsPvP(), -- Boots on the Ground: Arathi Basin
	Ach(62112):IsPvP(), -- Boots on the Ground: Battle for Gilneas
	Ach(62113):IsPvP(), -- Boots on the Ground: Silvershard Mines
	Ach(62114):IsPvP(), -- Learning the Landscape: Arathi Basin
	Ach(62115):IsPvP(), -- Learning the Landscape: Battle for Gilneas
	Ach(62116):IsPvP(), -- Learning the Landscape: Silvershard Mines
	Ach(62117):Other(), -- Abyss Anglers: Finnow Chum
	Ach(62118):Other(), -- Abyss Anglers: Plecofin Bait
	Ach(62119):Other(), -- Abyss Anglers: Murkskimmer Meat
	Ach(62120), -- Altar of Blessings: The Penitent Troll
	Ach(62121), -- Altar of Blessings: Sacred Buffet Devotee
	Ach(62122):HousingDecor(15573), -- Tallest Tree in the Forest
	Ach(62125):Toy(), -- Treasures of Zul'Aman
	Ach(62126):Toy(), -- Treasures of Voidstorm
	Ach(62130):HousingDecor(15757), -- The Ultimate Predator
	Ach(62133), -- Thrill of the Chase
	Ach(62134):IsPvP(), -- The Deadliest of Prey
	Ach(62135):IsPvP(), -- Now It's A Party
	Ach(62136):IsPvP(), -- I'm Good At What I Do
	Ach(62137), -- I'm Not Trapped In Here With You
	Ach(62138), -- You're Trapped In Here With Me
	Ach(62139), -- Midnight Hunter
	Ach(62140), -- Kitchen Nightmare
	Ach(62141), -- Look, I'm Just Trying To Fish Here
	Ach(62142), -- I Didn't Hear No Bell
	Ach(62143), -- Trapped In The Middle With You
	Ach(62144):HousingDecor(17455), -- Prey: Mad Magisters (Hard)
	Ach(62153):HousingDecor(17456), -- Prey: Insane Inventors (Hard)
	Ach(62154):HousingDecor(17522), -- Prey: A Different Kind of Void (Hard)
	Ach(62155):HousingDecor(17457), -- Prey: Ethereal Assassins (Hard)
	Ach(62156):HousingDecor(17458), -- Prey: Anger Management (Hard)
	Ach(62157):HousingDecor(17459), -- Prey: Sadistic Shamans (Hard)
	Ach(62158):HousingDecor(17523), -- Prey: The Fallen Farstriders (Hard)
	Ach(62159):HousingDecor(17460), -- Prey: Bloody Green Thumbs (Hard)
	Ach(62160):HousingDecor(17462), -- Prey: Blinded By The Light (Hard)
	Ach(62161):HousingDecor(17464), -- Prey: Outsmarting the Schemers (Hard)
	Ach(62162):HousingDecor(17465), -- Prey: Dominating the Void (Hard)
	Ach(62163):HousingDecor(17467), -- Prey: Chasing Death (Hard)
	Ach(62164):HousingDecor(17469), -- Prey: No Rest for the Wretched (Hard)
	Ach(62165):HousingDecor(17472), -- Prey: A Thorn in the Side (Hard)
	Ach(62166):HousingDecor(17474), -- Prey: Breaking the Blade (Hard)
	Ach(62167):HousingDecor(17439), -- Prey: Mad Magisters (Nightmare)
	Ach(62168):HousingDecor(17440), -- Prey: Insane Inventors (Nightmare)
	Ach(62169):HousingDecor(17520), -- Prey: A Different Kind of Void (Nightmare)
	Ach(62173):HousingDecor(17441), -- Prey: Ethereal Assassins (Nightmare)
	Ach(62174):HousingDecor(17442), -- Prey: Anger Management (Nightmare)
	Ach(62175):HousingDecor(17443), -- Prey: Sadistic Shamans (Nightmare)
	Ach(62176):HousingDecor(17521), -- Prey: The Fallen Farstriders (Nightmare)
	Ach(62177):HousingDecor(17444), -- Prey: Bloody Green Thumbs (Nightmare)
	Ach(62178):HousingDecor(17446), -- Prey: Blinded By The Light (Nightmare)
	Ach(62179):HousingDecor(17447), -- Prey: Outsmarting the Schemers (Nightmare)
	Ach(62180):HousingDecor(17449), -- Prey: Dominating the Void (Nightmare)
	Ach(62181):HousingDecor(17450), -- Prey: Chasing Death (Nightmare)
	Ach(62182):HousingDecor(17452), -- Prey: No Rest for the Wretched (Nightmare)
	Ach(62183):HousingDecor(17453), -- Prey: A Thorn in the Side (Nightmare)
	Ach(62184):HousingDecor(17454), -- Prey: Breaking the Blade (Nightmare)
	Ach(62185):HousingDecor(1446), -- Ever Painting
	Ach(62186):HousingDecor(8872), -- The Party Must Go On
	Ach(62187), -- Grand Magister's Sommelier
	Ach(62188), -- More Than Just Their Roots
	Ach(62189), -- Mind-Seeker
	Ach(62190):Mount(2755), -- Life of the Party
	Ach(62191), -- Call of the Light
	Ach(62192):Transmog(), -- Midnight Diplomat
	Ach(62193), -- Midnight Dungeon Damage Dealer
	Ach(62194), -- Midnight Dungeon Healer
	Ach(62195), -- Midnight Dungeon Tank
	Ach(62196):Transmog(), -- Midnight Dungeoneer
	Ach(62199), -- Put a Pin in It
	Ach(62200), -- Gnome Alone
	Ach(62201), -- The Frog and the Princesses
	Ach(62202), -- Spiritpaw Marathon
	Ach(62206), -- Midnight Delver III
	Ach(62207):Other(), -- Abyss Anglers: Reinforced Joints
	Ach(62208):Other(), -- Abyss Anglers: Depth Grease
	Ach(62209):Other(), -- Abyss Anglers: Pahk Trench Fins
	Ach(62210):Other(), -- Abyss Anglers: Depthdiver's Used Tank
	Ach(62211):Other(), -- Abyss Anglers: Fathom-Tested Tank
	Ach(62212):Other(), -- Abyss Anglers: Nalorakk's Breath Tank
	Ach(62213):Other(), -- Abyss Anglers: Shallows Net
	Ach(62214):Other(), -- Abyss Anglers: Triple-Thread Net
	Ach(62217):Other(), -- Abyss Anglers: Idol of the Depths
	Ach(62218), -- Abyss Anglers: Even The Best
	Ach(62219), -- Abyss Anglers: No Sea Can Hold Me
	Ach(62220), -- Abyss Anglers: Proper Procedure
	Ach(62221), -- Abyss Anglers: Fresh Depth Nets
	Ach(62222), -- Abyss Anglers: Free Transport
	Ach(62223), -- Alchemy-on-Demand
	Ach(62232), -- Blacksmithing-on-Demand
	Ach(62233), -- Enchanting-on-Demand
	Ach(62234), -- Engineering-on-Demand
	Ach(62235), -- Inscription-on-Demand
	Ach(62236), -- Jewelcrafting-on-Demand
	Ach(62237), -- Leatherworking-on-Demand
	Ach(62238), -- Tailoring-on-Demand
	Ach(62239):Title(), -- Dedicated to the Craft: Alchemy
	Ach(62240):Title(), -- Dedicated to the Craft: Blacksmithing
	Ach(62241):Title(), -- Dedicated to the Craft: Enchanting
	Ach(62242):Title(), -- Dedicated to the Craft: Engineering
	Ach(62243):Title(), -- Dedicated to the Craft: Inscription
	Ach(62244):Title(), -- Dedicated to the Craft: Jewelcrafting
	Ach(62245):Title(), -- Dedicated to the Craft: Leatherworking
	Ach(62246):Title(), -- Dedicated to the Craft: Tailoring
	Ach(62247), -- Herbalism-on-Demand
	Ach(62248), -- Mining-on-Demand
	Ach(62249), -- Skinning-on-Demand
	Ach(62250):Title(), -- Dedicated to the Craft: Herbalism
	Ach(62251):Title(), -- Dedicated to the Craft: Mining
	Ach(62252):Title(), -- Dedicated to the Craft: Skinning
	Ach(62256), -- Yelling into the Voidstorm
	Ach(62260), -- That's Aln, Folks!
	Ach(62261), -- Forever Song
	Ach(62262), -- Silvermoon Court Champion
	Ach(62263), -- Amani Tribe Champion
	Ach(62264), -- Hara'ti Champion
	Ach(62265), -- The Singularity Champion
	Ach(62266), -- Abundance: An Acolyte no Longer
	Ach(62267), -- A Most Violent Loa
	Ach(62268), -- Abundance: Professionals Only
	Ach(62269), -- Altar of Blessings: Amani Curious
	Ach(62270), -- Altar of Blessings: One for Altar
	Ach(62271), -- Abyss Anglers: Trench Berserker
	Ach(62272):Other(), -- Abyss Anglers: Certified Depthdiver
	Ach(62273):NotCategorized(), -- Echoes of Midnight
	Ach(62288):HousingDecor(10542), -- Eversong Woods: The Highest Peaks
	Ach(62289):HousingDecor(11325), -- Zul'Aman: The Highest Peaks
	Ach(62290):HousingDecor(17516), -- Harandar: The Highest Peaks
	Ach(62291):HousingDecor(15890), -- Voidstorm: The Highest Peaks
	Ach(62324), -- Abundance: Loa of all Trades
	Ach(62325), -- Abundance: Treasures Aplenty
	Ach(62326), -- Abundance: Golden Opportunities
	Ach(62329), -- Abundance: Squash the Competition
	Ach(62330), -- Abundance: One Bite at a Time
	Ach(62331), -- Abundance: Drops of Prosperity
	Ach(62332), -- Abundance: Dundun's Favored
	Ach(62333), -- Abundance: Harvester
	Ach(62336), -- Abundance: Contributor
	Ach(62337), -- Abundance: Professional
	Ach(62338), -- Abundance: Artisan
	Ach(62339), -- Abundance: Gambler
	Ach(62340), -- Abundance: Investor
	Ach(62341), -- Abundance: Ain't Dun Till It's Dun
	Ach(62351):Title(), -- Preying For Midnight
	Ach(62352), -- Nothing to See Here
	Ach(62357):NotCategorized():Other(), -- Classically Trained Lumberjack
	Ach(62358):NotCategorized():Other(), -- Outlandish Lumberjack
	Ach(62359):NotCategorized():Other(), -- Wrathful Lumberjack
	Ach(62360):NotCategorized():Other(), -- Cataclysmic Lumberjack
	Ach(62361):NotCategorized():Other(), -- Mist-Shrouded Lumberjack
	Ach(62362):NotCategorized():Other(), -- Lumberjack Warlord
	Ach(62363):NotCategorized():Other(), -- Legion Lumberjack
	Ach(62364):NotCategorized():Other(), -- Azeroth's Lumberjack
	Ach(62365):NotCategorized():Other(), -- Shadowy Lumberjack
	Ach(62366):NotCategorized():Other(), -- Draconic Lumberjack
	Ach(62369):NotCategorized():Other(), -- The Lumberjack Within
	Ach(62370):NotCategorized():Other(), -- Midnight Lumberjack
	Ach(62371), -- Couponing for Beginners
	Ach(62373), -- Coupon Collector
	Ach(62374), -- You Get The Best Deals Anywhere
	Ach(62375), -- Buying in Bulk
	Ach(62376), -- Extreme Couponing
	Ach(62377), -- A Fist Full of Coupons
	Ach(62378), -- A Few Coupons More
	Ach(62383), -- Gotta Hunt Them All
	Ach(62385):Mount(2829), -- Staring Into The Void
	Ach(62386):Mount(2707), -- Light Up the Night
	Ach(62387):HousingDecor(14467):Obtainable("Before", "Version", {12, 0, 1}), -- It's Nearly Midnight
	Ach(62388):Toy(), -- Illicit Rain: Five Stars
	Ach(62400), -- Craft Your World
	Ach(62403), -- 'Tis But A Scratch
	Ach(62406), -- All the Things She Said
	Ach(62493):IsPvP(), -- Slayer's Rise Victory
	Ach(62494):IsPvP(), -- Slayer's Rise Veteran
	Ach(62514):IsPvP(), -- Slayer's Rise Dominance
	Ach(62516):IsPvP(), -- The Voided Gazelle
	Ach(62517):IsPvP(), -- Rise of the Ultradon Slayer
}

KrowiAF.AchievementData["12_00_05"] = {
	Ach(61792):Obtainable("Before", "Version", {12, 1, 0}), -- T-A-G that spells "Gotcha!"
	Ach(61793):Obtainable("Before", "Version", {12, 1, 0}), -- Deployed to the Void
	Ach(61878):Obtainable("Before", "Version", {12, 1, 0}), -- Tagged and Bagged
	Ach(61879):Obtainable("Before", "Version", {12, 1, 0}), -- You're It
	Ach(61880):Obtainable("Before", "Version", {12, 1, 0}), -- It's Cold Here in This Shadow
	Ach(61881):Obtainable("Before", "Version", {12, 1, 0}), -- Hide and Peekless
	Ach(61882):Obtainable("Before", "Version", {12, 1, 0}), -- Null and Avoided
	Ach(61883):Obtainable("Before", "Version", {12, 1, 0}), -- Now You Don't See Me...
	Ach(61886):Obtainable("Before", "Version", {12, 1, 0}), -- The Whole Kit and Caboodle
	Ach(61887):Obtainable("Before", "Version", {12, 1, 0}), -- Disguised to the Nines
	Ach(62342), -- Abyss Anglers: The Finest of Fish
	Ach(62343), -- Abyss Anglers: Myths from Beneath
	Ach(62450), -- Ritual Sites 101: An Introduction to Basic Magical Rituals
	Ach(62451), -- Ritual Sites 200: Intermediate Ritual Practices
	Ach(62452), -- Ritual Sites 320: Ritual Items and Their Uses in Quel'Thalas
	Ach(62453), -- Ritual Sites 415: Applied Ritual Strategies
	Ach(62454), -- Ritual Sites 505: A Seminar in Void Ritual Nuance
	Ach(62498), -- Void Assault: Eversong
	Ach(62499), -- Void Assault: Zul'Aman
	Ach(62506):Other(), -- Abyss Anglers: Pressurized Eyeglass
	Ach(62507), -- Void Smasher: Eversong
	Ach(62508), -- Void Eradicator: Eversong
	Ach(62509), -- Void Bane: Eversong
	Ach(62510), -- Void Smasher: Zul'Aman
	Ach(62511), -- Void Eradicator: Zul'Aman
	Ach(62512), -- Void Bane: Zul'Aman
	Ach(62513), -- Outstanding in the Field
	Ach(62518):Pet(5039), -- Cosmic Exterminator
	Ach(62521), -- Ritual Site: Broken Throne
	Ach(62522), -- Ritual Site: Daggerspine Point
	Ach(62523), -- Ritual Site Mastery: Broken Throne
	Ach(62524), -- Ritual Site Challenge: Broken Throne
	Ach(62525), -- Ritual Site Extreme: Broken Throne
	Ach(62526), -- Ritual Site Mastery: Daggerspine Point
	Ach(62527), -- Ritual Site Challenge: Daggerspine Point
	Ach(62528), -- Ritual Site Extreme: Daggerspine Point
	Ach(62529), -- Ritual Site Starter
	Ach(62530), -- Ritual Site Achiever
	Ach(62531), -- Ritual Site Adept
	Ach(62532), -- Ritual Site Handler
	Ach(62533), -- Ritual Site Master
	Ach(62534), -- Ritual Site Rogue: Broken Throne
	Ach(62535), -- Ritual Site Rogue: Daggerspine Point
	Ach(62536), -- Neighborhood Ritual Watch: Broken Throne
	Ach(62537), -- Neighborhood Ritual Team: Broken Throne
	Ach(62538), -- Neighborhood Ritual Watch: Daggerspine Point
	Ach(62539), -- Neighborhood Ritual Team: Daggerspine Point
	Ach(62540), -- Challenge: Tendrils
	Ach(62541), -- Challenge: Tainted Corpses
	Ach(62542), -- Challenge: Manifestations
	Ach(62543), -- Challenge: Patrols!
	Ach(62544), -- Challenge: Magical Alarm Bells
	Ach(62545), -- Challenge: Malevolent Boons
	Ach(62546), -- Challenge: Reinforced
	Ach(62547), -- Challenge: Embers
	Ach(62548), -- Expert Challenge: Tendrils
	Ach(62549), -- Expert Challenge: Tainted Corpses
	Ach(62550), -- Expert Challenge: Manifestations
	Ach(62551), -- Expert Challenge: Patrols!
	Ach(62552), -- Expert Challenge: Magical Alarm Bells
	Ach(62553), -- Expert Challenge: Malevolent Boons
	Ach(62554), -- Expert Challenge: Reinforced
	Ach(62555), -- Expert Challenge: Embers
	Ach(62556), -- Quick Reflexes
	Ach(62558), -- Patrol Ambusher
	Ach(62559), -- Malevolence Shrugged
	Ach(62560), -- Ember Still Burning
	Ach(62561), -- Reinforcement Obliteration
	Ach(62562), -- Ritual Site Disruptor
	Ach(62563):Mount(2915), -- Void Response Team
	Ach(62568), -- Void Shmoid
	Ach(62569), -- Traces in the Dark
	Ach(62570), -- Cosmic Slayer
	Ach(62571), -- Everybody Gets One
	Ach(62572), -- Battery Bombardment
	Ach(62573), -- Air Traffic Controller
	Ach(62574), -- Accolade to Rest
	Ach(62621), -- Challenging Sites
	Ach(62622), -- Ritual Renown
	Ach(62759), -- Abyss Anglers: History Below
	Ach(62760), -- Abyss Anglers: Angler Physics
	Ach(62761), -- Abyss Anglers: One with the Depths
	Ach(62762), -- Abyss Anglers: Top of the Class
	Ach(62763), -- Abyss Anglers: Vintage Collector
	Ach(62772), -- Abyss Anglers: Now That's Anglin'
	Ach(62773), -- Abyss Anglers: Jeju's New Rival
	Ach(62774), -- Abyss Anglers: Not Done Yet
	Ach(62775), -- Abyss Anglers: Delicate Diver
	Ach(62776):Pet(5065), -- Abyss Anglers: All Blue Angler
	Ach(62777), -- Abyss Anglers: Pearls to the Abyss
	Ach(62778), -- Abyss Anglers: Luck of the Loa
	Ach(62829), -- Abyss Anglers: Don't Know What You Expected
	Ach(62832), -- Abyss Anglers: Reservation for One
	Ach(63097):Mount():Title():PvE(17), -- Midnight Keystone Myth: Season One
}

KrowiAF.AchievementData["12_00_07"] = {
	Ach(61335):AutoFactionSplit(faction.Horde, 61336):Obtainable("Event", 341), -- Flame Keeper / Warden of Midnight
	Ach(61442):HousingDecor(21857), -- Lorewalking: The Loa
	Ach(61463):Mount(2806):Obtainable("Event", 1425), -- Master of the Turbulent Timeways V
	-- Ach(62413), -- The Curse of Ula'tek
	Ach(62606), -- The Sunstrider Omnium
	Ach(62842), -- A Celestial Pain
	Ach(62873):Mount(2988), -- A Trip Around the Stars
	Ach(62874):Mount(2990), -- A Trip Through the Stars
	Ach(62880):Pet(5074), -- Showdown Success: Val
	Ach(62881):Transmog(), -- Showdown Slugger: Val
	Ach(62882):Pet(5074), -- Showdown Success: Naigtal
	Ach(62883), -- Showdown Slugger: Naigtal
	Ach(62887), -- Heroic: Worlds Ahead
	Ach(62901), -- Heroic: Power Creep
	Ach(62903), -- Climate Strange: Val
	Ach(62904), -- Climate Strange: Naigtal
	Ach(62905), -- Pain of Command
	Ach(62909), -- Heroic: Pain of Command
	Ach(62917), -- Heroic Climate Strange: Val
	Ach(62919), -- Heroic Climate Strange: Naigtal
	Ach(62940), -- Ritual Sites 612: Practical Ritual Work
	Ach(62941):Title(), -- Pinnacle Ritual Work
	Ach(63164):PvE(17), -- Big Prey Hunter (Season 1)
	Ach(63182), -- Advanced Ritual Site Studies
	Ach(63237), -- Rotmire
	Ach(63240), -- Heroic: Rotmire
	Ach(63241), -- Mythic: Rotmire
	Ach(63264), -- Heroic Showdowns
	Ach(63325):HousingDecor(25307), -- Omnium Folio Studies
	Ach(63343):HousingDecor(23706, 24193, 24194):Obtainable("Version", {12, 0, 7}), -- Goal!
	Ach(63348), -- Heroic Slugger
	Ach(63349):Pet(5073), -- Ultradon Carnage
	Ach(63383), -- Into the Stars
	Ach(63384), -- Prepared for a Showdown
	Ach(63385), -- A Hal'hadar Walks into a Swamp
	Ach(63386), -- Frosty Domanaar Politics
}

KrowiAF.AchievementData["12_01_00"] = {
	Ach(62282), -- Altar of Fangs
	Ach(62283), -- Heroic: Altar of Fangs
	Ach(62284), -- Mythic: Altar of Fangs
	Ach(62297), -- The Curse of Ula'tek
	Ach(62410):Other():PvE(18), -- Adventurer of the Mist
	Ach(62411):Other():PvE(18), -- Veteran of the Mist
	Ach(62412):Other():PvE(18), -- Champion of the Mist
	Ach(62414):Other():PvE(18), -- Hero of the Mist
	Ach(62416):PvE(18), -- Myth of the Mist
	Ach(62417):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 12
	Ach(62418):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 13
	Ach(62419):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 14
	Ach(62420):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 15
	Ach(62421):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 16
	Ach(62422):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 17
	Ach(62423):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 18
	Ach(62424):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 19
	Ach(62425):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 20
	Ach(62426):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 21
	Ach(62427):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 22
	Ach(62428):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 23
	Ach(62429):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 24
	Ach(62430):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 25
	Ach(62431):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 26
	Ach(62432):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 27
	Ach(62433):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 28
	Ach(62434):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 29
	Ach(62435):KeystoneResilience():PvE(18), -- Midnight Season 2: Resilient Keystone 30
	Ach(62436):Title():PvE(18), -- Venomous Hero: Midnight Season 2
	Ach(62437):Teleport():PvE(18), -- Keystone Hero: The Blinding Vale
	Ach(62438):Teleport():PvE(18), -- Keystone Hero: Voidscar Arena
	Ach(62439):Teleport():PvE(18), -- Keystone Hero: Den of Nalorakk
	Ach(62440):Teleport():PvE(18), -- Keystone Hero: Murder Row
	Ach(62441):Teleport():PvE(18), -- Keystone Hero: Altar of Fangs
	Ach(62442):Teleport():PvE(18), -- Keystone Hero: Ruby Life Pools (Midnight Season 2)
	Ach(62443):Teleport():PvE(18), -- Keystone Hero: Temple of Sethraliss
	Ach(62444):Teleport():PvE(18), -- Keystone Hero: Kings' Rest
	Ach(62445):PvE(18), -- Midnight Keystone Explorer: Season 2
	Ach(62446):Title():PvE(18), -- Midnight Keystone Conqueror: Season 2
	Ach(62447):Mount(3063):PvE(18), -- Midnight Keystone Master: Season 2
	Ach(62448):PvE(18), -- Midnight Keystone Hero: Season 2
	Ach(62449):Mount(3064):PvE(18), -- Midnight Keystone Legend: Season 2
	Ach(62460):Pet(5026), -- Family Battler of Outland
	Ach(62461):Pet(5027), -- Family Battler of Cataclysm
	Ach(62466), -- Aquatic Battler of Outland
	Ach(62467), -- Beast Battler of Outland
	Ach(62468), -- Critter Battler of Outland
	Ach(62469), -- Dragonkin Battler of Outland
	Ach(62470), -- Elemental Battler of Outland
	Ach(62471), -- Flying Battler of Outland
	Ach(62472), -- Humanoid Battler of Outland
	Ach(62473), -- Magic Battler of Outland
	Ach(62474), -- Mechanical Battler of Outland
	Ach(62475), -- Undead Battler of Outland
	Ach(62476), -- Aquatic Battler of Cataclysm
	Ach(62477), -- Beast Battler of Cataclysm
	Ach(62478), -- Critter Battler of Cataclysm
	Ach(62479), -- Dragonkin Battler of Cataclysm
	Ach(62480), -- Elemental Battler of Cataclysm
	Ach(62481), -- Flying Battler of Cataclysm
	Ach(62482), -- Humanoid Battler of Cataclysm
	Ach(62483), -- Magic Battler of Cataclysm
	Ach(62487), -- Mechanical Battler of Cataclysm
	Ach(62488), -- Undead Battler of Cataclysm
	Ach(62492):Pet(5132), -- The Coiled Isle Safari
	Ach(62497):Transmog():PvP(42), -- Venomous Weapons of Conquest
	Ach(62600), -- Ritual Behavior
	Ach(62601), -- Soft Underbelly
	Ach(62604), -- Dance While Everyone Watches
	Ach(62649), -- A Lone Wanderer
	Ach(62871):Transmog():PvE(18), -- Midnight Season 2: Catalyst Unbound
	Ach(62872):NotCategorized():PvE(18), -- Midnight Season 2: Serpent Scion
	Ach(62889):Other():PvE(18), -- Midnight Delves: Tier 4 (Season 2)
	Ach(62890):Other():PvE(18), -- Midnight Delves: Tier 5 (Season 2)
	Ach(62891):Other():PvE(18), -- Midnight Delves: Tier 6 (Season 2)
	Ach(62892):Other():PvE(18), -- Midnight Delves: Tier 7 (Season 2)
	Ach(62893):Other():PvE(18), -- Midnight Delves: Tier 8 (Season 2)
	Ach(62894):Other():PvE(18), -- Midnight Delves: Tier 9 (Season 2)
	Ach(62895):Other():PvE(18), -- Midnight Delves: Tier 10 (Season 2)
	Ach(62897):Title():PvE(18), -- Midnight Delves: Tier 11 (Season 2)
	Ach(62911):Transmog():PvP(42), -- Rival II: Midnight Season 2
	Ach(62921):Title():PvP(42), -- Battle Mender: Midnight Season 2
	Ach(62922):Title():PvP(42), -- Venomous Gladiator: Midnight Season 2
	Ach(62923):Title():PvP(42), -- Venomous Legend: Midnight Season 2
	Ach(62924):AutoFactionSplit(faction.Alliance, 62925):Title():PvP(42), -- Venomous Marshal / Warlord: Midnight Season 2
	Ach(62926):Title():PvP(42), -- Combatant I: Midnight Season 2
	Ach(62927):Title():PvP(42), -- Challenger I: Midnight Season 2
	Ach(62928):Title():PvP(42), -- Rival I: Midnight Season 2
	Ach(62929):Title():PvP(42), -- Duelist: Midnight Season 2
	Ach(62930):Mount(2821):Title():PvP(42), -- Gladiator: Midnight Season 2
	Ach(62931):Title():PvP(42), -- Elite: Midnight Season 2
	Ach(62932):Title():Toy():PvP(42), -- Legend: Midnight Season 2
	Ach(62950):Title():Toy():PvP(42), -- Strategist: Midnight Season 2
	Ach(62951):PvP(42), -- Combatant II: Midnight Season 2
	Ach(62952):PvP(42), -- Challenger II: Midnight Season 2
	Ach(62953):AutoFactionSplit(faction.Alliance, 62954):PvP(42), -- Hero of the Alliance / Horde: Venomous
	Ach(62955):Mount(2821):PvP(42), -- Venomous Gladiator's Goredrake
	Ach(63104):Mount(3069):PvE(17), -- Umbral Champion: Midnight Season 1
	Ach(63167):Toy():IsPvP(), -- Tour of Duty: The Coiled Isle
	Ach(63170), -- Gnarldor Isle Discoveries
	Ach(63171), -- The Ring of Glory Discoveries
	Ach(63250), -- Is Venom Stasis A Joke To You?
	Ach(63253):Obtainable("Event", 372), -- A Round on the House in Midnight
	Ach(63254):Mount(3021), -- Glory of the Venomous Raider
	Ach(63326):Transmog():PvE(18), -- My Venomous Nemesis
	Ach(63332):Title(), -- Purging the Poison
	Ach(63333):Transmog():PvE(18), -- Let Me Solo Him: Azta'rec
	Ach(63334):Title():PvE(18):Weeks(1), -- Fabled Let Me Solo Him: Azta'rec
	Ach(63358):HousingDecor(15283), -- Coiled to Strike
	Ach(63359):Mount(3023), -- Treasures of the Coiled Isle
	Ach(63381):Title(), -- Cursebreaker
	Ach(63382), -- It's Definitely Something
	Ach(63390), -- Turn the Surge
	Ach(63391), -- Jumping Through Hoops
	Ach(63395), -- The Coiled Isles Glyph Hunter
	Ach(63397), -- Kept You Waiting Huh?
	Ach(63400):Obtainable("Event", 324), -- Tricks and Treats of Midnight
	Ach(63415), -- Prey: Coiled Nightmares
	Ach(63416), -- That's a Wrap
	Ach(63418), -- Well, Well, Little Sky
	Ach(63432):HousingDecor(5130), -- Mysterious Mix Master
	Ach(63433):PvE(18), -- Midnight: Journey's End (Season 2)
	Ach(63434), -- Buddy System VII: Valeera
	Ach(63435), -- Buddy System VIII: Valeera
	Ach(63436), -- The Ring of Glory Stories
	Ach(63437), -- Gnarldor Isle Stories
	Ach(63441), -- Souvenir Seeker, Razorwind Shores
	Ach(63451):HousingDecor(22145), -- Scales for Days
	Ach(63452):HousingDecor(22146), -- Fangs for the Memories
	Ach(63453):HousingDecor(24891), -- One, Two, Ral'kala's Coming for You
	Ach(63454):HousingDecor(22148), -- Nine, Ten, Never Sleep Again
	Ach(63457), -- Let Sleeping Skulls Lie
	Ach(63472), -- Fang Fatale
	Ach(63473):NotCategorized(), -- Sssensational!
	Ach(63476):Title(), -- Mythic: Ula'tek
	Ach(63510):Title(), -- The Briny Best
	Ach(63512), -- Treasures of the Damned
	Ach(63520), -- Heroic: The Venomous Abyss
	Ach(63521), -- The Venomous Abyss
	Ach(63522), -- Mythic: The Venomous Abyss
	Ach(63523), -- Mythic: Nek'zali the Soulcoiler
	Ach(63524), -- Mythic: Entombed Sentinels
	Ach(63525), -- Mythic: The Lost Explorers
	Ach(63526), -- Mythic: Vashnik the Malignant
	Ach(63527), -- Mythic: Sszorak
	Ach(63528), -- Mythic: The Twin Fangs
	Ach(63529), -- Mythic: The Coiled Altar
	Ach(63530), -- The Venomous Abyss: Essence of Ula'tek
	Ach(63531), -- The Venomous Abyss: Beasts of Ula'tek
	Ach(63532), -- The Venomous Abyss: Ula'tek
	Ach(63596), -- Snake Stompin'
	Ach(63598), -- Roll the Patrol
	Ach(63599), -- Submerge the Incursion
	Ach(63600), -- Spike the Strike
	Ach(63601), -- Oppose the Foes
	Ach(63605), -- Souvenir Seeker, Founder's Point
	Ach(63606), -- Superlative Souvenir Seeker
	Ach(63608), -- Venomous Vestments
	Ach(63609):Pet(5130), -- No Egg Scramble
	Ach(63610), -- The Honored Dead
	Ach(63611):PvE(18), -- Big Prey Hunter (Season 2)
	Ach(63619), -- New Friends
	Ach(63620), -- Well Decorated
	Ach(63621):PvE(18), -- Keystone Victor: Altar of Fangs
	Ach(63622):PvE(18), -- Keystone Victor: Den of Nalorakk
	Ach(63623):PvE(18), -- Keystone Victor: Murder Row
	Ach(63624):PvE(18), -- Keystone Victor: The Blinding Vale
	Ach(63625):PvE(18), -- Keystone Victor: Voidscar Arena
	Ach(63626):PvE(18), -- Keystone Victor: Kings' Rest
	Ach(63627):PvE(18), -- Keystone Victor: Ruby Life Pools
	Ach(63628):PvE(18), -- Keystone Victor: Temple of Sethraliss
	Ach(63629):Transmog(), -- Angler of The Coiled Isle
	Ach(63630):Mount(3062), -- Assault the Vault
	Ach(63631), -- Captain Tokka's Crew
	Ach(63632), -- Toxic Trophies
	Ach(63633):Pet(5131), -- A Stack of Snacks
	Ach(63634), -- Where Did You Get That?
	Ach(63635):Title(), -- Tokka's Terrible Trials
	Ach(63636):Title(), -- Fully Corroded
	Ach(63639), -- Ula'tek Uncoiled
	Ach(63640), -- Explore the Coiled Isle
	Ach(63641), -- Snake Charmed, I'm Sure
	Ach(63642), -- Sashay Away
	Ach(63643), -- You Guys, Again?
	Ach(63644), -- Kill Me Now
	Ach(63645), -- Accidental Inclusion
	Ach(63650):PvE(18), -- Ahead of the Curve: Ula'tek
	Ach(63651):PvE(18), -- Cutting Edge: Ula'tek
	Ach(63653):Mount(3053), -- Pro Poison Patroller
	Ach(63656), -- Taking a Bite out of Slime
	Ach(63662):Toy(), -- Student of Hissstory
	Ach(63669), -- Watch Out Behind You
	Ach(63670), -- Comforting De Spirits
	Ach(63679), -- In Case Of Emergency
	Ach(63681), -- Heroic: Nymrissa Wavecaller
	Ach(63682), -- Mythic: Nymrissa Wavecaller
	Ach(63683), -- Nymrissa Wavecaller
	Ach(63685):HousingDecor():Obtainable("From", "Date", {2026, 9, 12}, "Until", "Date", {2026, 9, 13}), -- BlizzCon 2026
	Ach(63695):IsPvP(), -- Arena Exercise
	Ach(63696):IsPvP(), -- Arena Exercise
	Ach(63697):IsPvP(), -- Arena Exercise
	Ach(63698):IsPvP(), -- Arena Exercise
	Ach(63699):IsPvP(), -- World Wide Trainer
	Ach(63838), -- Zul'jarra's Forces Champion
	Ach(64140):TradersTender():Obtainable("Event", 1636), -- Winds of Particularly Mysterious Fortune
}

KrowiAF.AchievementData["12_01_05"] = {
	Ach(62500):Obtainable("Event", 324), -- Sweet Tooth
	Ach(62501):Obtainable("Event", 324), -- I Ain't Afraid of no Ghost
	Ach(62502):Obtainable("Event", 141), -- Master of Merry Mayhem
	Ach(63519):Title(), -- The Promise of Tomorrow
	Ach(63657):Obtainable("Before", "Version", {12, 1, 7}), -- Aqir Research Associate
	Ach(63658):Obtainable("Before", "Version", {12, 1, 7}), -- No Hives Left Standing
	Ach(63659):Title():Obtainable("Before", "Version", {12, 1, 7}), -- Bane of the Swarm
	Ach(63680):Obtainable("Before", "Version", {12, 1, 7}), -- Driving Back the Swarm
	Ach(63690):Mount():Title():PvE(18), -- Midnight Keystone Myth: Season 2
	Ach(63692), -- Kith'ix
	Ach(63693), -- Heroic: Kith'ix
	Ach(63694), -- Mythic: Kith'ix
	Ach(63714):Obtainable("From", "Date", {2026, 11, 17}, "Until", "Date", {2026, 12, 8}), -- WoW's 22nd Anniversary
	Ach(63715):Mount(3144):PvE(18), -- Let Me Solo Him: Kindo'jan
	Ach(63716):Title(), -- The First Hash'ey
	Ach(63717):Title(), -- Kindo'jan's Labyrinth Discoveries
	Ach(63718), -- Lock and Key
	Ach(63719):Title(), -- Lock and Key Master
	Ach(63720), -- Happy Hexmask Collector
	Ach(63721), -- The Labyrinth of Kindo'jan
	Ach(63722):Title(), -- Whose Labyrinth?
	Ach(63723), -- My Labyrinth
	Ach(63724), -- Knock Knock
	Ach(63727), -- Treasures Upon Treasures
	Ach(63728), -- A Few More Can't Hurt
	Ach(63830), -- Fungal Not Frugal
	Ach(64039):Title():PvE(18):Weeks(9), -- Fabled Let Me Solo Him: Kindo'jan
	Ach(64118):Title():PvE(18), -- The Labyrinth of Kindo'jan: One-Champion Army
	Ach(64160):Obtainable("Event", 324), -- Duskwood Caramel Crafter
	Ach(64161):Obtainable("Event", 324), -- Felwood Fudge Bite Former
	Ach(64162):Obtainable("Event", 324), -- Drustvar Choc-O-Drop Designer
}

-- From the 12.1.7 PTR (12.1.7.71087), provisional until the live build (docs/work/2026-11-21-patch-12-1-7)
KrowiAF.AchievementData["12_01_07"] = {
	Ach(63604):HousingDecor(28339), -- Lorewalking: Tyr
	Ach(63691):HousingDecor(28340), -- Lorewalking: Thrall
	Ach(63710):HousingDecor(28582), -- Lorewalking: Titans
	Ach(63712):HousingDecor(28496), -- Lorewalking: Jaina
	Ach(63713), -- The Coreway Advance
	Ach(63729):TaleboundSilver(), -- The Giant of Greenthistle Wood
	Ach(63734):TaleboundSilver(), -- Veteran: The Giant of Greenthistle Wood
	Ach(63735):TaleboundSilver(), -- Heroic: The Giant of Greenthistle Wood
	Ach(63737):TaleboundSilver(), -- The Witch of the Woods
	Ach(63738):TaleboundSilver(), -- Veteran: The Witch of the Woods
	Ach(63741):TaleboundSilver(), -- Heroic: The Witch of the Woods
	Ach(63743):TaleboundSilver(), -- The Witch of the Wilds
	Ach(63744):TaleboundSilver(), -- Veteran: The Witch of the Wilds
	Ach(63745):TaleboundSilver(), -- Heroic: The Witch of the Wilds
	Ach(63748):TaleboundSilver(), -- The Lord Marshal
	Ach(63749):TaleboundSilver(), -- Veteran: The Lord Marshal
	Ach(63754):TaleboundSilver(), -- The Vampire Bishop
	Ach(63755):TaleboundSilver(), -- Veteran: The Vampire Bishop
	Ach(63758):TaleboundSilver(), -- Heroic: The Vampire Bishop
	Ach(63760):TaleboundSilver(), -- The Fairy Queen
	Ach(63761):TaleboundSilver(), -- Veteran: The Fairy Queen
	Ach(63762):TaleboundSilver(), -- Heroic: The Fairy Queen
	Ach(63764):TaleboundSilver(), -- The Nightmare King
	Ach(63765):TaleboundSilver(), -- Veteran: The Nightmare King
	Ach(63766):TaleboundSilver(), -- Heroic: The Nightmare King
	Ach(63768):TaleboundSilver(), -- The Hadal Tyrant
	Ach(63769):TaleboundSilver(), -- Veteran: The Hadal Tyrant
	Ach(63770):TaleboundSilver(), -- Heroic: The Hadal Tyrant
	Ach(63772):TaleboundSilver(), -- The Herald from Beyond
	Ach(63773):TaleboundSilver(), -- Veteran: The Herald from Beyond
	Ach(63774):TaleboundSilver(), -- Heroic: The Herald from Beyond
	Ach(63776):WarbandCampsite(), -- The Final Confrontation
	Ach(63777):TaleboundSilver(), -- Veteran: The Final Confrontation
	Ach(63778):TaleboundSilver(), -- Heroic: The Final Confrontation
	Ach(63780):TaleboundSilver(), -- Heroic: The Lord Marshal
	Ach(63782):TaleboundSilver(), -- The Tale of Greenthistle Wood
	Ach(63783):TaleboundSilver(), -- Veteran: The Tale of Greenthistle Wood
	Ach(63784):TaleboundSilver(), -- Heroic: The Tale of Greenthistle Wood
	Ach(63786):TaleboundSilver(), -- The Tale of Darkhaven
	Ach(63787):TaleboundSilver(), -- Veteran: The Tale of Darkhaven
	Ach(63788):TaleboundSilver(), -- Heroic: The Tale of Darkhaven
	Ach(63790):TaleboundSilver(), -- The Tale of the Court of Night
	Ach(63791):TaleboundSilver(), -- Veteran: The Tale of the Court of Night
	Ach(63792):TaleboundSilver(), -- Heroic: The Tale of the Court of Night
	Ach(63794):TaleboundSilver(), -- The Tale of Greywake's Expedition
	Ach(63795):TaleboundSilver(), -- Veteran: The Tale of Greywake's Expedition
	Ach(63796):TaleboundSilver(), -- Heroic: The Tale of Greywake's Expedition
	Ach(63798):TaleboundSilver(), -- The Complete Tale
	Ach(63799):TaleboundSilver(), -- Veteran: The Complete Tale
	Ach(63800):TaleboundSilver(), -- Heroic: The Complete Tale
	Ach(63802):TaleboundSilver(), -- The Slayer's Final Confrontation
	Ach(63803):TaleboundSilver(), -- Veteran: The Slayer's Final Confrontation
	Ach(63804):Title(), -- Heroic: The Slayer's Final Confrontation
	Ach(63806):TaleboundSilver(), -- The Witch's Final Confrontation
	Ach(63807):TaleboundSilver(), -- Veteran: The Witch's Final Confrontation
	Ach(63808):Title(), -- Heroic: The Witch's Final Confrontation
	Ach(63810):TaleboundSilver(), -- The Inquisitor's Final Confrontation
	Ach(63811):TaleboundSilver(), -- Veteran: The Inquisitor's Final Confrontation
	Ach(63812):Title(), -- Heroic: The Inquisitor's Final Confrontation
	Ach(63814):TaleboundSilver(), -- Traveler's Coin
	Ach(63815):TaleboundSilver(), -- Traveler's Purse
	Ach(63816):TaleboundSilver(), -- Traveler's Cache
	Ach(63817):TaleboundSilver(), -- Traveler's Trove
	Ach(63818):TaleboundSilver(), -- Traveler's Fortune
	Ach(63819):TaleboundSilver(), -- A Puzzling Tale
	Ach(63820):TaleboundSilver(), -- The Tale of the Puzzle Master
	Ach(63821):TaleboundSilver(), -- The Slayer and the Scribe
	Ach(63822):TaleboundSilver(), -- The Witch and the Scribe
	Ach(63823):TaleboundSilver(), -- The Inquisitor and the Scribe
	Ach(63824):TaleboundSilver(), -- The Outfitter's Story
	Ach(63825):TaleboundSilver(), -- The Arcanist's Account
	Ach(63826):TaleboundSilver(), -- The Antiquarian's Chapter
	Ach(64135):TaleboundSilver(), -- The Stories of Greenthistle Wood
	Ach(64136):TaleboundSilver(), -- The Story of Darkhaven
	Ach(64137):TaleboundSilver(), -- The Verses of the Court of Night
	Ach(64138):TaleboundSilver(), -- The Story of Greywake's Expedition
	Ach(64139):Title(), -- Stories to Share
	Ach(64174), -- Bow Go
	Ach(64175), -- Let's Put A Bow On It
	Ach(64207):Mount(3175):Obtainable("Event", 1425), -- Master of the Turbulent Timeways VI
	Ach(64227):TaleboundSilver(), -- The Sanguine Puzzlemaster
	Ach(64228):TaleboundSilver(), -- The Hexed Puzzlemaster
	Ach(64229):TaleboundSilver(), -- The Eldritch Puzzlemaster
	Ach(64230):TaleboundSilver(), -- The Fae Puzzlemaster
	Ach(64367):Obtainable("Event", 141), -- Bells Will Be Ringing
	Ach(64368):Obtainable("Event", 141), -- That's Not For You
	Ach(64369):Obtainable("Event", 141), -- Sockin' Around the Winter Veil Tree
	Ach(64370):Obtainable("Event", 141), -- Season's Beatings
	Ach(64371):Obtainable("Event", 141), -- Candy Cane Brigade
	Ach(64372):Obtainable("Event", 141), -- Tree-fense
	Ach(64416), -- Tapping at the Trader's Door
	Ach(64417):Other(), -- Delving into a Tale
	Ach(64418):Other(), -- The Tale of the Puzzle Master Rewarded
	Ach(64419):Other(), -- The Sanguine Puzzlemaster's Reward
	Ach(64420):Other(), -- The Hexed Puzzlemaster's Reward
	Ach(64421):Other(), -- The Eldrich Puzzlemaster's Reward
	Ach(64422):Other(), -- The Fae Puzzlemaster's Reward
	Ach(64423):Other(), -- It's Just a Normal Tale
	Ach(64424):Other(), -- Starting Down a Veteran's Tale
	Ach(64425):Other(), -- Stepping up to a Heroic Tale
	Ach(64427):Other(), -- The Final Confrontation's Conclusion
	Ach(64428):Other(), -- Veteran: The Final Confrontation's Conclusion
	Ach(64429):Other(), -- Heroic: The Final Confrontation's Conclusion
	Ach(64431):Other(), -- The Comprehensive Final Confrontation
	Ach(64432):Other(), -- Veteran: The Comprehensive Final Confrontation
	Ach(64433):Other(), -- Heroic: The Comprehensive Final Confrontation
	Ach(64435):Other(), -- Traveler's Coin Exchanged
	Ach(64436):Other(), -- Traveler's Purse Exchanged
	Ach(64437):Other(), -- Traveler's Cache Exchanged
	Ach(64438):Other(), -- Traveler's Trove Exchanged
	Ach(64439):Other(), -- Traveler's Fortune Exchanged
	Ach(64440):Other(), -- The Antiquarian's Chapter Complete
	Ach(64441):Other(), -- The Outfitter's Story Complete
	Ach(64442):Other(), -- The Arcanist's Account Complete
	Ach(64443):Other(), -- The Inquisitor and the Scribe Complete
	Ach(64444):Other(), -- The Slayer and the Scribe Complete
	Ach(64445):Other(), -- The Witch and the Scribe Complete
	Ach(64446):Other(), -- A Puzzling Tale Reward
	Ach(64464):Toy(), -- Stories Shared
	Ach(64465):Toy(), -- The Tale Complete
}