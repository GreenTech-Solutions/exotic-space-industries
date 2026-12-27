-- Deep gold and lead veins on a Nauvis that is older than this mod in the save.
-- An existing surface keeps its own map gen settings, so the entries that
-- prototypes/electricity_age/drill-deposits.lua adds to the planet prototype never reach it.

local model = {}

local VEINS = {"ei-gold-patch", "ei-lead-patch"}

---Adds the missing veins to the map gen settings of Nauvis (idempotent). Only new chunks get them.
---An existing entry stays as it is: the player or another mod may have switched the vein off.
---The values come from the planet prototype, where Razi Protocol scales them by difficulty.
function model.add_missing()
    local planet = prototypes.space_location["nauvis"]
    local planet_settings = planet and planet.map_gen_settings
    local surface = game.get_surface("nauvis")
    if not planet_settings or not surface then
        return
    end

    local planet_controls = planet_settings.autoplace_controls or {}
    local planet_entities = planet_settings.autoplace_settings
        and planet_settings.autoplace_settings.entity
        and planet_settings.autoplace_settings.entity.settings
        or {}
    local settings = surface.map_gen_settings
    local controls = settings.autoplace_controls
    local entities = settings.autoplace_settings
        and settings.autoplace_settings.entity
        and settings.autoplace_settings.entity.settings
    if not controls or not entities then
        return
    end

    local added = {}
    for _, name in ipairs(VEINS) do
        if planet_controls[name] and controls[name] == nil and entities[name] == nil then
            controls[name] = planet_controls[name]
            entities[name] = planet_entities[name] or {}
            added[#added + 1] = name
        end
    end
    if #added == 0 then
        return
    end

    -- never let a map gen detail break the migration
    local ok, message = pcall(function() surface.map_gen_settings = settings end)
    if not ok then
        log("exotic-space-industries-razi: the deep veins were not added to Nauvis: " .. tostring(message))
        return
    end
    for _, name in ipairs(added) do
        log("exotic-space-industries-razi: " .. name .. " added to the map gen settings of Nauvis")
    end
end

return model
