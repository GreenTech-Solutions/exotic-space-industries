-- treat tech mainly added by other mods
-- swap vanilla science packs with ei_science packs
-- TODO: add recursive age inclusion

local ei_data = require("lib/data")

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

--====================================================================================================
--UTIL
--====================================================================================================

---Returns a copy of `list` without duplicate values (keeps the first occurrence).
local function unique_list(list)
    local seen = {}
    local result = {}
    for _, value in ipairs(list) do
        if not seen[value] then
            seen[value] = true
            table.insert(result, value)
        end
    end
    return result
end

---Returns a copy of a science pack list without duplicate packs (keeps the first occurrence).
local function unique_ingredients(ingredients)
    local seen = {}
    local result = {}
    for _, ingredient in ipairs(ingredients) do
        local name = ingredient[1] or ingredient.name
        if name and not seen[name] then
            seen[name] = true
            table.insert(result, ingredient)
        end
    end
    return result
end

local function is_exoplanetary_science(pack)
  if string.sub(pack, 1, 3) == "ei-" then return false end
  if not science_dict[pack] then return true end
  return false
end

local function is_exoplanetary_tech(tech)
  if data.raw.technology[tech].unit then
    for x,y in ipairs(data.raw.technology[tech].unit.ingredients) do
      -- error(serpent.block(y[1]))
      if is_exoplanetary_science(y[1]) then return true end 
    end
  end
  return false
end

local function set_packs(tech, ingredients, exclude)
    -- test if tech is in data.raw
    if not data.raw["technology"][tech] then
        log("Error: "..tech.." not found in data.raw")
        return
    end

    if exclude[tech] then
        return
    end

    -- set pack for tech
    if data.raw["technology"][tech].unit then
      data.raw["technology"][tech].unit.ingredients = ingredients
    end

end


local function fix_age_packs(packs, exclude)
    for i,v in pairs(data.raw.technology) do
        if string.sub(i, 1, 3) == "ei-" and not is_exoplanetary_tech(i) then
          if data.raw.technology[i].age then
              set_packs(i, packs[data.raw.technology[i].age], exclude)
          end
        end
    end
end


--====================================================================================================
--PREREQ TECH FIXES
--====================================================================================================

local science_packs = ei_data.science
local exclude = {
    ["electric-engine"] = true,
    ["ei-electricity-power"] = true
}

-- check all techs and fix if a prerequisit is registered more than once
-- also fixup order and number of tech icons
for i,v in pairs(data.raw.technology) do
    if string.sub(i, 1, 3) == "ei-" then
        -- prereqs
        if v.prerequisites then
            v.prerequisites = unique_list(v.prerequisites)
        end

        if v.unit and v.unit.ingredients then
            v.unit.ingredients = unique_ingredients(v.unit.ingredients)
        end
    end
end

fix_age_packs(science_packs, exclude)

-- loop over all techs and check if any of their prerequisits contain
-- a pack they dont, if so add it to the tech

local to_add = {}

for tech_id,_ in pairs(data.raw.technology) do
    local tech = data.raw.technology[tech_id]

    if string.sub(tech_id, 1, 3) == "ei-" and tech.prerequisites and #tech.prerequisites > 0 then
        local prereq_packs = {}

        for _,prereq in ipairs(tech.prerequisites) do
            if string.sub(prereq, 1, 3) == "ei-" then
                local prereq_tech = data.raw.technology[prereq]

                if prereq_tech and prereq_tech.unit and prereq_tech.unit.ingredients then
                    for _,pack in ipairs(prereq_tech.unit.ingredients) do
                        prereq_packs[pack[1]] = true
                    end
                end
            end
        end

        if tech.unit and tech.unit.ingredients and #tech.unit.ingredients > 0 then
            for pack_name,_ in pairs(prereq_packs) do
                local missing = true

                for _,pack in ipairs(tech.unit.ingredients) do
                    if pack[1] == pack_name then
                        missing = false
                    end
                end

                if missing then
                    table.insert(to_add, {tech_id, pack_name})
                end
            end
        end
    end
end

for i,v in ipairs(to_add) do

    local tech = v[1]
    local pack = v[2]
    log("Added "..pack.." to "..tech)
    data.raw.technology[tech].unit.ingredients = table.deepcopy(data.raw.technology[tech].unit.ingredients)
    table.insert(data.raw.technology[tech].unit.ingredients, {pack, 1})
    
end

for i,v in pairs(data.raw.technology) do
  if string.sub(i, 1, 3) == "ei-" then
    if data.raw.technology[i].unit then
      if data.raw.technology[i].unit.count and data.raw.technology[i].unit.ingredients then
        if data.raw.technology[i].unit.count >= 9999 then data.raw.technology[i].unit.count = 9999 end
        if data.raw.technology[i].unit.time >= 9999 then data.raw.technology[i].unit.time = 9999 end
      end
    end

    if data.raw.technology[i].unit and data.raw.technology[i].unit.ingredients then
      data.raw.technology[i].unit.ingredients = unique_ingredients(data.raw.technology[i].unit.ingredients)
    end
  end
end
