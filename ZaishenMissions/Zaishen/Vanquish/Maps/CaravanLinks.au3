#include-once

; Recorded zone-to-zone exits (caravans, "Walk into the next zone"), ending on the portal; joined at the nearest point.
; Named a<From>To<To>Path; listed in _Vanquisher_CaravanSteps.

; Nebo Terrace -> North Kryta Province
Global $aNeboTerraceToNorthKrytaProvincePath[9][2] = [ _
	[12214, 6381], _
	[13478, 6286], _
	[15827, 5955], _
	[16639, 6003], _
	[16892, 5189], _
	[18363, 5289], _
	[19694, 4786], _
	[20254, 3772], _
	[20433, 3277] _
]

; North Kryta Province -> Scoundrel's Rise
Global $aNorthKrytaProvinceToScoundrelsRisePath[8][2] = [ _
	[12819, 15226], _
	[13411, 13035], _
	[14609, 11889], _
	[15840, 12198], _
	[16292, 12334], _
	[18725, 11227], _
	[19469, 10934], _
	[20332, 11431] _
]

; Griffon's Mouth -> Deldrimor Bowl
Global $aGriffonsMouthToDeldrimorBowlPath[9][2] = [ _
	[656, 6644], _
	[2610, 7901], _
	[3370, 8235], _
	[3897, 7631], _
	[5568, 6016], _
	[5907, 5693], _
	[7376, 6818], _
	[7523, 7265], _
	[7768, 8012] _
]

; Deldrimor Bowl -> Anvil Rock
Global $aDeldrimorBowlToAnvilRockPath[8][2] = [ _
	[3855, 25000], _
	[4107, 25321], _
	[7064, 26019], _
	[8210, 25295], _
	[10048, 25136], _
	[10416, 25295], _
	[12397, 25908], _
	[13526, 26142] _
]

; Iron Horse Mine -> Traveler's Vale (the zone line is at about 24918, -5665, short of the portal coordinate)
Global $aIronHorseMineToTravelersValePath[10][2] = [ _
	[24756, 2492], _
	[25905, 1431], _
	[26137, -92], _
	[25723, -1125], _
	[25690, -2023], _
	[25403, -3254], _
	[24548, -4056], _
	[24864, -5599], _
	[24918, -5665], _
	[26061, -7845] _
]
