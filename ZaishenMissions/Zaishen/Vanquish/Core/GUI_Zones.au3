#include-once
Global $g_a_VanquisherZones[1][5]
Global $g_i_VanquisherZoneCount = 0

Func _Vanquisher_InitZones()
    Static $bDone = False
    If $bDone Then Return
    $bDone = True
    Global $g_a_VanquisherZones, $g_i_VanquisherZoneCount
    ; Zone order follows Core/Linker.au3 / Maps folder order: Prophecies, Factions, Nightfall, EotN.
    ; Ascalon caravan: TV -> Foothills -> Diessa -> FTC -> DG -> Breach -> Old Ascalon -> Regent -> Pockmark -> Eastern Frontier
    Local $sData = _
        "TravelersVale|TRAVELER''S VALE|Prophecies|0|Ascalon" & @CRLF & _
        "AscalonFoothills|ASCALON FOOTHILLS|Prophecies|0|Ascalon" & @CRLF & _
        "DiessaLowlands|DIESSA LOWLANDS|Prophecies|0|Ascalon" & @CRLF & _
        "FlameTempleCorridor|FLAME TEMPLE CORRIDOR|Prophecies|0|Ascalon" & @CRLF & _
        "DragonsGullet|DRAGON''S GULLET|Prophecies|0|Ascalon" & @CRLF & _
        "TheBreach|THE BREACH|Prophecies|0|Ascalon" & @CRLF & _
        "OldAscalon|OLD ASCALON|Prophecies|0|Ascalon" & @CRLF & _
        "RegentValley|REGENT VALLEY|Prophecies|0|Ascalon" & @CRLF & _
        "PockmarkFlats|POCKMARK FLATS|Prophecies|0|Ascalon" & @CRLF & _
        "EasternFrontier|EASTERN FRONTIER|Prophecies|0|Ascalon" & @CRLF & _
        "AnvilRock|ANVIL ROCK|Prophecies|0|Northern Shiverpeaks" & @CRLF & _
        "DeldrimorBowl|DELDRIMOR BOWL|Prophecies|0|Northern Shiverpeaks" & @CRLF & _
        "GriffonsMouth|GRIFFON''S MOUTH|Prophecies|0|Northern Shiverpeaks" & @CRLF & _
        "IronHorseMine|IRON HORSE MINE|Prophecies|0|Northern Shiverpeaks" & @CRLF & _
        "DryTop|DRY TOP|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "EttinsBack|ETTIN''S BACK|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "MamnoonLagoon|MAMNOON LAGOON|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "ReedBog|REED BOG|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "SageLands|SAGE LANDS|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "Silverwood|SILVERWOOD|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "TangleRoot|TANGLE ROOT|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "TheFalls|THE FALLS|Prophecies|0|Maguuma Jungle" & @CRLF & _
        "DivinersAscent|DIVINER''S ASCENT|Prophecies|0|Crystal Desert" & @CRLF & _
        "ProphetsPath|PROPHET PATH|Prophecies|0|Crystal Desert" & @CRLF & _
        "SaltFlats|SALT FLATS|Prophecies|0|Crystal Desert" & @CRLF & _
        "SkywardReach|SKYWARD REACH|Prophecies|0|Crystal Desert" & @CRLF & _
        "TheAridSea|THE ARID SEA|Prophecies|0|Crystal Desert" & @CRLF & _
        "TheScar|THE SCAR|Prophecies|0|Crystal Desert" & @CRLF & _
        "VultureDrifts|VULTURE DRIFTS|Prophecies|0|Crystal Desert" & @CRLF & _
        "CursedLands|CURSED LANDS|Prophecies|0|Kryta" & @CRLF & _
        "KessexPeak|KESSEX PEAK|Prophecies|0|Kryta" & @CRLF & _
        "MajestysRest|MAJESTY''S REST|Prophecies|0|Kryta" & @CRLF & _
        "NeboTerrace|NEBO TERRACE|Prophecies|0|Kryta" & @CRLF & _
        "NorthKrytaProvince|NORTH KRYTA PROVINCE|Prophecies|0|Kryta" & @CRLF & _
        "ScoundrelsRise|SCOUNDREL''S RISE|Prophecies|0|Kryta" & @CRLF & _
        "StingrayStrand|STINGRAY STRAND|Prophecies|0|Kryta" & @CRLF & _
        "TalmarkWilderness|TALMARK WILDERNESS|Prophecies|0|Kryta" & @CRLF & _
        "TearsoftheFallen|TEARS OF THE FALLEN|Prophecies|0|Kryta" & @CRLF & _
        "TheBlackCurtain|THE BLACK CURTAIN|Prophecies|0|Kryta" & @CRLF & _
        "TwinSerpentLakes|TWIN SERPENT LAKES|Prophecies|0|Kryta" & @CRLF & _
        "WatchtowerCoast|WATCHTOWER COAST|Prophecies|0|Kryta" & @CRLF & _
        "DreadnoughtsDrift|DREADNOUGHT''S DRIFTS|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "FrozenForest|FROZEN FOREST|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "GrenthsFootprint|GRENTH''S FOOTPRINT|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "IceFloe|ICE FLOE|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "IceDome|ICEDOME|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "LornarsPass|LORNAR''S PASS|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "MineralSprings|MINERAL SPRINGS|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "SnakeDance|SNAKE DANCE|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "SpearheadPeak|SPEARHEAD PEAK|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "TalusChute|TALUS CHUTE|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "TascasDemise|TASCA DEMISE|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "WitmansFolly|WITMAN''S FOLLY|Prophecies|0|Southern Shiverpeaks" & @CRLF & _
        "PerditionRock|PERDITION ROCK|Prophecies|0|Ring of Fire" & @CRLF & _
        "HaijuLagoon|HAIJU LAGOON|Factions|0|Shing Jea Island" & @CRLF & _
        "JayaBluffs|JAYA BLUFFS|Factions|0|Shing Jea Island" & @CRLF & _
        "KinyaProvince|KINYA PROVINCE|Factions|0|Shing Jea Island" & @CRLF & _
        "MinisterChosEstate|MINISTER''S CHO ESTATE|Factions|0|Shing Jea Island" & @CRLF & _
        "PanjiangPeninsula|PANJIANG PENINSULA|Factions|0|Shing Jea Island" & @CRLF & _
        "SaoshangTrail|SAOSHANG TRAIL|Factions|0|Shing Jea Island" & @CRLF & _
        "SunquaVale|SUNQUA VALE|Factions|0|Shing Jea Island" & @CRLF & _
        "ZenDaijun|ZEN DAIJUN|Factions|0|Shing Jea Island" & @CRLF & _
        "BukdekByway|BUKDEK BYWAY|Factions|0|Kaineng City" & @CRLF & _
        "NahpuiQuarter|NAHPUI QUARTER|Factions|0|Kaineng City" & @CRLF & _
        "PongmeiValley|PONGMEI VALLEY|Factions|0|Kaineng City" & @CRLF & _
        "RaisuPalace|RAISU PALACE|Factions|0|Kaineng City" & @CRLF & _
        "ShadowsPassage|SHADOW''S PASSAGE|Factions|0|Kaineng City" & @CRLF & _
        "ShenzunTunnels|SHENZUN TUNNEL|Factions|0|Kaineng City" & @CRLF & _
        "SunjiangDistrict|SUNJIANG DISTRICT|Factions|0|Kaineng City" & @CRLF & _
        "TahnnakiTemple|TAHNNAKAI TEMPLE|Factions|0|Kaineng City" & @CRLF & _
        "WajjunBazaar|WAJJUN BAZAAR|Factions|0|Kaineng City" & @CRLF & _
        "XaquangSkyway|XAQUANG SKYWAY|Factions|0|Kaineng City" & @CRLF & _
        "Arborstone|ARBORSTONE|Factions|1|Echovald Forest" & @CRLF & _
        "DrazachThicket|DRAZACH THICKET|Factions|1|Echovald Forest" & @CRLF & _
        "Ferndale|FERNDALE|Factions|1|Echovald Forest" & @CRLF & _
        "MelandrusHope|MELANDRU''S HOPE|Factions|1|Echovald Forest" & @CRLF & _
        "MorostavTrail|MOROSTAV TRAIL|Factions|1|Echovald Forest" & @CRLF & _
        "MourningVeilFalls|MOURNING VEIL FALLS|Factions|1|Echovald Forest" & @CRLF & _
        "TheEternalGrove|THE ETERNAL GROVE|Factions|1|Echovald Forest" & @CRLF & _
        "Archipelagos|ARCHIPELAGOS|Factions|1|The Jade Sea" & @CRLF & _
        "BoreasSeabed|BOREAS SEABED|Factions|1|The Jade Sea" & @CRLF & _
        "GyalaHatchery|GYALA HATCHERY|Factions|1|The Jade Sea" & @CRLF & _
        "MaishangHills|MAISHANG HILLS|Factions|1|The Jade Sea" & @CRLF & _
        "MountQinkai|MOUNT QINKAI|Factions|1|The Jade Sea" & @CRLF & _
        "RheasCrater|RHEA''S CRATER|Factions|1|The Jade Sea" & @CRLF & _
        "SilentSurf|SILENT SURF|Factions|1|The Jade Sea" & @CRLF & _
        "UnwakingWaters|UNWAKING WATER|Factions|1|The Jade Sea" & @CRLF & _
        "CliffsOfDohjok|CLIFFS OF DOHJOK|Nightfall|0|Istan" & @CRLF & _
        "FahranurTheFirstCity|FAHRANUR, THE FIRST CITY|Nightfall|0|Istan" & @CRLF & _
        "IssnurIsles|ISSNUR ISLES|Nightfall|0|Istan" & @CRLF & _
        "LahtendaBog|LAHTENDA BOG|Nightfall|0|Istan" & @CRLF & _
        "MehtaniKeys|MEHTANI KEYS|Nightfall|0|Istan" & @CRLF & _
        "PlainsofJarin|PLAINS OF JARIN|Nightfall|0|Istan" & @CRLF & _
        "ZehlonReach|ZEHLON REACH|Nightfall|0|Istan" & @CRLF & _
        "ArkjokWard|ARKJOK WARD|Nightfall|0|Kourna" & @CRLF & _
        "BahdokCaverns|BAHDOK CAVERNS|Nightfall|0|Kourna" & @CRLF & _
        "BarbarousShore|BARBAROUS SHORE|Nightfall|0|Kourna" & @CRLF & _
        "DejarinEstate|DEJARIN ESTATE|Nightfall|0|Kourna" & @CRLF & _
        "GandaraTheMoonFortress|GANDARA THE MOON FORTRESS|Nightfall|0|Kourna" & @CRLF & _
        "JahaiBluffs|JAHAI BLUFFS|Nightfall|0|Kourna" & @CRLF & _
        "MargaCoast|MARGA COAST|Nightfall|0|Kourna" & @CRLF & _
        "SunwardMarches|SUNWARD MARCHES|Nightfall|0|Kourna" & @CRLF & _
        "TheFloodplainOfMahnkelon|THE FLOODPLAIN OF MAHNKELON|Nightfall|0|Kourna" & @CRLF & _
        "TuraisProcession|TURAI''S PROCESSION|Nightfall|0|Kourna" & @CRLF & _
        "ForumHighlands|FORUM HIGHLANDS|Nightfall|0|Vabbi" & @CRLF & _
        "GardenOfSeborhin|GARDEN OF SEBORHIN|Nightfall|0|Vabbi" & @CRLF & _
        "HoldingsOfChokhin|HOLDINGS OF CHOKHIN|Nightfall|0|Vabbi" & @CRLF & _
        "ResplendentMakuun|RESPLENDENT MAKUUN|Nightfall|0|Vabbi" & @CRLF & _
        "TheHiddenCityOfAhdashim|THE HIDDEN CITY OF AHDASHIM|Nightfall|0|Vabbi" & @CRLF & _
        "TheMirrorOfLyss|THE MIRROR OF LYSS|Nightfall|0|Vabbi" & @CRLF & _
        "VehjinMines|VEHJIN MINES|Nightfall|0|Vabbi" & @CRLF & _
        "VehtendiValley|VEHTENDI VALLEY|Nightfall|0|Vabbi" & @CRLF & _
        "WildernessOfBahdza|WILDERNESS OF BAHZDA|Nightfall|0|Vabbi" & @CRLF & _
        "YatendiCanyons|YATENDI CANYONS|Nightfall|0|Vabbi" & @CRLF & _
        "CrystalOverlook|CRYSTAL OVERLOOK|Nightfall|0|The Desolation" & @CRLF & _
        "JokosDomain|JOKO''S DOMAIN|Nightfall|0|The Desolation" & @CRLF & _
        "PoisonedOutcrops|POISONED OUTCROPS|Nightfall|0|The Desolation" & @CRLF & _
        "TheAlkaliPan|THE ALKALI PAN|Nightfall|0|The Desolation" & @CRLF & _
        "TheRupturedHeart|THE RUPTURED HEART|Nightfall|0|The Desolation" & @CRLF & _
        "TheShatteredRavines|THE SHATTERED RAVINES|Nightfall|0|The Desolation" & @CRLF & _
        "TheSulfurousWastes|THE SULFUROUS WASTES|Nightfall|0|The Desolation" & @CRLF & _
        "DaladaUplands|DALADA UPLANDS|EotN|0|Charr Homelands" & @CRLF & _
        "GrothmarWardowns|GROTHMAR WARDOWNS|EotN|0|Charr Homelands" & @CRLF & _
        "SacnothValley|SACNOTH VALLEY|EotN|0|Charr Homelands" & @CRLF & _
        "BjoraMarches|BJORA MARCHES|EotN|0|Far Shiverpeaks" & @CRLF & _
        "DrakkarLake|DRAKKAR LAKE|EotN|0|Far Shiverpeaks" & @CRLF & _
        "IceCliffChasms|ICE CLIFF CHASM|EotN|0|Far Shiverpeaks" & @CRLF & _
        "JagaMoraine|JAGA MORAINE|EotN|0|Far Shiverpeaks" & @CRLF & _
        "NorrhartDomains|NORRHART DOMAINS|EotN|0|Far Shiverpeaks" & @CRLF & _
        "VarajarFells|VARAJAR FELLS|EotN|0|Far Shiverpeaks" & @CRLF & _
        "ArborBay|ARBOR BAY|EotN|0|Tarnished Coast" & @CRLF & _
        "AlcaziaTangle|ALCAZIA TANGLE|EotN|0|Tarnished Coast" & @CRLF & _
        "MagusStones|MAGUS STONE|EotN|0|Tarnished Coast" & @CRLF & _
        "RivenEarth|RIVEN EARTH|EotN|0|Tarnished Coast" & @CRLF & _
        "SparkflySwamp|SPARKFLY SWAMP|EotN|0|Tarnished Coast" & @CRLF & _
        "VerdantCascades|VERDANT CASCADES|EotN|0|Tarnished Coast"
    Local $aLines = StringSplit(StringStripWS($sData, 3), @CRLF, 1)
    Local $iCount = 0
    For $i = 1 To $aLines[0]
        If StringStripWS($aLines[$i], 3) <> "" Then $iCount += 1
    Next
    $g_i_VanquisherZoneCount = $iCount
    ReDim $g_a_VanquisherZones[$g_i_VanquisherZoneCount][5]
    Local $iZone = 0
    For $i = 1 To $aLines[0]
        If StringStripWS($aLines[$i], 3) = "" Then ContinueLoop
        Local $aP = StringSplit($aLines[$i], "|", 2)
        $g_a_VanquisherZones[$iZone][0] = $aP[0]
        $g_a_VanquisherZones[$iZone][1] = StringReplace($aP[1], "''", "'") ; data escapes apostrophes as ''
        $g_a_VanquisherZones[$iZone][2] = $aP[2]
        $g_a_VanquisherZones[$iZone][3] = Number($aP[3])
        $g_a_VanquisherZones[$iZone][4] = UBound($aP) > 4 ? $aP[4] : ""
        $iZone += 1
    Next
EndFunc

Func _Vanquisher_ZoneTitle($a_i_Index)
    _Vanquisher_InitZones()
    If $a_i_Index < 0 Or $a_i_Index >= $g_i_VanquisherZoneCount Then Return ""
    Return $g_a_VanquisherZones[$a_i_Index][0]
EndFunc

Func _Vanquisher_ZoneDisplay($a_i_Index)
    _Vanquisher_InitZones()
    If $a_i_Index < 0 Or $a_i_Index >= $g_i_VanquisherZoneCount Then Return ""
    Return $g_a_VanquisherZones[$a_i_Index][1]
EndFunc

Func _Vanquisher_ZoneCampaign($a_i_Index)
    _Vanquisher_InitZones()
    If $a_i_Index < 0 Or $a_i_Index >= $g_i_VanquisherZoneCount Then Return ""
    Return $g_a_VanquisherZones[$a_i_Index][2]
EndFunc

Func _Vanquisher_ZoneIsFaction($a_i_Index)
    _Vanquisher_InitZones()
    If $a_i_Index < 0 Or $a_i_Index >= $g_i_VanquisherZoneCount Then Return False
    Return $g_a_VanquisherZones[$a_i_Index][3] = 1
EndFunc

Func _Vanquisher_ZoneRegion($a_i_Index)
    _Vanquisher_InitZones()
    If $a_i_Index < 0 Or $a_i_Index >= $g_i_VanquisherZoneCount Then Return ""
    Return $g_a_VanquisherZones[$a_i_Index][4]
EndFunc

Func _Vanquisher_ZoneSectionLabel($a_i_Index)
    Local $sRegion = _Vanquisher_ZoneRegion($a_i_Index)
    If $sRegion <> "" Then Return $sRegion
    Return _Vanquisher_ZoneCampaign($a_i_Index)
EndFunc

Func _Vanquisher_ZoneIndexByTitle($a_s_Title)
    _Vanquisher_InitZones()
    For $i = 0 To $g_i_VanquisherZoneCount - 1
        If $g_a_VanquisherZones[$i][0] = $a_s_Title Then Return $i
    Next
    Return -1
EndFunc

; Queue = the route rows to vanquish. Caravans leave out pass-through rows, rows they can't reach yet,
; and rows already done this session (so Start after a pause carries on from where it stopped).
Func _Vanquisher_InitZoneQueueFromSelection()
    Global $g_a_VanquisherZoneQueue, $g_i_VanquisherZoneQueueIndex
    Local $l_a_Zones[0], $l_a_Rows[0]
    For $i = 0 To UBound($g_a_Vanquisher_Route) - 1
        If _Vanquisher_CaravanActive() Then
            If Not $g_a_Vanquisher_Route[$i][$VQ_ROUTE_VQ] Then ContinueLoop
            If Not _Vanquisher_CaravanReachable($g_s_Vanquisher_Caravan, $i) Then ContinueLoop
            If $g_a_Vanquisher_Route[$i][$VQ_ROUTE_STATUS] = "Done" Then ContinueLoop
        EndIf
        _ArrayAdd($l_a_Zones, $g_a_Vanquisher_Route[$i][$VQ_ROUTE_ZONE])
        _ArrayAdd($l_a_Rows, $i)
    Next
    $g_a_VanquisherZoneQueue = $l_a_Zones
    $g_a_Vanquisher_QueueRows = $l_a_Rows
    If UBound($g_a_VanquisherZoneQueue) = 0 Then
        $g_i_VanquisherZoneQueueIndex = -1
        Return False
    EndIf
    $g_i_VanquisherZoneQueueIndex = 0
    Return True
EndFunc

Func _Vanquisher_GetActiveZoneQueueIndex()
    Return $g_i_VanquisherZoneQueueIndex
EndFunc

