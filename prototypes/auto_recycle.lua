--====================================================================================================
-- RECYCLING OF OTHER MODS' ITEMS
--====================================================================================================
-- The recycler builds the recycling recipe of an item from the last recipe that makes it, unless that
-- recipe has auto_recycle = false. Several Exotic Space Industries recipes are an alternative way to make
-- an item of the base game or another mod (red circuits from wafers, rails from mechanical parts, rocket
-- fuel from bio matter, landfill from sand, ...). Defined after the item's own recipe, they took over its
-- recycling: the recycler turned red circuits into ESI wire and semiconductors instead of the parts of
-- the advanced-circuit recipe.
--
-- Every such alternative recipe opts out of recycling, so the item keeps the recycling of its own
-- recipe (the recipe that has the item's name). Runs at the end of the data stage, before the
-- recycler's data-updates, and again after the ESI data-updates (metalworks casting), before the second
-- recycling pass some mods (Krastorio 2) run in data-final-fixes.
--====================================================================================================

local ESI_RECIPE_PREFIX = "ei-"

---Tells whether a recipe is a recycling recipe, which the recycler never reverses.
---@param recipe table Recipe prototype.
---@return boolean is_recycling True when one of the recipe categories is "recycling".
local function is_recycling_recipe(recipe)
    -- recipes with a single category
    if recipe.category == "recycling" then
        return true
    end

    -- recipes with a list of categories
    for _, category in pairs(recipe.categories or {}) do
        if category == "recycling" then
            return true
        end
    end
    return false
end

---Returns the item an ESI recipe makes when that item belongs to another mod and has a recipe of its own.
---@param recipe_name string Name of the recipe.
---@param recipe table Recipe prototype.
---@return string|nil item_name Name of that item, or nil when the recipe makes several products, a
---fluid, an ESI item or an item that no recipe of its own name makes.
local function get_foreign_item_with_own_recipe(recipe_name, recipe)
    local results = recipe.results or {}
    if #results ~= 1 then
        return nil
    end

    local product = results[1]
    local item_name = product.name
    if product.type ~= "item" or not item_name then
        return nil
    end

    -- an ESI item is recycled through ESI recipes anyway
    if string.sub(item_name, 1, #ESI_RECIPE_PREFIX) == ESI_RECIPE_PREFIX then
        return nil
    end

    -- without a recipe of its own the ESI recipe is the only one to reverse
    local own_recipe = data.raw.recipe[item_name]
    if not own_recipe or own_recipe == recipe or item_name == recipe_name then
        return nil
    end
    return item_name
end

local auto_recycle = {}

---Sets auto_recycle = false on every ESI recipe that makes an item of another mod which has its own recipe.
---Safe to call more than once: a recipe already marked is skipped.
---Side effects: changes data.raw.recipe and writes one log line per changed recipe.
function auto_recycle.keep_own_recipe_recycling()
    -- look at every ESI recipe that the recycler would still reverse
    for recipe_name, recipe in pairs(data.raw.recipe) do
        local is_esi_recipe = string.sub(recipe_name, 1, #ESI_RECIPE_PREFIX) == ESI_RECIPE_PREFIX
        if is_esi_recipe and recipe.auto_recycle ~= false and not is_recycling_recipe(recipe) then
            local item_name = get_foreign_item_with_own_recipe(recipe_name, recipe)
            -- the item keeps the recycling of its own recipe
            if item_name then
                recipe.auto_recycle = false
                log("exotic-space-industries-razi: " .. recipe_name .. " does not set the recycling of " .. item_name)
            end
        end
    end
end

return auto_recycle
