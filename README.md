# WoW-Forever-AdOns

World of Warcraft: Forever addons for the `_forever_` client (game version 1.60.1, Interface 16001). Forever uses Classic Azeroth content on the Mainline client engine.

## LazyFishing

True 1-button fishing for WoW Forever. `/fish` toggles Fishing Mode. While it is on, **Spacebar** casts or applies a lure, then reels the soft-targeted bobber.

```
https://github.com/firehuge/WoW-Forever-AdOns
```

Per-addon zip (optional):

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyFishing-forever.zip
```

Full command list and Spacebar setup: [LazyFishing/README.md](LazyFishing/README.md)

## LazyGuildInvite

Guild invites from chat names, targets, and a floating Invite button. Main command: `/lgi`

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyGuildInvite-forever.zip
```

Full command list: [LazyGuildInvite/README.md](LazyGuildInvite/README.md)

## How to install in WowUp.io

1. Open **WowUp** 2.24.0 or newer and select **World of Warcraft: Forever**.
2. Go to **Get Addons** and click **Install from URL**.
3. Paste the GitHub repository URL to install from releases:

```
https://github.com/firehuge/WoW-Forever-AdOns
```

4. Click **Import**, then **Install**. WowUp looks for the Forever release zip (`*-forever.zip`) and keeps the addon updated from later GitHub releases.
5. To install only one addon from this multi-addon repo, paste that addon's `.zip` link instead.

WowUp GitHub installs need a published GitHub release. After the first `v0.1.0` tag, Install from URL can use the repository address above.

## Manual install

Download the addon's `.zip` from [Releases](https://github.com/firehuge/WoW-Forever-AdOns/releases), then extract it so the addon folder sits directly in:

`World of Warcraft/_forever_/Interface/AddOns/`

## Maintainer: Publish a Release

```bash
git tag v0.1.0 && git push origin v0.1.0
```

Or open the [release workflow](.github/workflows/release.yml) on GitHub Actions and click **Run workflow**. The workflow attaches `LazyFishing-<version>-forever.zip` with `LazyFishing/` at the zip root.
