local module = ... or D:module("rainbow_xp_bar")

-- Register the saved values first, then build the menu entries.
-- This is the same order that other DAHM modules use.
module:add_config_option("_rxp_speed", 0.09)
module:add_config_option("_rxp_saturation", 1.0)
module:add_config_option("_rxp_value", 1.0)
module:add_config_option("_rxp_neon_boost", 0.14)

module:add_menu_option("_rxp_speed", {
	type = "slider",
	text_id = "_rxp_speed",
	help_id = "_rxp_speed_help",
	min = 0.01,
	max = 1.0,
	step = 0.01,
	value_accuracy = 2,
	show_value = true,
})

module:add_menu_option("_rxp_saturation", {
	type = "slider",
	text_id = "_rxp_saturation",
	help_id = "_rxp_saturation_help",
	min = 0.0,
	max = 1.0,
	step = 0.05,
	value_accuracy = 2,
	show_value = true,
})

module:add_menu_option("_rxp_value", {
	type = "slider",
	text_id = "_rxp_value",
	help_id = "_rxp_value_help",
	min = 0.0,
	max = 1.0,
	step = 0.05,
	value_accuracy = 2,
	show_value = true,
})

module:add_menu_option("_rxp_neon_boost", {
	type = "slider",
	text_id = "_rxp_neon_boost",
	help_id = "_rxp_neon_boost_help",
	min = 0.0,
	max = 0.35,
	step = 0.01,
	value_accuracy = 2,
	show_value = true,
})
