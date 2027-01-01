# Eye of the North Story Runner

A GwAu3 bot that plays the Eye of the North story in Normal or Hard Mode, from the Hall of Monuments through Against the Destroyers.

## Getting started

1. Put this folder in `GwAu3-main\Scripts\` so it can find `..\..\API\_GwAu3.au3`.
2. Log your character into Guild Wars.
3. Run `EotN_Story_Runner.au3` with AutoIt3 x86. On Windows it asks for administrator rights. On Linux, run it in the same Wine prefix as Guild Wars.
4. Pick your character, choose **Normal Mode** or **Hard Mode**, and click **Start**. Use **Attach** to connect without starting.

When the script starts, it checks [GitHub main](https://github.com/mrdomrocks/Gwau3_EoTN_Reforged) and replaces any script file that is out of date, then restarts. Settings, teams, repeats, consumables, and progress stay in this folder. If GitHub cannot be reached, the copy already on disk starts. A git checkout is left unchanged. The first copy that contains this check has to be put in place by hand; after that, later launches update themselves.

Your character should already have every Eye of the North outpost and hero unlocked, and should lead the party. Map travel keeps the party together. When an outpost does not send the party on, the bot tries the current district and then stops at Eye of the North before travelling on. The log shows the party size, the party limits, and the travel command GwAu3 sends. Use a GwAu3 updated for the 2026-09-30 Guild Wars client.

## Story

The bot reads your quest log and starts at the next unfinished step. It runs these in order:

1. Take the story quests in the Hall of Monuments
2. The Knowledgeable Asura
3. The Missing Vanguard
4. Northern Allies
5. The finale, ending with A Time for Heroes and Against the Destroyers

- If Eye of the North is still locked, the bot enters it from your campaign's city. A Nightfall character goes through Hole of Istan from Kamadan.
- Click a step while the bot is stopped to start from there.
- If a step keeps failing, the bot pauses and the log says why.

## Team

Set up heroes, behaviours and builds on the **Team** tab. Each character has one default team of you and 7 heroes, and any mission can have its own.

- **Save team** stores the team you set up. **Use default** removes it.
- **Fill from party** copies your current party. **Load into party** loads the team shown.
- With no saved team, the bot adds the story heroes it has, or henchmen if none join.

## Repeat

The **Repeat** tab replays [repeatable Eye of the North quests](https://wiki.guildwars.com/wiki/List_of_repeatable_quests) your character has already finished.

- Tick the quests, set the number of rounds or **Keep repeating until stopped**, and click **Start repeats**.
- Each quest is taken from the Scrying Pool in the Hall of Monuments.
- Repeats use your saved teams and leave story progress alone.

## Consumables

Tick what to use on the **Consumables** tab. The bot uses those items from bags 1-4 in explorable areas, during the story and repeats.

- Conset, personal consumables, Rock Candy and summoning stones are used as their effects run out.
- Death penalty removers, starting with Four-Leaf Clovers, are used once your death penalty reaches the level you set.
- Scrolls of Resurrection are used in missions when nobody standing can resurrect.

## Storage

The **Storage** tab restocks consumables from Xunlai storage at Embark Beach.

- Tick the option, set how many of each item to carry, and click **Save**. A count of 0 skips that item.
- Only items ticked on the Consumables tab are taken.
- The bot restocks at the start of a run and again when a supply runs low.
- **Check storage** shows what you have without taking anything.

## Settings

Settings are saved next to the script in `Settings.ini`, `Teams.ini`, `Repeats.ini` and `Consumables.ini`. Story progress is saved in `Progress\`.

## Credits

- [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) by Apo, for routes and dialogs
- The Zaishen runner, for the mission scripts and combat
- GwAu3, for the framework
- The Factions Character Leveler by Apo and Wick, for the way to the Hall of Monuments
