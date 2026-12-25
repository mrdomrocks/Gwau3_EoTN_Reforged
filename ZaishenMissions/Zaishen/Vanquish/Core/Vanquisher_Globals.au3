#include-once
; Master Vanquisher globals loaded before GwAu3_AddOns.au3 (avoid duplicate constant errors)

Global Const $VANQUISHER_APP_DIR = @ScriptDir & "\Vanquish" ; Zaishen's copy of the engine
Global Const $VANQUISHER_CONFIG_DIR = $VANQUISHER_APP_DIR & "\Config"
Global Const $VANQUISHER_CHAR_INI = $VANQUISHER_CONFIG_DIR & "\Vanquisher.ini"
Global Const $VANQUISHER_CHAR_INI_LOCAL = $VANQUISHER_CONFIG_DIR & "\Vanquisher.local.ini"
Global Const $VANQUISHER_LOG_DIR = @ScriptDir & "\logs" ; <character> <yyyy-mm-dd>.log, one a character a day
Global Const $VANQUISHER_LOG_APP = StringRegExpReplace(@ScriptName, "\.[^.]*$", "") ; the log's name before a character is attached (the bot's own)

Global Enum $INSTANCETYPE_OUTPOST = 0, $INSTANCETYPE_EXPLORABLE, $INSTANCETYPE_LOADING

Global Enum $BAG_Backpack = 1, $BAG_BeltPouch, $BAG_Bag1, $BAG_Bag2, $BAG_EquipmentPack, $BAG_UnclaimedItems = 7, $BAG_Storage1, $BAG_Storage2, _
        $BAG_Storage3, $BAG_Storage4, $BAG_StorageAnniversary, $BAG_Storage5, $BAG_Storage6, $BAG_Storage7, $BAG_Storage8

Global Enum $HERO_Norgu = 1, $HERO_Goren, $HERO_Tahlkora, $HERO_MasterOfWhispers, $HERO_AcolyteJin, $HERO_Koss, $HERO_Dunkoro, $HERO_AcolyteSousuke, $HERO_Melonni, _
        $HERO_ZhedShadowhoof, $HERO_GeneralMorgahn, $HERO_MargridTheSly, $HERO_Olias = 14, $HERO_Razah, $HERO_MOX, $HERO_Jora = 18, $HERO_PyreFierceshot, _
        $HERO_Livia = 21, $HERO_Hayda, $HERO_Kahmu, $HERO_Gwen, $HERO_Xandra, $HERO_Vekk, $HERO_Ogden
Global Enum $HERO_MercenaryHero1 = 28, $HERO_MercenaryHero2 = 29, $HERO_MercenaryHero3 = 30, $HERO_MercenaryHero4 = 31, $HERO_MercenaryHero5 = 32, $HERO_MercenaryHero6 = 33, $HERO_MercenaryHero7 = 34, $HERO_MercenaryHero8 = 35

; Standard loot pickup defaults (used by GwAu3_AddOns CanPickUp)
Global $isGoldPickup = True
Global $g_b_Vanquisher_SkipCoins = False ; leave gold coins lying (a mission where the walk to them costs too much time)
Global $g_b_Vanquisher_PickCoins = True ; the bot's "Gold coins" loot option (off: coins are never picked up)
Global $g_s_Vanquisher_ZonedHook = "" ; called first in VQ(), on reaching the zone ("": none)
Global $g_s_Vanquisher_BlessHook = "" ; called with the NPC's X, Y after a blessing is taken (a Multibox leader has its followers take it too)
Global $g_s_Vanquisher_HoldHook = "" ; called between fights while walking (a Multibox leader holds for a dropped follower)
Global $g_s_Vanquisher_OutpostHook = "" ; called in the outpost before going out, after Hard Mode is set ("": none)
Global $isPurplePickup = False
Global $isBluePickup = False
Global $isWhiteRarityPickup = False
Global $isWhitePickup = True
Global $isBlackPickup = True
Global $isOtherPickup = False
Global $isCollPickup = False
Global $isCSalvPickup = False
Global $isCBagPickup = False

; Dyes to pickup: black (1670), white (1678)
Global Const $VANQUISHER_DYE_MODEL_IDS[] = [1670, 1678]

; Tomes to pickup [20]
Global Const $VANQUISHER_TOME_MODEL_IDS[] = [21796, 21797, 21798, 21799, 21800, 21801, 21802, 21803, 21804, 21805, 21786, 21787, 21788, 21789, 21790, 21791, 21792, 21793, 21794, 21795]
; Alcohol to pickup [17]
Global Const $VANQUISHER_ALCOHOL_MODEL_IDS[] = [910, 2513, 5585, 6049, 6366, 6367, 6375, 15477, 19171, 22190, 24593, 28435, 30855, 31145, 31146, 35124, 36682]
; Pcons to pickup or use [39]
Global Const $VANQUISHER_PCON_MODEL_IDS[] = [910, 5585, 6366, 6375, 22190, 24593, 28435, 30855, 31145, 35124, 36682, 6376, 21809, 21810, 21813, 36683, 21492, 21812, 22269, 22644, 22752, 28436, 15837, 21490, 30648, 31020, 6370, 21488, 21489, 22191, 26784, 28433, 5656, 18345, 21491, 37765, 21833, 28433, 28434]
; DP removers in eating order: party-wide first, then own from least to most removed. Elixir of Valor left out.
Global Const $VANQUISHER_DEATH_MODEL_IDS[] = [$GC_I_MODELID_FOUR_LEAF_CLOVER, $GC_I_MODELID_OATH_OF_PURITY, _
        $GC_I_MODELID_HONEYCOMB, $GC_I_MODELID_RAINBOW_CC, $GC_I_MODELID_PUMPKIN_COOKIE, $GC_I_MODELID_SEAL_OF_THE_DRAGON_EMPIRE, _
        $GC_I_MODELID_SHINING_BLADE_RATION, $GC_I_MODELID_WINTERGREEN_CC, $GC_I_MODELID_REFINED_JELLY, $GC_I_MODELID_PEPPERMINT_CC]

; Bird's Eye Compass (ModelID 38614, ItemID 58, Type 9 / $GC_I_TYPE_USABLE)
Global Const $VANQUISHER_BIRDSEYE_COMPASS_MODEL_ID = 38614
Global Const $VANQUISHER_BIRDSEYE_MAX_MISSES = 6 ; bag scans that found no compass before giving up on this zone

Global $OpenedChestAgentIDs[1] = [0]
Global $aChestID[24]
$aChestID[0] = 65   ; Krytan Chest
$aChestID[1] = 66   ; Elonian Chest
$aChestID[2] = 67   ; Maguuma Chest
$aChestID[3] = 68   ; Phantom Chest
$aChestID[4] = 69   ; Ascalonian Chest
$aChestID[5] = 70   ; Miners Chest
$aChestID[6] = 71   ; Steel Chest
$aChestID[7] = 72   ; Shiverpeak Chest
$aChestID[8] = 73   ; Darkstone Chest
$aChestID[9] = 74   ; Obsidian Chest
$aChestID[10] = 4576 ; Forbidden Chest
$aChestID[11] = 4577 ; Kurzick Chest
$aChestID[12] = 4578 ; Stoneroot Chest
$aChestID[13] = 4579 ; Shing Jea Chest
$aChestID[14] = 4580 ; Luxon Chest
$aChestID[15] = 4581 ; Deep Jade Chest
$aChestID[16] = 4582 ; Canthan Chest
$aChestID[17] = 6061 ; Ancient Elonian Chest
$aChestID[18] = 6062 ; Istani Chest
$aChestID[19] = 6063 ; Vabbi Chest
$aChestID[20] = 6064 ; Kournan Chest
$aChestID[21] = 6065 ; Margonite Chest
$aChestID[22] = 7053 ; Demonic Chest
$aChestID[23] = 8141 ; Locked Chest

; Faction guild donation: 5k per deposit packet, start only once 10k+ is held
Global Const $VANQUISHER_FACTION_DONATE_CHUNK = 5000
Global Const $VANQUISHER_FACTION_DONATE_MIN = 10000
; What "Turn in faction" spends it on: the alliance gets the most out of it, amber/jadeite is for a maxed title
Global Const $VANQUISHER_FACTION_USE_DONATE = "Donate to alliance"
Global Const $VANQUISHER_FACTION_USE_RESOURCE = "Amber / Jadeite"

; Heroes' Trifecta (a full conset in one, tried first) and Empowering Feast (30 min, used before the separate pcons)
Global Const $VANQUISHER_TRIFECTA_MODEL_ID = $GC_I_MODELID_HEROES_TRIFECTA
Global Const $VANQUISHER_FEAST_MODEL_ID = $GC_I_MODELID_EMPOWERING_FEAST
Global Const $VANQUISHER_FEAST_MS = 30 * 60000
; Timers since a feast that took (untracked pie/war supplies held back) / one that didn't (not retried meanwhile)
Global $g_h_Vanquisher_FeastUsed = 0, $g_h_Vanquisher_FeastFailed = 0

; BU pcons; Drake Kabob and Pahnai Salad last (no Empowering Feast equivalent)
Global Const $VANQUISHER_BU_MODEL_IDS[] = [ _
		$GC_I_MODELID_CANDY_CORN, _
		$GC_I_MODELID_CUPCAKE, _
		$GC_I_MODELID_CANDY_APPLE, _
		$GC_I_MODELID_PUMPKIN_PIE, _
		$GC_I_MODELID_GOLDEN_EGG, _
		$GC_I_MODELID_SKALEFIN_SOUP, _
		$GC_I_MODELID_WAR_SUPPLIES, _
		$GC_I_MODELID_DRAKE_KABOB, _
		$GC_I_MODELID_PAHNAI_SALAD _
]
; Parallel effect skill IDs (0 = no effect tracking, use if item present)
Global Const $VANQUISHER_BU_EFFECT_IDS[] = [ _
		$GC_I_SKILL_ID_CANDY_CORN_SKILL, _
		$GC_I_SKILL_ID_BIRTHDAY_CUPCAKE_SKILL, _
		$GC_I_SKILL_ID_CANDY_APPLE_SKILL, _
		0, _
		$GC_I_SKILL_ID_GOLDEN_EGG_SKILL, _
		0, _
		0, _
		$GC_I_SKILL_ID_DRAKE_SKIN, _
		$GC_I_SKILL_ID_PAHNAI_SALAD_ITEM_EFFECT _
]
; The first N are what an Empowering Feast gives: these tell whether a feast is on
Global Const $VANQUISHER_BU_FEAST_COUNT = 7
; All summons; the first in the bags is used. 38369 = Cracked Ascalonian War Horn (BotsHub GWA2_ID_Items.au3, Apache 2.0).
Global Const $VANQUISHER_STONE_MODEL_IDS[] = [ _
		38369, _
		$GC_I_MODELID_MERCANTILE_SUMMONING_STONE, _
		$GC_I_MODELID_TENGU_SUPPORT_FLARE, _
		$GC_I_MODELID_IMPERIAL_GUARD_REINFORCEMENT_ORDER, _
		$GC_I_MODELID_AUTOMATON_SUMMONING_STONE, _
		$GC_I_MODELID_IGNEOUS_SUMMONING_STONE, _
		$GC_I_MODELID_CHITINOUS_SUMMONING_STONE, _
		$GC_I_MODELID_MYSTICAL_SUMMONING_STONE, _
		$GC_I_MODELID_AMBER_SUMMONING_STONE, _
		$GC_I_MODELID_ARTIC_SUMMONING_STONE, _
		$GC_I_MODELID_DEMONIC_SUMMONING_STONE, _
		$GC_I_MODELID_GELATINOUS_SUMMONING_STONE, _
		$GC_I_MODELID_FOSSILIZED_SUMMONING_STONE, _
		$GC_I_MODELID_JADEITE_SUMMONING_STONE, _
		$GC_I_MODELID_MISCHIEVOUS_SUMMONING_STONE, _
		$GC_I_MODELID_FROSTY_SUMMONING_STONE, _
		$GC_I_MODELID_MYSTERIOUS_SUMMONING_STONE, _
		$GC_I_MODELID_ZAISHEN_SUMMONING_STONE, _
		$GC_I_MODELID_GHASTLY_SUMMONING_STONE, _
		$GC_I_MODELID_CELESTIAL_SUMMONING_STONE, _
		$GC_I_MODELID_SHINING_BLADE_WAR_HORN, _
		$GC_I_MODELID_LEGIONNAIRE_SUMMONING_STONE _
]
Global Const $VANQUISHER_CONSUMABLE_BUFFER_MS = 1800000 ; 30 min between stone summons while pet is alive
Global Const $VANQUISHER_CONSUMABLE_DEBOUNCE_MS = 5000 ; short anti-spam after use while effect applies
Global Const $VANQUISHER_CONSUMABLE_POLL_MS = 10000 ; check effects every 10s during movement (not every tick)
Global Const $VANQUISHER_REZ_COMBAT_WAIT_MS = 30000 ; max wait for party rez during aggro movement
Global Const $VANQUISHER_CONSET_RENEW_SHARE = 0.3 ; consets ran out mid-zone: use another set while more than this share of the foes is left
Global Const $VANQUISHER_STONE_INTERVAL = $VANQUISHER_CONSUMABLE_BUFFER_MS
Global $g_h_Vanquisher_FightTimer = 0
; A fight ends after FIGHT_MAX_MS, extended to FIGHT_HARD_MAX_MS while foes are still losing health
Global Const $VANQUISHER_FIGHT_MAX_MS = 120000
Global Const $VANQUISHER_FIGHT_HARD_MAX_MS = 600000
Global Const $VANQUISHER_FIGHT_PROGRESS_MS = 20000 ; how often a long fight checks the foes' health
Global Const $VANQUISHER_ENGAGED_RANGE = 2500 ; after a fight, a foe this close that is attacking, casting or closing in is still part of it
Global Const $VANQUISHER_HOLD_QUIET_MS = 2500 ; ...so the bot holds until none has looked engaged for this long
Global Const $VANQUISHER_HOLD_MAX_MS = 30000 ; ...but no longer than this (a foe casting on itself, a patrol walking our way)
Global Const $VANQUISHER_FIGHT_LEASH = 500 ; a fight stops once the character is aggro range + this from where it started
Global Const $VANQUISHER_LOOT_RANGE = 2000 ; loot farther than this is left: walking to it can pull the next group
Global $g_i_Vanquisher_FightRange = 1450
Global $g_h_Vanquisher_FightProgress = 0
Global $g_f_Vanquisher_FightFoeHP = 0

; Compass hunting near the end of a vanquish
Global Const $VANQUISHER_HUNT_MAX_REMAINING = 20 ; only hunt once this many foes or fewer are left
; ...and at most this share of the total (Kaineng zones add ambush groups to the total as they appear)
Global Const $VANQUISHER_HUNT_MAX_SHARE = 0.25
Global Const $VANQUISHER_HUNT_RANGE = 5000 ; compass radius
Global Const $VANQUISHER_HUNT_TIMEOUT_MS = 45000 ; give up on one target after this long

; Detours: a lone, reachable foe this close to the route is fought when safe (out of combat, party healthy).
; Per character: DetourRange under [Route] in Vanquisher.local.ini, 0 = off
Global Const $VANQUISHER_DETOUR_RANGE = 2500
Global Const $VANQUISHER_DETOUR_GROUP_RANGE = 1450 ; foes this close to the target are its own group
Global Const $VANQUISHER_DETOUR_CLEAR_RANGE = 2700 ; ...any other foe this close to it is a second group: no detour
Global Const $VANQUISHER_DETOUR_MIN_HP = 0.7 ; average party health needed to go looking for a fight
Global Const $VANQUISHER_DETOUR_SCAN_MS = 1000
Global Const $VANQUISHER_DETOUR_MAX_STRETCH = 1.3 ; ...and only when the walk there is at most this x the straight line (+500)
Global $g_i_Vanquisher_DetourRange = $VANQUISHER_DETOUR_RANGE
Global $g_h_Vanquisher_DetourScan = 0

; Last-seen spot of each living foe in this instance [id, x, y], for the end-of-pass sweep
Global $g_a_Vanquisher_LastSeen[0][3]
Global $g_i_Vanquisher_LastSeenMap = 0
Global $g_h_Vanquisher_LastSeenScan = 0
Global Const $VANQUISHER_LASTSEEN_SCAN_MS = 2000
Global Const $VANQUISHER_LASTSEEN_MAX_VISITS = 30 ; spots one sweep walks to at most
Global Const $VANQUISHER_LASTSEEN_WAIT_MS = 20000 ; stand at each spot this long for a patrol to come back round

; Resume from the nearest waypoint only once this share of the zone is already cleared
Global Const $VANQUISHER_RESUME_MIN_SHARE = 0.1

; Loop route = last waypoint this close to the first; rotated when entering further than LOOP_ROTATE_MIN from waypoint 1
Global Const $VANQUISHER_LOOP_CLOSE = 1500
Global Const $VANQUISHER_LOOP_ROTATE_MIN = 2500
Global Const $VANQUISHER_BLOCKED_PATHFIND = 4 ; blocked checks on a waypoint before Pathfinder looks for the way around
; Wall-sliding never reads as "blocked": not 150 closer in STALL_MS = stuck (Pathfinder, then sidestep);
; STALL_GIVE_UP in a row gives up on the waypoint
Global Const $VANQUISHER_STALL_MS = 6000
Global Const $VANQUISHER_STALL_GIVE_UP = 6
Global Const $VANQUISHER_FRUITLESS_FIGHTS = 3 ; fights in a row with no kill before trying to reach (or skip) the foes in range
Global Const $VANQUISHER_HUNT_STUCK_MS = 8000 ; give up when the distance hasn't closed for this long (unreachable)
Global Const $VANQUISHER_RESPAWN_TIMEOUT_MS = 120000 ; resign if a wiped party hasn't respawned at a shrine by then
Global Const $VANQUISHER_PORTAL_PUSH_STEP = 300 ; no load at a path's portal point: walk this much further per try
Global Const $VANQUISHER_PORTAL_PUSH_TRIES = 3
Global Const $VANQUISHER_GOOUT_MAX_TRIES = 3 ; walks out of a map that leave us on it, before the run starts over
Global Const $VANQUISHER_PORTAL_SNAP_RANGE = 2000 ; pushing didn't load: a real portal this close to the path's portal point is the one
Global Const $VANQUISHER_PORTAL_THROUGH = 300 ; walk this far past the portal's centre to go through it
Global Const $VANQUISHER_PORTAL_AVOID = 800 ; mid-vanquish, a fight this close to a zone portal steps back (and loot this close is left)
Global Const $VANQUISHER_PORTAL_BACKOFF = 1100 ; ...to this far from its centre
Global $g_i_Vanquisher_RouteMap = 0 ; the explorable a vanquish route pass is running in (0 = none); leaving it loses the vanquish
Global $g_a_Vanquisher_RoutePortals[0][2] ; its travel portals (x, y), read once as the pass starts
Global $g_h_Vanquisher_PortalCheck = 0
Global Const $VANQUISHER_ROUTE_START_RANGE = 1500 ; farther than this from a route's first waypoint, Pathfinder leads the way there
Global Const $VANQUISHER_TELEPORT_HOP = 3500 ; a Pathfinder path step this long is a teleporter (Crystal Desert); the bot walks around them where it can
Global $g_a_Vanquisher_TeleportBlocks[0][3] ; teleporter pads found on this map (x, y, radius), kept out of later paths
Global $g_i_Vanquisher_TeleportBlocksMap = 0
; Usable teleporters: map, platform x, y, landing x, y (4 switches around the platform)
Global $g_a_Vanquisher_Teleporters[2][5] = [ _
    [113, -5089, 6017, -8119, 9143], _ ; Prophet's Path: into the north-west corner
    [113, -8119, 9143, -5089, 6017]]   ; ...and back out
Global Const $VANQUISHER_TELEPORTER_LIT = 0x8000 ; set in a switch's NameProperties while it's lit
Global Const $VANQUISHER_TELEPORTER_TRIES = 6 ; steps onto the platform before giving up (it switches off if guessing takes too long)
Global $g_b_Vanquisher_InTeleporter = False ; walking to a platform: don't look for a teleporter again
Global Const $VANQUISHER_ONMAP_RETRIES = 1 ; foes left after both passes: go round the route this many more times before resigning (which loses the kills)
Global $g_i_Vanquisher_OnMapRetries = 0 ; ...used so far on this map visit
Global Const $VANQUISHER_NPC_SEARCH_RANGE = 2500 ; bounty/blessing NPC must stand this close to its map coordinates
Global Const $VANQUISHER_NPC_WALK_TIMEOUT_MS = 30000 ; give up walking to a bounty/blessing NPC after this
Global Const $VANQUISHER_STONE_RETRY_MS = 120000 ; wait between summoning stone attempts
Global Const $VANQUISHER_DP_MIN_MORALE = -15 ; eat death penalty consumables while morale is below this
Global Const $VANQUISHER_MAX_WIPES_AT_SPOT = 5 ; wipes at one spot in a zone before its vanquish is given up
Global Const $VANQUISHER_WIPE_SPOT_RANGE = 1000 ; wipes at waypoints this close together count as the same spot
Global $g_a_Vanquisher_WipeSpots[0][3] ; this zone's wipe spots [x, y, wipes]

; Route tab requests, handled by the main loop once the current attempt unwinds
Global $g_b_Vanquisher_SkipRequested = False
Global $g_b_Vanquisher_RetryRequested = False
; Pause button: the route holds at its next stop check for manual play
Global $g_b_Vanquisher_Paused = False

; Vanquish route: one row per queued zone. Columns are the $VQ_ROUTE_* indexes.
; $VQ_ROUTE_VQ is False for caravan zones that are only walked through.
Global Const $VQ_ROUTE_ZONE = 0, $VQ_ROUTE_STATUS = 1, $VQ_ROUTE_TRIES = 2, $VQ_ROUTE_WIPES = 3, $VQ_ROUTE_TIME = 4, $VQ_ROUTE_VQ = 5
Global Const $VQ_ROUTE_COLS = 6
Global $g_a_Vanquisher_Route[0][$VQ_ROUTE_COLS]
Global $g_a_Vanquisher_QueueRows[0] ; route row of each zone queue entry (caravans skip pass-through rows)

; Caravan mode: "" for a normal route, otherwise a caravan ID from _Vanquisher_CaravanIDs
Global $g_s_Vanquisher_Caravan = ""
Global $g_b_Vanquisher_CaravanChecksDirty = False ; route list checkboxes changed; applied on the next route tick
Global $g_b_Vanquisher_RouteListRefreshing = False
Global $g_h_Vanquisher_MapTimer = 0 ; running zone's timer; 0 while nothing is running
Global $g_i_Vanquisher_MapTimeShown = 0 ; frozen MAP TIME once a zone ends
Global $g_h_Vanquisher_SessionTimer = 0
Global $g_i_Vanquisher_SessionZones = 0, $g_i_Vanquisher_SessionWipes = 0, $g_i_Vanquisher_SessionFails = 0
Global $g_a_Vanquisher_HuntSkipIDs[0] ; compass targets the hunt couldn't walk to; only the hunt ignores them
Global $g_a_Vanquisher_DetourSkipIDs[0] ; foes the detour judged too far round to walk to; only the detour ignores them
Global $g_a_Vanquisher_UnreachableIDs[0] ; foes fought in range without a kill (up on a bridge); ignored everywhere
; Bounties only (Zaishen): skip unwalkable foes in range after each fight (_Vanquisher_SkipUnwalkableFoes)
Global $g_b_Vanquisher_SkipUnwalkable = False
; Respawner models whose kills no longer count: hunt, detours and sweep ignore them (still fought in range)
Global Const $VANQUISHER_RESPAWNER_STRIKES = 3 ; hunted kills of a model that didn't move the counter, in a row
Global $g_a_Vanquisher_RespawnStrikes[0][2] ; [model, strikes]
Global $g_a_Vanquisher_RespawnModels[0]

; Blessing/bounty NPCs are taken when the route passes within this range
Global Const $VANQUISHER_BLESSING_RANGE = 2500
Global $g_a_Vanquisher_BlessingTalked[0] ; NPC agents already talked to this instance
Global $g_h_Vanquisher_BlessingScan = 0

; Junundu skill IDs (bar slot order may vary — always resolve by SkillID), as in the API's GwAu3_Const_Skill.au3
Global Const $JUNUNDU_SKILL_FEAST = $GC_I_SKILL_ID_JUNUNDU_FEAST ; 1438, heals off a corpse
Global Const $JUNUNDU_SKILL_STRIKE = $GC_I_SKILL_ID_JUNUNDU_STRIKE ; 1439
Global Const $JUNUNDU_SKILL_SMASH = $GC_I_SKILL_ID_JUNUNDU_SMASH ; 1440
Global Const $JUNUNDU_SKILL_SIEGE = $GC_I_SKILL_ID_JUNUNDU_SIEGE1 ; 1441, ranged
Global Const $JUNUNDU_SKILL_SIEGE2 = $GC_I_SKILL_ID_JUNUNDU_SIEGE2 ; 2679, the other version of it
Global Const $JUNUNDU_SKILL_TUNNEL = $GC_I_SKILL_ID_JUNUNDU_TUNNEL ; 1442
Global Const $JUNUNDU_SKILL_LEAVE = $GC_I_SKILL_ID_LEAVE_JUNUNDU ; 1443, never cast
Global Const $JUNUNDU_SKILL_BITE = $GC_I_SKILL_ID_JUNUNDU_BITE ; 1862, melee
Global Const $JUNUNDU_SKILL_WAIL = $GC_I_SKILL_ID_JUNUNDU_WAIL ; 1865
Global Const $JUNUNDU_RANGE_MELEE = 400
Global Const $JUNUNDU_RANGE_SIEGE_MAX = 1450 ; Siege is used on any foe out of melee reach up to this far
Global Const $JUNUNDU_RANGE_AGGRO = 1450
Global Const $JUNUNDU_RANGE_FEAST = 144
Global Const $JUNUNDU_RANGE_WAIL = 1010
; Sulfur tripwire: only the Haze effect is visible, so keep a trail of hazeless spots to back out along
Global Const $VANQUISHER_HAZE_TRAIL = 8 ; hazeless spots kept to back out along
Global Const $VANQUISHER_HAZE_TRAIL_STEP = 100 ; ...at least this far apart
Global Const $VANQUISHER_HAZE_BACKOUT_MS = 3500 ; time to get back out before it kills
Global Const $VANQUISHER_HAZE_REMOUNT_TRIES = 3 ; goes at getting a wurm through to one waypoint before skipping it
Global Const $VANQUISHER_HAZE_SPOOR_RANGE = 5000 ; no spoor on the route: look this far (the compass) for one
Global $g_a_Vanquisher_HazeTrail[0][2] ; newest last
Global $g_i_Vanquisher_HazeTrailMap = 0 ; the map that trail is on
Global $g_b_Vanquisher_HazeTripped = False ; set when we backed out of sulfur; AggroMoveTo clears it, its route loop reads it
; A pillar only Junundu Smash knocks over (The Sulfurous Wastes): Smash is kept out of fights until it's down
Global $g_b_Vanquisher_SaveSmash = False
; "Use Pathfinder maps" option. Off: plugin never loaded, WalkNet only. On: map data downloaded once (~1.8 GB, ~19 GB unpacked).
Global $g_b_Vanquisher_UsePathfinder = False
; "Walk into the next zone when it's next door" option
Global $g_b_Vanquisher_WalkNextDoor = True
Global Const $VANQUISHER_NEXTDOOR_MAX_MS = 600000 ; the walk into the next zone gives up after this (fights on the way included)
Global $g_h_Vanquisher_NextDoorTimer = 0 ; running while walking into the next zone, 0 otherwise
; Walk to and unlock locked outposts
Global $g_b_Vanquisher_UnlockOutposts = False ; the effective switch, already ANDed with Pathfinder by each bot
Global $g_s_Vanquisher_UnlockHaveFunc = "" ; Multibox: extra "has it unlocked" check (every follower in the batch); "" = this character only
Global $g_b_Vanquisher_UnlockSmaller = False
Global $g_i_Vanquisher_UnlockPending = 0
Global $g_s_Vanquisher_UnlockTeamHook = ""
Global Const $VANQUISHER_UNLOCK_LEG_TRIES = 4
Global Const $VANQUISHER_UNLOCK_MAX_WIPES = 3
Global $g_b_Vanquisher_PillarDone = False
Global Const $VANQUISHER_PILLAR_TRIES = 3
Global Const $VANQUISHER_PILLAR_WAIT_MS = 90000 ; for Smash's adrenaline, at the spot the foes up on the ledge hit us
Global $g_h_Vanquisher_ConsumablePollTimer = 0
Global $g_h_Vanquisher_StoneTimer = 0
Global $g_a_Vanquisher_BULastUsed[UBound($VANQUISHER_BU_MODEL_IDS)]
Global $g_a_Vanquisher_BUUsedThisZone[UBound($VANQUISHER_BU_MODEL_IDS)]
Global $g_a_Vanquisher_ConsetLastUsed[3]
Global $g_b_Vanquisher_ConsetAppliedThisZone = False
Global $g_b_Vanquisher_BirdsEyeAppliedThisZone = False
Global $g_i_Vanquisher_BirdsEyeMisses = 0

; $g_h_EditText is declared by the GwAu3 API this story completer already includes.

; Character/client attach (AscEnd-style GwAu3 integration)
Global Const $doLoadLoggedChars = True
Global $ProcessID = ""
Global $Bot_Core_Initialized = False

; Legacy GWA/GWAPI names still referenced by some launcher builds (e.g. Gw2Auto_Reforged.au3)
Global $nHandle = 0
Global $nPID = 0

; Vanquish baseline on zone-in (foes remaining/killed when entering the explorable)
Global $g_i_Vanquisher_InitialFoesToKill = -1
Global $g_i_Vanquisher_InitialFoesKilled = 0
Global $g_b_Vanquisher_CounterUnreliable = False
Global $g_i_Vanquisher_SessionStartKilled = 0
Global $g_b_Vanquisher_HasRunRoute = False
Global $g_b_Vanquisher_RunFinished = False
Global $g_b_Vanquisher_FactionTurnInFailed = False ; a turn-in took no faction, so don't go back every run
Global $g_b_Vanquisher_AbortRoute = False
Global $g_b_Vanquisher_DeathResignPending = False
Global $g_b_Vanquisher_CombatAIReady = False
Global $g_b_Vanquisher_SkillBarEmpty = False ; cached while the bar still read empty (just zoned); recached once skills show
Global $g_b_Vanquisher_TransitOnly = False
Global $g_i_Vanquisher_GoOutLastMapHandled = -1
Global $g_i_TearsRoute_LastMapHandled = -1
Global $g_i_StingrayRoute_LastMapHandled = -1

; Multi-zone queue (copied from the Route tab on Start, run in order)
Global $g_a_VanquisherZoneQueue[0]
Global $g_i_VanquisherZoneQueueIndex = -1
Global $g_b_Vanquisher_QueueAdvanced = False
Global $g_b_Vanquisher_SessionStarted = False
Global $g_b_AscalonCaravan_VisitedDG = False
