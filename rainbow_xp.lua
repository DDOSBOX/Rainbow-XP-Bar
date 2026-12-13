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
	bar = nil,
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

local function resolve_xp_bar(hud_mgr)
	if alive(state.bar) then
		return state.bar
	end

	if hud_mgr and type(hud_mgr.script) == "function" then
		local ok, xp_hud = pcall(hud_mgr.script, hud_mgr, GUI_EXPERIENCE_HUD_IDS)
		if ok and type(xp_hud) == "table" and alive(xp_hud.bar) then
			state.bar = xp_hud.bar
			return state.bar
		end
	end

	return nil
end

module:post_hook(60, HUDManager, "load_hud", function(self, name)
	if name and name:key() == GUI_EXPERIENCE_HUD_IDS:key() then
		state.bar = nil
		resolve_xp_bar(self)
	end
end, false)

module:post_hook(60, HUDManager, "update", function(self, t, dt)
	if not dt or dt <= 0 then
		return
	end

	-- Ограничиваем шаг dt, чтобы при просадках FPS или сворачивании окна не было резкого скачка цвета
	local smooth_dt = math.min(dt, 0.05)

	local bar = resolve_xp_bar(self)
	if not alive(bar) then
		return
	end

	state.hue = (state.hue + smooth_dt * state.speed) % 1.0
	local r, g, b = hsv_to_neon_rgb(state.hue, state.saturation, state.value, state.neon_boost)
	pcall(function()
		bar:set_color(Color(1, r, g, b))
	end)
end, false)
