# Rainbow XP Bar (DAHM)

<img width="378" height="28" alt="YztgPM" src="https://github.com/user-attachments/assets/2a1a2c22-0952-4bc6-9483-fa3f6c398ee2" />


**Author:** DDOSBOX  
**Version:** 1.4

Smooth neon rainbow transition for the reputation / XP progress bar in PAYDAY: The Heist. Works standalone with DAHM and alongside `_hud` or other custom HUD mods.

## Requirements
- DAHM

## Installation
1. Extract `rainbow_xp_bar` into your DAHM modules directory.
2. Enable **Rainbow XP Bar** in-game via `OPTIONS -> MODS -> MOD MANAGER -> AVAILABLE`.

## Configuration (`rainbow_xp.lua`)
- `speed` — cycle speed per second (`0.09` by default; lower = slower/smoother).
- `saturation` — color saturation (`0..1`).
- `value` — brightness (`0..1`).
- `neon_boost` — neon glow lift (`0..0.35`).

v1.4

Hid experience_panel during ingame_waiting_for_players (unless viewing the stats screen) to prevent overlap with player slots in the lobby load-out screen

Hooked load_hud, toggle_xp_panel, update_hud_visibility, and update to enforce lobby visibility behavior

v1.3

Removed the hard dependency on [_hud] so the module works standalone on DAHM as well as alongside other custom HUD mods

Added bar resolution across guis/experience_hud (bar, flash_bar, and matching bar elements) with a fallback scan of HUDManager._hud panels

Added safer UI element handling (alive checks, pcall guards, and cleanup of invalid references)

v1.2

Lowered cycle speed (speed = 0.09) for smoother hue transitions

Added a neon color profile (saturation = 1.0, value = 1.0, neon_boost = 0.14)

Clamped frame delta time (math.min(dt, 0.05)) to prevent abrupt color jumps during frame drops or window focus changes

Set author attribution to DDOSBOX and added README.md

v1.1

Packaged as a standalone DAHM module (base.lua + rainbow_xp.lua) hooking lib/managers/hudmanager with bar re-resolution on HUD load
