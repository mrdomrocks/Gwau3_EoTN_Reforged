#include-once

; Steps, maps, quests, and runtime flags for the Eye of the North story completer.

Global Const $STORY_STEP_ACCESS = 0
Global Const $STORY_STEP_HUB = 1
Global Const $STORY_STEP_GUNNAR = 2
Global Const $STORY_STEP_LONGEYE = 3
Global Const $STORY_STEP_SIFHALLA = 4
Global Const $STORY_STEP_OLAFSTEAD = 5
Global Const $STORY_STEP_UMBRAL = 6
Global Const $STORY_STEP_VLOX = 7
Global Const $STORY_STEP_GADDS = 8
Global Const $STORY_STEP_RATA = 9
Global Const $STORY_STEP_TARNISHED = 10
Global Const $STORY_STEP_FINDING_GADD = 11
Global Const $STORY_STEP_BLOODSTONE = 12
Global Const $STORY_STEP_LAB = 13
Global Const $STORY_STEP_GOLEMANCER = 14
Global Const $STORY_STEP_RENK = 15
Global Const $STORY_STEP_LITTLE_HELP = 16
Global Const $STORY_STEP_GOLEM = 17
Global Const $STORY_STEP_ASURA_REWARD = 18
Global Const $STORY_STEP_SEARCH = 19
Global Const $STORY_STEP_CHARR = 20
Global Const $STORY_STEP_DAWN = 21
Global Const $STORY_STEP_DOOMLORE = 22
Global Const $STORY_STEP_WARBAND = 23
Global Const $STORY_STEP_MUST_BE_DONE = 24
Global Const $STORY_STEP_ASSAULT = 25
Global Const $STORY_STEP_VANGUARD_REWARD = 26
Global Const $STORY_STEP_TRACKING = 27
Global Const $STORY_STEP_CURSE = 28
Global Const $STORY_STEP_FLAMES = 29
Global Const $STORY_STEP_BLOOD = 30
Global Const $STORY_STEP_VISION = 31
Global Const $STORY_STEP_GATE = 32
Global Const $STORY_STEP_ALLIES_REWARD = 33
Global Const $STORY_STEP_FINAL_VISION = 34
Global Const $STORY_STEP_HEART = 35
Global Const $STORY_STEP_DEPTHS = 36
Global Const $STORY_STEP_HEROES = 37
Global Const $STORY_STEP_DESTROYERS_REWARD = 38
Global Const $STORY_STEP_DONE = 39
Global Const $STORY_STEP_COUNT = 40
; This run goes from the way into Eye of the North through Against the Destroyers' reward.
Global Const $STORY_STEP_RUN_FIRST = 0
Global Const $STORY_STEP_ASURA_FIRST = 11
Global Const $STORY_STEP_ASURA_END = 19
Global Const $STORY_STEP_RUN_END = 39

Global $g_as_StepNames[$STORY_STEP_COUNT] = [ _
		"Reach Eye of the North", _
		"Hall of Monuments", _
		"Unlock Gunnar's Hold", _
		"Unlock Longeye's Ledge", _
		"Unlock Sifhalla", _
		"Unlock Olafstead", _
		"Unlock Umbral Grotto", _
		"Unlock Vlox's Falls", _
		"Unlock Gadd's Encampment", _
		"Unlock Rata Sum", _
		"Unlock Tarnished Haven", _
		"Finding Gadd", _
		"Finding the Bloodstone", _
		"Lab Space", _
		"The Elusive Golemancer", _
		"A Little Help: Renk", _
		"A Little Help", _
		"G.O.L.E.M.", _
		"The Knowledgeable Asura", _
		"Search for the Ebon Vanguard", _
		"Against the Charr", _
		"The Dawn of Rebellion", _
		"Unlock Doomlore Shrine", _
		"Warband of Brothers", _
		"What Must Be Done", _
		"Assault on the Stronghold", _
		"The Missing Vanguard", _
		"Tracking the Nornbear", _
		"Curse of the Nornbear", _
		"Flames of the Bear Spirit", _
		"Blood Washes Blood", _
		"Vision of the Raven Spirit", _
		"A Gate Too Far", _
		"Northern Allies", _
		"The Final Vision", _
		"Heart of the Shiverpeaks", _
		"Destruction's Depths", _
		"A Time for Heroes", _
		"Against the Destroyers", _
		"Done" _
		]
; The chain each step belongs to, shown beside it. Progress files still store the step name.
Global $g_as_StepChain[$STORY_STEP_COUNT] = [ _
		"Story", _
		"Story", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Outposts", _
		"Asura, Gadd", _
		"Asura, Gadd", _
		"Asura, Oola", _
		"Asura, Oola", _
		"Asura, Renk", _
		"Asura, Renk", _
		"Asura", _
		"Asura", _
		"Ebon Vanguard", _
		"Ebon Vanguard", _
		"Ebon Vanguard", _
		"Outposts", _
		"Ebon Vanguard", _
		"Ebon Vanguard", _
		"Ebon Vanguard", _
		"Ebon Vanguard", _
		"Norn, Jora", _
		"Norn, Jora", _
		"Norn, Egil", _
		"Norn, Egil", _
		"Norn, Olaf", _
		"Norn, Olaf", _
		"Norn", _
		"Finale", _
		"Finale", _
		"Finale", _
		"Finale", _
		"Finale", _
		"Story" _
		]
Global $g_ab_StepDone[$STORY_STEP_COUNT]

Global Const $MAP_LIONS_ARCH = 55
Global Const $MAP_LIONS_ARCH_WINTERSDAY = 809
Global Const $MAP_NORTH_KRYTA = 58
Global Const $MAP_KAINENG = 194
Global Const $MAP_BUKDEK = 240
Global Const $MAP_KAMADAN = 449
Global Const $MAP_KAMADAN_HALLOWEEN = 818
Global Const $MAP_KAMADAN_WINTERSDAY = 819
Global Const $MAP_KAMADAN_NEW_YEAR = 820
Global Const $MAP_PLAINS_OF_JARIN = 430
Global Const $MAP_ICE_CLIFF = 499
Global Const $MAP_RIVEN_EARTH = 501
Global Const $MAP_ALCAZIA_TANGLE = 572
Global Const $MAP_VARAJAR = 513
Global Const $MAP_NORRHART = 548
Global Const $MAP_JAGA = 546
Global Const $MAP_BJORA = 654 ; Blood Washes Blood instance
Global Const $MAP_ICE_FLOE = 553
Global Const $MAP_ALCAZIA = 558
Global Const $MAP_ARBOR = 566
Global Const $MAP_MAGUS = 569
Global Const $MAP_SPARKFLY = 572
Global Const $MAP_VLOX = 624
Global Const $MAP_BATTLEDEPTHS = 625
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
Global Const $MAP_DALADA = 647
Global Const $MAP_DOOMLORE = 648
Global Const $MAP_GROTHMAR = 649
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
Global Const $DIALOG_DEPTHS_ACCEPT = 0x833001
Global Const $DIALOG_HEROES_REWARD = 0x836507
Global Const $DIALOG_YES = 0x84
Global Const $DIALOG_ENTER = 0x86

; The eighteen arc quests, each on its own chain:
; step, quest, umbrella quest, earlier quests in the same chain, later quests in the same chain, umbrella objective it ends with.
; The Knowledgeable Asura is three chains. Gadd is Finding Gadd then Finding the Bloodstone. Oola is Lab Space then The Elusive Golemancer.
; Renk is A Little Help: meet him in Riven Earth, then again in Alcazia Tangle once Gadd and Oola are recruited. G.O.L.E.M. needs all three.
; A quest on one of those chains does not finish a quest on another.
; The Missing Vanguard is one chain, in this order.
; Northern Allies is Jora's chain, then two chains that do not depend on each other: Egil, and Olaf.
; A Little Help's first meeting is its own step, so it is not in this table.
Global Const $STORY_PLAN_STEP = 0
Global Const $STORY_PLAN_QUEST = 1
Global Const $STORY_PLAN_UMBRELLA = 2
Global Const $STORY_PLAN_EARLIER = 3
Global Const $STORY_PLAN_LATER = 4
Global Const $STORY_PLAN_OBJECTIVE = 5
Global Const $g_a_StoryPlan[18][6] = [ _
		[$STORY_STEP_FINDING_GADD, 819, 915, "", "818,815", "Recruit Gadd"], _
		[$STORY_STEP_BLOODSTONE, 818, 915, "819", "815", "Recruit Gadd"], _
		[$STORY_STEP_LAB, 812, 915, "", "807,815", "Enlist Oola"], _
		[$STORY_STEP_GOLEMANCER, 807, 915, "812", "815", "Enlist Oola"], _
		[$STORY_STEP_LITTLE_HELP, 820, 915, "818,807", "815", "Acquire Renk"], _
		[$STORY_STEP_GOLEM, 815, 915, "820", "", "golem foundry"], _
		[$STORY_STEP_SEARCH, 792, 793, "", "790,908,791,909,906", "clues about the Vanguard"], _
		[$STORY_STEP_CHARR, 790, 793, "792", "908,791,909,906", "clues about the Vanguard"], _
		[$STORY_STEP_DAWN, 908, 793, "792,790", "791,909,906", "warband"], _
		[$STORY_STEP_WARBAND, 791, 793, "792,790,908", "909,906", "warband"], _
		[$STORY_STEP_MUST_BE_DONE, 909, 793, "792,790,908,791", "906", "remaining Ebon Vanguard"], _
		[$STORY_STEP_ASSAULT, 906, 793, "792,790,908,791,909", "", "remaining Ebon Vanguard"], _
		[$STORY_STEP_TRACKING, 808, 905, "", "806,800,907,814,813", "Assist Jora"], _
		[$STORY_STEP_CURSE, 806, 905, "808", "800,907,814,813", "Assist Jora"], _
		[$STORY_STEP_FLAMES, 800, 905, "808,806", "907", "Speak with Egil"], _
		[$STORY_STEP_BLOOD, 907, 905, "808,806,800", "", "Speak with Egil"], _
		[$STORY_STEP_VISION, 814, 905, "808,806", "813", "Speak with Olaf"], _
		[$STORY_STEP_GATE, 813, 905, "808,806,814", "", "Speak with Olaf"] _
		]

Global Const $STORY_FAIL_LIMIT = 8
Global Const $STORY_FAIL_LIMIT_BLOCKED = 2

Global Const $MODEL_JALIS = 6238
Global Const $MODEL_JORA = 6034
Global Const $MODEL_JORA_ALT = 6374
Global Const $MODEL_GWEN = 6021
Global Const $MODEL_OGDEN = 5983
Global Const $MODEL_VEKK = 5964
Global Const $MODEL_POOL = 5959
Global Const $MODEL_SIEGE_DEVOURER = 6582
Global Const $MODEL_KEIRAN_BOW = 35829

Global Const $STORY_ARRIVE = 180
Global Const $STORY_PASS = 350 ; an intermediate waypoint is handed on from here
Global Const $STORY_RESEND_MS = 1500 ; a move still under way is sent again this often
Global Const $STORY_AHEAD_STEPS = 6
Global Const $STORY_AHEAD_DIST = 2500
Global Const $STORY_EGIL_BEHIND = 1500
Global Const $STORY_EGIL_NEAR = 1000
Global Const $STORY_EGIL_WAIT_MS = 6000
Global Const $STORY_EGIL_AGAIN_MS = 20000
Global Const $STORY_TALK = 250
Global Const $STORY_GOLD_MODEL = 2511
Global Const $STORY_GOLD_RANGE = 1000
Global Const $STORY_GOLD_MS = 5000
Global $g_ai_StoryGoldFailed[0]
Global $g_i_StoryGoldMap = 0
Global $g_i_StoryGoldUp = 0
; The recipe moves from the one being walked on, for handing on and skipping ahead
Global $g_a_StoryAhead[$STORY_AHEAD_STEPS + 1][2]
Global $g_i_StoryAheadCount = 0
Global $g_i_StoryAheadSkip = 0
Global $g_b_StoryPassed = False
Global $g_i_StoryArrive = 180
Global $g_h_StoryFightQuiet = 0
Global $g_b_StoryEscort = False
Global $g_b_StoryFlee = False ; run past foes and gold
Global $g_i_StoryFleeQuest = 0 ; stop fighting once this quest is in the log
Global $g_h_StoryEscortWaited = 0

Global $g_b_StoryPaused = False
Global $g_b_StoryRunning = False
; The Repeat tab owns the run. $g_b_RepeatNorn is on while one of the Norn quests is being repeated.
Global $g_b_RepeatMode = False
Global $g_b_RepeatNorn = False
Global $g_h_RepeatLast = 0
Global $g_b_StoryOutpostWalk = False
Global $g_b_PathfinderReady = False
Global $g_b_PathfinderFailed = False
Global $g_i_StoryPathMap = 0
Global $g_b_SkillCacheReady = False
Global $g_i_SkillCacheMap = 0
Global $g_i_Step = 0
Global $g_b_StoryBlessing = False
Global $g_h_StoryBlessScan = 0
Global $g_i_StoryBlessMap = 0
Global $g_ai_StoryBlessTalked[0]
; With Norn Hunting Party on, another shrine Norn is only visited once this many more enemies are slain.
Global Const $STORY_BLESS_SLAIN = 25
Global $g_i_StoryBlessSlainAt = 0
Global $g_i_StoryBlessUp = 0
Global $g_p_StoryChatLog = 0
; "%num1% enemies slain." in the chat log: 0x8102, 0x1F45 as one dword.
Global Const $STORY_CHAT_SLAIN = 0x1F458102
Global $g_b_NeedResume = False
Global $g_b_AcceptStepPick = False
Global $g_i_PendingStepPick = -1
Global $g_h_MainGui = 0
Global $g_h_LogEdit = 0
Global $g_h_QuestList = 0
Global $g_h_QuestListRead = 0
Global $g_s_QuestListShown = ""
Global $g_s_CharName = ""
Global $g_s_CurrentHeader = ""
Global $g_h_CinematicSkip = 0
Global $g_b_CinematicLogged = False
Global $g_i_ForcedStep = -1
Global $g_i_PickedStep = -1
Global $g_ai_StepFails[$STORY_STEP_COUNT]
Global $g_s_StoryBlocked = ""
Global $g_b_StoryQuestSeen = False
; Words in a quest's stored objectives: between two of them, before the sentence, and at the start of a finished one.
Global Const $STORY_CODE_NEXT = 0x2
Global Const $STORY_CODE_ARGUMENT = 0x10A
Global Const $STORY_CODE_FINISHED = 0x2AF5
; Wiki order of the objectives. The game stores each line as a string id and a finished or open mark.
; The name comes from that order, so the story does not ask the game to decode the sentence.
Global Const $g_as_AsuraObjectives[9] = [ _
		"Seek assistance from the Asura.", _
		"Speak to Vekk in the Hall of Monuments.", _
		"Journey through the Asura Gate in the Vloxen Excavations.", _
		"Assemble a krewe for project G.O.L.E.M.", _
		"Recruit Gadd to help with the project.", _
		"Enlist Oola to help with the project.", _
		"Acquire Renk's help with the project.", _
		"Protect the golem foundry from the Destroyers.", _
		"See Mamp for your reward." _
		]
Global Const $g_as_VanguardObjectives[6] = [ _
		"Search for the Ebon Vanguard in the Charr homelands.", _
		"Speak to Gwen in the Hall of Monuments.", _
		"Travel to Longeye's Ledge and search for clues about the Vanguard.", _
		"Free Pyre's warband and gain their aid.", _
		"Free the remaining Ebon Vanguard from the stronghold of Hierophant Burntsoul.", _
		"See Captain Langmar for your reward." _
		]
; Northern Allies as the game lists it. Tracking the Nornbear and Curse of the Nornbear share the "Assist Jora" line.
; Each line is named by its string id, so a line the game leaves out does not shift the others.
Global Const $g_ai_NornObjectiveIds[7] = [62150, 75872, 62138, 62139, 62142, 62140, 62141]
Global Const $g_as_NornObjectives[7] = [ _
		"Convince the Norn to ally with you.", _
		"Speak to Ogden Stonehealer in the Hall of Monuments.", _
		"Seek out Jora near the Eye of the North.", _
		"Assist Jora, despite her reservations, in her hunt.", _
		"Ask Sif for information on Olaf Olafson and Egil Fireteller.", _
		"Speak with Egil Fireteller in Jaga Moraine.", _
		"Speak with Olaf Olafson in Olafstead." _
		]
; The first six lines of Against the Destroyers, as the game stores them. The lines after them are named in order.
Global Const $g_ai_DestroyerObjectiveIds[6] = [73219, 73220, 73221, 73222, 73223, 73226]
Global Const $STORY_DESTROYER_POOL_LINE = 5
Global Const $g_as_DestroyerObjectives[9] = [ _
		"Speak with Jora.", _
		"Investigate the Eye of the North.", _
		"Seek assistance from the Asura.", _
		"Gain the Norn as allies.", _
		"Search for the Ebon Vanguard in the Charr homelands.", _
		"Look into the scrying pool at the Eye of the North.", _
		"Seek out Jalis Ironhammer and help summon the power of the Great Dwarf.", _
		"Eliminate the Destroyers.", _
		"See Droknar for your reward." _
		]
Global Const $g_as_LittleHelpObjectives[5] = [ _
		"Seek Renk in Riven Earth and recruit him for the project.", _
		"Meet Renk at his laboratory in Alcazia Tangle once you've recruited Gadd and Oola.", _
		"Eliminate the Destroyers.", _
		"Speak to Renk.", _
		"Talk to Mamp in Rata Sum regarding the G.O.L.E.M. project." _
		]
Global $g_ai_ObjectiveQuest[8] = [0, 0, 0, 0, 0, 0, 0, 0]
Global $g_as_ObjectiveText[8] = ["", "", "", "", "", "", "", ""]
Global $g_ah_ObjectiveRead[8] = [0, 0, 0, 0, 0, 0, 0, 0]

; The walk that opens each outpost and the outpost it starts from. The unlock steps and the quest steps use this.
Global Const $g_a_StoryOutposts[10][4] = [ _
		[$MAP_GUNNAR, $MAP_EOTN, "eotn_to_gunnars", "Gunnar's Hold"], _
		[$MAP_LONGEYE, $MAP_GUNNAR, "gunnars_to_longeyes", "Longeye's Ledge"], _
		[$MAP_DOOMLORE, $MAP_LONGEYE, "longeyes_to_doomlore", "Doomlore Shrine"], _
		[$MAP_SIFHALLA, $MAP_GUNNAR, "gunnars_to_sifhala", "Sifhalla"], _
		[$MAP_OLAFSTEAD, $MAP_SIFHALLA, "sifhalla_to_olafstead", "Olafstead"], _
		[$MAP_UMBRAL, $MAP_OLAFSTEAD, "olafstead_to_umbral_grotto", "Umbral Grotto"], _
		[$MAP_VLOX, $MAP_UMBRAL, "umbral_grotto_to_vlox", "Vlox's Falls"], _
		[$MAP_GADDS, $MAP_VLOX, "vlox_to_gadds", "Gadd's Encampment"], _
		[$MAP_RATA, $MAP_VLOX, "vlox_to_rata", "Rata Sum"], _
		[$MAP_TARNISHED, $MAP_RATA, "rata_to_tarnished", "Tarnished Haven"] _
		]
