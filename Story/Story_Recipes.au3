#include-once

; Recorded Eye of the North steps from Py4GW Reforged modular JSON.
; Each step is a pipe-separated command consumed by Story_RunRecipe.

; A Little Help, first meeting: Plaxx in Vlox's Falls, then Renk by the falls in Riven Earth.
Func Story_Recipe_a_little_help_renk()
	Local $l_as[13] = [ _
		"travel|624", _
		"move|16569|15999|1", _
		"dialog|Plaxx|0x833401", _
		"travel|640", _
		"party", _
		"move|18915|16758|1", _
		"exit|20051|16797|501", _
		"move|-24231|-5562|1", _
		"dialog|Sky Krewe Member|0x84", _
		"move|-10529|-11988|1", _
		"move|-3596|-10821|1", _
		"move|17413|-9350|1", _
		"dialog|Renk|0x833404" _
		]
	Return $l_as
EndFunc

; A Little Help, after Gadd and Oola: from Rata Sum through Riven Earth to Renk in Alcazia Tangle, then Mamp.
Func Story_Recipe_a_little_help()
	Local $l_as[16] = [ _
		"travel|640", _
		"party", _
		"move|18915|16758|1", _
		"exit|20051|16797|501", _
		"move|-5210|-11643|1", _
		"move|-7698|-12251|1", _
		"move|-8439|-13153|1", _
		"exit|-8569|-13698|572", _
		"move|-5387|16137|1", _
		"dialog|Machine Krewe Member|0x84", _
		"move|-21948|-9462|1", _
		"move|-23997|-10397|1", _
		"dialog|Renk|0x833404", _
		"travel|640", _
		"move|16093|15293|1", _
		"dialog|Mamp|0x833407" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_against_the_destroyers_start()
	Local $l_as[18] = [ _
		"travel|642", _
		"move|-3615|4369|1", _
		"exit|-4547|5064|646", _
		"move|-6545|6562|1", _
		"talk|Gwen", _
		"dialog|Scrying Pool|0x63A,0x63C", _
		"wait|7400", _
		"waitmap|646", _
		"dialog|Gwen|0x89,0x89,0x831904", _
		"move|-6134|5830|1", _
		"dialog|Ogden Stonehealer|0x838904", _
		"move|-5757|6223|1", _
		"dialog|Vekk|0x839304", _
		"travel|642", _
		"move|438|1333|1", _
		"exit|781|1061|499", _
		"move|2851|-365|1", _
		"dialog|Jora|0x832801" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_finding_gadd()
	Local $l_as[42] = [ _
		"travel|624", _
		"party", _
		"move|16304|15742|1", _
		"dialog|Livia|0x833301", _
		"travel|638", _
		"party", _
		"move|-8405|-23510|1", _
		"dialog|Bartholos|0x833304", _
		"move|-9215|-21820|1", _
		"exit|-9528|-20315|558", _
		"move|-2300|-20218|1", _
		"move|2392|-20893|1", _
		"move|6911|-19863|1", _
		"move|11722|-23627|1", _
		"dialog|Livia|0x833304", _
		"move|8714|-18746|1", _
		"move|8756|-14334|1", _
		"kill|Inscribed Ettin", _
		"kill|Inscribed Ettin", _
		"wait|5000", _
		"move|11362|-13960|1", _
		"wait|5000", _
		"move|-5766|-13633|1", _
		"kill|Inscribed Ettin", _
		"kill|Inscribed Ettin", _
		"wait|5000", _
		"move|-6709|-21983|1", _
		"wait|5000", _
		"move|-2464|-19708|1", _
		"move|2185|-21518|1", _
		"move|2690|-22827|1", _
		"kill|Inscribed Ettin", _
		"kill|Inscribed Ettin", _
		"wait|5000", _
		"move|2827|-25231|1", _
		"wait|5000", _
		"move|7662|-19975|1", _
		"move|11937|-24061|1", _
		"talk|Gadd", _
		"dialog|Gadd|0x833304", _
		"talk|Inscription Stone", _
		"dialog|Inscription Stone|0x833307" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_flames_of_the_bear_spirit()
	; Jaga Moraine is not a straight walk. This route follows the recorded Blood Washes Blood path:
	; from the Sifhalla arrival, north to Egil Fireteller, then south-east to the Sacred Altar.
	Local $l_as[139] = [ _
		"travel|643", _
		"party", _
		"move|15958|22933|1", _
		"exit|16690|22876|546", _
		"move|-11949|-23710|1", _
		"move|-11435|-23629|1", _
		"move|-10955|-23489|1", _
		"move|-10482|-23317|1", _
		"move|-10002|-23116|1", _
		"move|-9524|-22940|1", _
		"move|-9114|-22629|1", _
		"move|-9002|-22103|1", _
		"move|-8794|-21644|1", _
		"move|-8579|-21146|1", _
		"move|-8381|-20685|1", _
		"move|-8221|-20182|1", _
		"move|-8036|-19713|1", _
		"move|-7831|-19219|1", _
		"move|-7637|-18753|1", _
		"move|-7445|-18290|1", _
		"move|-7265|-17814|1", _
		"move|-7090|-17342|1", _
		"move|-6900|-16879|1", _
		"move|-6687|-16386|1", _
		"move|-6391|-15979|1", _
		"move|-6279|-15458|1", _
		"move|-6049|-14991|1", _
		"move|-5838|-14537|1", _
		"move|-5625|-14080|1", _
		"move|-5414|-13626|1", _
		"move|-5217|-13166|1", _
		"move|-5003|-12670|1", _
		"move|-4800|-12200|1", _
		"move|-4578|-11723|1", _
		"move|-4387|-11228|1", _
		"move|-4156|-10784|1", _
		"move|-3914|-10344|1", _
		"move|-3660|-9881|1", _
		"move|-3416|-9438|1", _
		"move|-3160|-8973|1", _
		"move|-3010|-8473|1", _
		"move|-2918|-7977|1", _
		"move|-2850|-7476|1", _
		"move|-2412|-7232|1", _
		"move|-2012|-6889|1", _
		"move|-1630|-6552|1", _
		"move|-1252|-6218|1", _
		"move|-840|-5914|1", _
		"move|-503|-5542|1", _
		"move|-140|-5191|1", _
		"move|165|-4758|1", _
		"move|417|-4323|1", _
		"move|669|-3868|1", _
		"move|903|-3424|1", _
		"move|1114|-2958|1", _
		"move|1323|-2500|1", _
		"move|1551|-2035|1", _
		"move|1768|-1559|1", _
		"move|1992|-1100|1", _
		"move|2209|-638|1", _
		"move|2427|-172|1", _
		"move|2648|299|1", _
		"move|2868|769|1", _
		"move|3086|1236|1", _
		"move|3303|1698|1", _
		"move|3466|2180|1", _
		"move|3351|2697|1", _
		"move|3150|3161|1", _
		"move|3415|3607|1", _
		"move|3713|4022|1", _
		"move|4012|4437|1", _
		"move|4291|4856|1", _
		"move|4442|5339|1", _
		"move|4530|5832|1", _
		"egil", _
		"move|4442|5339|1", _
		"move|4291|4856|1", _
		"move|4012|4437|1", _
		"move|3713|4022|1", _
		"move|3415|3607|1", _
		"move|3150|3161|1", _
		"move|3351|2697|1", _
		"move|3353|1594|1", _
		"move|3295|1095|1", _
		"move|3180|600|1", _
		"move|3049|111|1", _
		"move|2911|-408|1", _
		"move|2931|-920|1", _
		"move|3191|-1389|1", _
		"move|3484|-1800|1", _
		"move|3776|-2210|1", _
		"move|4065|-2619|1", _
		"move|4351|-3031|1", _
		"move|4639|-3446|1", _
		"move|4938|-3877|1", _
		"move|5219|-4293|1", _
		"move|5516|-4706|1", _
		"move|5786|-5132|1", _
		"move|6070|-5548|1", _
		"move|6375|-5969|1", _
		"move|6656|-6388|1", _
		"move|6949|-6825|1", _
		"move|7236|-7237|1", _
		"move|7585|-7600|1", _
		"move|7939|-7954|1", _
		"move|8301|-8329|1", _
		"move|8655|-8719|1", _
		"move|8993|-9090|1", _
		"move|9333|-9464|1", _
		"move|9632|-9865|1", _
		"move|9895|-10294|1", _
		"move|10157|-10720|1", _
		"move|10431|-11167|1", _
		"move|10695|-11597|1", _
		"move|10961|-12031|1", _
		"move|11249|-12491|1", _
		"move|11456|-12985|1", _
		"move|11663|-13441|1", _
		"move|11726|-13941|1", _
		"move|11791|-14463|1", _
		"move|11769|-15002|1", _
		"move|11601|-15495|1", _
		"move|11327|-15920|1", _
		"move|11149|-16397|1", _
		"move|11048|-16888|1", _
		"move|11178|-17392|1", _
		"move|11072|-17891|1", _
		"move|10862|-18368|1", _
		"move|10850|-18889|1", _
		"move|10871|-19416|1", _
		"move|10671|-19883|1", _
		"move|10432|-20324|1", _
		"move|10088|-20698|1", _
		"move|9706|-21029|1", _
		"flag|9415|-21413", _
		"altar|240000", _
		"waitmap|546", _
		"move|9459|-21539|1", _
		"dialog|Egil Fireteller|0x832007" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_lab_space()
	; After Blimm at the Magus Stones entrance, the walk to the Timberland Guardian follows the recorded route.
	; A straight move west from 9567, 11496 stops short of that route.
	Local $l_as[83] = [ _
		"travel|624", _
		"move|16313|16016|1", _
		"dialog|Lork|0x832C01", _
		"travel|640", _
		"party", _
		"move|16064|18401|1", _
		"dialog|Blimm|0x832C04", _
		"move|16532|14408|1", _
		"exit|16407|13739|569", _
		"move|14811|13087|1", _
		"dialog|Experiment Krewe Member|0x84", _
		"move|10371|11459|1", _
		"dialog|Blimm|0x832C04", _
		"move|10972|9275|1", _
		"move|10455|9336|1", _
		"move|9993|9129|1", _
		"move|9494|9183|1", _
		"move|9107|9500|1", _
		"move|8663|9733|1", _
		"move|8225|10020|1", _
		"move|7806|10298|1", _
		"move|7736|10808|1", _
		"move|7220|10944|1", _
		"move|6717|10931|1", _
		"move|6201|10919|1", _
		"move|5689|10919|1", _
		"move|5191|10970|1", _
		"move|4769|11246|1", _
		"move|4347|11526|1", _
		"move|3946|11867|1", _
		"move|3633|12278|1", _
		"move|3269|12623|1", _
		"move|2866|12927|1", _
		"move|2423|13243|1", _
		"move|2014|13533|1", _
		"move|1607|13828|1", _
		"move|1154|14093|1", _
		"move|641|14181|1", _
		"move|198|13911|1", _
		"move|-182|13582|1", _
		"move|-560|13254|1", _
		"move|-941|12924|1", _
		"move|-1393|12705|1", _
		"move|-1896|12633|1", _
		"move|-2411|12548|1", _
		"move|-2938|12561|1", _
		"move|-3392|12771|1", _
		"move|-3603|12901|1", _
		"move|-4099|12732|1", _
		"move|-4608|12583|1", _
		"move|-5097|12720|1", _
		"move|-5247|13213|1", _
		"move|-5769|13257|1", _
		"move|-6237|13519|1", _
		"move|-6692|13773|1", _
		"move|-7136|14022|1", _
		"move|-7583|14271|1", _
		"move|-8055|14478|1", _
		"move|-8502|14716|1", _
		"move|-8939|14961|1", _
		"move|-9377|15207|1", _
		"move|-9813|15452|1", _
		"move|-10268|15715|1", _
		"move|-10783|15774|1", _
		"move|-11151|16156|1", _
		"move|-11508|15785|1", _
		"move|-11515|15272|1", _
		"move|-11992|15484|1", _
		"move|-12317|15067|1", _
		"move|-12854|14999|1", _
		"move|-13393|15025|1", _
		"move|-13872|14872|1", _
		"move|-14376|14746|1", _
		"move|-14876|14705|1", _
		"move|-15396|14705|1", _
		"move|-15899|14748|1", _
		"move|-16398|14790|1", _
		"move|-16895|14869|1", _
		"move|-17225|14922|1", _
		"pickup|24628", _
		"move|-16325|14284|1", _
		"talk|Blimm", _
		"dialog|Blimm|0x832C07" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_northern_allies_reward()
	Local $l_as[1] = [ _
		"dialog|Jalis Ironhammer|0x838907" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_search_for_the_ebon_vanguard()
	; Grothmar Wardowns uses the recorded helmet route. A straight walk from the entrance stalls on the slope.
	Local $l_as[33] = [ _
		"travel|650", _
		"move|-25104|13667|1", _
		"dialog|Olfun Longeye|0x831801", _
		"party", _
		"move|-22533|13311|1", _
		"exit|-22051|12850|649", _
		"move|-20840|11205|1", _
		"move|-20202|10839|1", _
		"move|-19701|10345|1", _
		"move|-19230|9803|1", _
		"move|-18716|9312|1", _
		"move|-18213|8816|1", _
		"move|-17720|8302|1", _
		"move|-17234|7770|1", _
		"move|-16768|7208|1", _
		"move|-16179|6769|1", _
		"move|-15654|6287|1", _
		"move|-15168|5763|1", _
		"move|-14675|5259|1", _
		"move|-14160|4736|1", _
		"move|-13659|4228|1", _
		"move|-13190|3696|1", _
		"move|-12760|3123|1", _
		"move|-12301|2557|1", _
		"move|-11951|1939|1", _
		"move|-11639|1289|1", _
		"move|-11328|650|1", _
		"move|-11037|-2|1", _
		"move|-10606|-566|1", _
		"move|-10296|-1217|1", _
		"move|-9916|-2350|1", _
		"talk|Vanguard Helmet", _
		"dialog|Vanguard Helmet|0x831807" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_the_big_unfriendly_yotun()
	Local $l_as[11] = [ _
		"travel|643", _
		"move|12222|24571|1", _
		"dialog|Undrath Blastrock|0x837E03,0x837E01", _
		"party", _
		"move|13360|19952|1", _
		"exit|13568|19423|513", _
		"move|15058|14305|1", _
		"move|15077|11936|1", _
		"travel|643", _
		"move|12191|24580|1", _
		"dialog|Undrath Blastrock|0x837E07" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_the_dawn_of_rebellion()
	; Grothmar and Dalada follow the recorded vanquish roads. The old quest points were several thousand apart.
	; After Pyre the road goes north from the camp to Dalada Uplands. It does not walk back along the road used to reach him.
	Local $l_as[74] = [ _
		"travel|650", _
		"party", _
		"move|-22469|13328|1", _
		"exit|-21791|12596|649", _
		"move|-21747|11494|1", _
		"move|-19496|12742|1", _
		"move|-16674|11580|1", _
		"move|-17628|13908|1", _
		"move|-18275|14549|1", _
		"move|-16576|12562|1", _
		"move|-14606|10845|1", _
		"move|-11991|11124|1", _
		"move|-10967|10495|1", _
		"move|-8535|9461|1", _
		"move|-9108|7658|1", _
		"move|-7084|9311|1", _
		"move|-4535|9710|1", _
		"move|-2332|8439|1", _
		"move|110|8352|1", _
		"move|2005|7558|1", _
		"move|4488|8462|1", _
		"move|7149|8495|1", _
		"move|7346|8115|1", _
		"move|5715|6090|1", _
		"move|6693|3646|1", _
		"move|4633|2193|1", _
		"move|2498|3532|1", _
		"move|4629|2057|1", _
		"move|6795|720|1", _
		"move|6854|-1806|1", _
		"move|6240|-4317|1", _
		"move|7808|-2365|1", _
		"move|8794|52|1", _
		"move|10715|1708|1", _
		"move|11960|2197|1", _
		"move|12624|-252|1", _
		"move|13889|-2470|1", _
		"move|15225|-4653|1", _
		"move|17709|-3828|1", _
		"move|18528|-1465|1", _
		"move|19287|924|1", _
		"move|19009|589|1", _
		"dialog|Pyre Fierceshot|0x838C01", _
		"move|19287|924|1", _
		"move|19576|2174|1", _
		"move|19864|3424|1", _
		"move|19708|4518|1", _
		"move|19552|5611|1", _
		"move|19396|6704|1", _
		"move|19240|7798|1", _
		"move|18349|8101|1", _
		"move|16561|9937|1", _
		"move|18384|11777|1", _
		"move|20486|13292|1", _
		"move|22540|14771|1", _
		"move|24292|15195|1", _
		"exit|25058|15327|647", _
		"move|-17566|440|1", _
		"move|-16293|-716|1", _
		"move|-13838|-1316|1", _
		"move|-13618|405|1", _
		"move|-13257|2634|1", _
		"move|-13273|5414|1", _
		"move|-15959|6655|1", _
		"move|-14466|9742|1", _
		"move|-13779|11592|1", _
		"move|-14930|13146|1", _
		"move|-15468|13454|1", _
		"move|-17616|14913|1", _
		"move|-16927|16674|1", _
		"waitmap|648", _
		"kill|Scorch Maulclaw", _
		"move|-19024|17888|1", _
		"dialog|Gron Fierceclaw|0x838C07" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_the_final_vision()
	Local $l_as[8] = [ _
		"travel|642", _
		"party", _
		"move|-3717|4387|1", _
		"exit|-4596|5017|646", _
		"move|-6462|6448|1", _
		"dialog|Scrying Pool|0x63A,0x63C", _
		"wait|11800", _
		"waitmap|646" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_tracking_the_nornbear()
	Local $l_as[14] = [ _
		"travel|644", _
		"party", _
		"move|24014|-7458|1", _
		"dialog|Gunnar Poundfist|0x832804", _
		"travel|643", _
		"party", _
		"move|14297|23859|1", _
		"dialog|Sif Shadowhunter|0x832804,0x84", _
		"waitmap|678", _
		"move|10413|23949|1", _
		"wait|6200", _
		"waitmap|643", _
		"move|14356|23862|1", _
		"dialog|Sif Shadowhunter|0x832807" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_vision_of_the_raven_spirit()
	; Olafstead only: take the quest from Olaf and walk out to Varajar Fells.
	; Story_StepVision then follows the recorded A Gate Too Far route to Raven's Point.
	Local $l_as[6] = [ _
		"travel|645", _
		"move|276|-631|1", _
		"dialog|Olaf Olafson|0x832E01", _
		"party", _
		"move|-873|1194|1", _
		"exit|-1427|1185|553" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_what_lies_beneath()
	Local $l_as[25] = [ _
		"travel|55", _
		"move|6251|9421|1", _
		"dialog|Len Caldoron|0x833701", _
		"party", _
		"move|636|11736|1", _
		"exit|310|12279|58", _
		"move|10129|-11419|1", _
		"move|8213|-9498|1", _
		"dialog|Crevasse|0x86,0x84", _
		"waitmap|691", _
		"move|2940|8744|1", _
		"move|3024|12659|1", _
		"move|6464|14161|1", _
		"move|9997|14424|1", _
		"move|10128|17026|1", _
		"wait|3100", _
		"waitmap|691", _
		"move|4544|15271|1", _
		"move|238|18431|1", _
		"move|-5223|17352|1", _
		"move|-10128|16472|1", _
		"move|-14250|18795|1", _
		"move|-18206|18636|1", _
		"move|-18709|19068|1", _
		"waitmap|675" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_what_must_be_done()
	; Dalada Uplands uses the recorded roads between Doomlore, the Seer, the scouts, Gron and the saurus.
	; From the Seer the road goes east to the scouts, then southwest to Gron. It does not climb north and walk back.
	; After Gron the road south is walked in short hops. The straight line stalls on the ridge above the saurus.
	Local $l_as[106] = [ _
		"travel|648", _
		"party", _
		"move|-14462|17060|1", _
		"dialog|Bonwor Fierceblade|0x838D01", _
		"move|-15842|14281|1", _
		"exit|-15303|13602|647", _
		"move|-13870|10072|1", _
		"move|-11537|9008|1", _
		"move|-8997|8865|1", _
		"move|-6375|8767|1", _
		"move|-3886|8264|1", _
		"move|-1464|7471|1", _
		"move|-2616|6456|1", _
		"dialog|Seer Fiercereign|0x838D04", _
		"talk|Cowl Fiercetongue", _
		"dialog|Siege Devourer|0x84", _
		"move|-1776|6457|1", _
		"move|-976|6457|1", _
		"move|-176|6457|1", _
		"move|624|6457|1", _
		"move|1424|6457|1", _
		"move|2224|6457|1", _
		"move|3024|6457|1", _
		"move|3824|6457|1", _
		"move|4624|6457|1", _
		"move|5424|6457|1", _
		"move|6224|6457|1", _
		"move|7049|6471|1", _
		"move|7774|6197|1", _
		"move|8624|6110|1", _
		"move|9424|6110|1", _
		"move|10224|6110|1", _
		"move|11024|6110|1", _
		"move|11874|6139|1", _
		"move|12524|5591|1", _
		"move|13199|5085|1", _
		"move|14024|5071|1", _
		"move|14723|5059|1", _
		"wait|30300", _
		"move|13924|5071|1", _
		"move|13074|5273|1", _
		"move|12524|5879|1", _
		"move|11724|6110|1", _
		"move|10874|5966|1", _
		"move|10124|5706|1", _
		"move|9624|5071|1", _
		"move|9224|4378|1", _
		"move|8724|3685|1", _
		"move|8124|3166|1", _
		"move|7424|2762|1", _
		"move|6624|2762|1", _
		"move|5824|2762|1", _
		"move|5024|2762|1", _
		"move|4224|2473|1", _
		"move|3524|2069|1", _
		"move|3074|1347|1", _
		"move|2324|914|1", _
		"move|1524|914|1", _
		"move|724|914|1", _
		"move|-76|914|1", _
		"move|-876|914|1", _
		"move|-1676|914|1", _
		"move|-2476|885|1", _
		"move|-3276|568|1", _
		"move|-4076|568|1", _
		"move|-4876|568|1", _
		"move|-5676|568|1", _
		"move|-6476|568|1", _
		"move|-7276|568|1", _
		"move|-8026|308|1", _
		"move|-8526|-385|1", _
		"move|-9201|-662|1", _
		"dialog|Gron Fierceclaw|0x838D04", _
		"move|-8726|-1309|1", _
		"move|-8616|-1692|1", _
		"move|-8626|-2117|1", _
		"move|-8657|-2713|1", _
		"move|-8576|-2896|1", _
		"move|-8626|-3676|1", _
		"move|-8607|-3816|1", _
		"move|-8576|-4513|1", _
		"move|-8726|-5292|1", _
		"move|-8676|-5379|1", _
		"move|-8685|-5363|1", _
		"move|-8226|-4773|1", _
		"move|-7676|-4167|1", _
		"move|-7026|-3734|1", _
		"move|-6776|-3647|1", _
		"move|-6757|-3638|1", _
		"move|-6626|-4426|1", _
		"move|-6576|-5206|1", _
		"move|-6626|-5985|1", _
		"move|-6731|-6187|1", _
		"move|-6576|-6765|1", _
		"move|-6626|-7544|1", _
		"move|-6576|-7746|1", _
		"move|-6579|-7723|1", _
		"kill|Armored Saurus", _
		"travel|648", _
		"move|-14384|17107|1", _
		"dialog|Bonwor Fierceblade|0x15,0x84", _
		"waitmap|674", _
		"move|-16532|16929|1", _
		"waitmap|648", _
		"move|-14397|17097|1", _
		"dialog|Bonwor Fierceblade|0x838D07" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_a_gate_too_far()
	Local $l_as[34] = [ _
		"move|-15236|8653|1", _
		"dialog|Olaf Olafson|0x81,0x86", _
		"waitmap|655", _
		"move|-6251|6310|1", _
		"move|-4971|7878|1", _
		"move|-6273|6457|1", _
		"wait|12000", _
		"move|-7593|7340|1", _
		"move|-6445|6617|1", _
		"wait|12000", _
		"move|-8254|5089|1", _
		"move|-6316|6433|1", _
		"wait|12000", _
		"move|-5259|3959|1", _
		"move|-6269|6352|1", _
		"wait|12000", _
		"talk|Shrine of the Raven Spirit", _
		"wait|30300", _
		"move|-6354|1149|1", _
		"move|-18283|9595|1", _
		"exit|-19801|9620|656", _
		"talk|Olaf Olafson", _
		"move|15085|9549|1", _
		"move|11311|11893|1", _
		"move|8222|12208|1", _
		"move|6034|16187|1", _
		"move|4236|17188|1", _
		"exit|3416|17728|657", _
		"talk|Olaf Olafson", _
		"move|4897|13358|1", _
		"move|6625|8526|1", _
		"move|7209|6096|1", _
		"kill|Undergate", _
		"waitmap|645" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_a_time_for_heroes()
	Local $l_as[9] = [ _
		"travel|652", _
		"party", _
		"move|17|-820|1", _
		"dialog|High Priest Alkar|0x86,0x84", _
		"waitmap|673", _
		"move|-15488|19062|1", _
		"move|-14486|16187|1", _
		"kill|Great Destroyer", _
		"waitmap|710" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_against_the_charr()
	Local $l_as[8] = [ _
		"move|-9660|-2967|1", _
		"dialog|Vanguard Helmet|0x84", _
		"waitmap|665", _
		"move|12464|-8850|1", _
		"move|18008|-2874|1", _
		"move|17836|2958|1", _
		"move|19851|3696|1", _
		"waitmap|649" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_assault_on_the_stronghold()
	Local $l_as[29] = [ _
		"travel|648", _
		"party", _
		"move|-15950|14257|1", _
		"exit|-15272|13607|647", _
		"move|-13666|11318|1", _
		"dialog|Roan Fierceheart|0x86,0x84", _
		"waitmap|669", _
		"move|5530|11697|1", _
		"move|6015|9124|1", _
		"dialog|Left Siege Devourer|0x85", _
		"move|5215|12149|1", _
		"dialog|Right Siege Devourer|0x85", _
		"move|3821|11103|1", _
		"move|1292|10679|1", _
		"wait|42800", _
		"move|1295|10590|1", _
		"wait|21500", _
		"move|-2426|11130|1", _
		"move|-3164|9874|1", _
		"move|-4130|10219|1", _
		"wait|600", _
		"move|-5225|10896|1", _
		"move|-6926|14394|1", _
		"move|-7230|11892|1", _
		"move|-8232|10143|1", _
		"move|-5958|8958|1", _
		"waitmap|649", _
		"move|-20949|12235|1", _
		"dialog|Captain Langmar|0x831907" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_blood_washes_blood()
	Local $l_as[24] = [ _
		"move|9852|-21129|1", _
		"dialog|Bear Spirit|0x84", _
		"move|15075|-20374|1", _
		"exit|15589|-20504|654", _
		"move|2676|13968|1", _
		"move|1923|12097|1", _
		"move|147|12953|1", _
		"move|499|15733|1", _
		"move|890|14115|1", _
		"wait|500", _
		"talk|Shrine of the Bear Spirit", _
		"move|8150|12058|1", _
		"move|11390|11327|1", _
		"move|13030|9321|1", _
		"move|14485|5848|1", _
		"move|13322|3666|1", _
		"move|14086|2207|1", _
		"wait|400", _
		"move|15484|3382|1", _
		"move|16878|3503|1", _
		"move|16801|4951|1", _
		"move|18194|3516|1", _
		"move|17283|1185|1", _
		"waitmap|644" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_curse_of_the_nornbear()
	Local $l_as[18] = [ _
		"travel|643", _
		"party", _
		"dialog|Sif Shadowhunter|0x81,0x86", _
		"waitmap|653", _
		"move|7227|23631|1", _
		"wait|600", _
		"wait|100", _
		"move|-5735|15902|1", _
		"wait|24000", _
		"move|8023|14368|1", _
		"wait|400", _
		"move|4136|15376|1", _
		"wait|400", _
		"move|3831|5747|1", _
		"wait|900", _
		"wait|100", _
		"move|4765|6711|1", _
		"waitmap|643" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_destructions_depths()
	Local $l_as[58] = [ _
		"dialog|Jalis Ironhammer|0x86,0x84", _
		"move|14812|-709|1", _
		"dialog|G.O.L.E.M.|0x88,0x87", _
		"move|14526|-557|1", _
		"dialog|G.O.L.E.M.|0x88", _
		"move|14205|-456|1", _
		"dialog|G.O.L.E.M.|0x88,0x87", _
		"move|7838|-3886|1", _
		"talk|Sokka", _
		"move|4742|-4053|1", _
		"wait|6200", _
		"move|-390|-6147|1", _
		"move|-3118|-10794|1", _
		"move|-3767|-16185|1", _
		"move|-7428|-17477|1", _
		"exit|-7636|-18030|671", _
		"wait|100", _
		"move|1857|2561|1", _
		"dialog|G.O.L.E.M.|0x88,0x87", _
		"move|2082|2596|1", _
		"dialog|G.O.L.E.M.|0x88", _
		"move|2334|2643|1", _
		"dialog|G.O.L.E.M.|0x88,0x87", _
		"move|2370|3762|1", _
		"wait|100", _
		"move|5756|526|1", _
		"move|6913|-2398|1", _
		"wait|100", _
		"move|4901|-5051|1", _
		"wait|6300", _
		"move|2643|-3608|1", _
		"move|5422|-4884|1", _
		"move|7698|-3307|1", _
		"move|5644|-5661|1", _
		"move|3273|-8011|1", _
		"move|2225|-3573|1", _
		"move|6520|-3836|1", _
		"move|5658|-5163|1", _
		"talk|Sif Shadowhunter", _
		"move|14731|-5776|1", _
		"wait|100", _
		"move|15432|-17509|1", _
		"exit|15446|-18281|672", _
		"move|313|3810|1", _
		"dialog|G.O.L.E.M.|0x88", _
		"move|-11|3815|1", _
		"dialog|G.O.L.E.M.|0x88", _
		"move|-329|3818|1", _
		"dialog|G.O.L.E.M.|0x88", _
		"wait|100", _
		"move|-1805|3022|1", _
		"move|0|4120|1", _
		"move|1958|3226|1", _
		"move|1269|2013|1", _
		"move|-820|778|1", _
		"move|15|153|1", _
		"move|-167|684|1", _
		"waitmap|652" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_finding_the_bloodstone()
	Local $l_as[26] = [ _
		"dialog|Inscription Stone|0x84", _
		"waitmap|661", _
		"move|17494|15175|1", _
		"move|16243|10279|1", _
		"move|15709|8096|1", _
		"kill|Inscribed Sentry", _
		"kill|Inscribed Sentry", _
		"move|15181|5611|1", _
		"wait|10000", _
		"move|18089|15393|1", _
		"gadget|Inscription Stone|18168|15240", _
		"wait|10000", _
		"exit|19119|15988|662", _
		"move|13810|-5801|1", _
		"kill|Inscribed Sentry", _
		"kill|Inscribed Sentry", _
		"kill|Inscribed Sentry", _
		"move|13882|-8673|1", _
		"wait|10000", _
		"move|16501|-10195|1", _
		"gadget|Inscription Stone|16712|-10366", _
		"wait|10000", _
		"exit|17326|-10300|663", _
		"move|-11979|-16822|1", _
		"move|-14856|-16744|1", _
		"waitmap|638" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_genius_operated_living_enchanted_manifestation()
	Local $l_as[27] = [ _
		"travel|640", _
		"party", _
		"move|16109|15251|1", _
		"dialog|Mamp|0x81,0x84", _
		"waitmap|664", _
		"move|-20477|8497|1", _
		"move|-18454|11236|1", _
		"move|-16538|14435|1", _
		"move|-11017|12502|1", _
		"move|-9218|11874|1", _
		"move|-7822|13260|1", _
		"flag|-7822|13260", _
		"move|-16410|14331|1", _
		"move|-17709|10878|1", _
		"move|-16464|9059|1", _
		"wait|3100", _
		"move|-17866|11514|1", _
		"move|-16301|14454|1", _
		"move|-13433|14038|1", _
		"move|-7787|13260|1", _
		"move|-8632|12975|1", _
		"wait|300000", _
		"unflag", _
		"move|-5942|15794|1", _
		"waitmap|640", _
		"move|16082|15252|1", _
		"dialog|Mamp|0x839307" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_the_elusive_golemancer()
	Local $l_as[81] = [ _
		"dialog|Blimm|0x86,0x84", _
		"move|-18595|16631|1", _
		"move|-19435|15626|1", _
		"exit|-20202|14705|658", _
		"move|-14626|12238|1", _
		"dialog|Worker Golem|0x81", _
		"move|-17511|7379|1", _
		"move|-15986|3506|1", _
		"wait|600", _
		"move|-11892|-3480|1", _
		"gadget|Golem Disabling Lever|-11737|-3710", _
		"move|-16895|-618|1", _
		"exit|-17506|-578|659", _
		"move|16166|-17658|1", _
		"gadget|Mystical Keyholder|15979|-17531", _
		"move|18044|-17162|1", _
		"move|17462|-15851|1", _
		"move|17862|-13835|1", _
		"move|15725|-13580|1", _
		"gadget|Mystical Keyholder|15551|-13705", _
		"move|18365|-13907|1", _
		"move|17849|-16170|1", _
		"move|16156|-17984|1", _
		"move|18094|-15751|1", _
		"move|17656|-12869|1", _
		"move|16336|-13932|1", _
		"wait|400", _
		"wait|100", _
		"move|13355|-12923|1", _
		"talk|Worker Golem", _
		"wait|3800", _
		"move|13126|-12889|1", _
		"wait|8100", _
		"move|11789|-12459|1", _
		"wait|3000", _
		"move|11319|-12281|1", _
		"wait|3500", _
		"move|10316|-11976|1", _
		"wait|7900", _
		"move|9280|-11554|1", _
		"wait|8300", _
		"move|8207|-11183|1", _
		"wait|10300", _
		"move|7010|-10767|1", _
		"wait|8100", _
		"move|3244|-9279|1", _
		"wait|600", _
		"move|3237|-11816|1", _
		"move|8|-12353|1", _
		"talk|Worker Golem", _
		"move|-2558|-15286|1", _
		"talk|Worker Golem", _
		"move|2904|-16544|1", _
		"move|3161|-17126|1", _
		"wait|500", _
		"move|3396|-16161|1", _
		"wait|3100", _
		"move|5450|-19196|1", _
		"flag|5450|-19196", _
		"move|5450|-19196|1", _
		"move|7512|-19115|1", _
		"pickup|22782", _
		"move|5628|-19288|1", _
		"gadget|Unstable Magical Energy Storage|5356|-19374", _
		"kill|Indestructible Golem", _
		"drop", _
		"pickup|22782", _
		"gadget|Unstable Magical Energy Storage|5356|-19374", _
		"kill|Indestructible Golem", _
		"drop", _
		"pickup|22782", _
		"gadget|Unstable Magical Energy Storage|5356|-19374", _
		"kill|Indestructible Golem", _
		"drop", _
		"move|6955|-20655|1", _
		"exit|6719|-21196|660", _
		"move|-12109|10735|1", _
		"move|-12178|12641|1", _
		"move|-13122|14083|1", _
		"move|-14959|16051|1", _
		"waitmap|640" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_warband_of_brothers()
	Local $l_as[53] = [ _
		"travel|648", _
		"move|-18862|17929|1", _
		"dialog|Gron Fierceclaw|0x86,0x84", _
		"waitmap|666", _
		"move|-10008|599|1", _
		"move|-11045|2230|1", _
		"move|-12264|3332|1", _
		"move|-8019|4391|1", _
		"move|-6423|5525|1", _
		"kill|Charr Prison Guard", _
		"move|-4181|6568|1", _
		"pickup|25413", _
		"move|-8108|6180|1", _
		"pickup|25413", _
		"move|-10243|4960|1", _
		"pickup|25413", _
		"move|-12704|3484|1", _
		"pickup|25413", _
		"move|-4358|6264|1", _
		"gadget|Charr Prison Lock|-3963|6390", _
		"move|3225|8428|1", _
		"move|-14309|2504|1", _
		"move|-18673|818|1", _
		"exit|-19279|552|667", _
		"move|-1702|11590|1", _
		"pickup|25413", _
		"move|-2090|11359|1", _
		"gadget|Charr Prison Lock|-2254|11176", _
		"move|-2463|8881|1", _
		"move|-2051|10637|1", _
		"wait|5500", _
		"move|16028|8852|1", _
		"exit|16657|8712|668", _
		"move|17203|-6240|1", _
		"pickup|25413", _
		"gadget|Charr Prison Lock|17159|-6461", _
		"move|19008|-10634|1", _
		"move|18661|-12008|1", _
		"move|18073|-14440|1", _
		"pickup|25413", _
		"move|18077|-14657|1", _
		"gadget|Charr Prison Lock|18147|-14974", _
		"move|8664|-10595|1", _
		"pickup|25413", _
		"move|9610|-12208|1", _
		"pickup|25413", _
		"move|10344|-13831|1", _
		"pickup|25413", _
		"move|10298|-14635|1", _
		"pickup|25413", _
		"gadget|Charr Prison Lock|10034|-14899", _
		"move|1111|-8282|1", _
		"waitmap|648" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_boreal_to_eotn()
	Local $l_as[20] = [ _
		"travel|675", _
		"party", _
		"move|5330|-27919|1", _
		"exit|4799|-27876|499", _
		"move|3136|-24396|1", _
		"wait|200", _
		"move|3542|-22151|1", _
		"wait|16100", _
		"dialog|Jora|0x839104", _
		"move|-2188|-14339|1", _
		"move|2404|-15330|1", _
		"wait|200", _
		"move|6162|-12536|1", _
		"move|7751|-11407|1", _
		"move|7406|-9367|1", _
		"wait|200", _
		"move|4863|-7815|1", _
		"move|4042|-4044|1", _
		"move|2636|-275|1", _
		"waitmap|642" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_eotn_to_gunnars()
	Local $l_as[30] = [ _
		"travel|642", _
		"party", _
		"move|-1814|2917|1", _
		"move|-964|2270|1", _
		"move|-115|1677|1", _
		"move|718|1060|1", _
		"exit|1522|464|499", _
		"move|2233|77|1", _
		"move|2586|2100|1", _
		"move|2547|4173|1", _
		"move|2588|6226|1", _
		"move|1481|7941|1", _
		"move|498|9692|1", _
		"move|661|11769|1", _
		"move|1021|13809|1", _
		"move|800|15865|1", _
		"move|465|17890|1", _
		"move|375|19935|1", _
		"move|-912|21480|1", _
		"move|-1995|23186|1", _
		"move|-2682|25118|1", _
		"move|-3591|26974|1", _
		"exit|-4031|27872|548", _
		"move|11007|-13090|1", _
		"move|12261|-11439|1", _
		"move|11975|-9409|1", _
		"move|11775|-7333|1", _
		"move|13639|-6465|1", _
		"move|14546|-6043|1", _
		"exit|15578|-6548|644" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_gunnars_to_longeyes()
	Local $l_as[28] = [ _
		"travel|644", _
		"party", _
		"move|15886|-6688|1", _
		"exit|15183|-6382|548", _
		"move|14234|-3639|1", _
		"move|14945|1198|1", _
		"move|14856|4450|1", _
		"move|16039|5238|1", _
		"move|17835|6892|1", _
		"move|19469|7258|1", _
		"move|19128|10532|1", _
		"move|22362|13906|1", _
		"move|20039|15751|1", _
		"move|16295|16370|1", _
		"exit|16392|16769|482", _
		"move|-11233|-16723|1", _
		"move|-7656|-13250|1", _
		"move|-6672|-13081|1", _
		"move|-5498|-11905|1", _
		"move|-3598|-11163|1", _
		"move|-3014|-9265|1", _
		"move|-1002|-8065|1", _
		"move|3533|-9983|1", _
		"move|7472|-10943|1", _
		"move|12985|-15342|1", _
		"move|17306|-17686|1", _
		"move|19048|-18814|1", _
		"exit|19634|-19119|650" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_gunnars_to_sifhala()
	Local $l_as[32] = [ _
		"travel|644", _
		"party", _
		"move|16004|-6544|1", _
		"exit|15193|-6387|548", _
		"move|13410|-3952|1", _
		"move|10150|-323|1", _
		"move|8119|2417|1", _
		"move|5626|2300|1", _
		"move|1010|1936|1", _
		"move|-500|2100|1", _
		"move|-1200|3400|1", _
		"move|-2013|3261|1", _
		"move|-3767|3390|1", _
		"move|-7325|2670|1", _
		"move|-9556|5570|1", _
		"move|-11109|6200|1", _
		"move|-14153|5198|1", _
		"move|-18538|7080|1", _
		"move|-22718|8758|1", _
		"move|-25531|10925|1", _
		"exit|-26333|11242|513", _
		"move|14399|-16963|1", _
		"move|12510|-13414|1", _
		"move|12012|-9633|1", _
		"move|11484|-5569|1", _
		"move|12457|-412|1", _
		"move|13399|4328|1", _
		"move|14001|8677|1", _
		"move|14211|12433|1", _
		"move|13847|15850|1", _
		"move|13596|18951|1", _
		"exit|13568|19432|643" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_longeyes_to_doomlore()
	Local $l_as[36] = [ _
		"travel|650", _
		"party", _
		"move|-22469|13328|1", _
		"exit|-21791|12596|649", _
		"move|-21747|11494|1", _
		"move|-19496|12742|1", _
		"move|-16674|11580|1", _
		"move|-16576|12562|1", _
		"move|-14606|10845|1", _
		"move|-11991|11124|1", _
		"move|-10967|10495|1", _
		"move|-8535|9461|1", _
		"move|-7084|9311|1", _
		"move|-4535|9710|1", _
		"move|-2332|8439|1", _
		"move|110|8352|1", _
		"move|1485|10500|1", _
		"move|3459|12079|1", _
		"move|5798|12986|1", _
		"move|7246|15164|1", _
		"move|9854|14782|1", _
		"move|12448|14602|1", _
		"move|14988|14428|1", _
		"move|17268|15468|1", _
		"move|18061|12390|1", _
		"move|20355|13479|1", _
		"move|22540|14771|1", _
		"move|24355|15175|1", _
		"exit|25188|15229|647", _
		"move|-16405|6898|1", _
		"move|-17622|7650|1", _
		"move|-19296|9646|1", _
		"move|-17460|10298|1", _
		"move|-14310|12724|1", _
		"move|-14930|13146|1", _
		"exit|-15582|13866|648" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_olafstead_to_umbral_grotto()
	Local $l_as[42] = [ _
		"travel|645", _
		"party", _
		"move|-883|1212|1", _
		"exit|-1452|1178|553", _
		"move|-3272|-730|1", _
		"move|-3173|-2716|1", _
		"move|-3166|-3963|1", _
		"move|-4055|-4363|1", _
		"move|-6963|-3716|1", _
		"move|-11110|-5252|1", _
		"move|-14969|-6789|1", _
		"move|-19739|-9123|1", _
		"move|-22088|-10958|1", _
		"move|-24811|-12084|1", _
		"exit|-25980|-13109|566", _
		"move|22596|12732|1", _
		"move|18976|11094|1", _
		"move|16437|9139|1", _
		"move|15407|7549|1", _
		"move|14353|7411|1", _
		"move|13416|4369|1", _
		"move|13585|156|1", _
		"move|14162|-1488|1", _
		"move|13520|-3782|1", _
		"move|11266|-4885|1", _
		"move|7803|-2784|1", _
		"move|6405|1634|1", _
		"move|6023|4174|1", _
		"move|3499|7248|1", _
		"move|3548|7485|1", _
		"move|1051|7097|1", _
		"move|-1762|5021|1", _
		"move|-4137|4404|1", _
		"move|-5300|1686|1", _
		"move|-7645|1717|1", _
		"move|-8373|2406|1", _
		"move|-11244|3637|1", _
		"move|-14829|4883|1", _
		"move|-18093|5580|1", _
		"move|-20727|5951|1", _
		"move|-22424|6340|1", _
		"exit|-22985|6893|639" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_sifhalla_to_olafstead()
	Local $l_as[42] = [ _
		"travel|643", _
		"party", _
		"move|13511|19647|1", _
		"exit|13596|19212|513", _
		"move|13946|14287|1", _
		"move|14388|10508|1", _
		"move|14100|8500|1", _
		"move|14288|6756|1", _
		"move|14684|3461|1", _
		"move|13005|2702|1", _
		"move|10141|2868|1", _
		"move|5936|3486|1", _
		"move|3749|3286|1", _
		"move|-12|-245|1", _
		"move|-2285|-2268|1", _
		"move|-2515|-3421|1", _
		"move|-3937|-3302|1", _
		"move|-5991|-4153|1", _
		"move|-6873|-7715|1", _
		"move|-7917|-9408|1", _
		"move|-9268|-10470|1", _
		"move|-9944|-13188|1", _
		"move|-10744|-16592|1", _
		"move|-12095|-20022|1", _
		"move|-11484|-22223|1", _
		"move|-11179|-24669|1", _
		"move|-11041|-25654|1", _
		"exit|-11020|-26164|553", _
		"move|-997|15641|1", _
		"move|-1723|11580|1", _
		"move|-2496|7633|1", _
		"move|-1901|4041|1", _
		"move|-3998|972|1", _
		"move|-4223|-2591|1", _
		"move|-4014|-4621|1", _
		"move|-2510|-3570|1", _
		"move|-2980|-2797|1", _
		"move|-3477|-1458|1", _
		"move|-2889|134|1", _
		"move|-1891|1086|1", _
		"move|-1394|1212|1", _
		"exit|-1090|1276|645" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_tarnished_to_rata()
	Local $l_as[29] = [ _
		"travel|641", _
		"party", _
		"move|22425|-12046|1", _
		"exit|19089|-10621|572", _
		"move|18184|-7413|1", _
		"move|17945|-5154|1", _
		"move|16707|-3236|1", _
		"move|19499|7|1", _
		"move|20078|1566|1", _
		"move|20919|7808|1", _
		"move|18432|7579|1", _
		"move|16062|8801|1", _
		"move|14848|8332|1", _
		"move|12101|9560|1", _
		"move|9699|10557|1", _
		"move|7245|11574|1", _
		"move|4707|12059|1", _
		"move|1915|13594|1", _
		"move|-657|14760|1", _
		"move|-2543|14793|1", _
		"move|-3038|15199|1", _
		"move|-4057|16237|1", _
		"exit|-3987|16860|501", _
		"move|-11733|-11176|1", _
		"move|-16270|-9512|1", _
		"move|-20738|-7199|1", _
		"move|-24031|-5271|1", _
		"move|-25487|-4223|1", _
		"exit|-26256|-4119|640" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_umbral_grotto_to_vlox()
	Local $l_as[19] = [ _
		"travel|639", _
		"party", _
		"move|-22642|10693|1", _
		"move|-24541|11572|1", _
		"exit|-26044|10600|604", _
		"move|-13779|18460|1", _
		"move|-13808|16443|1", _
		"move|-14953|13219|1", _
		"move|-17230|9955|1", _
		"move|-16309|7242|1", _
		"move|-16267|5037|1", _
		"move|-17457|1883|1", _
		"move|-17889|-1213|1", _
		"move|-16952|-3971|1", _
		"move|-17606|-7403|1", _
		"move|-16885|-10820|1", _
		"move|-18921|-11643|1", _
		"move|-19455|-11828|1", _
		"exit|-19922|-11963|624" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_vlox_to_gadds()
	Local $l_as[31] = [ _
		"travel|624", _
		"party", _
		"move|16356|14638|1", _
		"move|15737|13131|1", _
		"exit|15471|12385|485", _
		"move|13958|10940|1", _
		"move|11597|6915|1", _
		"move|10650|1716|1", _
		"move|10843|-1363|1", _
		"move|9931|-4878|1", _
		"move|9027|-6093|1", _
		"move|8213|-10234|1", _
		"move|9694|-14933|1", _
		"move|10640|-18085|1", _
		"exit|8944|-20527|581", _
		"move|-14101|8760|1", _
		"move|-11921|9941|1", _
		"move|-9500|9850|1", _
		"move|-7806|9829|1", _
		"move|-6000|10500|1", _
		"move|-4170|11332|1", _
		"move|-1382|12572|1", _
		"move|1604|15277|1", _
		"move|6106|14173|1", _
		"move|10786|13449|1", _
		"move|12491|15101|1", _
		"move|14073|16225|1", _
		"move|16029|16965|1", _
		"move|17143|13564|1", _
		"move|16173|11678|1", _
		"exit|14106|12184|638" _
		]
	Return $l_as
EndFunc

; First walk to Rata Sum: Vlox's Falls, Arbor Bay, Alcazia Tangle, Magus Stones. Used when map travel to Rata Sum does not leave.
Func Story_Recipe_vlox_to_rata()
	Local $l_as[30] = [ _
		"travel|624", _
		"party", _
		"move|16356|14638|1", _
		"move|15737|13131|1", _
		"exit|15471|12385|485", _
		"move|13856|11004|1", _
		"move|6067|-95|1", _
		"move|-4525|-4292|1", _
		"move|-5923|-7830|1", _
		"move|-2872|-11614|1", _
		"move|-6080|-13317|1", _
		"move|-12623|-14600|1", _
		"move|-17826|-14505|1", _
		"exit|-20751|-20094|572", _
		"move|16143|13302|1", _
		"move|11572|13967|1", _
		"move|4551|15089|1", _
		"move|-1219|14737|1", _
		"move|-6124|15859|1", _
		"move|-11606|14416|1", _
		"move|-17312|12108|1", _
		"move|-20647|9415|1", _
		"move|-23916|9351|1", _
		"move|-25863|10650|1", _
		"exit|-26394|10028|569", _
		"move|17610|-6862|1", _
		"move|17279|-1470|1", _
		"move|17874|7038|1", _
		"move|16322|13060|1", _
		"exit|16411|14405|640" _
		]
	Return $l_as
EndFunc

; Rata Sum, Riven Earth, Alcazia Tangle, Tarnished Haven. The Krewe blessing is taken in each explorable.
Func Story_Recipe_rata_to_tarnished()
	Local $l_as[63] = [ _
		"travel|640", _
		"party", _
		"move|18915|16758|1", _
		"exit|20051|16797|501", _
		"move|-24727|-4462|1", _
		"move|-24274|-5712|1", _
		"blessing|Sky Krewe Member|-24272|-5719", _
		"move|-23701|-5748|1", _
		"move|-22993|-5972|1", _
		"move|-22463|-6066|1", _
		"move|-21709|-6193|1", _
		"move|-21147|-6103|1", _
		"move|-20191|-6029|1", _
		"move|-19410|-6070|1", _
		"move|-18673|-6270|1", _
		"move|-18112|-6393|1", _
		"move|-17408|-6547|1", _
		"move|-16696|-6703|1", _
		"move|-15248|-7057|1", _
		"move|-13800|-7411|1", _
		"move|-12855|-8317|1", _
		"move|-12413|-8572|1", _
		"move|-11806|-8572|1", _
		"move|-10805|-8526|1", _
		"move|-10257|-8586|1", _
		"move|-9341|-8698|1", _
		"move|-8367|-8885|1", _
		"move|-8450|-10000|1", _
		"move|-8540|-11200|1", _
		"move|-8540|-12400|1", _
		"move|-8439|-13153|1", _
		"exit|-8569|-13698|572", _
		"move|-4057|16237|1", _
		"move|-4600|16050|1", _
		"blessing|Machine Krewe Member|-5387|16137", _
		"move|-3038|15199|1", _
		"move|-2543|14793|1", _
		"move|-657|14760|1", _
		"move|2000|13700|1", _
		"move|3075|13939|1", _
		"move|4707|12059|1", _
		"move|7245|11574|1", _
		"move|8800|11200|1", _
		"move|9699|10557|1", _
		"move|10379|10320|1", _
		"move|12101|9560|1", _
		"move|14848|8332|1", _
		"move|16062|8801|1", _
		"move|17702|7219|1", _
		"move|18432|7579|1", _
		"move|18872|7859|1", _
		"move|20312|8339|1", _
		"move|20919|7808|1", _
		"move|21100|6800|1", _
		"move|20680|5000|1", _
		"move|20600|3000|1", _
		"move|20078|1566|1", _
		"move|19499|7|1", _
		"move|16707|-3236|1", _
		"move|17945|-5154|1", _
		"move|18184|-7413|1", _
		"move|18793|-10097|1", _
		"exit|19072|-10799|641" _
		]
	Return $l_as
EndFunc

Func Story_Recipe_heart_of_the_shiverpeaks()
	Local $l_as[68] = [ _
		"travel|642", _
		"party", _
		"move|117|1606|1", _
		"exit|801|1068|499", _
		"move|-8696|-3832|1", _
		"exit|-10012|-3870|625", _
		"move|-4838|17784|1", _
		"dialog|Jalis Ironhammer|0x833101", _
		"move|6025|7355|1", _
		"exit|5979|7661|607", _
		"move|7424|758|1", _
		"dialog|Budger Blackpowder|0x833104", _
		"move|12224|-2976|1", _
		"wait|4300", _
		"talk|Budger Blackpowder", _
		"move|12216|-3011|1", _
		"drop", _
		"move|16981|-5961|1", _
		"wait|200", _
		"move|18161|-6911|1", _
		"exit|19234|-6894|608", _
		"move|-15406|-5638|1", _
		"move|-17112|-3788|1", _
		"wait|3100", _
		"talk|Budger Blackpowder", _
		"move|-17108|-3743|1", _
		"drop", _
		"move|-16576|1836|1", _
		"wait|200", _
		"move|-18046|2889|1", _
		"exit|-18707|3647|609", _
		"move|1317|-17229|1", _
		"wait|3500", _
		"talk|Budger Blackpowder", _
		"move|1283|-17241|1", _
		"drop", _
		"move|-4920|-9366|1", _
		"move|-5195|-11412|1", _
		"wait|3500", _
		"talk|Budger Blackpowder", _
		"move|-5161|-11471|1", _
		"drop", _
		"move|-6314|-12157|1", _
		"wait|200", _
		"move|-5852|-16125|1", _
		"move|-5816|-16985|1", _
		"gadget|Stone Pedestal|-5739|-17127", _
		"move|-7233|-15837|1", _
		"move|-7248|-16181|1", _
		"talk|Budger Blackpowder", _
		"kill|Cyndr the Mountain Heart", _
		"drop", _
		"move|-7233|-15837|1", _
		"move|-7248|-16181|1", _
		"talk|Budger Blackpowder", _
		"kill|Cyndr the Mountain Heart", _
		"drop", _
		"move|-7233|-15837|1", _
		"move|-7248|-16181|1", _
		"talk|Budger Blackpowder", _
		"kill|Cyndr the Mountain Heart", _
		"drop", _
		"move|-6126|-16994|1", _
		"gadget|Stone Pedestal|-5739|-17127", _
		"move|-6490|-17169|1", _
		"gadget|Mountain Heart Chest|-6592|-16928", _
		"waitmap|625", _
		"dialog|Jalis Ironhammer|0x833107" _
		]
	Return $l_as
EndFunc

Func Story_RecipeSteps($a_s_Key)
	Switch $a_s_Key
		Case "a_little_help"
			Return Story_Recipe_a_little_help()
		Case "a_little_help_renk"
			Return Story_Recipe_a_little_help_renk()
		Case "against_the_destroyers_start"
			Return Story_Recipe_against_the_destroyers_start()
		Case "finding_gadd"
			Return Story_Recipe_finding_gadd()
		Case "flames_of_the_bear_spirit"
			Return Story_Recipe_flames_of_the_bear_spirit()
		Case "lab_space"
			Return Story_Recipe_lab_space()
		Case "northern_allies_reward"
			Return Story_Recipe_northern_allies_reward()
		Case "search_for_the_ebon_vanguard"
			Return Story_Recipe_search_for_the_ebon_vanguard()
		Case "the_big_unfriendly_yotun"
			Return Story_Recipe_the_big_unfriendly_yotun()
		Case "the_dawn_of_rebellion"
			Return Story_Recipe_the_dawn_of_rebellion()
		Case "the_final_vision"
			Return Story_Recipe_the_final_vision()
		Case "tracking_the_nornbear"
			Return Story_Recipe_tracking_the_nornbear()
		Case "vision_of_the_raven_spirit"
			Return Story_Recipe_vision_of_the_raven_spirit()
		Case "what_lies_beneath"
			Return Story_Recipe_what_lies_beneath()
		Case "what_must_be_done"
			Return Story_Recipe_what_must_be_done()
		Case "a_gate_too_far"
			Return Story_Recipe_a_gate_too_far()
		Case "a_time_for_heroes"
			Return Story_Recipe_a_time_for_heroes()
		Case "against_the_charr"
			Return Story_Recipe_against_the_charr()
		Case "assault_on_the_stronghold"
			Return Story_Recipe_assault_on_the_stronghold()
		Case "blood_washes_blood"
			Return Story_Recipe_blood_washes_blood()
		Case "curse_of_the_nornbear"
			Return Story_Recipe_curse_of_the_nornbear()
		Case "destructions_depths"
			Return Story_Recipe_destructions_depths()
		Case "finding_the_bloodstone"
			Return Story_Recipe_finding_the_bloodstone()
		Case "genius_operated_living_enchanted_manifestation"
			Return Story_Recipe_genius_operated_living_enchanted_manifestation()
		Case "the_elusive_golemancer"
			Return Story_Recipe_the_elusive_golemancer()
		Case "warband_of_brothers"
			Return Story_Recipe_warband_of_brothers()
		Case "boreal_to_eotn"
			Return Story_Recipe_boreal_to_eotn()
		Case "eotn_to_gunnars"
			Return Story_Recipe_eotn_to_gunnars()
		Case "gunnars_to_longeyes"
			Return Story_Recipe_gunnars_to_longeyes()
		Case "gunnars_to_sifhala"
			Return Story_Recipe_gunnars_to_sifhala()
		Case "longeyes_to_doomlore"
			Return Story_Recipe_longeyes_to_doomlore()
		Case "olafstead_to_umbral_grotto"
			Return Story_Recipe_olafstead_to_umbral_grotto()
		Case "sifhalla_to_olafstead"
			Return Story_Recipe_sifhalla_to_olafstead()
		Case "tarnished_to_rata"
			Return Story_Recipe_tarnished_to_rata()
		Case "umbral_grotto_to_vlox"
			Return Story_Recipe_umbral_grotto_to_vlox()
		Case "vlox_to_gadds"
			Return Story_Recipe_vlox_to_gadds()
		Case "vlox_to_rata"
			Return Story_Recipe_vlox_to_rata()
		Case "rata_to_tarnished"
			Return Story_Recipe_rata_to_tarnished()
		Case "heart_of_the_shiverpeaks"
			Return Story_Recipe_heart_of_the_shiverpeaks()
	EndSwitch
	Local $l_as[0]
	Return $l_as
EndFunc

