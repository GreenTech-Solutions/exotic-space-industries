**A fork of [Exotic Space Industries](https://mods.factorio.com/mod/exotic-space-industries) by Eliont, maintained for [Razi Protocol](https://mods.factorio.com/mod/razi-protocol).** Exotic Space Industries continues [Exotic Industries](https://mods.factorio.com/mod/exotic-industries) by PreLeyZero. All credit for the content goes to them.

**Requires:** Factorio 2.1, Space Age, Quality, Informatron and the three Exotic Space Industries graphics mods  
**Source:** [GreenTech-Solutions/exotic-space-industries](https://github.com/GreenTech-Solutions/exotic-space-industries)

# Exotic Space Industries

The ages stay inside the mod: ESI age packs go only into ESI research, and no technology of another mod needs them. Content:

* **Ages.** Research goes through six ages, from the dark age to the exotic age, with twelve science packs of their own.
* **Gaia.** A planet with a pressure of 2000 and no solar power, lightning storms and freezing. Materials come from scrap deposits and ruins. Gaia's lakes are morphium: it is pumped, burned as fuel and used in many recipes, neodym extraction among them.
* **Late machines.** The thermonuclear fusion reactor heats liquid lead coolant. The induction matrix stores energy, and the black hole generator is the last power source. The mod also adds EM trains, a big lab, a drone port and other machines.

The Informatron pages in game describe the machines and their modes.

## Coming from Exotic Space Industries?

Remove the original mod before installing the fork; both mods do not load together. The fork retains the ESI prototype and setting names that remain in the mod. Settings removed with their code are not carried over.

## With Razi Protocol

Razi assigns a chapter card according to the highest ESI age pack used by each technology:

| ESI research group | Razi chapter card | ESI gate and Razi chapter prerequisite |
| --- | --- | --- |
| Dark | None | `ei-dark-age`: `electronics`, and `planet-discovery-nauvis` when it exists. |
| Steam | None | `ei-steam-age`: ESI age progression. |
| Electricity | None | `ei-electricity-age`: ESI age progression. |
| Computer | Solaris | `ei-computer-age`: `planet-discovery-castra`. |
| Advanced Computer | Vibrant | `ei-advanced-computer-age-tech`: `planet-discovery-ribbonia`. |
| Alien Computer | Vibrant | `ei-alien-computer-age-tech`: `planet-discovery-ribbonia`. |
| Gaia | Vibrant | `ei-gaia`: `planet-discovery-ribbonia` and `planet-discovery-fulgora`. |
| Quantum, Fusion Quantum, Imersite Quantum, Matter Quantum | Beetlejuice | `ei-quantum-age`: `planet-discovery-cubium`. |
| Exotic, Black Hole Exotic | Deep Space | `ei-exotic-age`: `razi-singularity-theory`. |

Gaia orbits Fulgora; its only space route starts at Fulgora and is 20,000 km long. The ESI modules keep their values.

Razi labs accept ESI age packs by tier:

| Labs | ESI age packs accepted |
| --- | --- |
| 1 — `lab` | Dark, Steam and Electricity |
| 2 — `biolab`, `kr-advanced-lab` | Through Computer |
| 3 — `thermodynamics-lab` (without it: `kr-advanced-lab`) | Through Advanced Computer and Alien Computer |
| 4 — `pressure-lab`, `kr-singularity-lab` | Through Quantum, Fusion Quantum, Imersite Quantum and Matter Quantum |
| 5 — `omega-lab` | Through Exotic and Black Hole Exotic |

`ei-big-lab` accepts the normal inputs from the biolab or standard lab, plus ESI age packs through Computer.

Razi caps the `ei-big-turbine` output at 200 MW and the `ei-energy-extractor-pylon` output flow at 3 GW.

The ESI molten gold and molten lead plate recipes accept one `gold-plate` or `lead-plate` input, respectively.

## Differences from Exotic Space Industries

* ESI age packs remain on ESI research; the fork does not spread them across technologies from other mods.
* Global changes to recipes and items from other mods have been removed.
* Patches for other mods have been removed.
* Nauvis has only the ESI gold and lead deposits; the neodymium core deposit is on Gaia.
* Settings for removed global changes are no longer included.
* On migrated saves, ESI research-price scaling is cleared and the research price multiplier is reset.

## If Gaia generates as plain grass

With some mod combinations the Gaia map generation breaks and the surface is a wide field of grass. Turn off Gaia freezing in the startup settings, load the save and run `/esi-gaia-reborn` as an admin: it rebuilds the surface, which takes some time. Then turn freezing back on.

## Credits

* PreLeyZero: [Exotic Industries](https://mods.factorio.com/mod/exotic-industries)
* Eliont: [Exotic Space Industries](https://mods.factorio.com/mod/exotic-space-industries)
* arighteousgod, ashot15: contributions to Exotic Space Industries
* Krastor, Linver and raiguard: Krastorio 2 graphics in the graphics mods
* asher_sky: glow sprites from Glow Trees

## License

GPL-3.0-or-later.
