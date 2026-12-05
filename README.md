# roblox-ping-region

A small HUD for Roblox games that shows the **server's region**, your **ping** and FPS in the top-right corner.

> **Ping is display only.** It is measured by the client. Never send it to the server and trust it (anti-cheat, lag compensation, matchmaking, rewards...). Exploiters can fake any value.

## Features
- Server region as `Region, Country`, with a UTC-offset guess if the lookup fails
- Round-trip ping, colored by quality
- FPS line (can be turned off)
- Optional add-on for a place version line
- Real `ScreenGui`, so you can restyle it in Studio
- One config module, debug logging toggle, per-player rate limit

There is **no region picker**: this shows where your server is, it does not let players choose or teleport.

## Install

Turn on **Game Settings > Security > Allow HTTP Requests** (needed for the region lookup).

### Rojo
```
git clone https://github.com/darealKin/roblox-ping-region
cd roblox-ping-region
rojo serve
```
Then connect from the Rojo plugin in Studio.

### .rbxmx
Insert `PingRegionSystem.rbxmx` into your place (right-click Workspace > Insert from File), then move things:

| From the inserted folder | Move to |
|---|---|
| `ReplicatedStorage > PingRegion` | `ReplicatedStorage` |
| `ServerScriptService > PingRegion` | `ServerScriptService` |
| `StarterPlayerScripts > PingRegion` | `StarterPlayer > StarterPlayerScripts` |
| `StarterGui > PingRegionHUD` | `StarterGui` |

Move the items listed on the left (not the wrapper folders), then delete what's left.

### Add-on: place version (optional)
Insert `addons/PingRegionVersion.rbxmx` and move the `PingRegionVersion` LocalScript (keep its `VersionLabel` child) to `StarterPlayer > StarterPlayerScripts`. This is the same for Rojo and `.rbxmx` installs. It shows `Version: v1234` under the other lines.

## Config
`ReplicatedStorage > PingRegion > PingRegionConfig`

| Option | Default | What it does |
|---|---|---|
| `DEBUG` | `false` | Print debug logs |
| `RemoteName` | `PingRegionRemote` | RemoteEvent created by the server |
| `GuiName` | `PingRegionHUD` | ScreenGui to drive |
| `RegionAttribute` | `ServerLocation` | Workspace attribute holding the region |
| `DisplayInterval` | `0.5` | Label/FPS refresh (s) |
| `PingInterval` | `2` | Time between pings (s) |
| `PingTimeout` | `5` | Forget unanswered pings after (s) |
| `ServerCooldown` | `0.5` | Server ignores faster requests (keep below `PingInterval`) |
| `ShowFPS` | `true` | Show the FPS line |
| `VersionPrefix` | `Version: v` | Text before the version (add-on only) |
| `PingGood` / `PingOkay` | `80` / `160` | Color thresholds (ms) |
| `Colors` | | `Unknown`, `Good`, `Okay`, `Bad` |
| `LookupEnabled` | `true` | Use the external lookup |
| `LookupUrl` | `https://ipconfig.io/json` | Lookup endpoint |
| `LookupCountryField` / `LookupRegionField` | `country` / `region_name` | JSON fields to read |
| `Regions` / `UnknownRegion` | | UTC-offset fallback names |

Clients can read the config, so **don't put API keys in it**. If your lookup service needs a key, keep it in a server-only place (for example Roblox Secrets) and change the server script.

## Usage
It runs by itself. To use the region in your own server script:
```lua
local function printRegion()
	print("This server is in:", workspace:GetAttribute("ServerLocation"))
end
workspace:GetAttributeChangedSignal("ServerLocation"):Connect(printRegion)
printRegion()
```
The first value is the timezone guess; it updates when the lookup finishes.

## External region detection
By default each server makes one request to [ipconfig.io](https://ipconfig.io), a third-party service this project does not control. It sees the Roblox **server's** IP address (not your players'). It can be rate limited, change or go offline, so check its terms before relying on it. Set `LookupEnabled = false` to skip it. The fallback is a rough guess and can be wrong. In Studio the region is your own location.

## Credits
Made by darealKin / **blacksea**.

## License
MIT, see [LICENSE](LICENSE).
