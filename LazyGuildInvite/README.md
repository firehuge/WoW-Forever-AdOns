# LazyGuildInvite

One-click guild inviting for **World of Warcraft: Forever** (1.60.1, Interface `16001`).

Left-click a player's name in chat, or target a friendly player in the world. The selected name appears under a solid red **Invite** button. Click **Invite** to send the guild invite.

## Features

- Floating **Invite** button, shown by default
  - Solid red (`#CC1F1F`) with bold white `Invite` text
  - Selected player name in a small label under the button and in the hover tooltip
  - Draggable; position is saved in `LazyGuildInviteDB`
  - Tiny **x** clears the current selection
  - Optional auto-hide when you are not in a guild or cannot invite (`/lgi autohide`; off by default)
- Left-click a `player:` or `playerGM:` name in chat to select that player (whisper and other chat-link behavior stay intact)
- Targeting a friendly player selects them automatically
- Right-click **Invite to Guild** on player menus (`MENU_UNIT_PLAYER`, `MENU_UNIT_FRIEND`, party, raid, target, and chat roster) when you can invite
- Slash commands: `/lgi`, `/lazyguild`, `/ginv`

## Slash commands

| Command | Action |
| --- | --- |
| `/lgi` | Show or hide the Invite button |
| `/lgi <name>` | Invite `<name>` to your guild |
| `/lgi lock` | Lock or unlock dragging |
| `/lgi reset` | Reset the button to the center of the screen |
| `/lgi autohide` | Toggle auto-hide when you cannot invite |
| `/lgi help` | Print this help |

## Install with WowUp.io

1. Install [WowUp](https://wowup.io/) and point it at your WoW Forever client (`_forever_`).
2. Open **Get Addons → Install from URL**.
3. Paste:

```text
https://github.com/firehuge/WoW-Forever-AdOns
```

4. WowUp installs the latest GitHub Release zip named `LazyGuildInvite-<version>-forever.zip` and keeps it updated.

The release zip contains `LazyGuildInvite/LazyGuildInvite.toc` at the archive root. Do not use GitHub's automatic source-code archives.

### Manual install

1. Download `LazyGuildInvite-<version>-forever.zip` from [GitHub Releases](https://github.com/firehuge/WoW-Forever-AdOns/releases).
2. Extract it so the folder is:

```text
World of Warcraft/_forever_/Interface/AddOns/LazyGuildInvite/LazyGuildInvite.toc
```

3. Enable **LazyGuildInvite** on the character AddOns list.

## Forever invite restriction

WoW Forever 1.60.1 forbids `C_GuildInfo.Invite` and `GuildInvite` from addon code. On Forever, LazyGuildInvite still selects the player and keeps the Invite button ready, then prints `/ginvite <name>` so you can send the invite from chat. The addon never calls the forbidden APIs, which avoids `ADDON_ACTION_FORBIDDEN`.

On clients where addon guild invites are allowed, clicking **Invite** calls `C_GuildInfo.Invite(name)` (or `GuildInvite` if needed).

## Compatibility

- Game: WoW Forever 1.60.1
- TOC: `## Interface: 16001`
- Uses Mainline 12.1 APIs (`Menu.ModifyMenu`, `C_GuildInfo`, `BackdropTemplate`, `hooksecurefunc`) with safe fallbacks
