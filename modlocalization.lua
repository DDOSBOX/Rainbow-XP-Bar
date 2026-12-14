local module = ... or D:module("rainbow_xp_bar")

local strings = {
	_rxp_speed = {
		english = "Cycle speed",
		german = "Geschwindigkeit",
	},
	_rxp_speed_help = {
		english = "How fast the colors change. Higher is faster.",
		german = "Wie schnell die Farben wechseln. Höher ist schneller.",
	},
	_rxp_saturation = {
		english = "Saturation",
		german = "Sättigung",
	},
	_rxp_saturation_help = {
		english = "Color strength. 0 is grey, 1 is full color.",
		german = "Farbstärke. 0 ist grau, 1 ist volle Farbe.",
	},
	_rxp_value = {
		english = "Brightness",
		german = "Helligkeit",
	},
	_rxp_value_help = {
		english = "Bar brightness. 0 is black, 1 is full brightness.",
		german = "Helligkeit des Balkens. 0 ist schwarz, 1 ist volle Helligkeit.",
	},
	_rxp_neon_boost = {
		english = "Neon glow",
		german = "Neon-Leuchten",
	},
	_rxp_neon_boost_help = {
		english = "Extra light added to the colors. 0 turns the glow off.",
		german = "Zusätzliches Licht auf den Farben. 0 schaltet das Leuchten aus.",
	},
}

for key, translations in pairs(strings) do
	module:add_localization_string(key, translations)
end
