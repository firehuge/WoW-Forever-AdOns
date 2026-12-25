# WoW-Forever-AdOns

Hub and index for the **Lazy** addon family for **World of Warcraft: Forever** (`_forever_` client, game version 1.60.1, Interface 16001).

**Each addon now lives and releases in its own standalone GitHub repo.** This repository is the hub/index that links to all five. Install each addon from its own repo URL so WowUp tracks it as a **GitHub** addon and updates it automatically and independently, just like AgarthaHall.

## All addons

| Addon | What it does | Standalone repo | WowUp **Install from URL** (paste this) |
| --- | --- | --- | --- |
| **LazyHunter** | New-player Hunter companion: level-aware gear, weapons, ammo, talents, pets, checklist | [firehuge/LazyHunter](https://github.com/firehuge/LazyHunter) | `https://github.com/firehuge/LazyHunter` |
| **LazyFishing** | One-button fishing with Auto-Lure, weapon restore, and bag stats | [firehuge/LazyFishing](https://github.com/firehuge/LazyFishing) | `https://github.com/firehuge/LazyFishing` |
| **LazyGuildInvite** | Forever-compliant `/ginvite` Copy Box and whisper queue | [firehuge/LazyGuildInvite](https://github.com/firehuge/LazyGuildInvite) | `https://github.com/firehuge/LazyGuildInvite` |
| **LazyChat** | Compact chat-channel tab switcher bar above General and Combat Log | [firehuge/LazyChat](https://github.com/firehuge/LazyChat) | `https://github.com/firehuge/LazyChat` |
| **LazyEmote** | 4-favorite compact emote bar and searchable emote browser | [firehuge/LazyEmote](https://github.com/firehuge/LazyEmote) | `https://github.com/firehuge/LazyEmote` |

## Install with WowUp (Auto-Updates)

1. Open **WowUp** and select **World of Warcraft: Forever** in the game-version dropdown.
2. Go to **Get Addons** and click **Install from URL**.
3. Paste the addon's **GitHub repository URL** from the table above, for example `https://github.com/firehuge/LazyHunter`.
4. Click **Import**, then **Install**. Repeat for each addon you want.

Paste the **repository URL, NOT a direct `.zip` link**. A repository URL makes WowUp use its **GitHub** provider, which follows that repo's GitHub Releases and updates the addon automatically. A direct `.zip` link makes WowUp use its **Zip** provider, which shows **Ignored** and never auto-updates. If an addon was previously installed from a `.zip` link, remove it in WowUp and reinstall it from its repository URL.

Each standalone repo publishes releases named `<Addon>-<version>-forever.zip` with the `<Addon>/` folder at the root of the zip.

## LazyHunter

New-player Hunter companion that watches your level, faction, gear, bags, ammo, talents, and pet, and shows the next useful upgrade.

**Slash commands:** `/lh`, `/lazyhunter` (show/hide dashboard); `/lh show`, `/lh hide`, `/lh auto`, `/lh button`, `/lh minimap`, `/lh minimap reset`, `/lh reset`, `/lh help`.

**Minimap button** (black circle with bold red LH initials): left-click opens or closes the dashboard; right-click opens **Gear & BiS** and refreshes the scan; drag to move it around the rim.

Repo and full README: [github.com/firehuge/LazyHunter](https://github.com/firehuge/LazyHunter)

## LazyFishing

One-button fishing helper. You still press a key to cast and again to reel; it does not automate catching. Saves and restores your combat weapons, equips your best pole, and supports Auto-Lure, a rebindable Fishing Key (Spacebar by default), and a session/bag value tracker.

**Slash commands:** `/fish`, `/lazyfish`, `/lf` (toggle Fishing Mode); `/fish on`, `/fish off`, `/fish bind`, `/fish lure`, `/fish minimap`, `/fish minimap reset`, `/fish reset`, `/fish help`.

**Minimap button** (black circle with bold red LF initials): left-click toggles Fishing Mode; right-click shows or hides the Fishing HUD while Fishing Mode is on, or opens settings when it is off; drag to move it around the rim.

Repo and full README: [github.com/firehuge/LazyFishing](https://github.com/firehuge/LazyFishing)

## LazyGuildInvite

Forever blocks addon guild invites, so LazyGuildInvite prepares a highlighted `/ginvite <Full Name>` Copy Box that you paste into chat yourself. Flow: `Click player → Click Invite → Ctrl+C → Enter → Ctrl+V → Enter`. Includes a floating red **Invite** button, a rolling 10-per-minute counter, and a passive Whisper Queue.

**Slash commands:** `/lgi`, `/lazyguild`, `/ginv` (show/hide Invite button); `/lgi <name>`, `/lgi reset`, `/lgi queue`, `/lgi lock`, `/lgi autohide`, `/lgi minimap`, `/lgi minimap reset`, `/lgi help`.

**Minimap button** (crimson shield): left-click shows or hides the red Invite button; right-click toggles the Whisper Queue; drag to move it around the rim.

Repo and full README: [github.com/firehuge/LazyGuildInvite](https://github.com/firehuge/LazyGuildInvite)

## LazyChat

Compact chat-tab bar directly above the default **General** and **Combat Log** tabs. Click a button to open chat already switched to Say, General, Trade, LFG, Party, Raid, Guild, Yell, Reply, or Officer, without wiping a draft.

**Slash commands:** `/lc`, `/lazychat`, `/chatbar` (open options); `/lc options`, `/lc lock`, `/lc unlock`, `/lc reset`, `/lc hide`, `/lc show`, `/lc minimap`, `/lc minimap reset`, `/lc help`.

**Minimap button** (black circle with bold red LC initials): left-click opens or closes the options popover; right-click shows or hides the chat tab bar; drag to move it around the rim.

Repo and full README: [github.com/firehuge/LazyChat](https://github.com/firehuge/LazyChat)

## LazyEmote

Compact bar with four favorite emotes plus a searchable browser of official `DoEmote` emotes. One click fires the emote immediately, with no copy-paste step.

**Slash commands:** `/le`, `/lazyemote`, `/emotes` (show bar and toggle browser); `/le show`, `/le hide`, `/le toggle`, `/le lock`, `/le unlock`, `/le minimap`, `/le minimap reset`, `/le reset`, `/le help`.

**Minimap button** (black circle with bold red LE initials): left-click opens or closes the Emote Browser; right-click shows or hides the 4-favorite compact bar; drag to move it around the rim.

Repo and full README: [github.com/firehuge/LazyEmote](https://github.com/firehuge/LazyEmote)

## Manual install

Download `<Addon>-<version>-forever.zip` from the addon's own [Releases](https://github.com/firehuge/LazyHunter/releases) page (each repo has one), then extract it so the addon folder sits directly in:

`World of Warcraft/_forever_/Interface/AddOns/`

Fully restart the game after adding a new addon folder.

## Maintainer notes

- `WoW-Forever-AdOns` is the hub/index. Development and releases for each addon happen in its standalone repo: [LazyHunter](https://github.com/firehuge/LazyHunter), [LazyFishing](https://github.com/firehuge/LazyFishing), [LazyGuildInvite](https://github.com/firehuge/LazyGuildInvite), [LazyChat](https://github.com/firehuge/LazyChat), [LazyEmote](https://github.com/firehuge/LazyEmote).
- The addon folders kept here are a snapshot from before the split. Treat the standalone repos as the source of truth.
