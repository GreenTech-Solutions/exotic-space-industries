-- Surface limits for ESI machines.
-- Merge bounds by property to retain other mods' limits, such as Maraxsis's roboport pressure cap.
-- Rule 1 follows the 5-atmosphere floor in Razi's 248k roboport compatibility; rule 2 uses Gaia's
-- pressure and solar output from prototypes/alien_structures/gaia-planet.lua; rule 3 follows the
-- pressure cap on kr-fusion-reactor.
local gaia_conditions = {
    {property = "pressure", min = 2000, max = 2000},
    {property = "solar-power", max = 0},
}

local entries = {
    {type = "roboport", name = "ei-advanced-port", conditions = {{property = "pressure", min = 5}}},
    {type = "container", name = "ei-drone-port", conditions = {{property = "pressure", min = 5}}},

    {type = "beacon", name = "ei-alien-beacon", conditions = gaia_conditions},
    {type = "container", name = "ei-alien-beacon_off-1", conditions = gaia_conditions},
    {type = "container", name = "ei-alien-beacon_off-2", conditions = gaia_conditions},
    {type = "container", name = "ei-alien-beacon_off-3", conditions = gaia_conditions},
    {type = "container", name = "ei-alien-console_off", conditions = gaia_conditions},
    {type = "assembling-machine", name = "ei-alien-stabilizer", conditions = gaia_conditions},
    {type = "assembling-machine", name = "ei-rift-stabilizer", conditions = gaia_conditions},
    {type = "container", name = "ei-crystal-accumulator_off-1", conditions = gaia_conditions},
    {type = "container", name = "ei-crystal-accumulator_off-2", conditions = gaia_conditions},
    {type = "container", name = "ei-crystal-accumulator_off-3", conditions = gaia_conditions},
    {type = "container", name = "ei-crystal-accumulator_off-4", conditions = gaia_conditions},
    {type = "container", name = "ei-farstation_off-1", conditions = gaia_conditions},
    {type = "container", name = "ei-farstation_off-2", conditions = gaia_conditions},
    {type = "container", name = "ei-farstation_off-3", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-1", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-2", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-3", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-4", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-5", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-6", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-7", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-8", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-9", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-10", conditions = gaia_conditions},
    {type = "simple-entity", name = "ei-alien-flowers-11", conditions = gaia_conditions},

    {type = "electric-energy-interface", name = "ei-crystal-accumulator-gaia", conditions = gaia_conditions},
    {type = "assembling-machine", name = "ei-resonance-synthesizer", conditions = gaia_conditions},
    {type = "container", name = "ei-alien-console", conditions = gaia_conditions},
    {type = "beacon", name = "ei-warp-beacon", conditions = gaia_conditions},

    {type = "assembling-machine", name = "ei-fusion-reactor", conditions = {{property = "pressure", max = 50000}}},
}

for _, entry in ipairs(entries) do
    local prototype = data.raw[entry.type] and data.raw[entry.type][entry.name]
    if prototype then
        local replaced_properties = {}
        local entry_conditions = {}
        for _, condition in ipairs(entry.conditions) do
            replaced_properties[condition.property] = true
            local merged_condition = table.deepcopy(condition)
            for _, existing in ipairs(prototype.surface_conditions or {}) do
                if existing.property == condition.property then
                    if merged_condition.min == nil then
                        merged_condition.min = existing.min
                    end
                    if merged_condition.max == nil then
                        merged_condition.max = existing.max
                    end
                end
            end
            table.insert(entry_conditions, merged_condition)
        end

        local merged_conditions = {}
        for _, condition in ipairs(prototype.surface_conditions or {}) do
            if not replaced_properties[condition.property] then
                table.insert(merged_conditions, condition)
            end
        end
        for _, condition in ipairs(entry_conditions) do
            table.insert(merged_conditions, condition)
        end
        prototype.surface_conditions = merged_conditions
    end
end
