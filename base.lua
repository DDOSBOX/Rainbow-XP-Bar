local module = DMod:new("rainbow_xp_bar", {
	name = "Rainbow XP Bar",
	description = "Smooth rainbow color cycle for the experience bar.",
	author = "DDOSBOX",
	version = "1.7.4",
	dependencies = { "hud" },
	includes = {
		{ "modlocalization", { type = "localization" } },
		{ "modoptions", { type = "menu_options" } },
	},
	hooks = {
		{ "post_require", "lib/managers/hudmanager", "rainbow_xp", 60 },
	},
})

return module
