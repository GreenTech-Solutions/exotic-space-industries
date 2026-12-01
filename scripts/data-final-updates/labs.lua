local science_pack_prototypes = require("lib/science_packs").get_prototypes()
local science_pack_names = {}

-- Before computer age, the big lab is unavailable and the dark-age lab accepts only the first three EI packs.
-- Without Razi Protocol, the vanilla lab must also accept the computer-age pack to let that age be researched.
-- Razi Protocol assigns lab inputs by age, so keep its vanilla lab inputs unchanged.
if not mods["razi-protocol"] and data.raw.lab and data.raw.lab.lab then
    -- Keep existing lab inputs intact and append only available, missing EI packs.
    for _, science_pack_name in ipairs(ei_data.lab_inputs["lab"]) do
        -- Skip packs that are unavailable or already accepted by the vanilla lab.
        if science_pack_prototypes[science_pack_name]
            and not ei_lib.table_contains_value(data.raw.lab.lab.inputs, science_pack_name)
        then
            table.insert(data.raw.lab.lab.inputs, science_pack_name)
        end
    end
end

-- Use a stable order so lab inputs are built deterministically across runs.
for science_pack_name in pairs(science_pack_prototypes) do
    table.insert(science_pack_names, science_pack_name)
end

table.sort(science_pack_names)

local big_lab_inputs = table.deepcopy(data.raw.lab.lab.inputs)
local age_science_packs = {
    "ei-dark-age-tech",
    "ei-steam-age-tech",
    "ei-electricity-age-tech",
    "ei-computer-age-tech",
    "ei-advanced-computer-age-tech",
    "ei-alien-computer-age-tech",
    "ei-quantum-age-tech",
    "ei-fusion-quantum-age-tech",
    "ei-imersite-quantum-age-tech",
    "ei-matter-quantum-age-tech",
    "ei-exotic-age-tech",
    "ei-black-hole-exotic-age-tech",
    "ei-alien-resonance-pack",
}

for _, science_pack_name in ipairs(age_science_packs) do
    if science_pack_prototypes[science_pack_name] and not ei_lib.table_contains_value(big_lab_inputs, science_pack_name) then
        table.insert(big_lab_inputs, science_pack_name)
    end
end

data.raw.lab["ei-big-lab"].inputs = big_lab_inputs

-- Hidden packs and packs already accepted by the large lab are also accepted by the dummy lab.
for _, science_pack_name in ipairs(science_pack_names) do
    local science_pack_prototype = science_pack_prototypes[science_pack_name]

    -- Hidden packs are routed to the dummy lab to prevent missing-lab warnings.
    if science_pack_prototype.hidden then
        if not ei_lib.table_contains_value(data.raw.lab["ei-dummy-lab"].inputs, science_pack_name) then
            table.insert(data.raw.lab["ei-dummy-lab"].inputs, science_pack_name)
        end
    -- Existing large-lab packs are also accepted by the dummy lab.
    elseif ei_lib.table_contains_value(data.raw.lab["ei-big-lab"].inputs, science_pack_name) then
        if not ei_lib.table_contains_value(data.raw.lab["ei-dummy-lab"].inputs, science_pack_name) then
            table.insert(data.raw.lab["ei-dummy-lab"].inputs, science_pack_name)
        end
    end
end

-- Age-specific labs intentionally accept only the packs configured for their stage.
data.raw.lab["ei-dark-age-lab"].inputs = table.deepcopy(ei_data.lab_inputs["dark-age-lab"])

-- Assign active EI packs, hidden packs and packs already accepted by the standard lab to the dummy lab.
for _, science_pack_name in ipairs(science_pack_names) do
    local science_pack_prototype = science_pack_prototypes[science_pack_name]
    local dummy_lab_inputs = data.raw.lab["ei-dummy-lab"].inputs

    -- Hidden packs should never become normal research inputs.
    if science_pack_prototype.hidden then
        if not ei_lib.table_contains_value(dummy_lab_inputs, science_pack_name) then
            table.insert(dummy_lab_inputs, science_pack_name)
        end
    -- EI-specific packs need a lab mapping even when they are not used by the vanilla lab.
    elseif string.sub(science_pack_name, 1, 3) == "ei-" then
        if not ei_lib.table_contains_value(dummy_lab_inputs, science_pack_name) then
            table.insert(dummy_lab_inputs, science_pack_name)
        end
    -- Preserve packs configured for the vanilla lab in the dummy lab as well.
    elseif ei_lib.table_contains_value(data.raw.lab.lab.inputs, science_pack_name) then
        if not ei_lib.table_contains_value(dummy_lab_inputs, science_pack_name) then
            table.insert(dummy_lab_inputs, science_pack_name)
        end
    end
end
