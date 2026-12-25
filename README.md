# Eye of the North Story Completer

GwAu3 bot that completes the Eye of the North primary story in normal mode, from the campaign access quest through A Time for Heroes and the Against the Destroyers reward.

The recorded routes, dialog ids, and quest steps come from [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) at commit `251a93f`. The primary missions, Heart of the Shiverpeaks, Destruction's Depths, and A Time for Heroes are run by the Eye of the North mission scripts from the Zaishen runner. The script uses the same GwAu3 include layout as the Factions Character Leveler: AutoIt3 x86, `API\_GwAu3.au3`, and Pathfinder for story walks and mission walks when that map has a mesh. Mission fights use the Zaishen mission combat runtime. Other story fights use UtilityAI.

## Run

1. Keep this folder at `GwAu3-main\Scripts\Gwau3_EoTN_Reforged-main` so `EotN_Story_Completer.au3` can include `..\..\API\_GwAu3.au3`.
2. Launch Guild Wars and log the character in.
3. Run `EotN_Story_Completer.au3` with AutoIt3 x86.
   On Windows the script asks for administrator rights so it can read the client. On Linux under Wine it stays in the current process; launch it inside the same Wine prefix as Guild Wars.
4. Pick the character and click Start.

The bot sets normal mode, adds unlocked heroes (Gwen, Vekk, Ogden, and any other story heroes already available), and fills with henchmen only when no hero can be added.

Progress is written to `Progress\<Character Name>.txt`. On Start the bot reads the quest log with the same `HasQuest` check the Zaishen missions use. A step stays open while its quest is still in the log. The Missing Vanguard, The Knowledgeable Asura, and Northern Allies stay in the log until that arc is handed in, and a quest from one arc does not mark another arc complete. A progress file that marked those steps done is corrected from the quest log. Click a row in the list to set a different resume point. Unlock steps for outposts that are already open are skipped on resume as well.

Pathfinder is part of the pathing. The bot loads `GWPathfinder.dll` and the maps already in the API plugin folder, then walks each Pathfinder route on the waypoint layers. A map with no Pathfinder file still uses the recorded waypoints. The bot does not download or replace the map archive.

## What it completes

1. Access: I Feel the Earth Move Under Cantha's Feet, What Lies Beneath, or Hole of Istan, then Boreal Station and Ice Cliff Chasms.
2. Hall of Monuments: the scrying pool, The Missing Vanguard, Northern Allies, and The Knowledgeable Asura.
3. Outpost unlocks from Gunnar's Hold through Rata Sum. An outpost that is already unlocked is skipped, and the bot travels there directly when a quest needs it.
4. Asura arc: Finding Gadd, Finding the Bloodstone, Lab Space, The Elusive Golemancer, A Little Help, and G.O.L.E.M.
5. Ebon Vanguard arc: Search for the Ebon Vanguard, Against the Charr, The Dawn of Rebellion, Warband of Brothers, What Must Be Done, and Assault on the Stronghold.
6. Norn arc: Tracking the Nornbear, Curse of the Nornbear, Flames of the Bear Spirit, Blood Washes Blood, Vision of the Raven Spirit, and A Gate Too Far, then the Northern Allies reward from Jalis Ironhammer.
7. Finale: the final scrying-pool vision, Heart of the Shiverpeaks, Destruction's Depths, and A Time for Heroes.

A Time for Heroes uses the Zaishen normal-mode mission script, then hands the quest in to High Priest Alkar if the reward is still waiting.

Mission travel goes through Embark Beach before entering an outpost, which is how those scripts avoid a failed mission start. The character needs Embark Beach available.

## Limits

This is a normal-mode primary-story completer. It does not run hard mode, dungeons other than Heart of the Shiverpeaks, or secondary quests such as The Big Unfriendly Jotun.

The character should already be able to leave the starter island and reach Kaineng Center, Lion's Arch, or Kamadan. A Factions character that has finished the Factions Character Leveler through the Eye of the North pool can start from the Hall of Monuments or Gunnar's Hold.

Mission fights depend on the character's own skill bar and the hero bars already on the heroes. The bot loads the Factions leveler bars for Gwen, Vekk, Ogden, Mox, and Olias when those heroes join. A `Teams.ini` beside the script is used only when a mission team has been saved there; otherwise the story party is kept.

Wintersday outposts are used when Lion's Arch, Kamadan, or Eye of the North is the event map.

## Credit

- Route and dialog source: Py4GW Reforged, by Apo
- Eye of the North mission scripts and their combat runtime: the Zaishen runner
- Framework: GwAu3
- Access path through the Hall of Monuments follows the Factions Character Leveler route by Apo and Wick
