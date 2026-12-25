# LazyFishing

True 1-button fishing for **World of Warcraft: Forever** (1.60.1, Interface 16001).

LazyFishing is a quality-of-life helper. You still press a key to cast and again when the bobber splashes. It does not automate catching.

## Commands

| Command | What it does |
| --- | --- |
| `/fish`, `/lazyfish`, `/lf` | Toggle Fishing Mode |
| `/fish on` | Turn Fishing Mode on |
| `/fish off` | Turn Fishing Mode off and restore combat weapons |
| `/fish bind` | Rebind the 1-button Fishing Key |
| `/fish lure` | Toggle Auto-Lure |
| `/fish reset` | Reset the bar position and preferences |
| `/fish help` | Show command help |

## Fishing Mode

First `/fish`:

- Saves your current main-hand, off-hand, and ranged weapons, plus any hat, gloves, or boots that will be swapped
- Never overwrites those saved combat weapons with a fishing pole
- Equips the best usable fishing pole in your bags
- Turns on Auto Loot and Soft Target Interact (`SoftTargetInteract = 3`, `SoftTargetIconGameObject = 1`) so the bobber is easy to reel
- Optionally boosts splash sound by raising SFX and lowering music/ambience
- Shows the compact Fishing Bar

Second `/fish`:

- Clears the Fishing Key override so Spacebar jumps again
- Re-equips the exact saved combat weapons and gear
- Restores the CVars and sound settings that were active before Fishing Mode

If you toggle during combat, gear, CVar, and binding changes wait until combat ends.

## Spacebar 1-button fishing

While Fishing Mode is on, the default Fishing Key is **Spacebar**:

1. If Auto-Lure is on and the pole has no lure, Space applies the best lure you have the skill to use.
2. Otherwise Space casts Fishing.
3. While the line is in the water, Space becomes Interact With Target and reels the soft-targeted bobber.
4. After the catch or cancel, Space goes back to cast/lure.

Shift+Space still jumps while Spacebar is the Fishing Key. You can also rebind from the Fishing Bar, `/fish bind`, or Esc → Options → Key Bindings → LazyFishing. Optional **Double Right-Click** anywhere in the world casts or reels while Fishing Mode is on.

## Fishing Bar

The compact bar shows when Fishing Mode is on:

- Fishing Mode toggle
- Equipped pole name
- Active lure and remaining timer
- Current Fishing skill and bonus
- 1-button keybind display/setter (`SPACE` by default)
- Toggles for Auto-Lure, Double Right-Click, and Focus Splash Sound
- Session catches and duration

Drag the bar to move it. The red **X** turns `/fish` off. Extra dock buttons open gear, lure, campfire/cooking, session value, and settings popovers.

Preferences persist in `LazyFishingDB`.

## WowUp.io

1. Select **World of Warcraft: Forever** in WowUp.
2. Open **Get Addons → Install from URL**.
3. Paste `https://github.com/firehuge/WoW-Forever-AdOns`.
4. Import and install. Later GitHub releases update the addon automatically.

You can also paste the permanent zip link:

`https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyFishing-forever.zip`

## Manual install

Copy the `LazyFishing` folder into:

`World of Warcraft/_forever_/Interface/AddOns/`

The folder must contain `LazyFishing.toc` (and `LazyFishing_Forever.toc`). Restart the client after installing.
