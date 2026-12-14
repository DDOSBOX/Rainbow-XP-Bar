
# Rainbow XP Bar (DAHM)

<img width="378" height="28" alt="YztgPM" src="https://github.com/user-attachments/assets/c5978ba6-3665-4079-8eaa-280d0d42ccd7" />


**Author:** DDOSBOX  
**Version:** 1.7.4

Smooth rainbow transition for the reputation / XP progress bar in PAYDAY: The Heist. Works standalone with DAHM and alongside `_hud` or other custom HUD mods.

## Requirements
- DAHM with the `hud` module enabled

## Installation
1. Remove the old `rainbow_xp_bar` folder from `mods/`.
2. Extract this `rainbow_xp_bar` folder into `mods/`. The result is `mods/rainbow_xp_bar/base.lua`.
3. Start the game and check `OPTIONS -> MODS`. **Rainbow XP Bar** must be in the list and enabled.

## Settings
`OPTIONS -> MODS -> RAINBOW XP BAR`

Four sliders. Use left/right to change a value:

<img width="1920" height="1080" alt="20261214132514_1" src="https://github.com/user-attachments/assets/c18ff892-30f3-4db0-ba4e-72fb83fef706" />

- **Cycle speed / Geschwindigkeit** — color cycle speed per second (`0.09` default).
- **Saturation / Sättigung** — color strength (`1.0` default). `0.0` is grey.
- **Brightness / Helligkeit** — bar brightness (`1.0` default).
- **Neon glow / Neon-Leuchten** — extra light on the colors (`0.14` default).

Changes apply at once, also in the middle of a game. DAHM saves the values.

The bar shows in the heist only. The mod checks the current game state: the
panel is visible only in states that start with `ingame_`, except the load-out
state `ingame_waiting_for_players`. The game also shows the panel on the
mission end, victory and game over screens, so the panel is hidden there. The
reputation and cash row of the results screen is part of this panel, so it is
hidden too.

## Languages
- English
- German (Deutsch) — the option names and the help texts

## How it works
- Hooks `HUDManager:update` and recolors the XP bar bitmaps every frame.
- Finds the bar in `guis/experience_hud` (`bar`, `flash_bar`, and bitmaps with
  `bar` in the name).
- Uses `Color` with values from 0 to 1, as the game does.
