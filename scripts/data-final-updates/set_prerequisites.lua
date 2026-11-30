-- Preserve EI prerequisite connections after data-stage prototype patches.
ei_lib.set_prerequisites("ei-electronic-parts", {"processing-unit"})
ei_lib.set_prerequisites("ei-lithium-battery", {"lithium-processing"})
ei_lib.set_prerequisites("ei-lithium-processing", {"lithium-processing"})
ei_lib.set_prerequisites("ei-iron-beacon", {"ei-copper-beacon"})
ei_lib.set_prerequisites("ei-superior-electric-mining-drill", {"ei-quantum-computer"})
ei_lib.set_prerequisites("ei-tank-column", {"fluid-handling"})
ei_lib.set_prerequisites("ei-tank-sphere", {"ei-tank-column"})
ei_lib.set_prerequisites("ei-tank-silo", {"ei-tank-sphere"})
ei_lib.set_prerequisites("ei-steam-age", {"ei-dark-age", "ei-burner-assembler", "logistics"})
ei_lib.set_prerequisites("ei-quantum-age", {"ei-advanced-computer-age-tech", "ei-alien-computer-age-tech"})
ei_lib.set_prerequisites("ei-fueler", {"ei-electricity-age"})
ei_lib.add_prerequisite("ei-personal-laser", "laser")
ei_lib.add_prerequisite("ei-rocket-parts", "rocket-fuel")
ei_lib.add_prerequisite("ei-black-hole-exploration", "ei-fusion-drive")

if mods["lignumis"] then
    ei_lib.set_prerequisites("ei-steam-age", {"ei-dark-age", "steam-automation"})
    ei_lib.set_prerequisites("ei-burner-assembler", {"burner-automation"})
end

-- EI recipes that other mods' technologies used to unlock: each one is unlocked by the EI age technology of the same age.
local age_recipe_unlocks = {
    {"ei-steam-age", "ei-1x1-container"},
    {"ei-electricity-age", "ei-1x1-container-blue"},
    {"ei-steam-age", "ei-1x1-container-filter"},
    {"ei-electricity-age", "ei-1x1-container-green"},
    {"ei-electricity-age", "ei-1x1-container-pink"},
    {"ei-electricity-age", "ei-1x1-container-red"},
    {"ei-electricity-age", "ei-1x1-container-yellow"},
    {"ei-steam-age", "ei-2x2-container"},
    {"ei-electricity-age", "ei-2x2-container-blue"},
    {"ei-steam-age", "ei-2x2-container-filter"},
    {"ei-electricity-age", "ei-2x2-container-green"},
    {"ei-electricity-age", "ei-2x2-container-pink"},
    {"ei-electricity-age", "ei-2x2-container-red"},
    {"ei-electricity-age", "ei-2x2-container-yellow"},
    {"ei-steam-age", "ei-6x6-container"},
    {"ei-electricity-age", "ei-6x6-container-blue"},
    {"ei-steam-age", "ei-6x6-container-filter"},
    {"ei-electricity-age", "ei-6x6-container-green"},
    {"ei-electricity-age", "ei-6x6-container-pink"},
    {"ei-electricity-age", "ei-6x6-container-red"},
    {"ei-electricity-age", "ei-6x6-container-yellow"},
    {"ei-electricity-age", "ei-acidic-water-sulfur"},
    {"ei-alien-computer-age-tech", "ei-advanced-motor"},
    {"ei-electricity-age", "ei-advanced-semiconductor"},
    {"ei-electricity-age", "ei-benzol-petroleum"},
    {"ei-steam-age", "ei-cable-to-copper-parts"},
    {"ei-steam-age", "ei-cable-to-plates"},
    {"ei-electricity-age", "ei-ceramic"},
    {"ei-steam-age", "ei-ceramic-steam-assembler"},
    {"ei-steam-age", "ei-coal-gas-reforming"},
    {"ei-computer-age", "ei-compound-ammo"},
    {"ei-electricity-age", "ei-crushed-copper"},
    {"ei-computer-age", "ei-crushed-pure-uranium"},
    {"ei-computer-age", "ei-crushed-uranium"},
    {"ei-electricity-age", "ei-desulfurize-kerosene"},
    {"ei-electricity-age", "ei-diesel-fuel-unit"},
    {"ei-electricity-age", "ei-electric-engine-lube"},
    {"ei-alien-computer-age-tech", "ei-express-loader"},
    {"ei-electricity-age", "ei-fast-loader"},
    {"ei-computer-age", "ei-fission-facility"},
    {"ei-computer-age", "ei-fission-tech"},
    {"ei-steam-age", "ei-heat-steel-furnace"},
    {"ei-computer-age", "ei-holo-asteroid"},
    {"ei-electricity-age", "ei-holo-gas"},
    {"ei-computer-age", "ei-holo-gas-giant"},
    {"ei-electricity-age", "ei-holo-mars"},
    {"ei-computer-age", "ei-holo-moon"},
    {"ei-computer-age", "ei-holo-nauvis-orbit"},
    {"ei-electricity-age", "ei-holo-sulf"},
    {"ei-computer-age", "ei-holo-sun"},
    {"ei-electricity-age", "ei-holo-uran"},
    {"ei-electricity-age", "ei-insulated-wire"},
    {"ei-electricity-age", "ei-kerosene-cracking"},
    {"ei-steam-age", "ei-kerosene-heavy-oil"},
    {"ei-dark-age", "ei-loader"},
    {"ei-electricity-age", "ei-metalworks-1"},
    {"ei-electricity-age", "ei-metalworks-2"},
    {"ei-alien-computer-age-tech", "ei-metalworks-3"},
    {"ei-computer-age", "ei-module-base"},
    {"ei-computer-age", "ei-module-part"},
    {"ei-computer-age", "ei-orbital-combinator"},
    {"ei-electricity-age", "ei-rocket-processing-unit"},
    {"ei-computer-age", "ei-seperate-uranium"},
    {"ei-computer-age", "ei-space-data"},
    {"ei-steam-age", "ei-steel-blend"},
    {"ei-steam-age", "ei-steel-mechanical-parts"},
    {"ei-steam-age", "ei-steel-mechanical-parts-metalworks"},
    {"ei-steam-age", "ei-steel-plate"},
    {"ei-electricity-age", "ei-sulfur-acidic-water"},
    {"ei-electricity-age", "ei-uranium-235-fuel"},
    {"ei-computer-age", "ei-uranium-hexafluorite"},
    {"ei-computer-age", "ei-uranium-ore"},
    {"ei-computer-age", "ei-uranium-solution"},
    {"ei-computer-age", "ei-uranium-test-fuel"},
}

for _, unlock in ipairs(age_recipe_unlocks) do
    local technology = data.raw.technology[unlock[1]]
    local recipe_name = unlock[2]
    local already_unlocked = false

    technology.effects = technology.effects or {}
    for _, effect in ipairs(technology.effects) do
        if effect.type == "unlock-recipe" and effect.recipe == recipe_name then
            already_unlocked = true
            break
        end
    end

    if data.raw.recipe[recipe_name] and not already_unlocked then
        table.insert(technology.effects, {type = "unlock-recipe", recipe = recipe_name})
    end
end
