# Eye of the North Story Completer

A GwAu3 bot that plays the Eye of the North story in Normal Mode, from entering Eye of the North through Against the Destroyers.

## Getting started

1. Put this folder in `GwAu3-main\Scripts\` so it can find `..\..\API\_GwAu3.au3`.
2. Log your character into Guild Wars.
3. Run `EotN_Story_Completer.au3` with AutoIt3 x86. On Windows it asks for administrator rights. On Linux, run it in the same Wine prefix as Guild Wars.
4. Pick your character and click **Start**. Use **Attach** to connect without starting.

Your character should be level 10 or higher and able to reach Kamadan, Kaineng Center or Lion's Arch.

## Story

The bot reads your quest log and starts at the next unfinished step. It runs these in order:

1. Enter Eye of the North and take the story quests in the Hall of Monuments
2. Unlock the outposts
3. The Knowledgeable Asura
4. The Missing Vanguard
5. Northern Allies
6. The finale, ending with A Time for Heroes and Against the Destroyers

- A Nightfall character enters through Hole of Istan from Kamadan and recruits M.O.X. along the way.
- Click a step while the bot is stopped to start from there.
- If a step keeps failing, the bot pauses and the log says why.

## Team

Set up heroes, behaviours and builds on the **Team** tab. Each character has a default team for 4, 6 and 8 player parties, and any mission can have its own.

- **Save team** stores the team you set up. **Use default** removes it.
- **Fill from party** copies your current party. **Load into party** loads the team shown.
- With no saved team, the bot adds the story heroes it has, or henchmen if none join.

## Repeat

The **Repeat** tab replays [repeatable Eye of the North quests](https://wiki.guildwars.com/wiki/List_of_repeatable_quests) your character has already finished.

- Tick the quests, set the number of rounds or **Keep repeating until stopped**, and click **Start repeats**.
- Each quest is taken from the Scrying Pool in the Hall of Monuments.
- Repeats use your saved teams and leave story progress alone.

## Settings

Settings are saved next to the script in `Teams.ini` and `Repeats.ini`. Story progress is saved in `Progress\`.

## Credits

- [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) by Apo, for routes and dialogs
- The Zaishen runner, for the mission scripts and combat
- GwAu3, for the framework
- The Factions Character Leveler by Apo and Wick, for the way to the Hall of Monuments
