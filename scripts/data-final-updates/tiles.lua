-- Items dropped into Gaia's morphium water are destroyed.
local dumped_item_trigger = nil

local function destroys_items(tile)
    tile.destroys_dropped_items = true
    tile.default_destroyed_dropped_item_trigger = dumped_item_trigger
end

local gaia_water = data.raw.tile["ei-gaia-water"]
if gaia_water then
    destroys_items(gaia_water)
end
