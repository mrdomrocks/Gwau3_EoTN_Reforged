# Eye of the North Story Completer

GwAu3 bot that runs the Eye of the North story in normal mode. It unlocks the outposts first, then runs from Finding Gadd through the Asura, Ebon Vanguard, and Norn quest lines and the finale that ends with A Time for Heroes.

The recorded routes, dialog ids, and quest steps come from [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) at commit `251a93f`. Grothmar Wardowns and Dalada Uplands walks that those quest files leave as a single point follow the recorded roads from the vanquish routes. Finding the Bloodstone, The Elusive Golemancer, G.O.L.E.M., Against the Charr, Warband of Brothers, Assault on the Stronghold, Curse of the Nornbear, Blood Washes Blood, and A Gate Too Far are run by the Eye of the North mission scripts from the Zaishen runner. The script uses the same GwAu3 include layout as the Factions Character Leveler: AutoIt3 x86, `API\_GwAu3.au3`, and the Pathfinder plugin folder. Story walks and mission walks move to the recorded points. In an explorable area the bot picks up gold coins within 1000. Mission fights use the Zaishen mission combat runtime. Other story fights use UtilityAI. Mission fights already loot after the fight, and the mission walk also picks up gold coins passed on the way.

## Run

1. Keep this folder at `GwAu3-main\Scripts\Gwau3_EoTN_Reforged-main` so `EotN_Story_Completer.au3` can include `..\..\API\_GwAu3.au3`.
2. Launch Guild Wars and log the character in.
3. Run `EotN_Story_Completer.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
4. Pick the character and click Attach, or Start. The quest log list then shows the Eye of the North story quests in that character's log.

The bot sets normal mode and puts the party together from the Team tab.

### Teams

The Team tab is the one from the Zaishen runner. Each character has a default team for 4, 6 and 8 player outposts, and any mission in the story can have its own.

- **Attach** on the Story tab connects to the character without starting the story. **Fill from party** and **Load into party** need it.
- Pick what the team is for, choose heroes, behaviours and build codes, then **Save team**. **Fill from party** reads the party you have now. A blank build code keeps the hero's own bar.
- **Use default** deletes what is saved for that entry.
- A mission with no team of its own, or an empty one, uses the default for the outpost's party size. If that is not saved either, the bot adds the story heroes it can (Gwen, Vekk, Ogden, Mox, Olias, Jora, Xandra, Pyre, Livia), and henchmen only when no hero joins.
- A saved team is loaded once and then left alone. It loads again when the party, a hero's skills or the saved team changes.
- **Load into party** is refused while the story runs. Saving is not, and the new team is used at the next outpost.

Teams are kept in `Teams.ini` beside the script, in the Zaishen runner's format, so a `Teams.ini` from the runner can be copied in.

### Repeats

The Repeat tab runs the [repeatable Eye of the North primary quests](https://wiki.guildwars.com/wiki/List_of_repeatable_quests) again: Finding the Bloodstone, The Elusive Golemancer, G.O.L.E.M., Against the Charr, Warband of Brothers, Assault on the Stronghold, Curse of the Nornbear, Blood Washes Blood, A Gate Too Far, Destruction's Depths, and A Time for Heroes. The connecting quests between them, such as Finding Gadd, Flames of the Bear Spirit, and Heart of the Shiverpeaks, can only be done once.

- Tick the quests, choose how many rounds to run or **Keep repeating until stopped**, and click **Start repeats**. It uses the character picked on the Story tab and the teams on the Team tab.
- Each quest is taken from the Scrying Pool in the Hall of Monuments and then run by its mission script. A quest already in the log is used as it is. The Scrying Pool only offers quests this character has finished, so one it does not give is skipped for the rest of the run.
- Each round runs the ticked quests once, in the order listed. A quest that fails is passed over for that round. If no quest finishes in a round, the repeats stop.
- **Pause** and **Resume** work from either tab. **Stop** ends the repeats. Starting the story while repeats are paused ends them too.
- After A Time for Heroes the party leaves the Epilogue for Eye of the North. Repeats do not change the saved story progress.
- The ticked quests and rounds are kept in `Repeats.ini` beside the script.

### How it finds its place

On Attach or Start the bot reads the quest log the same way the Zaishen runner does: it walks the log entries and keeps each quest id. The quest log list shows only the story quests among them, and Start uses them to work out the next story step:

- A quest in the log is open, and so is everything after it in the same chain. The quests before it in that chain are finished.
- Once the story quests from the Hall of Monuments are taken, Start begins at the first outpost unlock that is still to do. Once those outposts are unlocked, it goes on to the first unfinished quest. Finding Gadd and Finding the Bloodstone count as finished when "Recruit Gadd" is finished.
- The objectives of The Knowledgeable Asura show which quests of the line are finished. The bot writes every objective it read to its log as `[finished]` or `[open]`.
- The game stores each objective as a string id, with a finished mark or an open mark. The bot reads those marks and names the line from the wiki order of that quest. It does not ask the game to decode the sentence.
- The objectives of The Missing Vanguard do the same for the Ebon Vanguard line.
- The objectives of Northern Allies do the same for the Norn line. Each of those lines is named by its string id: "Assist Jora" covers Tracking the Nornbear and Curse of the Nornbear, "Speak with Egil" covers Blood Washes Blood, and "Speak with Olaf" covers A Gate Too Far.
- If those objectives cannot be read, the bot does a quest from the same line that is in the log before one it is unsure about.
- If The Knowledgeable Asura is not in the log yet, the bot reaches Eye of the North and takes the quests from the Hall of Monuments first, then unlocks the outposts and starts Finding Gadd.
- After the three lines are handed in, the bot reads Against the Destroyers. The map that quest points at, and whether Heart of the Shiverpeaks, Destruction's Depths, or A Time for Heroes is in the log, decide which finale step is next.
- An unlocked outpost never counts as story progress.
- What the game cannot show comes from `Progress\<Character Name>.txt`. Files from older versions are ignored because they can hold wrong marks.

Click a row while the bot is stopped to start from that row. When a step keeps failing, the bot pauses and says which NPC or quest it was stuck on.

Pathfinder is loaded from `GWPathfinder.dll` and the maps already in the API plugin folder. Story walks send a move to each recorded waypoint and log the position every few seconds. The walk carries on through waypoints in the middle of a route and stops precisely only at the last one. After a fight or a blessing, the walk goes on from the nearest of the next few waypoints, and each fight's start and end are logged. Gold that cannot be picked up is left for the rest of that map. On a mission walk, a fight stays anchored where it started: the foes first met, and any that come close or chase the party, are killed, and then the party returns to the route. A walk that stops closing on its point is logged as stalled and given up after three nudges. Lab Space follows the recorded Magus Stones route from Blimm at the Rata Sum entrance to the Timberland Guardian. Leaving Rata Sum walks to the south portal at 16407, 13739. After Lab Space is handed in to Blimm in Magus Stones, The Elusive Golemancer carries on there: Blimm is asked to open the bridge to Oola's lab (0x86, then 0x84). In Magus Stones the bot waits until the position is no longer the load's 0, 0, then takes the Experiment Krewe Member's Asuran Bodyguard and follows the recorded route from the waypoint nearest that position. A Little Help meets Renk by the falls on the recorded Riven Earth route, then goes through Magus Stones and Alcazia Tangle to his lab. A portal walk goes through the portal coordinate, because stopping on that coordinate can leave the character on this side of the exit. The Pathfinder path search is left unused on these walks, because that call stopped the run on Tarnished Haven before any move was sent. The bot does not download or replace the map archive. If map travel does not leave, the bot walks the recorded route to that outpost. From Tarnished Haven, Rata Sum is walked through Alcazia Tangle and Riven Earth only after travel does not leave. From Vlox's Falls that walk goes through Arbor Bay, Alcazia Tangle, and Magus Stones. Party travel can take about 10 seconds to start. Pause stops that walk; Resume runs the step again.

## The steps

This run follows the [Guild Wars Wiki list of Eye of the North missions and primary quests](https://wiki.guildwars.com/wiki/List_of_Eye_of_the_North_missions_and_primary_quests) through the Asura, Ebon Vanguard, and Norn quest lines and the finale, and ends when Against the Destroyers is handed in.

Each step in the list shows the chain it belongs to. A quest on one chain does not finish a quest on another.

| Arc | Chain | Quests, in order | Handed in to |
| --- | --- | --- | --- |
| The Knowledgeable Asura | Gadd | Finding Gadd, Finding the Bloodstone | |
| The Knowledgeable Asura | Oola | Lab Space, The Elusive Golemancer | |
| The Knowledgeable Asura | Renk | A Little Help: Renk in Riven Earth, then A Little Help in Alcazia Tangle once Gadd and Oola are recruited | |
| The Knowledgeable Asura | | G.O.L.E.M., after all three | Mamp, Rata Sum |
| The Knowledgeable Asura | | Hand in the finished quest | Vekk, Hall of Monuments |
| The Missing Vanguard | | Search for the Ebon Vanguard, Against the Charr, The Dawn of Rebellion, Warband of Brothers, What Must Be Done, Assault on the Stronghold | |
| The Missing Vanguard | | Hand in the finished quest | Captain Langmar, Grothmar Wardowns |
| Northern Allies | Jora | Tracking the Nornbear, Curse of the Nornbear | |
| Northern Allies | Egil | Flames of the Bear Spirit, Blood Washes Blood | |
| Northern Allies | Olaf | Vision of the Raven Spirit, A Gate Too Far | |
| Northern Allies | | Hand in the finished quest | Jalis Ironhammer, Battledepths |
| Finale | | The Final Vision, Heart of the Shiverpeaks, Destruction's Depths, A Time for Heroes | |
| Finale | | Against the Destroyers | Droknar, Epilogue |

After Against the Charr the party is back in the Grothmar Wardowns camp. The bot speaks to Pyre Fierceshot there, then walks north to Dalada Uplands.

The bot finishes Gadd, then Oola, then Renk. A Little Help can already be in the log before that. Its first meeting is done when the quest no longer points at Riven Earth. The second meeting waits until Gadd and Oola are recruited.

Tracking the Nornbear takes the quest from Jora in Ice Cliff Chasms, then opens Gunnar's Hold and Sifhalla before the recorded route. Curse of the Nornbear, Flames of the Bear Spirit, and Blood Washes Blood open Sifhalla before they start. During the Norn quests, any explorable area stops for a nearby shrine Norn and takes Norn Hunting Party, including the duel those Norn ask for first. Once that blessing is on, the bot only stops for another shrine Norn after the game has reported 25 more enemies slain. Curse of the Nornbear leaves the quest log when it is rewarded. If it is missing from the log and Jora is already on the hero roster, the bot treats that quest as finished and continues with Flames of the Bear Spirit. Flames of the Bear Spirit then walks the recorded Jaga Moraine route from the Sifhalla arrival, north to Egil Fireteller, and south-east to the Sacred Altar. Egil gives the quest, or, when it is already in the log, is asked to set off (0x832004). The walk to the altar starts only once he is following, and waits a few seconds for him when he falls far behind. The party holds the altar until the quest is ready, for up to four minutes, and then the heroes are unflagged. After that hand-in the party stays in Jaga Moraine, speaks with the Bear Spirit, and leads her into Bjora Marches. A restart in Jaga Moraine or in that quest instance continues there instead of returning to Sifhalla first. In Bjora Marches, packs on the way to the Shrine of the Bear Spirit are pulled back to the heroes, and foes already fighting from range are fought at once. Barricades the party has passed are not charged again. Vision of the Raven Spirit and A Gate Too Far open Olafstead, and Sifhalla before it, before they start. Vision of the Raven Spirit takes the quest from Olaf in Olafstead, walks out to Varajar Fells, and follows the recorded route to Raven's Point, where it fights the attacking Destroyers and hands the quest in to Olaf. A restart in Varajar Fells with that quest continues along the route. After that hand-in the party stays at Raven's Point and speaks with Olaf there to enter the Raven Shrine for A Gate Too Far. Northern Allies is handed in to Jalis Ironhammer in Battledepths. The way there starts in Eye of the North, including its Wintersday map, and goes out through Ice Cliff Chasms.

The Final Vision is seen at the scrying pool in the Hall of Monuments with "Look deep into the pool." Heart of the Shiverpeaks is taken from Jalis Ironhammer in Battledepths. The party walks to the dungeon entrance, meets Budger Blackpowder, blows open the cracked walls with his powder kegs, defeats Cyndr the Mountain Heart, using powder kegs again each time he burrows and comes back up, takes the Hammer of the Great Dwarf, and hands the quest back to Jalis. Jalis then sends the party into Destruction's Depths, which powers the golems on each level and ends in Central Transfer Chamber. In its last room, a Destroyer of Lives or another foe that never moves is fought where it stands. High Priest Alkar there starts A Time for Heroes. After the Great Destroyer falls, the party is in the Epilogue, where Against the Destroyers is handed in to Droknar and Droknar's Key is taken. The party then travels to Eye of the North. A restart inside one of these missions carries on from where the party is.

### Entering Eye of the North

The list starts with **Reach Eye of the North** and **Hall of Monuments**. A character that has not been to Eye of the North yet is taken there first, by the way of the campaign it is standing in. From a core outpost such as Embark Beach, a character who began in Chahbek Village takes the Nightfall way.

- A Nightfall character of level 10 or higher travels to Kamadan and takes Hole of Istan from Bendah.
- Outside Kamadan, M.O.X. is recruited when M.O.X. is there and not yet on the hero roster. The party then goes back to Kamadan to bring M.O.X. along.
- The party walks across Plains of Jarin to the fissure and enters Caverns Below Kamadan. It fights through the Corsairs until The Beginning of the End starts.
- The Beginning of the End gives three minutes to reach the Asura Gate. The character runs there without fighting or picking up gold, and the heroes avoid combat. The heroes' behaviour is put back afterwards.
- From Boreal Station the party walks to Jora in Ice Cliff Chasms, waits for her and speaks to her, then follows the road through Ice Cliff Chasms to Eye of the North.
- On this way, henchmen fill the places no hero took. A saved team whose heroes all joined is left as it is.
- A restart in Plains of Jarin, Caverns Below Kamadan, or Ice Cliff Chasms carries on from the nearest point of the route.

### Outposts

After those two rows comes an unlock row for each outpost: Gunnar's Hold, Longeye's Ledge, Sifhalla, Olafstead, Umbral Grotto, Vlox's Falls, Gadd's Encampment, Rata Sum, and Tarnished Haven. Outposts that are already open are skipped. Gunnar's Hold only lets in a character holding Tracking the Nornbear, so that row takes the quest from Jora in Ice Cliff Chasms first. Doomlore Shrine's gate stays shut until The Dawn of Rebellion is handed in, so its unlock row comes right after that quest. Each quest still opens the outpost it needs before that quest's route. After Attach, the log names each story outpost and whether this character has it unlocked. Travel is tried first, because the unlock bit can stay clear after an outpost is already open. The walk starts only when that travel does not leave. The bot travels to the outpost the walk starts from, and walks to an outpost on the way only when it is locked or travel to it fails.

- Eye of the North, Gunnar's Hold
- Gunnar's Hold, Sifhalla
- Sifhalla, Olafstead
- Olafstead, Umbral Grotto, Vlox's Falls
- Vlox's Falls, Gadd's Encampment
- Vlox's Falls, Arbor Bay, Alcazia Tangle, Magus Stones, Rata Sum
- Rata Sum, Riven Earth, Alcazia Tangle, Tarnished Haven
- Gunnar's Hold, Longeye's Ledge
- Longeye's Ledge, Grothmar Wardowns, Dalada Uplands, Doomlore Shrine

On the walk to Tarnished Haven, the bot takes the Asuran Bodyguard blessing from the Sky Krewe Member in Riven Earth and the Machine Krewe Member in Alcazia Tangle. A locked Sifhalla is walked from Gunnar's Hold. A locked Olafstead is walked from Sifhalla. A quest that needs a locked outpost walks there first, opening the ones before it on the way.

A mission starts from its own outpost when the character is already there. If the client has crashed or been closed, the bot travels to that outpost and starts the mission. Embark Beach is not used for that start.

## Limits

This run is the normal-mode Eye of the North story, from the outpost unlocks through Against the Destroyers.

The character should already be able to leave the starter island and reach Kaineng Center, Lion's Arch, or Kamadan. A character that already has The Knowledgeable Asura, The Missing Vanguard, or Northern Allies starts at the first unfinished quest of those lines in the log.

Mission fights depend on the character's own skill bar and the builds in the saved team. Without a saved team, the bot loads the Factions leveler bars for Gwen, Vekk, Ogden, Mox, and Olias when those heroes join.

Event outposts are used when Lion's Arch, Kamadan, or Eye of the North is the event map.

## Credit

- Route and dialog source: Py4GW Reforged, by Apo
- Eye of the North mission scripts and their combat runtime: the Zaishen runner
- Framework: GwAu3
- Access path through the Hall of Monuments follows the Factions Character Leveler route by Apo and Wick
