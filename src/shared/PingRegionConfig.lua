-- VERSION: V1.0.0 (Created)
-- TYPE: ModuleScript
-- NAME: PingRegionConfig
-- PLACE IN: ReplicatedStorage > PingRegion
-- All settings for the ping + server region HUD live here.
--
-- WARNING: ping is measured by the CLIENT and is for DISPLAY ONLY.
-- Never send it to the server and trust it (exploiters can fake any value).
--
-- Clients can read this module, so never put API keys or other secrets in it.

return {
	-- Print debug logs (server and client)
	DEBUG = false,

	-- Names
	RemoteName = "PingRegionRemote", -- RemoteEvent the server creates in ReplicatedStorage
	GuiName = "PingRegionHUD", -- ScreenGui in StarterGui
	RegionAttribute = "ServerLocation", -- workspace attribute holding the server region

	-- Update rates (seconds)
	DisplayInterval = 0.5, -- how often the labels and FPS refresh
	PingInterval = 2, -- how often a ping is sent
	PingTimeout = 5, -- unanswered pings are forgotten after this
	ServerCooldown = 0.5, -- server ignores faster requests (keep below PingInterval)

	-- Optional HUD lines
	ShowFPS = true,

	-- Version add-on (only used if PingRegionVersion is installed)
	VersionPrefix = "Version: v", -- followed by game.PlaceVersion

	-- Ping thresholds (ms): below Good = good, below Okay = okay, otherwise bad
	PingGood = 80,
	PingOkay = 160,
	Colors = {
		Unknown = Color3.fromRGB(180, 180, 180),
		Good = Color3.fromRGB(80, 255, 120),
		Okay = Color3.fromRGB(255, 200, 60),
		Bad = Color3.fromRGB(255, 80, 80),
	},

	-- Server region lookup (needs Game Settings > Security > Allow HTTP Requests)
	LookupEnabled = true,
	LookupUrl = "https://ipconfig.io/json", -- external service, no key needed
	LookupCountryField = "country",
	LookupRegionField = "region_name",

	-- Fallback when the lookup is off or fails: rough guess from the server's UTC offset (hours)
	UnknownRegion = "Unknown",
	Regions = {
		[-12] = "United States", [-11] = "United States", [-10] = "United States",
		[-9] = "United States", [-8] = "United States", [-7] = "United States",
		[-6] = "United States", [-5] = "United States", [-4] = "Canada",
		[-3] = "Brazil", [-2] = "Brazil", [-1] = "Portugal",
		[0] = "United Kingdom",
		[1] = "Germany", [2] = "Finland", [3] = "Russia",
		[3.5] = "Iran", [4] = "UAE", [4.5] = "Iran",
		[5] = "Pakistan", [5.5] = "India",
		[5.75] = "Nepal", [6] = "Bangladesh", [6.5] = "Myanmar",
		[7] = "Thailand", [8] = "Singapore", [9] = "Japan",
		[9.5] = "Australia", [10] = "Australia", [11] = "Australia",
		[12] = "New Zealand",
	},
}
