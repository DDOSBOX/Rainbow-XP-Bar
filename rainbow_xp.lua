-- Rainbow XP Bar for PAYDAY: The Heist (DAHM module)
-- Author: DDOSBOX

local module = ... or D:module("rainbow_xp_bar")
local HUDManager = module:hook_class("HUDManager")

-- The experience bar lives in its own HUD component.
local XP_HUD = Idstring("guis/experience_hud")

local state = {
	hue = 0,
	bars = {},
	panel = nil,
	hidden_by_us = false,
	settings = nil,
	next_settings_t = 0,
	next_scan_t = 0,
}

--------------------------------------------------------------------------------
-- settings
--------------------------------------------------------------------------------

local function conf_number(key, default, min, max)
	local value = D and D:conf(key)
	if type(value) ~= "number" then
		value = default
	end
	if min and value < min then
		value = min
	end
	if max and value > max then
		value = max
	end
	return value
end

-- The menu writes the config at any time, so read it once per second.
local function get_settings(t)
	if state.settings and t < state.next_settings_t then
		return state.settings
	end

	state.next_settings_t = t + 1.0
	state.settings = {
		speed = conf_number("_rxp_speed", 0.09, 0.01, 1.0),
		saturation = conf_number("_rxp_saturation", 1.0),
		value = conf_number("_rxp_value", 1.0),
		neon_boost = conf_number("_rxp_neon_boost", 0.14, 0.0, 0.35),
	}
	return state.settings
end

--------------------------------------------------------------------------------
-- color
--------------------------------------------------------------------------------

local function hsv_to_rgb(h, s, v, boost)
	h = h % 1.0

	local i = math.floor(h * 6.0)
	local f = h * 6.0 - i
	local p = v * (1.0 - s)
	local q = v * (1.0 - f * s)
	local t = v * (1.0 - (1.0 - f) * s)
	local m = i % 6

	local r, g, b
	if m == 0 then
		r, g, b = v, t, p
	elseif m == 1 then
		r, g, b = q, v, p
	elseif m == 2 then
		r, g, b = p, v, t
	elseif m == 3 then
		r, g, b = p, q, v
	elseif m == 4 then
		r, g, b = t, p, v
	else
		r, g, b = v, p, q
	end

	-- boost = 0 returns the plain colors.
	return r + (1.0 - r) * boost, g + (1.0 - g) * boost, b + (1.0 - b) * boost
end

--------------------------------------------------------------------------------
-- panel and bars
--------------------------------------------------------------------------------

-- The game shows the XP HUD in the load-out menu and on the mission end
-- screen too. All heist states start with "ingame_"; the load-out screen is
-- "ingame_waiting_for_players". The bar belongs to the heist only.
local function in_game()
	local gsm = game_state_machine
	if not gsm or type(gsm.current_state_name) ~= "function" then
		return false
	end

	local ok, name = pcall(gsm.current_state_name, gsm)
	return ok and type(name) == "string"
		and name ~= "ingame_waiting_for_players"
		and name:sub(1, 7) == "ingame_"
end

local function xp_panel(hud_manager)
	if not (state.panel and alive(state.panel)) then
		state.panel = hud_manager:exists(XP_HUD) and hud_manager:panel(XP_HUD) or nil
	end
	return state.panel
end

local function update_panel_visibility(hud_manager)
	local panel = xp_panel(hud_manager)
	if not panel or not alive(panel) then
		return
	end

	if not in_game() then
		state.hidden_by_us = true
		if panel:visible() then
			panel:set_visible(false)
		end
	elseif state.hidden_by_us then
		state.hidden_by_us = false
		panel:set_visible(true)
	end
end

-- Only bitmaps get the color. Panels also have set_color and would tint
-- the whole XP panel.
local function is_bitmap(obj)
	return obj and alive(obj) and type(obj.set_color) == "function" and type(obj.set_image) == "function"
end

local function add_bar(list, obj)
	if not is_bitmap(obj) then
		return
	end
	for i = 1, #list do
		if list[i] == obj then
			return
		end
	end
	list[#list + 1] = obj
end

local function scan_panel(panel, list, depth)
	if depth > 2 or not panel or not alive(panel) or type(panel.children) ~= "function" then
		return
	end

	for _, child in ipairs(panel:children()) do
		if alive(child) then
			local name = type(child.name) == "function" and child:name() or ""
			name = name:lower()
			if name:find("bar", 1, true) and not name:find("bg", 1, true) then
				add_bar(list, child)
			end
			scan_panel(child, list, depth + 1)
		end
	end
end

local function find_bars(hud_manager)
	local list = {}

	-- managers.hud:script() gives the data table of the XP HUD script.
	local ok, xp_hud = pcall(function()
		return hud_manager:script(XP_HUD)
	end)
	if not ok or type(xp_hud) ~= "table" then
		return list
	end

	add_bar(list, xp_hud.bar)
	add_bar(list, xp_hud.flash_bar)
	scan_panel(xp_hud.experience_panel, list, 1)

	return list
end

--------------------------------------------------------------------------------
-- update
--------------------------------------------------------------------------------

local function update(hud_manager, t, dt)
	update_panel_visibility(hud_manager)

	local bars = state.bars

	for i = #bars, 1, -1 do
		if not alive(bars[i]) then
			table.remove(bars, i)
		end
	end

	if #bars == 0 and t >= state.next_scan_t then
		-- The XP HUD can load after the first update. Scan again, but only
		-- once per second.
		state.next_scan_t = t + 1.0
		bars = find_bars(hud_manager)
		state.bars = bars
	end
	if #bars == 0 then
		return
	end

	local cfg = get_settings(t)

	-- Ignore long frame gaps (level load, window focus change).
	state.hue = (state.hue + math.min(dt, 0.05) * cfg.speed) % 1.0

	local r, g, b = hsv_to_rgb(state.hue, cfg.saturation, cfg.value, cfg.neon_boost)
	local color = Color(r, g, b)

	for i = 1, #bars do
		bars[i]:set_color(color)
	end
end

module:post_hook(60, HUDManager, "update", function(self, t, dt)
	if type(t) ~= "number" or type(dt) ~= "number" or dt <= 0 then
		return
	end

	-- One bad frame must not break the HUD loop.
	pcall(update, self, t, dt)
end, false)

module:post_hook(60, HUDManager, "load_hud", function()
	state.bars = {}
	state.panel = nil
	state.hidden_by_us = false
	state.next_scan_t = 0
end, false)
