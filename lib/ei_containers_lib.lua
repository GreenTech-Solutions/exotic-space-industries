local ei_containers_lib = {}

--====================================================================================================
--BASE PROTOTYPES
--====================================================================================================

local mod_entity_base = {
    name = "ei-1x1-container",
    type = "container",
    flags = {"placeable-neutral", "player-creation"},
    icon = ei_containers_item_path.."1x1-container.png",
    icon_size = 64,
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    collision_box = {{-0.35, -0.35}, {0.35, 0.35}},
    picture = {
        layers = {
            {
                filename = ei_containers_entity_path.."1x1-container.png",
                priority = "extra-high",
                width = 256*2,
                height = 256*2,
                scale = 0.13,
            },
            {
                filename = ei_containers_entity_path.."1x1-container_shadow.png",
                priority = "extra-high",
                width = 256*2,
                height = 256*2,
                scale = 0.13,
                draw_as_shadow = true,
            }
        }
    },
    minable = {
        mining_time = 1,
        result = "ei-1x1-container"
    },
    inventory_size = 48,
    circuit_connector_sprites = data.raw["container"]["steel-chest"].circuit_connector_sprites,
    circuit_wire_connection_point = data.raw["container"]["steel-chest"].circuit_wire_connection_point,
    circuit_wire_max_distance = data.raw["container"]["steel-chest"].circuit_wire_max_distance,
    -- inventory_type = "with_filters_and_bar",
    scale_info_icons = true,
    fast_replaceable_group = "container",
    max_health = 350,
}

local entity_base = table.deepcopy(data.raw["logistic-container"]["buffer-chest"])
entity_base['picture'] = mod_entity_base['picture']
-- Factorio 2.1 moved logistic-container robot interaction visuals into robot_door.
entity_base.robot_door = entity_base.robot_door or {}
entity_base.robot_door.animation = mod_entity_base['picture']
for old_key, new_key in pairs({
    landing_location_offset = "location_offset",
    opened_duration = "opened_duration",
    animation_sound = "animation_sound",
}) do
    if entity_base[old_key] ~= nil then
        entity_base.robot_door[new_key] = entity_base[old_key]
        entity_base[old_key] = nil
    end
end
entity_base.animation = nil
entity_base['name'] = mod_entity_base['name']
entity_base['minable'] = mod_entity_base['minable']
entity_base['inventory_size'] = mod_entity_base['inventory_size']
entity_base['next_upgrade'] = nil

local plain_base = table.deepcopy(data.raw["container"]["steel-chest"])
plain_base.name = mod_entity_base.name
plain_base.flags = mod_entity_base.flags
plain_base.icon = mod_entity_base.icon
plain_base.icon_size = mod_entity_base.icon_size
plain_base.selection_box = mod_entity_base.selection_box
plain_base.collision_box = mod_entity_base.collision_box
plain_base.picture = mod_entity_base.picture
plain_base.minable = mod_entity_base.minable
plain_base.inventory_size = mod_entity_base.inventory_size
plain_base.fast_replaceable_group = mod_entity_base.fast_replaceable_group
plain_base.max_health = mod_entity_base.max_health
plain_base.next_upgrade = nil

local item_base = {
    name = "ei-1x1-container",
    type = "item",
    icon = ei_containers_item_path.."1x1-container.png",
    icon_size = 64,
    subgroup = "energy",
    order = "f[nuclear-energy]-b[basic-heat-pipe]",
    place_result = "ei-1x1-container",
    stack_size = 50
}

local recipe_base = {
    name = "ei-1x1-container",
    type = "recipe",
    categories = {"crafting"},
    energy_required = 1,
    ingredients =
    {
      {type="item", name="steel-plate", amount=1},
    },
    results = {{type="item", name="ei-1x1-container", amount=1}},
    enabled = false,
    always_show_made_in = true,
    main_product = "ei-1x1-container",
}

local order_dict = {
    ["none"] = "a",
    ["filter"] = "b",
    ["blue"] = "e",
    ["red"] = "c",
    ["yellow"] = "d",
    ["green"] = "f",
    ["pink"] = "g",
}

local logistic_modes = {
    blue = {mode = "requester", slots = 1000},
    yellow = {mode = "storage", slots = 1},
    red = {mode = "passive-provider", slots = 0},
    green = {mode = "buffer", slots = 1000},
    pink = {mode = "active-provider", slots = 0},
}


--====================================================================================================
--UTIL FUNCTIONS
--====================================================================================================

function ei_containers_lib.switch_recipe(old_recipe, new_recipes)
    -- loop over all techs and look into their effects
    -- if the effect is a recipe unlock, check if it is the old recipe
    -- if it is, replace it with the new recipe

    for _, tech in pairs(data.raw.technology) do
        if tech.effects then
            for _, effect in pairs(tech.effects) do
                if effect.type == "unlock-recipe" and effect.recipe == old_recipe then
                    effect.recipe = new_recipes
                end
            end
        end
    end
end


function ei_containers_lib.swap_item_in_recipe(item, new_item)
    -- loop over all recipes and look into their ingredients
    -- if the ingredient is the item, replace it with the new item

    for _, recipe in pairs(data.raw.recipe) do
        -- account normal and expensive mode aswell
        for _, difficulty in pairs({recipe.expensive or nil, recipe.normal or nil, recipe}) do
            if difficulty.ingredients then
                for _, ingredient in pairs(difficulty.ingredients) do
                    if ingredient[1] == item then
                        ingredient[1] = new_item
                    end
                end
            end
        end
    end

end


function ei_containers_lib.add_bigger_containers()
    -- loop over all techs and look into their effects
    -- if the effect is a recipe unlock, check if it unlocks a 1x1_container
    -- if so also add unlock for the 2x2 and 6x6 container

    local done = {}

    for i, tech in pairs(data.raw.technology) do
        if tech.effects then
            for j, effect in pairs(tech.effects) do
                if effect.type == "unlock-recipe" then
                    -- log
                    -- log("effect: "..effect.recipe)

                    start, stop = string.find(effect.recipe, "ei-1x1-")

                    if start and stop then
                        -- log 
                        log("Adding bigger container to tech: "..tech.name)

                        -- swap ei_1x1- with ei_2x2-
                        local new_recipe_2x2 =  "ei-2x2"..string.sub(effect.recipe, 7)
                        local new_recipe_6x6 =  "ei-6x6"..string.sub(effect.recipe, 7)

                        -- dont do stuff multiple times
                        if not done[new_recipe_2x2] then
                            table.insert(data.raw.technology[i].effects, {type = "unlock-recipe", recipe = new_recipe_2x2})
                            table.insert(data.raw.technology[i].effects, {type = "unlock-recipe", recipe = new_recipe_6x6})

                            done[new_recipe_2x2] = true
                        end
                    end
                end
            end
        end
    end

end


---Creates the item, recipe, and entity prototypes for one container variant.
---This extends the data stage with the requested prototypes.
---@param size number Container width and height in tiles.
---@param typus string|nil Variant suffix, or nil for a plain container.
---@param slots number Number of inventory slots.
---@param time number Recipe energy required in seconds.
---@param animation boolean Whether logistic robot door animation should be added.
---@param ingredients table Recipe ingredients.
---@return nil Prototypes are added to the data stage.
function ei_containers_lib.make_all(size, typus, slots, time, animation, ingredients)
    -- build item, recipe, entity
    ei_containers_lib.make_recipe(size, typus, ingredients, time)
    ei_containers_lib.make_item(size, typus)
    ei_containers_lib.make_container(size, slots, typus, animation)

    -- Keep the former buffer-chest prototype available for save migration.
    if typus == nil or typus == "filter" then
        ei_containers_lib.make_legacy_container(size, slots, typus)
    end
end

function ei_containers_lib.make_recipe(size, typus, ingredients, time)
    local recipe = table.deepcopy(recipe_base)

    if typus then
        typename = "-"..typus
    else
        typename = ""
    end

    name = size.."x"..size.."-container"
    fullname = "ei-"..name..typename

    recipe.name = fullname

    recipe.ingredients = ingredients
    recipe.energy_required = time

    recipe.results = {{type="item", name=fullname, amount=1}}
    recipe.main_product = fullname
    
    data:extend({recipe})
end


function ei_containers_lib.make_item(size, typus)
    local item = table.deepcopy(item_base)

    if typus then
        typename = "-"..typus
    else
        typename = ""
    end

    name = size.."x"..size.."-container"
    fullname = "ei-"..name..typename

    item.name = fullname
    item.place_result = fullname

    item.icon = ei_containers_item_path..name..typename..".png"

    item.subgroup = "ei-containers-"..size.."x"..size
    
    if not typus then
        typus = "none"
    end
    item.order = order_dict[typus]

    data:extend({item})
end


---Applies a container's name, geometry, image, mining result, and inventory size.
---Mutates the supplied prototype and returns values used by robot-door animation.
---@param container table Container prototype to update.
---@param size number Container width and height in tiles.
---@param slots number Number of inventory slots.
---@param typus string|nil Variant suffix, or nil for a plain container.
---@return table shape Resolved prototype names and image sizing values.
local function apply_container_shape(container, size, slots, typus)
    local typename = typus and "-" .. typus or ""
    local name = size .. "x" .. size .. "-container"
    local fullname = "ei-" .. name .. typename
    local image_size = 512
    local adjust = 1

    -- Large containers use a larger source image and half scale adjustment.
    if size > 2 then
        image_size = 1024
        adjust = 0.5
    end

    container.name = fullname
    container.icon = ei_containers_item_path .. name .. typename .. ".png"
    container.selection_box = {{-size / 2, -size / 2}, {size / 2, size / 2}}
    container.collision_box = {
        {-size / 2 + 0.15, -size / 2 + 0.15},
        {size / 2 - 0.15, size / 2 - 0.15},
    }
    container.picture.layers[1].filename = ei_containers_entity_path .. name .. typename .. ".png"
    container.picture.layers[1].width = image_size
    container.picture.layers[1].height = image_size
    container.picture.layers[2].filename = ei_containers_entity_path .. name .. "_shadow.png"
    container.picture.layers[2].width = image_size
    container.picture.layers[2].height = image_size
    container.picture.layers[1].scale = 0.13 * size * adjust
    container.picture.layers[2].scale = 0.13 * size * adjust
    container.minable.result = fullname
    container.inventory_size = slots

    return {
        name = name,
        typename = typename,
        image_size = image_size,
        adjust = adjust,
    }
end


---Creates a plain or logistic container prototype with the requested variant settings.
---Extends the data stage with the configured entity.
---@param size number Container width and height in tiles.
---@param slots number Number of inventory slots.
---@param typus string|nil Variant suffix, or nil for a plain container.
---@param animation boolean Whether logistic robot door animation should be added.
---@return nil Prototypes are added to the data stage.
function ei_containers_lib.make_container(size, slots, typus, animation)
    -- size can be 1 for 1x1, 2 for 2x2, 3 for 3x3, etc.
    -- type can be blue, red, pink, filter, green, yellow

    local logistic_mode = logistic_modes[typus]
    local container_base = logistic_mode and entity_base or plain_base
    local container = table.deepcopy(container_base)
    local shape = apply_container_shape(container, size, slots, typus)
    container.next_upgrade = nil

    -- Preserve the filtering inventory behavior on the ordinary chest prototype.
    if typus == "filter" then
        container.inventory_type = "with_filters_and_bar"
    end

    -- Only logistic variants have robot doors and logistic-mode fields.
    if logistic_mode then
        container.type = "logistic-container"
        container.logistic_mode = logistic_mode.mode
        container.max_logistic_slots = logistic_mode.slots

        -- Keep robot delivery visuals exclusive to variants that request them.
        if animation then
            container.robot_door = container.robot_door or {}
            container.robot_door.animation = {
                layers = {
                    {
                        filename = ei_containers_entity_path .. shape.name .. shape.typename .. ".png",
                        priority = "extra-high",
                        width = shape.image_size,
                        height = shape.image_size,
                        scale = 0.13 * size * shape.adjust,
                        frame_count = 1,
                        line_length = 1,
                        animation_speed = 1,
                        repeat_count = 5,
                    },
                    {
                        filename = ei_containers_entity_path .. shape.name .. shape.typename .. "_beam.png",
                        priority = "extra-high",
                        width = shape.image_size,
                        height = shape.image_size,
                        scale = 0.13 * size * shape.adjust,
                        frame_count = 5,
                        line_length = 5,
                        animation_speed = 1,
                        run_mode = "backward",
                    },
                    {
                        filename = ei_containers_entity_path .. shape.name .. "_shadow.png",
                        priority = "extra-high",
                        width = shape.image_size,
                        height = shape.image_size,
                        scale = 0.13 * size * shape.adjust,
                        draw_as_shadow = true,
                        frame_count = 1,
                        line_length = 1,
                        animation_speed = 1,
                        repeat_count = 5,
                    }
                }
            }
        end
    end

    data:extend({container})
end


---Creates the hidden buffer-chest prototype used to migrate existing saves.
---Extends the data stage with an entity that has no matching item or recipe.
---@param size number Container width and height in tiles.
---@param slots number Number of inventory slots.
---@param typus string|nil Plain or filtering variant suffix.
---@return nil Prototypes are added to the data stage.
function ei_containers_lib.make_legacy_container(size, slots, typus)
    local container = table.deepcopy(entity_base)
    apply_container_shape(container, size, slots, typus)
    local original_name = container.name
    local legacy_name = original_name .. "-legacy"

    container.name = legacy_name
    container.minable.result = original_name
    container.placeable_by = {item = original_name, count = 1}
    container.hidden = true
    container.localised_name = {"entity-name." .. original_name}
    container.localised_description = {"entity-description." .. original_name}

    -- Preserve filter slots and bar on migrated filtering containers.
    if typus == "filter" then
        container.inventory_type = "with_filters_and_bar"
    end

    data:extend({container})
end



return ei_containers_lib


