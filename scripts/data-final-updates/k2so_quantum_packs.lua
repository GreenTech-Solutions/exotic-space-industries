--====================================================================================================
-- KRASTORIO 2 SPACED OUT QUANTUM SCIENCE PACKS
--====================================================================================================

if mods["Krastorio2-spaced-out"] then
local ei_lib = require("lib.lib")
local ei_data = require("lib.data")

if data.raw['item-group']['science'] then 

  data:extend({
      {
          name = "ei-science-science",
          type = "item-subgroup",
          group = "science",
          order = "d",
      },
  })

else

data:extend({

      {
        name = "ei-science",
        type = "item-group",
        icon = ei_graphics_other_path.."science.png",
        icon_size = 128,
        inventory_order = "d-a",
        order = "d-a",
    },
  {
      name = "ei-science-science",
      type = "item-subgroup",
      group = "ei-science",
      order = "d",
  },
})

end

data:extend({
    {
        name = "ei-matter-quantum-age-tech",
        type = "item",
        icon = ei_graphics_item_path.."matter-quantum-age-tech.png",
        icon_size = 64,
        stack_size = 200,
        subgroup = "ei-science-science",
        order = "a5-4",
        pictures = {
            layers =
            {
              {
                size = 64,
                filename = ei_graphics_item_path.."matter-quantum-age-tech.png",
                scale = 0.25
              },
              {
                draw_as_light = true,
                flags = {"light"},
                size = 64,
                filename = ei_graphics_item_path.."quantum-age-tech_light.png",
                scale = 0.25
              }
            }
        },
    },
    {
        name = "ei-imersite-quantum-age-tech",
        type = "item",
        icon = ei_graphics_item_path.."imersite-quantum-age-tech.png",
        icon_size = 64,
        stack_size = 200,
        subgroup = "ei-science-science",
        order = "a5-3",
        pictures = {
            layers =
            {
              {
                size = 64,
                filename = ei_graphics_item_path.."imersite-quantum-age-tech.png",
                scale = 0.25
              },
              {
                draw_as_light = true,
                flags = {"light"},
                size = 64,
                filename = ei_graphics_item_path.."quantum-age-tech_light.png",
                scale = 0.25
              }
            }
        },
    },
})

data:extend({
    {
        name = "ei-antimatter-cube",
        type = "item",
        icon = ei_graphics_item_path.."antimatter-cube.png",
        icon_size = 64,
        subgroup = "intermediate-product",
        order = "r",
        stack_size = 1
    },
    {
        name = "ei-antimatter-cube",
        type = "recipe",
        categories = {"ei-accelerator"},
        energy_required = 100, -- 100s at 100MW = 10GJ
        ingredients = {
            {type = "item", name = "kr-matter-cube", amount = 1},
            {type = "item", name = "kr-ai-core", amount = 1},
            {type = "item", name = "steel-plate", amount = 10},
            {type = "item", name = "ei-eu-magnet", amount = 1},
        },
        results = {
            {type = "item", name = "ei-antimatter-cube", amount = 1, independent_probability = 0.5},
            {type = "item", name = "kr-matter-cube", amount = 1, independent_probability = 0.5},
            {type = "item", name = "kr-ai-core", amount = 1, independent_probability = 0.5},
            {type = "item", name = "ei-eu-magnet", amount = 1, independent_probability = 0.5},
        },
        main_product = "ei-antimatter-cube",
        enabled = false,
        always_show_made_in = true,
    },
    {
        name = "ei-antimatter-cube",
        type = "technology",
        icon = ei_graphics_tech_path.."antimatter.png",
        icon_size = 128,
        prerequisites = {"ei-accelerator"},
        effects = {
            {
                type = "unlock-recipe",
                recipe = "ei-antimatter-cube"
            },
        },
        unit = {
            count = 100,
            ingredients = ei_data.science["four-quantum-age"],
            time = 20
        },
        age = "four-quantum-age",
    },
})

data:extend({
    {
        name = "ei-matter-quantum-age-tech",
        type = "recipe",
        categories = {"ei-nano-factory"},
        energy_required = 60,
        ingredients = {
            {type = "item", name = "ei-clean-plating", amount = 2},
            {type = "item", name = "kr-energy-control-unit", amount = 1},
            {type = "item", name = "kr-matter-tech-card", amount = 1},
        },
        results = {{type = "item", name = "ei-matter-quantum-age-tech", amount = 10}},
        enabled = false,
        always_show_made_in = true,
    },
    {
        name = "ei-imersite-quantum-age-tech",
        type = "recipe",
        categories = {"ei-nano-factory"},
        energy_required = 60,
        ingredients = {
            {type = "item", name = "kr-imersium-plate", amount = 10},
            {type = "item", name = "ei-carbon-structure", amount = 1},
            -- {type = "item", name = "", amount = },
        },
        results = {{type = "item", name = "ei-imersite-quantum-age-tech", amount = 10}},
        enabled = false,
        always_show_made_in = true,
    },
})

ei_lib.add_unlock_recipe("kr-imersium-processing", "ei-imersite-quantum-age-tech")
ei_lib.add_unlock_recipe("kr-energy-control-unit", "ei-matter-quantum-age-tech")
end
