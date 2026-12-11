local model = {}

local plain_by_legacy = {
    ["ei-1x1-container-legacy"] = "ei-1x1-container",
    ["ei-1x1-container-filter-legacy"] = "ei-1x1-container-filter",
    ["ei-2x2-container-legacy"] = "ei-2x2-container",
    ["ei-2x2-container-filter-legacy"] = "ei-2x2-container-filter",
    ["ei-6x6-container-legacy"] = "ei-6x6-container",
    ["ei-6x6-container-filter-legacy"] = "ei-6x6-container-filter",
}

local buffer_by_legacy = {
    ["ei-1x1-container-legacy"] = "ei-1x1-container-green",
    ["ei-2x2-container-legacy"] = "ei-2x2-container-green",
    ["ei-6x6-container-legacy"] = "ei-6x6-container-green",
}

local legacy_names = {
    "ei-1x1-container-legacy",
    "ei-1x1-container-filter-legacy",
    "ei-2x2-container-legacy",
    "ei-2x2-container-filter-legacy",
    "ei-6x6-container-legacy",
    "ei-6x6-container-filter-legacy",
}

---Checks whether an old buffer chest has any active logistic requests.
---@param entity LuaEntity Legacy container to inspect.
---@return boolean True when a request filter or blueprint request mode is active.
local function has_logistic_requests(entity)
    local logistic_sections = entity.get_logistic_sections()

    -- Any populated request in any section means the plain container must remain logistic.
    if logistic_sections then
        -- Inspect every saved logistic section, including named and disabled sections.
        for _, section in pairs(logistic_sections.sections or {}) do
            -- An individual populated filter is enough to preserve the request behavior.
            for _, filter in pairs(section.filters or {}) do
                local filter_value = filter.value

                -- Ignore empty filters while retaining filters with a concrete item value.
                if filter_value and filter_value.name and filter_value.name ~= "" then
                    return true
                end
            end
        end
    end

    local control_behavior = entity.get_control_behavior()

    -- Blueprint-provided requests can be active even when no request section has a filter.
    if control_behavior and control_behavior.set_requests == true then
        return true
    end

    return false
end


---Moves trash inventory stacks into the main inventory, spilling anything that does not fit.
---Mutates both inventories and preserves stack quality and metadata.
---@param entity LuaEntity Legacy container whose trash inventory should be emptied.
---@return boolean True when the trash inventory has been processed, false if inventories are missing.
local function move_trash_to_main(entity)
    local trash_inventory = entity.get_inventory(defines.inventory.logistic_container_trash)
    local main_inventory = entity.get_inventory(defines.inventory.chest)

    -- Do not replace the entity if its inventory state cannot be transferred safely.
    if not trash_inventory or not main_inventory then
        return false
    end

    -- Process each slot separately so partial insertions can be spilled without losing metadata.
    for index = 1, #trash_inventory do
        local trash_stack = trash_inventory[index]

        -- Keep item quality and stack metadata by transferring the LuaItemStack itself.
        if trash_stack.valid_for_read then
            local inserted_count = main_inventory.insert(trash_stack)

            -- Clear the source when all of its contents fit in the main inventory.
            if inserted_count >= trash_stack.count then
                trash_stack.clear()
            else
                trash_stack.count = trash_stack.count - inserted_count
            end

            -- Spill the remaining stack with its original data before clearing the trash slot.
            if trash_stack.valid_for_read then
                entity.surface.spill_item_stack{
                    position = entity.position,
                    stack = trash_stack,
                    enable_looted = true,
                    force = entity.force,
                    allow_belts = false,
                }
                trash_stack.clear()
            end
        end
    end

    return true
end


---Returns whether an entity uses one of the hidden legacy prototype names.
---@param entity LuaEntity|nil Entity to inspect.
---@return boolean True when the entity is a valid legacy container.
function model.is_legacy(entity)
    return entity ~= nil and entity.valid and plain_by_legacy[entity.name] ~= nil
end


---Replaces a legacy entity while preserving its contents and relevant state.
---Moves trash items, may spill leftovers, raises a script-built event, and logs the result.
---Returns nil when the target cannot be placed or entity creation fails.
---@param entity LuaEntity Legacy container to replace.
---@return LuaEntity|nil The replacement when it remains valid, otherwise nil.
function model.replace(entity)
    local legacy_name = entity.name
    local plain_name = plain_by_legacy[legacy_name]

    -- Refuse names outside the migration map instead of creating an invalid prototype.
    if not plain_name then
        return nil
    end

    local target_name = plain_name

    -- Retain requester intent in a same-size green buffer container when possible.
    if buffer_by_legacy[legacy_name] and has_logistic_requests(entity) then
        target_name = buffer_by_legacy[legacy_name]
    end

    local surface = entity.surface
    local surface_name = surface.name
    local position = {x = entity.position.x, y = entity.position.y}
    local direction = entity.direction
    local force = entity.force
    local quality = entity.quality
    local health_ratio = entity.health / entity.max_health

    -- Leave the old entity untouched if the requested replacement cannot occupy its tile.
    if not surface.can_fast_replace{
        name = target_name,
        position = position,
        direction = direction,
        force = force,
    } then
        log("exotic-space-industries-razi: cannot replace " .. legacy_name .. " at "
            .. position.x .. ", " .. position.y .. " on " .. surface_name)
        return nil
    end

    -- Preserve the old entity if either required inventory is unavailable.
    if not move_trash_to_main(entity) then
        log("exotic-space-industries-razi: cannot move trash inventory from " .. legacy_name .. " at "
            .. position.x .. ", " .. position.y .. " on " .. surface_name)
        return nil
    end

    local replacement = surface.create_entity{
        name = target_name,
        position = position,
        direction = direction,
        force = force,
        quality = quality,
        fast_replace = true,
        spill = false,
        raise_built = false,
    }

    -- Preserve the legacy entity and its now-full main inventory if creation failed.
    if not replacement or not replacement.valid then
        log("exotic-space-industries-razi: failed to create " .. target_name .. " for "
            .. legacy_name .. " at " .. position.x .. ", " .. position.y .. " on " .. surface_name)
        return nil
    end

    -- Fast replacement can leave a script-built legacy entity beside the new container.
    if entity.valid then
        local old_inventory = entity.get_inventory(defines.inventory.chest)
        local replacement_inventory = replacement.get_inventory(defines.inventory.chest)

        -- Transfer the leftover main inventory without discarding stack quality or metadata.
        if old_inventory and replacement_inventory then
            for index = 1, #old_inventory do
                local stack = old_inventory[index]

                -- Process only populated slots left on the old entity after fast replacement.
                if stack.valid_for_read then
                    local inserted_count = replacement_inventory.insert(stack)

                    -- Clear fully transferred stacks and reduce partially transferred stacks.
                    if inserted_count >= stack.count then
                        stack.clear()
                    else
                        stack.count = stack.count - inserted_count
                    end

                    -- Spill any remaining items with their original stack data.
                    if stack.valid_for_read then
                        surface.spill_item_stack{
                            position = position,
                            stack = stack,
                            enable_looted = true,
                            force = force,
                            allow_belts = false,
                        }
                        stack.clear()
                    end
                end
            end
        end

        entity.destroy{raise_destroy = false}
        log("exotic-space-industries-razi: removed leftover " .. legacy_name .. " at "
            .. position.x .. ", " .. position.y .. " on " .. surface_name)
    end

    replacement.health = replacement.max_health * health_ratio
    script.raise_script_built{entity = replacement}

    -- The built event can trigger other mods, so check validity after raising it.
    if not replacement.valid then
        log("exotic-space-industries-razi: replacement " .. target_name .. " for " .. legacy_name
            .. " became invalid at " .. position.x .. ", " .. position.y .. " on " .. surface_name)
        return nil
    end

    log("exotic-space-industries-razi: replaced " .. legacy_name .. " with " .. target_name .. " at "
        .. position.x .. ", " .. position.y .. " on " .. surface_name)
    return replacement
end


---Migrates all placed legacy containers across every surface and logs a final count.
---Unreplaceable entities remain in place for a later retry.
---@return nil Existing legacy entities are replaced in place where fast replacement is possible.
function model.migrate()
    local replaced_count = 0
    local not_replaced_count = 0

    -- Search every surface because old containers can exist outside the primary world.
    for _, surface in pairs(game.surfaces) do
        local legacy_entities = surface.find_entities_filtered{name = legacy_names}

        -- Count each existing legacy entity according to the replacement result.
        for _, entity in pairs(legacy_entities) do
            -- A failed replacement remains available for a later retry.
            if model.replace(entity) then
                replaced_count = replaced_count + 1
            else
                not_replaced_count = not_replaced_count + 1
            end
        end
    end

    log("exotic-space-industries-razi: container migration replaced " .. replaced_count
        .. " legacy entities; " .. not_replaced_count .. " could not be replaced")
end


---Replaces a legacy entity built after configuration migration.
---May emit a script-built event and returns whether the original entity was removed.
---@param entity LuaEntity Newly built entity.
---@return boolean True when the legacy entity was replaced.
function model.on_built_entity(entity)
    -- Leave all ordinary and logistic containers to the existing build handlers.
    if not model.is_legacy(entity) then
        return false
    end

    model.replace(entity)
    return not entity.valid
end

return model
