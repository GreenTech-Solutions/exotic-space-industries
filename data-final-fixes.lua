--====================================================================================================
-- DATA FINAL FIXES
--====================================================================================================

ei_mod.stage = "data-final-updates"
local ei_lib = require("lib/lib")

--====================================================================================================
--FINAL FIXES
--====================================================================================================

require("scripts/data-final-updates/final-tech-fixes")
require("scripts/data-final-updates/final-recipe-fixes")
require("scripts/data-final-updates/set_age_packs")
require("scripts/data-final-updates/set_prerequisites")
require("scripts/data-final-updates/tiles")
require("scripts/data-final-updates/items")

--====================================================================================================
--COMPATIBILITY
--====================================================================================================

require("scripts/data-final-updates/k2so_quantum_packs")
require("scripts/data-final-updates/labs")
-- data center: one recipe per science pack of the big lab (needs the final lab inputs of labs.lua)
require("scripts/data-final-updates/data_center_recipes")

--====================================================================================================
--FUELS
--====================================================================================================

data.raw.reactor["ei-burner-heater"].energy_source.fuel_categories = {"chemical"}

--====================================================================================================
--ENTITY TWEAKS
--====================================================================================================

-- the steam assembler can craft everything the assembling machine 1 can
local steam_assembler = data.raw["assembling-machine"]["ei-steam-assembler"]
steam_assembler.crafting_categories = table.deepcopy(data.raw["assembling-machine"]["assembling-machine-1"].crafting_categories)
for _, crafting_category in pairs({"ei-steam-assembler", "crafting", "crafting-with-fluid"}) do
    if not ei_lib.table_contains_value(steam_assembler.crafting_categories, crafting_category) then
        table.insert(steam_assembler.crafting_categories, crafting_category)
    end
end

-- Gaia variant of the crystal accumulator: mined as the regular accumulator, so the boosted variant
-- can not be moved away from Gaia (the runtime script swaps both variants depending on the surface)
local gaia_accumulator = data.raw["electric-energy-interface"]["ei-crystal-accumulator-gaia"]
if gaia_accumulator then
    gaia_accumulator.minable.result = "ei-crystal-accumulator"
    gaia_accumulator.placeable_by = {item = "ei-crystal-accumulator", count = 1}
    if data.raw.item["ei-crystal-accumulator-gaia"] then
        data.raw.item["ei-crystal-accumulator-gaia"].hidden = true
    end
end

-- broken alien artifacts: salvage loot, lightning immunity (3.2.0)
require("scripts/data-final-updates/alien_artifacts")

-- filled barrels of ESI fluids get a generic description naming their fluid (3.2.0)
for name, item in pairs(data.raw.item) do
    if string.sub(name, 1, 3) == "ei-" and string.sub(name, -7) == "-barrel" and not item.localised_description then
        local fluid_name = string.sub(name, 1, -8)
        if data.raw.fluid[fluid_name] then
            item.localised_description = {"item-description.ei-filled-barrel", {"fluid-name." .. fluid_name}}
        end
    end
end

--====================================================================================================
--TECHNOLOGIES
--====================================================================================================

-- remove hidden technologies from prerequisite lists (backwards, removing shifts the indices)
for _, tech in pairs(data.raw.technology) do
    if string.sub(tech.name, 1, 3) == "ei-" then
        local prerequisites = tech.prerequisites
        if prerequisites then
            for i = #prerequisites, 1, -1 do
                local prerequisite = data.raw.technology[prerequisites[i]]
                if prerequisite and prerequisite.hidden then
                    table.remove(prerequisites, i)
                end
            end
        end
    end
end

--====================================================================================================
--LIGHTNING (Gaia storms)
--====================================================================================================

-- Storm EMP (design doc §7): каждый удар молнии вызывает скриптовое событие "ei-storm-emp"
local STORM_EMP_TRIGGER = {
    type = "direct",
    action_delivery = {
        type = "instant",
        target_effects = {{type = "script", effect_id = "ei-storm-emp"}},
    },
}

---Добавляет EMP триггер к эффекту удара молнии (strike_effect).
---@param strike_effect table|nil Исходный эффект удара молнии.
---@return table Обновлённый список или элемент триггера.
local function add_storm_emp(strike_effect)
    -- Если эффектов не было, возвращаем список с новым триггером
    if strike_effect == nil then
        return {STORM_EMP_TRIGGER}
    end

    -- Если передана одиночная структура триггера, превращаем её в массив
    if strike_effect.type then
        return {strike_effect, STORM_EMP_TRIGGER}
    end

    -- Добавляем триггер в существующий массив
    table.insert(strike_effect, STORM_EMP_TRIGGER)
    return strike_effect
end

for _, lightning in pairs(data.raw["lightning"]) do
    lightning.strike_effect = add_storm_emp(lightning.strike_effect)
end

--====================================================================================================
--TREES AND PLANTS
--====================================================================================================

-- Gaia trees yield twice the wood.
for name, tree in pairs(data.raw.tree) do
    if string.sub(name, 1, 13) == "ei-gaia-tree-" then
        local results = tree.minable and tree.minable.results
        for _, result in ipairs(results or {}) do
            if result.amount_min and result.amount_max then
                result.amount_min = result.amount_min * 2
                result.amount_max = result.amount_max * 2
            end
            if result.amount then
                result.amount = result.amount * 2
            end
        end
    end
end

-- Planted Gaia trees yield at least 10 of each result.
for name, plant in pairs(data.raw.plant) do
    local results = plant.minable and plant.minable.results
    if results and string.sub(name, 1, 13) == "ei-gaia-tree-" then
        for _, result in ipairs(results) do
            if result.amount and result.amount < 10 then
                result.amount = 10
            end
        end
    end
end

--====================================================================================================
--GUARDS (must run last)
--====================================================================================================

-- computing power only travels through data cables
require("scripts/data-final-updates/data_network")

-- Gaia terrain can not be broken by mods changing Fulgora / all planets
require("prototypes/alien_structures/gaia-map-gen").enforce_gaia_map_gen()


require("scripts/data-final-updates/tech_debloat")

-- remelting loops (plate -> molten -> plate) must not gain productivity
require("scripts/data-final-updates/productivity_loops")

-- technologies must not require science packs they unlock themselves
require("scripts/data-final-updates/tech_pack_cycles")

require("scripts/data-final-updates/surface_conditions")

-- alien tree technologies: script-only, visible, dependent on the resonance synthesizer (3.2.0)
require("scripts/data-final-updates/alien_tree_techs")
