# Eye of the North Story Completer

GwAu3 bot that completes the Eye of the North primary story in normal mode, from the campaign access quest through A Time for Heroes and the Against the Destroyers reward.

The recorded routes, dialog ids, and quest steps come from [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) at commit `251a93f`. The primary missions, Heart of the Shiverpeaks, Destruction's Depths, and A Time for Heroes are run by the Eye of the North mission scripts from the Zaishen runner. The script uses the same GwAu3 include layout as the Factions Character Leveler: AutoIt3 x86, `API\_GwAu3.au3`, and the Pathfinder plugin folder. Story walks and mission walks move to the recorded points. Mission fights use the Zaishen mission combat runtime. Other story fights use UtilityAI.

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

On Attach or Start the bot reads the quest log the same way the Zaishen runner does: it walks the log entries and keeps each quest id. The quest log list shows those quests, and Start uses them to work out the next step:

- A quest in the log is open, and so is everything after it in the same arc. The quests before it in that arc are finished.
- The First Vision gives The Knowledgeable Asura, The Missing Vanguard and Northern Allies together. When one is gone while another is still there, its arc has been handed in.
- The objectives of The Knowledgeable Asura, The Missing Vanguard and Northern Allies show which quests of the arc are finished. "Recruit Gadd" being finished covers both Finding Gadd and Finding the Bloodstone. The bot writes every objective it read to its log as `[finished]` or `[open]`.
- The game stores each objective as a string id, with a finished mark or an open mark. The bot reads those marks and names the line from the wiki order of that quest. It does not ask the game to decode the sentence. Northern Allies uses the shorter wiki order unless the log shows the optional talk with Sif, which adds one line.
- If those objectives cannot be read, the bot does a quest from the same arc that is in the log before one it is unsure about.
- An unlocked outpost never counts as story progress. Characters are often run to Central Transfer Chamber before they start.
- What the game cannot show comes from `Progress\<Character Name>.txt`. Files from older versions are ignored because they can hold wrong marks.
- If Central Transfer Chamber is open and the log has no story quest at all, the bot stops and asks you to click the right row instead of guessing.

Click a row while the bot is stopped to start from that row. When a step keeps failing, the bot pauses and says which NPC or quest it was stuck on.

Pathfinder is loaded from `GWPathfinder.dll` and the maps already in the API plugin folder. Story walks send a move to each recorded waypoint and log the position a few seconds later. The Pathfinder path search is left unused on these walks, because that call stopped the run on Tarnished Haven before any move was sent. The bot does not download or replace the map archive. If map travel stays in the current outpost, the bot walks the recorded route to the next story outpost. From Tarnished Haven, Lab Space walks to Rata Sum through Alcazia Tangle and Riven Earth. From Vlox's Falls that walk goes through Arbor Bay, Alcazia Tangle, and Magus Stones. Party travel can take about 10 seconds to start. Pause stops that walk; Resume runs the step again.

## The steps

The order follows the [Guild Wars Wiki list of Eye of the North missions and primary quests](https://wiki.guildwars.com/wiki/List_of_Eye_of_the_North_missions_and_primary_quests).

1. **Reach Eye of the North.** I Feel the Earth Move Under Cantha's Feet, What Lies Beneath or Hole of Istan, then Boreal Station, where Against the Destroyers is given.
2. **Hall of Monuments.** Jora outside Boreal Station, Gwen, then the scrying pool for The First Vision and the three arc quests.
3. **The three arcs.** Each step in the list shows the chain it belongs to. A quest on one chain does not finish a quest on another.

| Arc | Chain | Quests, in order | Handed in to |
| --- | --- | --- | --- |
| The Knowledgeable Asura | Gadd | Finding Gadd, Finding the Bloodstone | |
| The Knowledgeable Asura | Oola | Lab Space, The Elusive Golemancer | |
| The Knowledgeable Asura | Renk | A Little Help: Renk in Riven Earth, then A Little Help in Alcazia Tangle once Gadd and Oola are recruited | |
| The Knowledgeable Asura | | G.O.L.E.M., after all three | Mamp, Rata Sum |
| The Missing Vanguard | Ebon Vanguard | Search for the Ebon Vanguard, Against the Charr, The Dawn of Rebellion, Warband of Brothers, What Must Be Done, Assault on the Stronghold | Captain Langmar, Grothmar Wardowns |
| Northern Allies | Jora | Tracking the Nornbear, Curse of the Nornbear | |
| Northern Allies | Egil | Flames of the Bear Spirit, Blood Washes Blood | |
| Northern Allies | Olaf | Vision of the Raven Spirit, A Gate Too Far | |
| Northern Allies | | both Norn chains | Jalis Ironhammer, Battledepths |

The bot finishes Gadd, then Oola, then Renk. A Little Help can already be in the log before that. Its first meeting is done when the quest no longer points at Riven Earth. The second meeting waits until Gadd and Oola are recruited. Egil's chain and Olaf's chain can be done in either order. The bot does Egil's chain and then Olaf's. If Olaf's quest is already in the log, that quest is finished when the bot reaches it, and an earlier open quest is not skipped.

4. **The Final Vision.** The scrying pool again, once all three arcs are handed in.
5. **Heart of the Shiverpeaks**, then **Destruction's Depths**, both from Jalis in Battledepths. The second opens Central Transfer Chamber.
6. **A Time for Heroes**, from High Priest Alkar in Central Transfer Chamber.
7. **Against the Destroyers**, handed in to Droknar in the Epilogue that follows. He is only there after A Time for Heroes, so if the reward is missed the bot runs that mission again.

### Outposts

Outposts have no rows of their own. A quest that needs a locked outpost walks there first, opening the ones before it on the way. Open outposts are travelled to directly.

- Eye of the North, Gunnar's Hold, Longeye's Ledge, Doomlore Shrine
- Gunnar's Hold, Sifhalla, Olafstead, Umbral Grotto, Vlox's Falls
- Vlox's Falls, Gadd's Encampment
- Vlox's Falls, Tarnished Haven
- Vlox's Falls, Arbor Bay, Alcazia Tangle, Magus Stones, Rata Sum

The Asura arc runs first, so on a character with none of these open, Finding Gadd does the walk from Gunnar's Hold to Gadd's Encampment. Doomlore Shrine's gate stays shut until The Dawn of Rebellion is handed in, so that quest starts from Longeye's Ledge and opens the outpost itself.

Mission travel goes through Embark Beach before entering an outpost, which is how those scripts avoid a failed mission start. The character needs Embark Beach available.

## Limits

This is a normal-mode primary-story completer. It does not run hard mode, dungeons other than Heart of the Shiverpeaks, or secondary quests such as The Big Unfriendly Jotun and Artificer Mullenix's quests.

The character should already be able to leave the starter island and reach Kaineng Center, Lion's Arch, or Kamadan. A Factions character that has finished the Factions Character Leveler through the Eye of the North pool can start from the Hall of Monuments row.

Mission fights depend on the character's own skill bar and the builds in the saved team. Without a saved team, the bot loads the Factions leveler bars for Gwen, Vekk, Ogden, Mox, and Olias when those heroes join.

Wintersday outposts are used when Lion's Arch, Kamadan, or Eye of the North is the event map.

## Credit

- Route and dialog source: Py4GW Reforged, by Apo
- Eye of the North mission scripts and their combat runtime: the Zaishen runner
- Framework: GwAu3
- Access path through the Hall of Monuments follows the Factions Character Leveler route by Apo and Wick
