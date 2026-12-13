-- Rainbow XP Bar for PAYDAY: The Heist (DAHM module)
-- Author: DDOSBOX

local module = ... or D:module("rainbow_xp_bar")
local HUDManager = module:hook_class("HUDManager")

local GUI_EXPERIENCE_HUD_IDS = Idstring("guis/experience_hud")

-- Неоновый профиль:
-- speed = 0.09 даёт медленный, тягучий цикл (~11 секунд на полный круг)
-- saturation = 1.0 + value = 1.0 + лёгкий подмес "свечения" дают яркий неон без блёклости
local state = {
	speed = 0.09,      -- циклов в секунду (меньше = плавнее)
	saturation = 1.0,  -- максимальная насыщенность для неонового оттенка (0..1)
	value = 1.0,       -- полная яркость (0..1)
	neon_boost = 0.14, -- подмешивает яркую составляющую для эффекта неона (0..0.35)
	hue = 0,
	bars = {},
}

local function hsv_to_neon_rgb(h, s, v, boost)
	h = h % 1.0
	local i = math.floor(h * 6.0)
	local f = h * 6.0 - i
	local p = v * (1.0 - s)
	local q = v * (1.0 - f * s)
	local t = v * (1.0 - (1.0 - f) * s)
	local m = i % 6

	local r, g, b = v, t, p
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

	-- Подтягиваем каналы к яркому неоновому уровню, сохраняя оттенок
	if boost and boost > 0 then
		r = math.min(1.0, r + (1.0 - r) * boost)
		g = math.min(1.0, g + (1.0 - g) * boost)
		b = math.min(1.0, b + (1.0 - b) * boost)
	end

	return r, g, b
end

local function add_candidate(list, seen, obj)
	if obj and alive(obj) and not seen[obj] and type(obj.set_color) == "function" then
		seen[obj] = true
		table.insert(list, obj)
	end
end

local function scan_panel_for_bars(panel, list, seen, depth)
	if not panel or not alive(panel) or depth > 4 then
		return
	end
	if type(panel.children) ~= "function" then
		return
	end
	local ok, children = pcall(panel.children, panel)
	if not ok or type(children) ~= "table" then
		return
	end
	for _, child in ipairs(children) do
		if alive(child) then
			local name = type(child.name) == "function" and child:name() or nil
			local name_str = name and tostring(name):lower() or ""
			if name_str:find("xp") or name_str:find("exp") or name_str:find("rep") or name_str == "bar" or name_str:find("_bar") then
				add_candidate(list, seen, child)
			end
			if type(child.children) == "function" then
				scan_panel_for_bars(child, list, seen, depth + 1)
			end
		end
	end
end

local function resolve_xp_bars(hud_mgr)
	local found = {}
	local seen = {}

	-- 1. Стандартный / DAHM experience_hud скрипт и его bar
	if hud_mgr and type(hud_mgr.script) == "function" then
		local ok, xp_hud = pcall(hud_mgr.script, hud_mgr, GUI_EXPERIENCE_HUD_IDS)
		if ok and type(xp_hud) == "table" then
			add_candidate(found, seen, xp_hud.bar)
			add_candidate(found, seen, xp_hud.flash_bar)
			if xp_hud.panel then
				scan_panel_for_bars(xp_hud.panel, found, seen, 1)
			end
			if xp_hud.experience_panel then
				scan_panel_for_bars(xp_hud.experience_panel, found, seen, 1)
			end
		end
	end

	-- 2. Фолбэк для кастомных HUD-модов (если они пересобирают шкалу репутации/опыта в других панелях)
	if #found == 0 and hud_mgr and type(hud_mgr._hud) == "table" then
		for _, hud_entry in pairs(hud_mgr._hud) do
			if type(hud_entry) == "table" then
				if type(hud_entry.bar) == "userdata" then
					add_candidate(found, seen, hud_entry.bar)
				end
				if hud_entry.panel then
					scan_panel_for_bars(hud_entry.panel, found, seen, 1)
				end
			end
		end
	end

	state.bars = found
	return found
end

local function hide_xp_in_waiting_lobby(hud_mgr)
	if not hud_mgr or hud_mgr._showing_stats_screen then
		return
	end
	if not Util or type(Util.is_in_state) ~= "function" then
		return
	end
	local ok, in_lobby = pcall(Util.is_in_state, Util, "ingame_waiting_for_players")
	if ok and in_lobby then
		local xp_hud = type(hud_mgr.script) == "function" and hud_mgr:script(GUI_EXPERIENCE_HUD_IDS)
		if xp_hud and alive(xp_hud.experience_panel) then
			pcall(function()
				xp_hud.experience_panel:set_visible(false)
			end)
			hud_mgr._xp_hud_hidden = true
		end
	end
end

module:post_hook(60, HUDManager, "load_hud", function(self, name)
	state.bars = {}
	resolve_xp_bars(self)
	hide_xp_in_waiting_lobby(self)
end, false)

module:post_hook(70, HUDManager, "toggle_xp_panel", function(self, visible)
	hide_xp_in_waiting_lobby(self)
end, false)

module:post_hook(70, HUDManager, "update_hud_visibility", function(self, name)
	hide_xp_in_waiting_lobby(self)
end, false)

module:post_hook(60, HUDManager, "update", function(self, t, dt)
	if not dt or dt <= 0 then
		return
	end

	hide_xp_in_waiting_lobby(self)

	-- Ограничиваем шаг dt, чтобы при просадках FPS или сворачивании окна не было резкого скачка цвета
	local smooth_dt = math.min(dt, 0.05)

	local bars = state.bars
	if not bars or #bars == 0 then
		bars = resolve_xp_bars(self)
	end
	if not bars or #bars == 0 then
		return
	end

	state.hue = (state.hue + smooth_dt * state.speed) % 1.0
	local r, g, b = hsv_to_neon_rgb(state.hue, state.saturation, state.value, state.neon_boost)
	local col = Color(1, r, g, b)

	for i = #bars, 1, -1 do
		local bar = bars[i]
		if alive(bar) then
			pcall(function()
				bar:set_color(col)
			end)
		else
			table.remove(bars, i)
		end
	end
end, false)
