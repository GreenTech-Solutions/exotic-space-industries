# Exotic Space Industries: Razi Protocol

> Players: the description, downloads and discussion are on the [mod portal page](https://mods.factorio.com/mod/exotic-space-industries-razi).

A fork of [Exotic Space Industries](https://mods.factorio.com/mod/exotic-space-industries) by Eliont ([source](https://github.com/Eliont/exotic-space-industries)), kept on Factorio 2.1 for [Razi Protocol](https://github.com/Raziphel/razi-protocol), under the mod name `exotic-space-industries-razi`.

## Upstream

The base is Exotic Space Industries 3.2.1 from the mod portal. `037d7d1` normalizes line endings, and `22b2cc8`, `948507c` and `ff89b75` import the files. Before that come a 3.0.0 import at `7364c5e` and Eliont's history up to `2d811c6`. `changelog-esi.txt` keeps the original changelog, `changelog.txt` is this mod's.

Prototype and setting names stay as in the original (`ei-…`). Do not rename them: saves migrate by name. A prototype that has to change gets a migration. `info.json` lists `exotic-space-industries` in `migrates_from` and conflicts with it, and `migrated_storage.lua` takes over the original's `storage` on the first load.

## Layout

| Path | Contents |
| --- | --- |
| `data.lua`, `data-updates.lua`, `data-final-fixes.lua` | Prototype stages |
| `prototypes/<age>/` | Machines, items and recipes of each age, `alien_structures/` for Gaia |
| `scripts/data-updates/`, `scripts/data-final-updates/` | Late passes over prototypes, recipes, technologies and labs |
| `control.lua`, `scripts/control/` | Runtime: EM trains, fueler, beacon overload, storm EMP, Informatron pages |
| `lib/` | Shared helpers, data tables and balance values, `echo_codex.lua` runs `/esi-gaia-reborn` |
| `migrations/` | Save migrations |
| `locale/` | Translations |

Most graphics live in `exotic-space-industries-graphics-1`, `-2` and `-3`. This repository keeps a few in `graphics/` and the EM train sounds in `sounds/`.

The Razi Protocol integration lives in razi-protocol, not here: chapter cards, lab inputs, the Gaia orbit and the power caps in `prototypes/compatibility/exotic-space-industries-razi/`, pinned settings in `prototypes/compatibility/common/pinned_foreign_settings.lua`, the Fulgora route in `prototypes/world/routes/route_authority.lua`. What it does is below.

## Razi Protocol

For eligible ESI research, Razi Protocol adds the chapter card that matches the highest ESI age pack in the cost, when that card exists. `ei-gaia` gets Vibrant whatever its packs:

| ESI research group | Razi chapter card | ESI gate and Razi chapter prerequisite |
| --- | --- | --- |
| Dark | None | `ei-dark-age`: `electronics`, and `planet-discovery-nauvis` when it exists |
| Steam | None | `ei-steam-age`: ESI age progression |
| Electricity | None | `ei-electricity-age`: ESI age progression |
| Computer | Solaris | `ei-computer-age`: `planet-discovery-castra` |
| Advanced Computer | Vibrant | `ei-advanced-computer-age-tech`: `planet-discovery-ribbonia` |
| Alien Computer | Vibrant | `ei-alien-computer-age-tech`: `planet-discovery-ribbonia` |
| Gaia | Vibrant | `ei-gaia`: `planet-discovery-ribbonia` and `planet-discovery-fulgora` |
| Quantum, Fusion Quantum, Imersite Quantum, Matter Quantum | Beetlejuice | `ei-quantum-age`: `planet-discovery-cubium` |
| Exotic, Black Hole Exotic | Deep Space | `ei-exotic-age`: `razi-singularity-theory` |

Gaia orbits Fulgora unless another mod has already moved it, and Razi Protocol connects it to Fulgora. Razi Protocol locks Gaia freezing on and beacon overload off.

Razi Protocol assigns the available ESI age packs to supported labs by tier at load:

| Labs | Age packs accepted |
| --- | --- |
| 1: `lab` | Dark, Steam and Electricity |
| 2: `biolab`, `kr-advanced-lab`, `foliax-burner-biolab`, `foliax-burner-biolab-mk2` | Through Computer |
| 3: `thermodynamics-lab` (without it, `kr-advanced-lab`) | Through Advanced Computer and Alien Computer |
| 4: `pressure-lab`, `kr-singularity-lab`, `circular-collider-lab` | Through all four Quantum packs |
| 5: `omega-lab` | Through Exotic and Black Hole Exotic |

The big lab accepts the inputs of the biolab or the standard lab, plus age packs through Computer.

Razi Protocol lowers the big turbine from 400 MW to 200 MW and the energy extractor pylon from 100 GW to 3 GW, each only when the original value is unchanged. For each metal, if another mod adds the plate and the molten plate recipe still takes one ingot, the recipe takes one plate instead. With BZ Lead, once the lead plate recipe is switched, ESI's deep lead deposits no longer generate on Nauvis.

## Remote interface

```lua
-- Use Gaia entity variants on another surface
remote.call("exotic-industries", "add_gaia_surface", "my-surface")
-- Drop every registered surface except Gaia itself
remote.call("exotic-industries", "clear_gaia_surfaces")
```

## Checks and releases

Workflows come from [factorio-mod-tools](https://github.com/GreenTech-Solutions/factorio-mod-tools). Every push to `main` and every pull request runs the check and a headless load with the required dependencies. A push to `main` releases when semantic-release finds a releasable commit: version, `changelog.txt`, `info.json`, the portal and a GitHub release. A pull request needs a `changes/<name>.<type>` fragment or the `no-notes` label. The mod portal page is set from `info.json` and `tools/portal/` on a push to `main` that changes them and after a release (`portal.yml`). The gallery is set on a push that changes it (`gallery.yml`).

## License

GPL-3.0-or-later (`LICENSE.md`). Authors and asset sources are in `CREDITS.md` and `CONTRIBUTORS.md`.
