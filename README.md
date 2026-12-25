# WoW-Forever-AdOns

World of Warcraft: Forever addons for the `_forever_` client (game version 1.60.1, Interface 16001). Forever uses Classic Azeroth content on the Mainline client engine.

Each addon has its own WowUp `.zip` link, so you can install only the addon you want.

## LazyFishing

One-button fishing with automatic pole swap and combat weapon restore. Main command: `/fish`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyFishing-forever.zip
```

Full command list: [LazyFishing/README.md](LazyFishing/README.md)

## LazyGuildInvite

Forever-compliant guild invites with a floating Invite button and Copy Box. Flow: `Click player → Click Invite → Ctrl+C → Enter → Ctrl+V → Enter`. Main command: `/lgi`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyGuildInvite-forever.zip
```

Full command list: [LazyGuildInvite/README.md](LazyGuildInvite/README.md)

## LazyHunter

New-player Hunter companion with level-aware gear, weapons, ammo, talents, pets, and a live checklist. Main command: `/lh`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyHunter-forever.zip
```

Full command list: [LazyHunter/README.md](LazyHunter/README.md)

## LazyChat

Compact chat-tab bar above General and Combat Log. Click to switch Say, General, Trade, LFG, Party, Raid, Guild, Yell, Reply, or Officer. Main command: `/lc`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyChat-forever.zip
```

Full command list: [LazyChat/README.md](LazyChat/README.md)

## LazyEmote

Compact 4-favorite emote bar plus a searchable browser of official `DoEmote` tokens. Main command: `/le`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyEmote-forever.zip
```

Full command list: [LazyEmote/README.md](LazyEmote/README.md)

## How to install in WowUp.io

1. Open **WowUp** and select **World of Warcraft: Forever** in the top game-version dropdown.
2. Go to **Get Addons** and click **Install from URL**.
3. Copy the `.zip` link above for the addon you want and paste it in.
4. Click **Import**, then **Install**.
5. Direct `.zip` links let you install each addon individually from this single repo; when a new version is released, just repeat **Install from URL** with the same link to update.

## Manual install

Download the addon's `.zip` from [Releases](https://github.com/firehuge/WoW-Forever-AdOns/releases), then extract it so the addon folder sits directly in:

`World of Warcraft/_forever_/Interface/AddOns/`

## Maintainer: Publish a Release

Every merge to `main` automatically builds and publishes (or updates) the GitHub release with the per-addon WowUp `.zip` assets. The version comes from the addon TOC (`0.1.0` → tag `v0.1.0`).

You can also push a version tag:

```bash
git tag v0.1.0 && git push origin v0.1.0
```

Or open the [release workflow](.github/workflows/release.yml) on GitHub Actions and click **Run workflow**.
