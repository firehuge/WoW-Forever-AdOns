# LazyChat

Compact chat-tab bar for **World of Warcraft: Forever** (1.60.1, Interface 16001).

LazyChat sits directly above the default **General** and **Combat Log** tabs. Click a button to open chat already switched to that channel. Draft text stays in the edit box if chat was already open.

## Commands

| Command | What it does |
| --- | --- |
| `/lc`, `/lazychat`, `/chatbar` | Open the options popover |
| `/lc options` | Open the options popover |
| `/lc lock` | Lock the bar in place |
| `/lc unlock` | Unlock the bar so you can drag it |
| `/lc reset` | Snap the bar back above General and Combat Log |
| `/lc hide` | Hide the bar |
| `/lc show` | Show the bar |
| `/lc minimap` | Show or hide the minimap button |
| `/lc minimap reset` | Restore the default minimap rim position |
| `/lc help` | Show command help |

The circular minimap button sits on the minimap rim. Left-click opens or closes the options popover. Right-click shows or hides the chat tab bar. Drag the button around the rim to reposition it.

Right-click any LazyChat button to open the same options popover. From there you can show or hide individual buttons, always show Officer, change scale, and lock, unlock, or reset the bar.

## Buttons

Buttons appear in this order:

1. **Say** (`/s`) — Common / Say
2. **Gen** — General, using the live channel number from `GetChannelList()`
3. **Trade** — Trade, dimmed outside a city or when you are not joined
4. **LFG** — LookingForGroup, dimmed when you are not joined
5. **Party** (`/p`) — dimmed while solo
6. **Raid** (`/ra`) — switches to Instance (`/i`) in an instance group without a raid, dimmed when unavailable
7. **Guild** (`/g`) — dimmed when you are not in a guild
8. **Yell** (`/y`)
9. **Reply** (`/r`) — replies to the last whisper
10. **Off** (`/o`) — hidden unless you can speak in officer chat, or you enable it in options

Unavailable buttons stay visible but dimmed. Clicking one prints a short explanation instead of throwing an error.

The General tooltip shows the live channel number and your current zone. The bar highlights the channel that matches the open chat edit box.

## Placement

By default the bar is locked and anchored flush with the left edge of the General tab, about 2 pixels above the General / Combat Log row. It does not cover those tabs.

- `/lc unlock` lets you drag the bar anywhere
- `/lc lock` keeps it where you left it
- `/lc reset` returns it to the default spot above the chat tabs

Position, scale, lock state, and button visibility are saved in `LazyChatDB`.

## Forever chat APIs

LazyChat uses Forever / Mainline 12.1 chat helpers when they exist: `ChatFrameUtil.OpenChat`, `ChatFrameUtil.ChooseBoxForSend`, `ChatFrameUtil.ActivateChat`, and the edit-box methods `SetChatType`, `SetChannelTarget`, `SetTellTarget`, and `UpdateHeader`. If a `ChatFrameUtil` function is missing, it falls back to `ChatFrame_OpenChat`, `ChatEdit_ChooseBoxForSend`, `ChatEdit_ActivateChat`, and `ChatEdit_UpdateHeader`.

It never puts a slash command into the edit box to change channels, so switching stays taint-safe and does not wipe a draft you already typed.

Live channel numbers come from `GetChannelList()`. Officer visibility uses `C_GuildInfo.CanSpeakInOfficerChat` when the client exposes it, then guild rank speak flags.

## Manual install

Copy the `LazyChat` folder into:

`World of Warcraft/_forever_/Interface/AddOns/`

The folder must contain `LazyChat.toc`. Restart the client after installing.

WowUp link:

```
https://github.com/firehuge/WoW-Forever-AdOns/releases/latest/download/LazyChat-forever.zip
```
