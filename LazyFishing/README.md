# LazyFishing

One-button fishing for **World of Warcraft: Forever** (1.60.1, Interface 16001).

LazyFishing is a quality-of-life helper. You still press a key to cast and again when the bobber splashes. It does not automate catching.

## Commands

| Command | What it does |
| --- | --- |
| `/fish`, `/lazyfish`, `/lf` | Toggle Fishing Mode |
| `/fish on` | Turn Fishing Mode on |
| `/fish off` | Turn Fishing Mode off and restore combat weapons |
| `/fish bind` | Rebind the 1-button Fishing Key |
| `/fish lure` | Toggle Auto-Lure |
| `/fish minimap` | Show or hide the minimap button |
| `/fish minimap reset` | Restore the default minimap rim position |
| `/fish reset` | Reset the bar position and preferences |
| `/fish help` | Show command help |

The circular minimap button sits on the minimap rim. Left-click toggles Fishing Mode. Right-click shows or hides the Fishing HUD while Fishing Mode is on, or opens settings when it is off. Drag the button around the rim to reposition it.

## Fishing Mode

First `/fish`:

- Saves your current main-hand and off-hand (and optional fishing hat/boots slots) in `LazyFishingDB`
- Never overwrites those saved combat weapons with a fishing pole
- Equips the best usable fishing pole in your bags
- Turns on Auto Loot and Soft Target Interact so the bobber is easy to reel
- Optionally boosts splash sound by raising SFX and lowering music/ambience
- Shows the compact Fishing Bar

Second `/fish`:

- Clears the Fishing Key override so Spacebar jumps again
- Re-equips the exact saved combat weapons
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

The compact bar shows Fishing rank and skill, live cast status, and the current Fishing Key. The red **X** turns `/fish` off. Drag the bar to move it.

Five icon buttons sit under the bar:

- **Pole / Gear** — equipped pole, saved combat weapons, swap or restore
- **Lures** — left-click applies the chosen lure; right-click opens Auto-Lure and lure choice
- **Campfire / Cooking** — drops Basic Campfire if known, or opens Cooking
- **Session Tracker** — catches, catch breakdown, session duration, and bag fish vendor/AH value
- **Settings** — Auto-Lure, Double Right-Click, Focus Splash Sound, Auto-Loot, Rebind Key, Reset Position

Preferences persist in SavedVariables.

## Manual install

Copy the `LazyFishing` folder into:

`World of Warcraft/_forever_/Interface/AddOns/`

The folder must contain `LazyFishing.toc` (and `LazyFishing_Forever.toc`). Restart the client after installing.
