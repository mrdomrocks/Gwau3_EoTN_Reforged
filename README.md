# Eye of the North Story Completer

GwAu3 bot that runs the Eye of the North Asura and Ebon Vanguard quest lines in normal mode, from Finding Gadd through The Missing Vanguard. The Norn line is left for later.

The recorded routes, dialog ids, and quest steps come from [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) at commit `251a93f`. Grothmar Wardowns and Dalada Uplands walks that those quest files leave as a single point follow the recorded roads from the vanquish routes. Finding the Bloodstone, The Elusive Golemancer, G.O.L.E.M., Against the Charr, Warband of Brothers, and Assault on the Stronghold are run by the Eye of the North mission scripts from the Zaishen runner. The script uses the same GwAu3 include layout as the Factions Character Leveler: AutoIt3 x86, `API\_GwAu3.au3`, and the Pathfinder plugin folder. Story walks and mission walks move to the recorded points. In an explorable area the bot picks up gold coins within 1000. Mission fights use the Zaishen mission combat runtime. Other story fights use UtilityAI. Mission fights already loot after the fight, and the mission walk also picks up gold coins passed on the way.

## Run

1. Keep this folder at `GwAu3-main\Scripts\Gwau3_EoTN_Reforged-main` so `EotN_Story_Completer.au3` can include `..\..\API\_GwAu3.au3`.
2. Launch Guild Wars and log the character in.
3. Run `EotN_Story_Completer.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
4. Pick the character and click Attach, or Start. The quest log list then shows every quest in that character's log.

The bot sets normal mode and puts the party together from the Team tab.

### Teams

The Team tab is the one from the Zaishen runner. Each character has a default team for 4, 6 and 8 player outposts, and any mission in the story can have its own.

- **Attach** on the Story tab connects to the character without starting the story. **Fill from party** and **Load into party** need it.
- Pick what the team is for, choose heroes, behaviours and build codes, then **Save team**. **Fill from party** reads the party you have now. A blank build code keeps the hero's own bar.
- **Use default** deletes what is saved for that entry.
- A mission with no team of its own, or an empty one, uses the default for the outpost's party size. If that is not saved either, the bot adds the story heroes it can (Gwen, Vekk, Ogden, Mox, Olias, Jora, Xandra, Pyre, Livia), and henchmen only when no hero joins.
- A saved team is loaded once and then left alone. It loads again when the party, a hero's skills or the saved team changes.
- **Load into party** is refused while the story runs. Saving is not, and the new team is used at the next outpost.

Teams are kept in `Teams.ini` beside the script, in the Zaishen runner's format, so a `Teams.ini` from the runner can be copied in. Presets are kept in `Presets\Saved\Teams`.

### How it finds its place

On Attach or Start the bot reads the quest log the same way the Zaishen runner does: it walks the log entries and keeps each quest id. The quest log list shows those quests, and Start uses them to work out the next Asura or Ebon Vanguard step:

- A quest in the log is open, and so is everything after it in the same chain. The quests before it in that chain are finished.
- When The Knowledgeable Asura is already in the log, Start begins at the first unfinished Asura quest. Finding Gadd and Finding the Bloodstone count as finished when "Recruit Gadd" is finished.
- The objectives of The Knowledgeable Asura show which quests of the line are finished. The bot writes every objective it read to its log as `[finished]` or `[open]`.
- The game stores each objective as a string id, with a finished mark or an open mark. The bot reads those marks and names the line from the wiki order of that quest. It does not ask the game to decode the sentence.
- The objectives of The Missing Vanguard do the same for the Ebon Vanguard line.
- If those objectives cannot be read, the bot does a quest from the same line that is in the log before one it is unsure about.
- If The Knowledgeable Asura is not in the log yet, the bot reaches Eye of the North and takes the quests from the Hall of Monuments first, then starts Finding Gadd.
- An unlocked outpost never counts as story progress.
- What the game cannot show comes from `Progress\<Character Name>.txt`. Files from older versions are ignored because they can hold wrong marks.

Click a row while the bot is stopped to start from that row. When a step keeps failing, the bot pauses and says which NPC or quest it was stuck on.

Pathfinder is loaded from `GWPathfinder.dll` and the maps already in the API plugin folder. Story walks send a move to each recorded waypoint and log the position every few seconds. A walk that stops closing on its point is logged as stalled and given up after three nudges. Lab Space follows the recorded Magus Stones route from Blimm at the Rata Sum entrance to the Timberland Guardian. Leaving Rata Sum walks to the south portal at 16407, 13739. In Magus Stones the bot waits until the position is no longer the load's 0, 0, then takes the Experiment Krewe Member's Asuran Bodyguard and follows the recorded route from the waypoint nearest that position. A Little Help meets Renk by the falls on the recorded Riven Earth route, then goes through Magus Stones and Alcazia Tangle to his lab. A portal walk goes through the portal coordinate, because stopping on that coordinate can leave the character on this side of the exit. The Pathfinder path search is left unused on these walks, because that call stopped the run on Tarnished Haven before any move was sent. The bot does not download or replace the map archive. If map travel does not leave, the bot walks the recorded route to that outpost. From Tarnished Haven, Rata Sum is walked through Alcazia Tangle and Riven Earth only after travel does not leave. From Vlox's Falls that walk goes through Arbor Bay, Alcazia Tangle, and Magus Stones. Party travel can take about 10 seconds to start. Pause stops that walk; Resume runs the step again.

## The steps

This run follows the Asura and Ebon Vanguard quest lines from the [Guild Wars Wiki list of Eye of the North missions and primary quests](https://wiki.guildwars.com/wiki/List_of_Eye_of_the_North_missions_and_primary_quests), and ends when The Missing Vanguard is handed in.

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

After Against the Charr the party is back in the Grothmar Wardowns camp. The bot speaks to Pyre Fierceshot there, then walks north to Dalada Uplands.

The bot finishes Gadd, then Oola, then Renk. A Little Help can already be in the log before that. Its first meeting is done when the quest no longer points at Riven Earth. The second meeting waits until Gadd and Oola are recruited.

### Outposts

Outposts have no rows of their own. After Attach, the log names each story outpost and whether this character has it unlocked. Travel is tried first, because the unlock bit can stay clear after an outpost is already open. The walk starts only when that travel does not leave.

- Eye of the North, Gunnar's Hold, Umbral Grotto, Vlox's Falls
- Vlox's Falls, Gadd's Encampment
- Vlox's Falls, Tarnished Haven
- Vlox's Falls, Arbor Bay, Alcazia Tangle, Magus Stones, Rata Sum
- Gunnar's Hold, Longeye's Ledge
- Longeye's Ledge, Grothmar Wardowns, Dalada Uplands, Doomlore Shrine

On a character with none of these open, Finding Gadd does the walk from Gunnar's Hold to Gadd's Encampment.

A mission starts from its own outpost when the character is already there. If the client has crashed or been closed, the bot travels to that outpost and starts the mission. Embark Beach is not used for that start.

## Limits

This run is the normal-mode Asura and Ebon Vanguard quest lines, through The Missing Vanguard.

The character should already be able to leave the starter island and reach Kaineng Center, Lion's Arch, or Kamadan. A character that already has The Knowledgeable Asura or The Missing Vanguard starts at the first unfinished quest of those lines in the log.

Mission fights depend on the character's own skill bar and the builds in the saved team. Without a saved team, the bot loads the Factions leveler bars for Gwen, Vekk, Ogden, Mox, and Olias when those heroes join.

Wintersday outposts are used when Lion's Arch, Kamadan, or Eye of the North is the event map.

## Credit

- Route and dialog source: Py4GW Reforged, by Apo
- Eye of the North mission scripts and their combat runtime: the Zaishen runner
- Framework: GwAu3
- Access path through the Hall of Monuments follows the Factions Character Leveler route by Apo and Wick
