## What it is

Exotic Space Industries: Razi Protocol adds its own six-age research progression alongside Space Age, from burner machines to a black hole generator that turns items into power. Midway you build a supply hub on Gaia, where solar panels make no power and lightning strikes day and night. Repairing alien ruins there opens a separate tech tree, and its gates ship items between planets through Gaia.

This is a fork of [Exotic Space Industries](https://mods.factorio.com/mod/exotic-space-industries) by Eliont, which continues [Exotic Industries](https://mods.factorio.com/mod/exotic-industries) by PreLeyZero. I maintain it for Factorio 2.1, and it works with or without [Razi Protocol](https://mods.factorio.com/mod/razi-protocol). ESI science packs are only needed for ESI research, so other mods keep their science and technology tree.

## How it plays

On Nauvis you start with burner assemblers and move up to steam. Deep drills reach gold and lead deposits, and in the computer age data cables carry computing power from a computer core to the machines that need it.

![Burner assemblers feed steam assemblers that make engines and science packs](https://raw.githubusercontent.com/GreenTech-Solutions/exotic-space-industries/main/tools/portal/inline/steam.jpg)

On Gaia you put up lightning attractors and bring in heat. With the default settings buildings there need heating, as on Aquilo, and a stray strike stalls nearby machines for a few seconds. You pump morphium from the lakes as fuel and for recipes, and deep deposits supply neodymium.

![A heated base on a Gaia lake fills barrels with morphium](https://raw.githubusercontent.com/GreenTech-Solutions/exotic-space-industries/main/tools/portal/inline/gaia.jpg)

Repairing a ruin gives alien knowledge and resonance data, and salvaging ruins gives knowledge too. A resonance synthesizer turns one piece of data into two with morphium and computing power. You spend alien knowledge near an alien terminal on Gaia, not in a lab. The alien tree unlocks the gates and a drone port whose drones salvage ruins, mine ore, haul one item type or repair buildings in a marked area.

![A drone port sends drones to salvage a ruin on Gaia](https://i.imgur.com/6l1IOSt.mp4)

Gates reach Nauvis, Gaia, the other Space Age planets and platforms orbiting Gaia. Setting up a gate exit on a planet other than Nauvis requires a one-time calibration with a rock sample from that planet. Planets from other mods get a gate exit only if a mod adds a rock sample for them.

![A gate on Gaia and its window with the destination planet](https://raw.githubusercontent.com/GreenTech-Solutions/exotic-space-industries/main/tools/portal/inline/gate.jpg)

In the later ages liquid lead coolant runs through a thermonuclear fusion reactor, an induction matrix grows with more coils, and EM locomotives draw power from chargers along the track. The Informatron pages in game explain the main systems.

## With Razi Protocol

Razi Protocol places ESI research into its chapters:

| ESI research | Razi chapter |
| --- | --- |
| Dark, Steam, Electricity | No chapter card |
| Computer | Solaris |
| Advanced Computer, Alien Computer, Gaia discovery | Vibrant |
| Quantum | Beetlejuice |
| Exotic | Deep Space |

Gaia orbits Fulgora unless another mod has already moved it, and you fly there from Fulgora. Higher-tier labs accept later ESI science packs, and the ESI advanced lab, renamed high-throughput laboratory by Razi Protocol, takes them only up to the computer age. Razi Protocol locks Gaia freezing on and beacon overload off, and lowers the high capacity turbine and energy extractor pylon output if they still have their original values. The lab table is in the [README](https://github.com/GreenTech-Solutions/exotic-space-industries#razi-protocol).

## Before you install

Back up your save before adding the mod to an existing Space Age game. The deep gold and lead deposits may not appear on an existing Nauvis, so start a new game if you want them. With Razi Protocol and BZ Lead, ESI lead deposits stop generating on Nauvis once the molten lead recipe takes lead plates, even in a new game.

The mod conflicts with the original Exotic Space Industries, Exotic Space Industries: Remembrance, Space Exploration, Factorio+ and Belt Quality.

## Settings

"Gaia storm EMP" can be changed during the game. The other two are startup settings.

- "Gaia freezing" makes buildings on Gaia need heating. It is on by default.
- "Gaia storm EMP" lets stray lightning stop nearby machines for a few seconds. It is on by default.
- "Enable beacon overload" stops a machine with more than four beacons near it. Compact beacons count twice. Alien and singularity beacons do not count. It is on by default.

## If Gaia generates as plain grass

With some mod combinations Gaia's map generation breaks, and the planet becomes plain grass without gas patches. Back up your save before running `/esi-gaia-reborn`. If the generated part of Gaia has no phytogas, cryoflux, ammonia or coal gas patches left, the command deletes Gaia with everything built there and generates it again, even if the terrain looks normal. Only an admin can run it. Players standing on Gaia are moved to Nauvis, and the command gives up after five tries.

## Coming from Exotic Space Industries?

Use Factorio 2.1.18 or later. Back up your save, turn off Exotic Space Industries and turn on this mod, and keep that mod selection when loading. The mod takes over the original's script state, and prototype and setting names that are still in the mod carry over. Removed settings do not. If the save used the original's research-price scaling, it is cleared and the research price multiplier goes back to 1. Razi Protocol can then set it again for its difficulty level.

## Compatibility

**Requires:** Space Age with Quality enabled, [Informatron](https://mods.factorio.com/mod/informatron), [Exotic Space Industries Graphics 1](https://mods.factorio.com/mod/exotic-space-industries-graphics-1), [2](https://mods.factorio.com/mod/exotic-space-industries-graphics-2) and [3](https://mods.factorio.com/mod/exotic-space-industries-graphics-3)

Razi Protocol is optional. The three graphics mods hold most of the textures.

## Bugs and feedback

**GitHub:** [Source](https://github.com/GreenTech-Solutions/exotic-space-industries) · [Issues](https://github.com/GreenTech-Solutions/exotic-space-industries/issues)

Bug reports and feedback are also welcome in the Discussion tab.

## Credits

- Eliont, the author of [Exotic Space Industries](https://mods.factorio.com/mod/exotic-space-industries)
- PreLeyZero, the author of [Exotic Industries](https://mods.factorio.com/mod/exotic-industries)
- arighteousgod and ashot15 for contributions to Exotic Space Industries
- Krastor for the Krastorio 2 graphics, Linver for its code and sound, raiguard for its code and maintenance
- asher_sky for glow sprites from Glow Trees
