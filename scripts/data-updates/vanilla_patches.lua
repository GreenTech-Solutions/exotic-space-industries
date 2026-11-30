-- vanilla patches like changed entities/prototypes are made here

local ei_lib = require("lib/lib")
local ei_data = require("lib/data")

--====================================================================================================
--GENERIC CHANGES
--====================================================================================================

-- since there is no iron gear used in EI use iron-mechanical parts instead
for i,v in pairs(data.raw["recipe"]) do
    ei_lib.recipe_swap(i, "iron-gear-wheel", "ei-iron-mechanical-parts")
    ei_lib.recipe_swap(i, "iron-stick", "ei-copper-mechanical-parts")
end

--====================================================================================================
--CHANGES
--====================================================================================================

--MINING
------------------------------------------------------------------------------------------------------

-- set furnace result inv to 2, when they have the smelting crafting category
for i,v in pairs(data.raw["furnace"]) do
    if v.crafting_categories[1] == "smelting" then
        data.raw["furnace"][i].result_inventory_size = 2
    end
end

--RECIPES
------------------------------------------------------------------------------------------------------

data.raw["recipe"]["burner-mining-drill"].ingredients = {
    {type="item", name="iron-plate", amount=3},
    {type="item", name="ei-iron-mechanical-parts", amount=3},
    {type="item", name="stone-furnace", amount=1}
}

data.raw["recipe"]["pipe"].ingredients = {
    {type="item", name="iron-plate", amount=1},
}

data.raw["recipe"]["basic-oil-processing"].ingredients =
{
    {type="fluid", name="crude-oil", amount=50},
    {type="fluid", name="water", amount=20},
}

data.raw["recipe"]["basic-oil-processing"].results = 
{
    {type="fluid", name="ei-residual-oil", amount=50},
    {type="fluid", name="petroleum-gas", amount=50},
}

data.raw["recipe"]["sulfuric-acid"].ingredients = {
    {type="fluid", name="water", amount=30},
    {type="item", name="sulfur", amount=3}
}

-- treat cracking
data.raw["recipe"]["heavy-oil-cracking"].icon = ei_graphics_other_path.."heavy-cracking.png"
data.raw["recipe"]["heavy-oil-cracking"].icon_size = 64
data.raw["recipe"]["heavy-oil-cracking"].results = {
    {type="fluid", name="ei-kerosene", amount=40},
}
ei_lib.recipe_new("heavy-oil-cracking",
{
    {type="fluid", name="heavy-oil", amount=50},
    {type="fluid", name="water", amount=50}
})

-- make engine recipe in recipe-category crafting
data.raw["recipe"]["engine-unit"].categories = {"crafting"}

-- reduce craft time of engines and electric engines
data.raw["recipe"]["engine-unit"].energy_required = 4
data.raw["recipe"]["electric-engine-unit"].energy_required = 6

--TECHS
------------------------------------------------------------------------------------------------------

--FUEL CATEGORIES
------------------------------------------------------------------------------------------------------

if data.raw["item"]["rocket-fuel"] then 
  if not data.raw["item"]["rocket-fuel"].fuel_categories then data.raw["item"]["rocket-fuel"].fuel_categories = {} end
  table.insert(data.raw["item"]["rocket-fuel"].fuel_categories,"ei-rocket-fuel")
end 

if data.raw["item"]["nuclear-fuel"] then 
  if not data.raw["item"]["nuclear-fuel"].fuel_categories then data.raw["item"]["nuclear-fuel"].fuel_categories = {} end
  table.insert(data.raw["item"]["nuclear-fuel"].fuel_categories,"ei-rocket-fuel")
end 

--ITEM SUBGROUPS
------------------------------------------------------------------------------------------------------

-- move iron and copper plates to plates subgroup
data.raw["item"]["iron-plate"].subgroup = "ei-refining-plate"
data.raw["item"]["iron-plate"].order = "a1"
data.raw["item"]["copper-plate"].subgroup = "ei-refining-plate"
data.raw["item"]["copper-plate"].order = "a2"

-- set train, cargo wagon, fluid wagon and artillery wagon to new ei_trains subgroup
data.raw["item-with-entity-data"]["locomotive"].subgroup = "ei-trains"
data.raw["item-with-entity-data"]["locomotive"].order = "c1"
data.raw["item-with-entity-data"]["cargo-wagon"].subgroup = "ei-trains"
data.raw["item-with-entity-data"]["cargo-wagon"].order = "c2"
data.raw["item-with-entity-data"]["fluid-wagon"].subgroup = "ei-trains"
data.raw["item-with-entity-data"]["fluid-wagon"].order = "c3"
data.raw["item-with-entity-data"]["artillery-wagon"].subgroup = "ei-trains"
data.raw["item-with-entity-data"]["artillery-wagon"].order = "c4"

data.raw["item"]["steel-plate"].subgroup = "ei-refining-plate"
data.raw["item"]["steel-plate"].order = "a3"

data.raw["item"]["lab"].subgroup = "ei-labs"
data.raw["item"]["lab"].order = "a2"

data.raw["fluid"]["lubricant"].order = "a[fluid]-d[lubricant]"

--OTHER
------------------------------------------------------------------------------------------------------

-- set fluid burn values for crude, light, heavy - oil and petrol
data.raw["fluid"]["crude-oil"].fuel_value = "150kJ"
data.raw["fluid"]["heavy-oil"].fuel_value = "100kJ"
data.raw["fluid"]["light-oil"].fuel_value = "100kJ"
data.raw["fluid"]["petroleum-gas"].fuel_value = "400kJ"

-- make locomotive use diesel and rocket fuel
-- add burnt fuel slot
data.raw["locomotive"]["locomotive"].energy_source.fuel_categories = {
    "ei-diesel-fuel",
    "ei-rocket-fuel"
}

data.raw["locomotive"]["locomotive"].localised_name = {"entity-name.ei-locomotive"}
-- data.raw["locomotive"]["locomotive"].burner.burnt_inventory_size = 1

-- make oil-refinery heat based
data.raw["assembling-machine"]["oil-refinery"].energy_source = {
    type = 'heat',
    max_temperature = 275,
    min_working_temperature = 185,
    specific_heat = ei_data.specific_heat,
    max_transfer = '10MW',
    connections = {
        {position = {-2.3, 0}, direction = defines.direction.west},
        {position = {-2.3, 1}, direction = defines.direction.west},
        {position = {-2.3, -1}, direction = defines.direction.west},
        -- {position = {0,1.4}, direction = defines.direction.south},
        {position = {2.3, 0}, direction = defines.direction.east},
        {position = {2.3, 1}, direction = defines.direction.east},
        {position = {2.3, -1}, direction = defines.direction.east},
        -- {position = {-1.5,0}, direction = defines.direction.west}
    }
}

-- make pump not use energy
data.raw["pump"]["pump"].energy_source = {
    type = 'void'
}

-- make burner inserter be able to fuel leech
data.raw["inserter"]["burner-inserter"].allow_burner_leech = true

-- make electric engine unit craft category be crafting
-- data.raw["recipe"]["electric-engine-unit"].categories = {"crafting"}

-- make underground pipes longer, read from setting
data.raw["pipe-to-ground"]["pipe-to-ground"].fluid_box.pipe_connections = {
    {
        direction=defines.direction.north,
        position = {
            0,
            0
        }
    },
    {
        connection_type = "underground",
        max_underground_distance = ei_lib.config("pipe-to-ground-length"),
        direction=defines.direction.south,
        position = {
            0,
            0
        }
    }
}

-- add handcrafting crafting category to player
table.insert(data.raw["character"]["character"].crafting_categories, "ei-handcrafting")

-- swap vanilla hr and normal reactor sprites with ei ones
-- also swap reactor lights
data.raw["reactor"]["nuclear-reactor"].picture.layers[1].filename = ei_graphics_entity_path.."hr-reactor.png"
data.raw["reactor"]["nuclear-reactor"].working_light_picture.filename = ei_graphics_entity_path.."hr-reactor-lights-color.png"

-- add fluidbox to centrifuge
data.raw["assembling-machine"]["centrifuge"].fluid_boxes_off_when_no_fluid_recipe = true
data.raw["assembling-machine"]["centrifuge"].fluid_boxes = {
    {
        production_type = "input",
        pipe_picture = ei_pipe_centrifuge,
        pipe_covers = pipecoverspictures(),
        volume = 200,
        pipe_connections = {
            {flow_direction = "input", direction = defines.direction.east, position = {1, 0}}
        },
        secondary_draw_orders = {north = -1}
    },
    {
        production_type = "output",
        pipe_picture = ei_pipe_centrifuge,
        pipe_covers = pipecoverspictures(),
        volume = 200,
        pipe_connections = {
            {flow_direction = "output", direction = defines.direction.west, position = {-1, 0}}
        },
        secondary_draw_orders = {north = -1}
    }
}
data.raw["assembling-machine"]["centrifuge"].fluid_boxes_off_when_no_fluid_recipe = true

-- remove neighbour bonus from nuclear reactor and set fuel category to ei_nuclear_fuel
-- also set energy output to 100MW (setting)

data.raw["reactor"]["nuclear-reactor"].energy_source.fuel_categories = {"ei-nuclear-fuel"}
data.raw["reactor"]["nuclear-reactor"].energy_source.effectivity = 2
if ei_lib.config("nuclear-reactor-remove-bonus") then
    data.raw["reactor"]["nuclear-reactor"].neighbour_bonus = 0
end
data.raw["reactor"]["nuclear-reactor"].consumption = ei_lib.config("nuclear-reactor-energy-output")

-- buff solar panel power output and set fast_replaceable_group/next_upgrade
data.raw["solar-panel"]["solar-panel"].production = "100kW"
data.raw["solar-panel"]["solar-panel"].fast_replaceable_group = "solar-panel"
data.raw["solar-panel"]["solar-panel"].next_upgrade = "ei-solar-panel-2"

-- buff accumulator capacity, max in and output
data.raw["accumulator"]["accumulator"].energy_source.buffer_capacity = "10MJ"

-- sort fission reactor into nuclear tab
data.raw["item"]["nuclear-reactor"].subgroup = "ei-nuclear-buildings"
data.raw["item"]["nuclear-reactor"].order = "b-a"

-- set fast replaceable group for chem plant
data.raw["assembling-machine"]["chemical-plant"].fast_replaceable_group = "chemical-plant"

-- make mining radius of burner mining drill 
data.raw["mining-drill"]["burner-mining-drill"].radius_visualisation_picture = data.raw["mining-drill"]["electric-mining-drill"].radius_visualisation_picture
data.raw["mining-drill"]["burner-mining-drill"].resource_searching_radius = 2

data.raw["mining-drill"]["electric-mining-drill"].resource_searching_radius = 4
data.raw["mining-drill"]["electric-mining-drill"].fast_replaceable_group = "electric-mining-drill"
data.raw["mining-drill"]["electric-mining-drill"].next_upgrade = nil

-- increase power output of fusion reactor equipment

data.raw["generator-equipment"]["fission-reactor-equipment"].power = "1MW"
data.raw["generator-equipment"]["fission-reactor-equipment"].burner = {
    type = "burner",
    fuel_categories = {"ei-nuclear-fuel"},
    effectivity = 1.0,
    fuel_inventory_size = 9,
    burnt_inventory_size = 9,
}
data.raw["generator-equipment"]["fission-reactor-equipment"].energy_source.usage_priority = "secondary-output"
data.raw["item"]["fission-reactor-equipment"].order = "a[energy-source]-g[fission-reactor-equipment]"

-- sort uranium 235/238 in the nuclear tab
data.raw["item"]["uranium-235"].subgroup = "ei-nuclear-processing"
data.raw["item"]["uranium-235"].order = "a-a-a"

data.raw["item"]["uranium-238"].subgroup = "ei-nuclear-processing"
data.raw["item"]["uranium-238"].order = "a-a-b"

-- let vanilla modules use new textures (prod, speed and effectivity modules)
data.raw.module["productivity-module"].icon = ei_graphics_item_path .. "productivity-module.png"
data.raw.module["productivity-module-2"].icon = ei_graphics_item_path .. "productivity-module-2.png"
data.raw.module["productivity-module-3"].icon = ei_graphics_item_path .. "productivity-module-3.png"

data.raw.module["speed-module"].icon = ei_graphics_item_path .. "speed-module.png"
data.raw.module["speed-module-2"].icon = ei_graphics_item_path .. "speed-module-2.png"
data.raw.module["speed-module-3"].icon = ei_graphics_item_path .. "speed-module-3.png"

data.raw.module["efficiency-module"].icon = ei_graphics_item_path .. "effectivity-module.png"
data.raw.module["efficiency-module-2"].icon = ei_graphics_item_path .. "effectivity-module-2.png"
data.raw.module["efficiency-module-3"].icon = ei_graphics_item_path .. "effectivity-module-3.png"

-- nerf vanilla modules a bit
data.raw.module["productivity-module"].effect = {
    productivity = 0.03,
    --consumption = 0.3,
    pollution = 0.05,
    speed = -0.05
}
data.raw.module["productivity-module-2"].effect = {
    productivity = 0.05,
    consumption = 0.2,
    pollution = 0.07,
    speed = -0.1
}
data.raw.module["productivity-module-3"].effect = {
    productivity = 0.07,
    consumption = 0.4,
    pollution = 0.15,
    speed = -0.2
}

data.raw.module["speed-module"].effect = {
    consumption = 0.1,
    speed = 0.3
}

data.raw.module["speed-module-2"].effect = {
    consumption = 0.2,
    speed = 0.4
}

data.raw.module["speed-module-3"].effect = {
    consumption = 0.3,
    speed = 0.5
}


-- add 2 more module slots to rocket silo
data.raw["rocket-silo"]["rocket-silo"].module_slots = 10

data.raw["recipe"]["heavy-oil-cracking"].localised_name = {"recipe-name.ei-heavy-oil-cracking"}


-- use mk2 armor sprite for bio armor
for _, animation in ipairs(data.raw["character"]["character"]["animations"]) do
    if animation.armors then
        for _, armor in ipairs(animation.armors) do
            if armor == "power-armor-mk2" then
                animation.armors[#animation.armors + 1] = "ei-bio-armor"
                break
            end
        end
    end
end


-- set next upgrade of express belt, splitter and underground to ei_neo-belt
data.raw["transport-belt"]["express-transport-belt"].next_upgrade = "ei-neo-belt"
data.raw["splitter"]["express-splitter"].next_upgrade = "ei-neo-splitter"
data.raw["underground-belt"]["express-underground-belt"].next_upgrade = "ei-neo-underground-belt"

-- set localised descriptions
data.raw["item"]["burner-inserter"].localised_description = {"item-description.ei-burner-inserter"}
data.raw["item"]["oil-refinery"].localised_description = {"item-description.ei-oil-refinery"}

--====================================================================================================
--FUNCTION STUFF
--====================================================================================================
