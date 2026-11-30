-- store data like switch tables and other constants/parameters here
-- excluding global table stuff
-- can be used in data stage AND in control

local ei_data = {}

ei_data.science = {}
ei_data.colors = {}
ei_data.lab_inputs = {}
ei_data.pipe_pictures = {}
ei_data.fusion = {}
ei_data.matter_stabilizer = {}

--====================================================================================================
--COLORS
--====================================================================================================

ei_data.colors.miner = {r = 1, g = 0.67, b = 0.3}
ei_data.colors.assembler = {r = 1, g = 0.67, b = 0.3}
ei_data.colors.neo = {r = 0.66, g = 0.14, b = 0.7, a = 0}
ei_data.colors.exotic = {r = 0.1, g = 0.5, b = 0.77, a = 0}
ei_data.colors.alien = {r = 0.16, g = 0.5, b = 0.2, a = 1}
ei_data.colors.solenoid = {r = 0.2, g = 0.2, b = 0.2, a = 0}
ei_data.colors.converter = {r = 0.2, g = 0.5, b = 0.9, a = 0}
ei_data.colors.coil = {r = 0.8, g = 0.45, b = 0.1, a = 0}

--ei_data.colors.neo = {r = 0.31, g = 0.22, b = 0.38, a = 0}
-- ei_data.colors.neo = {r = 0.55, g = 0.29, b = 0.56, a = 0}

--====================================================================================================
--SCIENCE PACKS
--====================================================================================================

-- science packs that are needed to research techs from their respective ages

ei_data.science["dark-age"] = {
    {"ei-dark-age-tech",1},
}

ei_data.science["steam-age"] = {
    {"ei-dark-age-tech",1},
    {"ei-steam-age-tech",1},
}

ei_data.science["electricity-age"] = {
    {"ei-dark-age-tech",1},
    {"ei-steam-age-tech",1},
    {"ei-electricity-age-tech",1},
}

ei_data.science["computer-age"] = {
    {"ei-dark-age-tech",1},
    {"ei-steam-age-tech",1},
    {"ei-electricity-age-tech",1},
    {"ei-computer-age-tech",1},
}

ei_data.science["computer-age-space"] = {
    {"ei-dark-age-tech",1},
    {"ei-steam-age-tech",1},
    {"ei-electricity-age-tech",1},
    {"ei-computer-age-tech",1},
    {"space-science-pack",1},
}

ei_data.science["advanced-computer-age"] = {
    {"ei-electricity-age-tech",1},
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
}

ei_data.science["alien-computer-age"] = {
    {"ei-electricity-age-tech",1},
    {"ei-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
}

ei_data.science["both-computer-age"] = {
    {"ei-electricity-age-tech",1},
    {"ei-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
}

ei_data.science["quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
}

ei_data.science["fusion-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
}

ei_data.science["space-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
}

ei_data.science["imersite-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-imersite-quantum-age-tech",1},
}

ei_data.science["matter-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
    {"ei-imersite-quantum-age-tech",1},
    {"ei-matter-quantum-age-tech",1},
}

ei_data.science["both-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
}

ei_data.science["four-quantum-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
    {"ei-imersite-quantum-age-tech",1},
    {"ei-matter-quantum-age-tech",1},
}

ei_data.science["exotic-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
    {"ei-exotic-age-tech",1},
}

ei_data.science["black-hole-exotic-age"] = {
    {"ei-computer-age-tech",1},
    {"ei-advanced-computer-age-tech",1},
    {"ei-alien-computer-age-tech",1},
    {"ei-quantum-age-tech",1},
    {"ei-fusion-quantum-age-tech",1},
    {"ei-exotic-age-tech",1},
    {"ei-black-hole-exotic-age-tech",1},
}

ei_data.science["interstellar"] = {
    {"electromagnetic-science-pack",1},
    {"metallurgic-science-pack",1},
    {"agricultural-science-pack",1},
}

-- inputs for labs

ei_data.lab_inputs["dark-age-lab"] = {
  "ei-dark-age-tech",
  "ei-steam-age-tech",
  "ei-electricity-age-tech"
}

ei_data.lab_inputs["lab"] = {
  "ei-dark-age-tech",
  "ei-steam-age-tech",
  "ei-electricity-age-tech",
  "ei-computer-age-tech",
}

--====================================================================================================
--OTHER
--====================================================================================================

ei_data.specific_heat = "100kJ"
ei_data.high_specific_heat = "1000kJ"

ei_data.matter_stabilizer.matter_range = 10
ei_data.matter_stabilizer.alien_range = 12

ei_data.beacon_range = 6

--====================================================================================================
--FUEL COMBINATIONS FOR FUSION REACTOR
--====================================================================================================

--> refer to the fusion reator prototype definition for more info

-- entries in MJ
-- time 10 since at least 5 of each fuel is required
ei_data.fusion.fuel_combinations = {
    ["ei-heated-protium"] = {
        ["ei-heated-protium"] = nil,
        ["ei-heated-deuterium"] = nil,
        ["ei-heated-tritium"] = nil,
        ["ei-heated-helium-3"] = nil,
        ["ei-heated-lithium-6"] = 2*60*10,
    },
    ["ei-heated-deuterium"] = {
        ["ei-heated-protium"] = nil,
        ["ei-heated-deuterium"] = 2*100*10,
        ["ei-heated-tritium"] = 2*200*10,
        ["ei-heated-helium-3"] = 2*220*10,
        ["ei-heated-lithium-6"] = 2*120*10,
    },
    ["ei-heated-tritium"] = {
        ["ei-heated-protium"] = nil,
        ["ei-heated-deuterium"] = 2*200*10,
        ["ei-heated-tritium"] = 2*300*10,
        ["ei-heated-helium-3"] = 2*380*10,
        ["ei-heated-lithium-6"] = nil,
    },
    ["ei-heated-helium-3"] = {
        ["ei-heated-protium"] = nil,
        ["ei-heated-deuterium"] = 2*220*10,
        ["ei-heated-tritium"] = 2*380*10,
        ["ei-heated-helium-3"] = 2*420*10,
        ["ei-heated-lithium-6"] = 2*220*10,
    },
    ["ei-heated-lithium-6"] = {
        ["ei-heated-protium"] = 2*60*10,
        ["ei-heated-deuterium"] = 2*120*10,
        ["ei-heated-tritium"] = nil,
        ["ei-heated-helium-3"] = 2*220*10,
        ["ei-heated-lithium-6"] = nil,
    },
}

ei_data.fusion.max_power = 2*420*2*1.2*10 -- 2*420MW * 2 * 1.2 * 10 = 2*10.080MW
-- for reference efficient, non breeder, DT = 200MW * 0.75 * 1.2 * 10 = 1.800MW

-- value is multiplied with power output
ei_data.fusion.temp_modes = {
    ["low"] = 0.2,
    ["medium"] = 1,
    ["high"] = 1.2,
}

-- first value is multiplied with power output
-- second value is fuel usage per second
ei_data.fusion.fuel_injection_modes = {
    ["low"] = {0.75, 5},
    ["medium"] = {1, 10},
    ["high"] = {2, 25},
}

-- multiplactors for the neutron flux calculation
ei_data.fusion.fuel_neutron_flux = {
    ["ei-heated-protium"] = 0.75,
    ["ei-heated-deuterium"] = 0.9,
    ["ei-heated-tritium"] = 1,
    ["ei-heated-helium-3"] = 1,
    ["ei-heated-lithium-6"] = 0.75,
}

ei_data.fusion.temp_neutron_flux = {
    ["low"] = 1,
    ["medium"] = 0.3,
    ["high"] = 0,
}

ei_data.fusion.injection_neutron_flux = {
    ["low"] = 1,
    ["medium"] = 1.5,
    ["high"] = 2,
}

-- fuel value of 1 hot coolant in MJ
ei_data.fusion.coolant_fuel_value = 40
-- power output in MW
ei_data.fusion.turbine_power = 400

-- amount of plasma per 1 fluid unit
ei_data.fusion.plasma_per_unit = 10

--====================================================================================================
--GAIA STUFF
--====================================================================================================

ei_data.repair_tools = {
    ["ei-crystal-accumulator-repair"] = {
        targets = {
            ["ei-crystal-accumulator_off-1"] = true,
            ["ei-crystal-accumulator_off-2"] = true,
            ["ei-crystal-accumulator_off-3"] = true,
            ["ei-crystal-accumulator_off-4"] = true
        },
        result = "ei-crystal-accumulator"
    },
    ["ei-farstation-repair"] = {
        targets = {
            ["ei-farstation_off-1"] = true,
            ["ei-farstation_off-2"] = true,
            ["ei-farstation_off-3"] = true,
        },
        result = "ei-farstation"
    },
    ["ei-alien-beacon-repair"] = {
        targets = {
            ["ei-alien-beacon_off-1"] = true,
            ["ei-alien-beacon_off-2"] = true,
            ["ei-alien-beacon_off-3"] = true,
        },
        result = "ei-alien-beacon"
    },
    -- 3.2.0: broken alien terminal (POI "gaia-terminal_ruin"). The repaired terminal belongs to the
    -- repairing force (own_force) and grants a one-time knowledge bonus (balance.alien_console).
    ["ei-alien-console-repair"] = {
        targets = {
            ["ei-alien-console_off"] = true,
        },
        result = "ei-alien-console",
        own_force = true,
    }
}

-- only used during data phase
function ei_data.repair_tool_entity_filter(name)
  local entity_filter = {}
  for ent, _ in pairs(ei_data.repair_tools[name].targets) do
    table.insert(entity_filter, ent)
  end
  return entity_filter
end

return ei_data
