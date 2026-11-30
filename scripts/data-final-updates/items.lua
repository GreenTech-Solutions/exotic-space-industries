
data.raw['item']["ei-gold-ingot"].subgroup = "ei-refining-ingot"
data.raw['item']["ei-lead-ingot"].subgroup = "ei-refining-ingot"
data.raw['item']["ei-neodym-ingot"].subgroup = "ei-refining-ingot"


local science_pack_prototypes = require("lib/science_packs").get_prototypes()

for _, item in pairs(data.raw.item) do
  local is_science_pack = science_pack_prototypes[item.name] ~= nil

  -- Preserve science-pack stack sizes; in Factorio 2.1 they now live in data.raw.item.
  if string.sub(item.name, 1, 3) == "ei-" and not is_science_pack and item.stack_size and item.stack_size > 100 then
    item.stack_size = 500
  end

  -- Keep the existing stack-size rule for ESI barrel items.
  if string.sub(item.name, 1, 3) == "ei-" and ei_lib.endswith(item.name, "-barrel") then
    item.stack_size = 100
  end
end

-- Gun prototypes live in data.raw.gun, not data.raw.item.
for name, gun in pairs(data.raw.gun or {}) do
  if string.sub(name, 1, 3) == "ei-" and gun.stack_size then
    gun.stack_size = 1
  end
end