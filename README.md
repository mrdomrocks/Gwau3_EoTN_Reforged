# Eye of the North quest review

Review of [Py4GW Reforged](https://github.com/apoguita/Py4GW_Reforged) for building a new GwAu3 bot that completes Eye of the North quests.

The older [Py4GW](https://github.com/apoguita/Py4GW) repository is retired. This review uses Reforged `main` at commit `251a93f` (25 Dec 2026).

## Verdict

Reforged has enough recorded routes, dialogs, and storyline scripts to design the bot. It does not contain a finished Eye of the North completer.

The furthest storyline bot, `Widgets/Automation/Bots/Levelers/Eotn storyline BT.py`, runs the Norn, Ebon Vanguard, and Asura arcs, then Heart of the Shiverpeaks and Destruction's Depths. It never runs A Time for Heroes, which is the mission that finishes Against the Destroyers.

## Sources in Reforged

| Source | Role |
| --- | --- |
| `json/modular/quests/eotn`, `missions/eotn`, `routes/eotn`, `dungeons` | Recorded steps: map ids, waypoints, dialog ids |
| `Sources/modular_data/prebuilt/modular_eotn.py` | 36-phase campaign order. `create_eotn_campaign_bot` is unused by widgets |
| `Widgets/Automation/Bots/Levelers/Eotn storyline BT.py` | Longest storyline run. Stops after Destruction's Depths |
| `Widgets/Automation/Bots/Levelers/Eotn storyline bot.py` | Stops after Finding the Bloodstone |
| `Widgets/Automation/Bots/Levelers/Eotn storyline bot Multibox.py` | Same cutoff, no heroes |
| `Widgets/Automation/Bots/Levelers/Factions/Factions Character Leveler.py` | Factions start into Eye of the North, hub quests, then Auspicious Beginnings to level 20 |

Quest ids live in `Py4GWCoreLib/enums_src/Quest_enums.py`. The client quest API can read completion and the quest log. The recorded recipes do not gate on those checks.

## Primary storyline

Compared with the [wiki list of Eye of the North missions and primary quests](https://wiki.guildwars.com/wiki/List_of_Eye_of_the_North_missions_and_primary_quests).

Usable paths exist for the Factions access start, the three story arcs, Heart of the Shiverpeaks, and Destruction's Depths. The storyline BT folds some quests together: Flames of the Bear Spirit sits inside Blood Washes Blood, and Against the Charr plus The Dawn of Rebellion sit inside Search for the Ebon Vanguard.

Partial:

- What Lies Beneath is recorded, and the storyline bots do not run it.
- The Beginning of the End is only implied by the access path.
- Against the Destroyers is started, not finished.
- Northern Allies, The Knowledgeable Asura, and The Missing Vanguard are taken by the Factions leveler and are not completed as named story phases.
- A Little Help JSON stops before G.O.L.E.M. The storyline BT continues into the mission.
- Against the Charr JSON is five steps.
- The Final Vision is a cinematic, and the JSON only walks to the scrying pool.

Missing:

- Hole of Istan, the Nightfall start.
- A Time for Heroes as a real mission run. The JSON is eight steps, and the storyline bots omit it.

## Other Eye of the North content

Outpost unlock walks exist as route JSON and as older scripts under `Sources/aC_Scripts`. The only secondary quest with a modular recipe is The Big Unfriendly Jotun. The Factions leveler completes Punch the Clown for the Kilroy farm. Title farms, Vaettir, and skill unlocks are separate bots, not story completion.

[Issue 73](https://github.com/apoguita/Py4GW_Reforged/issues/73) records dialog failures on the storyline bot, including Finding Gadd and G.O.L.E.M. A GwAu3 bot should confirm quest state after a dialog, not treat a sent dialog id as success.

## GwAu3 bot plan

Port quest ids, map ids, dialog ids, and waypoints. Keep the AutoIt API used by the existing Factions leveler. Do not carry over the Py4GW in-process Python runtime.

1. Access. Detect the Prophecies, Factions, or Nightfall start. Reach Boreal Station and the Eye of the North.
2. Hall of Monuments. Unlock Gwen, Ogden, and Vekk. Take the hub quests and the story book.
3. Outposts. Walk each unlock route once, then travel.
4. Three arcs. Run Norn, Vanguard, and Asura, gated by the quest log.
5. Finale. Final Vision, Heart of the Shiverpeaks, Destruction's Depths, and a rewritten A Time for Heroes.
6. Later. Secondary quests, hero quests, skill unlocks, and title farms.

Build rules:

- Gate every phase on quest id, map id, and reward state.
- Add heroes as the story grants them.
- Prefer map-load and out-of-combat checks over recorded waits.
- Keep the first slice to the primary storyline through A Time for Heroes.
