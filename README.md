# WoW-Forever-AdOns

World of Warcraft: Forever addons for the `_forever_` client (game version 1.60.1, Interface 16001). Forever uses Classic Azeroth content on the Mainline client engine.

Each addon lives in its own sibling folder so this repository can hold more addons later.

## Addons

| Addon | Folder | Summary |
| --- | --- | --- |
| [LazyFishing](LazyFishing/README.md) | `LazyFishing/` | `/fish` toggle, Spacebar 1-button fishing, automatic pole swap, and combat weapon restore |

## Install with WowUp.io

WowUp can install and auto-update these addons from this GitHub repository after a release is published.

1. Install [WowUp](https://wowup.io/) 2.24 or newer and point it at your `_forever_` client.
2. Open **Get Addons → Install from URL**.
3. Paste:

```
https://github.com/firehuge/WoW-Forever-AdOns
```

4. Install the Forever package. WowUp looks for a release zip whose name ends in `-forever.zip`, for example `LazyFishing-0.1.0-forever.zip`.
5. Restart the game client (a `/reload` is not enough for a new install).

WowUp will offer updates when a newer GitHub release is published.

### Manual install

Download the latest `*-forever.zip` from [Releases](https://github.com/firehuge/WoW-Forever-AdOns/releases), then extract it so the addon folder sits directly in:

`World of Warcraft/_forever_/Interface/AddOns/`

Do not leave an extra wrapper folder around `LazyFishing/`.

## Cutting a release

Push a tag such as `v0.1.0` or `lazyfishing-v0.1.0`. The [release workflow](.github/workflows/release.yml) builds `LazyFishing-<version>-forever.zip` with `LazyFishing/` at the zip root and attaches it to the GitHub release. You can also run the workflow manually from the Actions tab.

## LazyFishing quick start

1. Learn Fishing and put a fishing pole in your bags.
2. Type `/fish` to enter Fishing Mode. Your combat weapons are saved and the best pole is equipped.
3. Press **Spacebar** to apply a lure if needed and cast. When the bobber splashes, press **Spacebar** again to reel.
4. Type `/fish` again to restore your combat weapons and normal Spacebar jump.

See [LazyFishing/README.md](LazyFishing/README.md) for the full command list.
