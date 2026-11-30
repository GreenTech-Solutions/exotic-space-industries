--====================================================================================================
-- DEBLOAT EXOPLANETARY TECHNOLOGIES
--====================================================================================================
-- EI technologies that need science packs from other planets / mods ("exoplanetary" packs) do not
-- additionally need the early EI age packs (dark, steam, electricity age).
--====================================================================================================

local science_dict = {
    ["automation-science-pack"] = "ei-dark-age-tech",
    ["logistic-science-pack"] = "ei-steam-age-tech",
    ["chemical-science-pack"] = "ei-electricity-age-tech",
    ["military-science-pack"] = "ei-electricity-age-tech",
    ["production-science-pack"] = "ei-computer-age-tech",
    ["utility-science-pack"] = "ei-computer-age-tech",

    ["wood-science-pack"] = "ei-dark-age-tech",
    ["steam-science-pack"] = "ei-steam-age-tech",

    -- K2 stuff
    -- ["basic-tech-card"] = "ei-dark-age-tech",
    ["kr-matter-tech-card"] = "ei-matter-quantum-age-tech",
    ["advanced-tech-card"] = "ei-imersite-quantum-age-tech",
    ["singularity-tech-card"] = "ei-exotic-age-tech",
}

local science_dict_obsolete = {
    ["kr-basic-tech-card"] = true,
    ["ei-dark-age-tech"] = true,
    ["ei-steam-age-tech"] = true,
    ["ei-electricity-age-tech"] = true,
    ["wood-science-pack"] = true,
    ["steam-science-pack"] = true,
}

---True for packs that are neither EI packs nor vanilla packs EI replaces.
local function is_exoplanetary_science(pack)
    local prefix = string.sub(pack, 1, 3)
    if prefix == "ei-" then
        return false
    end
    return not science_dict[pack]
end

for _, technology in pairs(data.raw.technology) do
    if string.sub(technology.name, 1, 3) == "ei-" then
        local ingredients = technology.unit and technology.unit.ingredients
        if ingredients then
            local exoplanetary = false
            for _, ingredient in pairs(ingredients) do
                if is_exoplanetary_science(ingredient[1] or ingredient.name) then
                    exoplanetary = true
                    break
                end
            end

            if exoplanetary then
                -- ingredient lists can be shared between technologies, work on a copy
                local cleaned = {}
                for _, ingredient in ipairs(ingredients) do
                    if not science_dict_obsolete[ingredient[1] or ingredient.name] then
                        table.insert(cleaned, ingredient)
                    end
                end
                technology.unit.ingredients = cleaned
            end
        end
    end
end
