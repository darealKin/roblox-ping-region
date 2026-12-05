-- VERSION: V1.0.0 (Created)
-- TYPE: Script
-- NAME: PingRegionServer
-- PLACE IN: ServerScriptService > PingRegion
-- Finds the server's region and echoes client ping requests.
-- In Studio the region is YOUR location (Studio runs the server on your PC).
--
-- WARNING: ping is measured by the CLIENT and is for DISPLAY ONLY.
-- This script never receives a ping value. Do not add server logic that trusts one.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage:WaitForChild("PingRegion"):WaitForChild("PingRegionConfig"))

local function dbg(...)
	if Config.DEBUG then
		print("[PingRegionServer]", ...)
	end
end

local remote = Instance.new("RemoteEvent")
remote.Name = Config.RemoteName
remote.Parent = ReplicatedStorage

-- Fallback: approximate server country from its UTC offset
local function guessRegion()
	local tz = os.date("%z")
	local hours = tonumber(tz:sub(2, 3)) or 0
	local minutes = tonumber(tz:sub(4, 5)) or 0
	local offset = hours + minutes / 60
	if tz:sub(1, 1) == "-" then
		offset = -offset
	end
	return Config.Regions[offset] or Config.Regions[math.floor(offset + 0.5)] or Config.UnknownRegion
end

local region = guessRegion()
workspace:SetAttribute(Config.RegionAttribute, region)
dbg("Timezone guess:", region)

-- Real lookup: "Region, Country" (repeats the country if there is no region)
if Config.LookupEnabled then
	task.spawn(function()
		local ok, data = pcall(function()
			return HttpService:JSONDecode(HttpService:GetAsync(Config.LookupUrl))
		end)

		if not ok or type(data) ~= "table" or not data[Config.LookupCountryField] then
			warn("[PingRegionServer] Location lookup failed, using timezone guess:", data)
			return
		end

		local country = tostring(data[Config.LookupCountryField])
		local area = data[Config.LookupRegionField]
		if not area or area == "" then
			area = country
		end

		region = tostring(area) .. ", " .. country
		workspace:SetAttribute(Config.RegionAttribute, region)
		dbg("Server location:", region)
	end)
end

local lastRequest = {}

remote.OnServerEvent:Connect(function(player, id)
	if type(id) ~= "number" then
		return
	end
	local now = os.clock()
	if lastRequest[player] and now - lastRequest[player] < Config.ServerCooldown then
		return
	end
	lastRequest[player] = now
	remote:FireClient(player, id, region)
end)

Players.PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
end)

dbg("Ready")
