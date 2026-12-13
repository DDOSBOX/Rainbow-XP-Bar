return DMod:new("rainbow_xp_bar", {
	name = "Rainbow XP Bar",
	author = "DDOSBOX",
	version = "1.4",
	dependencies = { "hud" },
	hooks = {
		{ "post_require", "lib/managers/hudmanager", "rainbow_xp", 60 },
	},
})
