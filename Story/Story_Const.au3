#include-once

; Steps, maps, quests, and runtime flags for the Eye of the North story completer.

Global Const $STORY_STEP_ACCESS = 0
Global Const $STORY_STEP_HUB = 1
Global Const $STORY_STEP_GUNNAR = 2
Global Const $STORY_STEP_LONGEYE = 3
Global Const $STORY_STEP_DOOMLORE = 4
Global Const $STORY_STEP_SIFHALLA = 5
Global Const $STORY_STEP_OLAFSTEAD = 6
Global Const $STORY_STEP_UMBRAL = 7
Global Const $STORY_STEP_VLOX = 8
Global Const $STORY_STEP_GADDS = 9
Global Const $STORY_STEP_TARNISHED = 10
Global Const $STORY_STEP_RATA = 11
Global Const $STORY_STEP_FINDING_GADD = 12
Global Const $STORY_STEP_BLOODSTONE = 13
Global Const $STORY_STEP_LAB = 14
Global Const $STORY_STEP_GOLEMANCER = 15
Global Const $STORY_STEP_LITTLE_HELP = 16
Global Const $STORY_STEP_GOLEM = 17
Global Const $STORY_STEP_ASURA_REWARD = 18
Global Const $STORY_STEP_SEARCH = 19
Global Const $STORY_STEP_CHARR = 20
Global Const $STORY_STEP_DAWN = 21
Global Const $STORY_STEP_WARBAND = 22
Global Const $STORY_STEP_MUST_BE_DONE = 23
Global Const $STORY_STEP_ASSAULT = 24
Global Const $STORY_STEP_VANGUARD_REWARD = 25
Global Const $STORY_STEP_ALLIES_REWARD = 26
Global Const $STORY_STEP_TRACKING = 27
Global Const $STORY_STEP_CURSE = 28
Global Const $STORY_STEP_FLAMES = 29
Global Const $STORY_STEP_BLOOD = 30
Global Const $STORY_STEP_VISION = 31
Global Const $STORY_STEP_GATE = 32
Global Const $STORY_STEP_FINAL_VISION = 33
Global Const $STORY_STEP_HEART = 34
Global Const $STORY_STEP_DEPTHS = 35
Global Const $STORY_STEP_HEROES = 36
Global Const $STORY_STEP_DESTROYERS_REWARD = 37
Global Const $STORY_STEP_DONE = 38
Global Const $STORY_STEP_COUNT = 39

Global $g_as_StepNames[$STORY_STEP_COUNT] = [ _
		"Reach Eye of the North", _
		"Hall of Monuments", _
		"Unlock Gunnar's Hold", _
		"Unlock Longeye's Ledge", _
		"Unlock Doomlore Shrine", _
		"Unlock Sifhalla", _
		"Unlock Olafstead", _
		"Unlock Umbral Grotto", _
		"Unlock Vlox's Falls", _
		"Unlock Gadd's Encampment", _
		"Unlock Tarnished Haven", _
		"Unlock Rata Sum", _
		"Finding Gadd", _
		"Finding the Bloodstone", _
		"Lab Space", _
		"The Elusive Golemancer", _
		"A Little Help", _
		"G.O.L.E.M.", _
		"The Knowledgeable Asura", _
		"Search for the Ebon Vanguard", _
		"Against the Charr", _
		"The Dawn of Rebellion", _
		"Warband of Brothers", _
		"What Must Be Done", _
		"Assault on the Stronghold", _
		"The Missing Vanguard", _
		"Northern Allies", _
		"Tracking the Nornbear", _
		"Curse of the Nornbear", _
		"Flames of the Bear Spirit", _
		"Blood Washes Blood", _
		"Vision of the Raven Spirit", _
		"A Gate Too Far", _
		"The Final Vision", _
		"Heart of the Shiverpeaks", _
		"Destruction's Depths", _
		"A Time for Heroes", _
		"Against the Destroyers", _
		"Done" _
		]
Global $g_ab_StepDone[$STORY_STEP_COUNT]

Global Const $MAP_LIONS_ARCH = 55
Global Const $MAP_LIONS_ARCH_WINTERSDAY = 809
Global Const $MAP_NORTH_KRYTA = 58
Global Const $MAP_KAINENG = 194
Global Const $MAP_BUKDEK = 240
Global Const $MAP_KAMADAN = 449
Global Const $MAP_KAMADAN_WINTERSDAY = 819
Global Const $MAP_PLAINS_OF_JARIN = 430
Global Const $MAP_ICE_CLIFF = 499
Global Const $MAP_RIVEN_EARTH = 501
Global Const $MAP_VARAJAR = 513
Global Const $MAP_NORRHART = 548
Global Const $MAP_JAGA = 546
Global Const $MAP_ICE_FLOE = 553
Global Const $MAP_ALCAZIA = 558
Global Const $MAP_ARBOR = 566
Global Const $MAP_MAGUS = 569
Global Const $MAP_SPARKFLY = 572
Global Const $MAP_VLOX = 624
Global Const $MAP_HALL_OF_MISTS = 625
Global Const $MAP_GADDS = 638
Global Const $MAP_UMBRAL = 639
Global Const $MAP_RATA = 640
Global Const $MAP_TARNISHED = 641
Global Const $MAP_EOTN = 642
Global Const $MAP_EOTN_EVENT = 821
Global Const $MAP_SIFHALLA = 643
Global Const $MAP_GUNNAR = 644
Global Const $MAP_OLAFSTEAD = 645
Global Const $MAP_HOM = 646
Global Const $MAP_GROTHMAR = 647
Global Const $MAP_DOOMLORE = 648
Global Const $MAP_DALADA = 649
Global Const $MAP_LONGEYE = 650
Global Const $MAP_CTC = 652
Global Const $MAP_CURSE = 653
Global Const $MAP_BLOOD_WASHES = 654
Global Const $MAP_GATE_1 = 655
Global Const $MAP_BLOODSTONE_1 = 661
Global Const $MAP_GOLEM = 664
Global Const $MAP_CHARR = 665
Global Const $MAP_WARBAND_1 = 666
Global Const $MAP_ASSAULT = 669
Global Const $MAP_DEPTHS_1 = 670
Global Const $MAP_HEROES = 673
Global Const $MAP_BOREAL = 675
Global Const $MAP_TUNNELS_CANTHA = 692
Global Const $MAP_TUNNELS_KRYTA = 691
Global Const $MAP_HOLE_OF_ISTAN = 693
Global Const $MAP_HEROES_END = 710
Global Const $MAP_HEART_1 = 607

Global Const $QUEST_EARTH_MOVE = 821
Global Const $QUEST_HOLE_OF_ISTAN = 822
Global Const $QUEST_WHAT_LIES_BENEATH = 823
Global Const $QUEST_BEGINNING_OF_THE_END = 824
Global Const $QUEST_AGAINST_DESTROYERS = 913
Global Const $QUEST_MISSING_VANGUARD = 793
Global Const $QUEST_NORTHERN_ALLIES = 905
Global Const $QUEST_KNOWLEDGEABLE_ASURA = 915
Global Const $QUEST_TRACKING = 808
Global Const $QUEST_CURSE = 806
Global Const $QUEST_FLAMES = 800
Global Const $QUEST_BLOOD = 907
Global Const $QUEST_VISION = 814
Global Const $QUEST_GATE = 813
Global Const $QUEST_FINDING_GADD = 819
Global Const $QUEST_BLOODSTONE = 818
Global Const $QUEST_LAB = 812
Global Const $QUEST_GOLEMANCER = 807
Global Const $QUEST_LITTLE_HELP = 820
Global Const $QUEST_GOLEM = 815
Global Const $QUEST_SEARCH = 792
Global Const $QUEST_CHARR = 790
Global Const $QUEST_DAWN = 908
Global Const $QUEST_WARBAND = 791
Global Const $QUEST_MUST_BE_DONE = 909
Global Const $QUEST_ASSAULT = 906
Global Const $QUEST_HEART = 817
Global Const $QUEST_DEPTHS = 816
Global Const $QUEST_HEROES = 869

Global Const $DIALOG_EARTH_ACCEPT = 0x833501
Global Const $DIALOG_HOLE_ACCEPT = 0x833601
Global Const $DIALOG_BENEATH_ACCEPT = 0x833701
Global Const $DIALOG_DESTROYERS_STEP = 0x839104
Global Const $DIALOG_DESTROYERS_REWARD = 0x839107
Global Const $DIALOG_POOL_CINEMATIC = 0x800001
Global Const $DIALOG_POOL_LOOK = 0x64C
Global Const $DIALOG_POOL_OPEN = 0x64E
Global Const $DIALOG_GWEN_TAPESTRY = 0x89
Global Const $DIALOG_VANGUARD_STEP = 0x831904
Global Const $DIALOG_VANGUARD_REWARD = 0x831907
Global Const $DIALOG_KEIRAN_BOW = 0x8A
Global Const $DIALOG_ALLIES_STEP = 0x838904
Global Const $DIALOG_ALLIES_REWARD = 0x838907
Global Const $DIALOG_ASURA_STEP = 0x839304
Global Const $DIALOG_ASURA_REWARD = 0x839307
Global Const $DIALOG_TRACKING_ACCEPT = 0x832801
Global Const $DIALOG_HEART_ACCEPT = 0x833101
Global Const $DIALOG_HEART_REWARD = 0x833107
Global Const $DIALOG_HEROES_REWARD = 0x836507
Global Const $DIALOG_YES = 0x84
Global Const $DIALOG_ENTER = 0x86

Global Const $MODEL_JORA = 6034
Global Const $MODEL_JORA_ALT = 6374
Global Const $MODEL_GWEN = 6021
Global Const $MODEL_OGDEN = 5983
Global Const $MODEL_VEKK = 5964
Global Const $MODEL_POOL = 5959
Global Const $MODEL_KEIRAN_BOW = 35829

Global Const $STORY_ARRIVE = 180
Global Const $STORY_TALK = 250

Global $g_b_StoryPaused = False
Global $g_b_StoryRunning = False
Global $g_b_PathfinderReady = False
Global $g_b_PathfinderFailed = False
Global $g_b_SkillCacheReady = False
Global $g_i_SkillCacheMap = 0
Global $g_i_Step = 0
Global $g_b_NeedResume = False
Global $g_b_AcceptStepPick = False
Global $g_i_PendingStepPick = -1
Global $g_h_MainGui = 0
Global $g_h_LogEdit = 0
Global $g_s_CharName = ""
Global $g_s_CurrentHeader = ""
Global $g_h_CinematicSkip = 0
Global $g_b_CinematicLogged = False
