--====================================================================================================
-- PRODUCTIVITY LOOP GUARD
--====================================================================================================
-- Remelting creates loops: plate -> molten metal -> plate (arc furnace + caster, foundry, other
-- mods' melting recipes, ...). As soon as any step of such a loop receives productivity
-- (foundry base productivity, modules, beacons, productivity research) the loop generates
-- endless metal ("foundry productivity allows infinite copper/iron/steel/gold").
--
-- This guard finds such loops in the final prototype data and disables productivity on every
-- recipe that is part of one:
--   * 1 step:  item X --melt--> fluid F --cast--> item X
--   * 2 steps: item X --craft--> item Y --melt--> fluid F --cast--> item X
-- A loop is considered dangerous when its yield could reach 100% with the maximum possible
-- productivity bonus (+300% per recipe by default).
-- Casting from ore (the normal way) is unaffected unless the same fluid can also be obtained
-- by remelting the cast product.
--====================================================================================================

local MAX_PRODUCTIVITY_FACTOR = 4 -- 1 + default maximum productivity (300%)

---Calculates the expected amount of a recipe product, including Factorio 2.1 probability modifiers.
---@param result table Recipe product in named or short form.
---@return number expected_amount Average amount produced per recipe execution.
local function result_amount(result)
    local amount = result.amount or result[2]

    -- Randomized amount ranges contribute their midpoint to the expected yield.
    if not amount and result.amount_min and result.amount_max then
        amount = (result.amount_min + result.amount_max) / 2
    end
    amount = (amount or 1) + (result.extra_count_fraction or 0)

    -- Independent probability is an additional roll for this product.
    if result.independent_probability then
        amount = amount * result.independent_probability
    end

    -- Shared probability reduces the expected yield by the configured interval width.
    if result.shared_probability then
        amount = amount * (result.shared_probability.max - result.shared_probability.min)
    end

    return amount
end

---Name and type of a recipe entry (full or short format).
local function entry(entry_table)
    return entry_table.name or entry_table[1], entry_table.type or "item"
end

local function is_candidate(recipe)
    local categories = recipe.categories or {}
    local is_recycling_recipe = ei_lib.table_contains_value(categories, "recycling")

    return not is_recycling_recipe and recipe.results and recipe.ingredients
end

local function is_ei_recipe(name)
    return string.sub(name, 1, 3) == "ei-" or string.sub(name, -11) == "-metalworks"
end

-- MELT: exactly one item ingredient (no fluid ingredients) -> fluid results
-- melt[item][fluid] = {{recipe = name, ratio = fluid_out / item_in}, ...}
local melt = {}
-- CAST: fluid ingredient -> item result
-- cast[fluid][item] = {{recipe = name, ratio = item_out / fluid_in}, ...}
local cast = {}
-- CRAFT: exactly one item ingredient -> item result (used for 2 step loops)
-- craft[item_out][item_in] = {{recipe = name, ratio = out / in}, ...}
local craft = {}

local function add(registry, key_1, key_2, value)
    registry[key_1] = registry[key_1] or {}
    registry[key_1][key_2] = registry[key_1][key_2] or {}
    table.insert(registry[key_1][key_2], value)
end

for recipe_name, recipe in pairs(data.raw.recipe) do
    if is_candidate(recipe) then
        local item_ingredients = {}
        local fluid_ingredients = {}
        for _, ingredient in pairs(recipe.ingredients) do
            local name, kind = entry(ingredient)
            local amount = ingredient.amount or ingredient[2] or 1
            if kind == "fluid" then
                table.insert(fluid_ingredients, {name = name, amount = amount})
            else
                table.insert(item_ingredients, {name = name, amount = amount})
            end
        end

        for _, result in pairs(recipe.results) do
            local name, kind = entry(result)
            local amount = result_amount(result)

            if kind == "fluid" and #fluid_ingredients == 0 and #item_ingredients == 1 then
                local input = item_ingredients[1]
                add(melt, input.name, name, {recipe = recipe_name, ratio = amount / input.amount})
            elseif kind ~= "fluid" then
                for _, input in pairs(fluid_ingredients) do
                    add(cast, input.name, name, {recipe = recipe_name, ratio = amount / input.amount})
                end
                if #fluid_ingredients == 0 and #item_ingredients == 1 and item_ingredients[1].name ~= name then
                    local input = item_ingredients[1]
                    add(craft, name, input.name, {recipe = recipe_name, ratio = amount / input.amount})
                end
            end
        end
    end
end

local loop_recipes = {}

---Marks recipes of a loop if the loop can reach >= 100% yield with maximum productivity.
local function check_loop(yield, steps, recipes)
    if yield * MAX_PRODUCTIVITY_FACTOR ^ steps >= 1 then
        for _, recipe_name in pairs(recipes) do
            loop_recipes[recipe_name] = true
        end
    end
end

for item, fluids in pairs(melt) do
    for fluid, melt_recipes in pairs(fluids) do
        local casts_by_item = cast[fluid]
        if casts_by_item then
            for _, melt_recipe in pairs(melt_recipes) do
                -- 1 step: X -> F -> X
                for _, cast_recipe in pairs(casts_by_item[item] or {}) do
                    check_loop(melt_recipe.ratio * cast_recipe.ratio, 2, {melt_recipe.recipe, cast_recipe.recipe})
                end

                -- 2 steps: X -> Y (= item) -> F -> X
                for source_item, craft_recipes in pairs(craft[item] or {}) do
                    for _, cast_recipe in pairs(casts_by_item[source_item] or {}) do
                        for _, craft_recipe in pairs(craft_recipes) do
                            check_loop(craft_recipe.ratio * melt_recipe.ratio * cast_recipe.ratio, 3,
                                {craft_recipe.recipe, melt_recipe.recipe, cast_recipe.recipe})
                        end
                    end
                end
            end
        end
    end
end

for recipe_name, _ in pairs(loop_recipes) do
    if is_ei_recipe(recipe_name) then
        local recipe = data.raw.recipe[recipe_name]
        if recipe.allow_productivity then
            log("Exotic Space Industries: disabled productivity for " .. recipe_name .. " (part of a remelting loop)")
        end
        recipe.allow_productivity = false
    end
end

-- productivity research must not target these recipes either
for _, technology in pairs(data.raw.technology) do
    if string.sub(technology.name, 1, 3) == "ei-" then
        local effects = technology.effects
        if effects then
            for i = #effects, 1, -1 do
                local effect = effects[i]
                if effect.type == "change-recipe-productivity" and is_ei_recipe(effect.recipe) and loop_recipes[effect.recipe] then
                    table.remove(effects, i)
                end
            end
        end
    end
end

--====================================================================================================
-- RECYCLING LOOPS
--====================================================================================================
-- The recycler builds X-recycling from one recipe of X (since 1.1.3 the item's own recipe) and returns a quarter
-- of its ingredients. Another recipe of X that needs fewer of an ingredient per X makes a loop with it:
-- ingredient --recipe--> X --recycling--> more of the ingredient than went in, once the recipe gets enough
-- productivity (ei-bio-insulated-wire with +300%: x2 plastic and cable; ei-ceramic-water: x1.33 sand).
-- Such a recipe keeps productivity up to the level at which the loop breaks even; none if even no productivity
-- does. The recipe the recycling is built from breaks even at +300% and keeps its limit.
--====================================================================================================

local DEFAULT_MAXIMUM_PRODUCTIVITY = MAX_PRODUCTIVITY_FACTOR - 1
local EPSILON = 1e-9

-- recycled[item][ingredient] = amount of the ingredient that recycling one item gives back
local recycled = {}
for _, recipe in pairs(data.raw.recipe) do
    local ingredients = recipe.ingredients or {}
    if ei_lib.table_contains_value(recipe.categories or {}, "recycling") and #ingredients == 1 then
        local item, kind = entry(ingredients[1])
        local amount = ingredients[1].amount or ingredients[1][2] or 1
        if kind == "item" and amount > 0 then
            for _, result in pairs(recipe.results or {}) do
                local name, result_kind = entry(result)
                if result_kind == "item" and name ~= item then
                    recycled[item] = recycled[item] or {}
                    recycled[item][name] = (recycled[item][name] or 0) + result_amount(result) / amount
                end
            end
        end
    end
end

---Highest productivity bonus at which no ingredient of the recipe comes back from recycling its products at a
---gain; nil when no product is recycled into an ingredient.
local function recycling_productivity_limit(recipe)
    local limit
    for _, ingredient in pairs(recipe.ingredients or {}) do
        local ingredient_name, ingredient_kind = entry(ingredient)
        local ingredient_amount = ingredient.amount or ingredient[2] or 1
        if ingredient_kind == "item" and ingredient_amount > 0 then
            -- what one craft gives back without productivity, and what the productive part of it adds per +100%
            local base, productive = 0, 0
            for _, result in pairs(recipe.results or {}) do
                local name, kind = entry(result)
                local back = kind == "item" and recycled[name] and recycled[name][ingredient_name]
                if back and name ~= ingredient_name then
                    local amount = result_amount(result)
                    base = base + amount * back
                    productive = productive + math.max(0, amount - (result.ignored_by_productivity or 0)) * back
                end
            end
            if base > 0 then
                -- base + p * productive <= ingredient_amount
                local ingredient_limit = productive > 0 and (ingredient_amount - base) / productive or math.huge
                if not limit or ingredient_limit < limit then
                    limit = ingredient_limit
                end
            end
        end
    end
    return limit
end

local recipe_names = {}
for recipe_name in pairs(data.raw.recipe) do
    recipe_names[#recipe_names + 1] = recipe_name
end
table.sort(recipe_names)

for _, recipe_name in ipairs(recipe_names) do
    local recipe = data.raw.recipe[recipe_name]
    if is_ei_recipe(recipe_name) and recipe.allow_productivity and is_candidate(recipe) then
        local current = recipe.maximum_productivity or DEFAULT_MAXIMUM_PRODUCTIVITY
        local limit = recycling_productivity_limit(recipe)
        if limit and limit < current - EPSILON then
            if limit <= EPSILON then
                recipe.allow_productivity = false
                log("Exotic Space Industries: disabled productivity for " .. recipe_name
                    .. " (recycling its product gives back more than it takes)")
            else
                -- floor to 1%, so the loop never quite breaks even upwards
                recipe.maximum_productivity = math.floor(limit * 100 + EPSILON) / 100
                log("Exotic Space Industries: productivity of " .. recipe_name .. " capped at "
                    .. recipe.maximum_productivity .. " (recycling its product would give back more than it takes)")
            end
        end
    end
end
