-- VERSION: V1.0.0 (Created)
-- TYPE: LocalScript
-- NAME: PingRegionClient
-- PLACE IN: StarterPlayer > StarterPlayerScripts > PingRegion
-- Shows server region, ping and FPS. The look lives in StarterGui > PingRegionHUD.
--
-- WARNING: ping is measured by the CLIENT and is for DISPLAY ONLY.
-- Never send it to the server and trust it (exploiters can fake any value).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("PingRegion"):WaitForChild("PingRegionConfig"))

local function dbg(...)
	if Config.DEBUG then
		print("[PingRegionClient]", ...)
	end
end

local remote = ReplicatedStorage:WaitForChild(Config.RemoteName)
local player = Players.LocalPlayer

local function findUI(parent, childName, timeout)
	local obj = parent:WaitForChild(childName, timeout or 10)
	if not obj then
		warn("[PingRegionClient] UI piece '" .. childName .. "' missing inside " .. parent:GetFullName())
	end
	return obj
end

local gui = findUI(player:WaitForChild("PlayerGui"), Config.GuiName, 60)
if not gui then return end
local container = findUI(gui, "Container")
if not container then return end
local regionLabel = findUI(container, "RegionLabel")
local pingLabel = findUI(container, "PingLabel")
local fpsLabel = findUI(container, "FPSLabel")
local versionLabel = findUI(container, "VersionLabel")
if not (regionLabel and pingLabel and fpsLabel and versionLabel) then return end

fpsLabel.Visible = Config.ShowFPS
versionLabel.Visible = Config.ShowVersion
versionLabel.Text = "Version: v" .. tostring(game.PlaceVersion)

-- FPS
local fps = 0
local frameCount = 0
local lastFpsUpdate = os.clock()

RunService.RenderStepped:Connect(function()
	frameCount += 1
	local now = os.clock()
	if now - lastFpsUpdate >= Config.DisplayInterval then
		fps = math.floor(frameCount / (now - lastFpsUpdate))
		frameCount = 0
		lastFpsUpdate = now
	end
end)

-- Ping (round trip, display only)
local serverRegion = "..."
local pingMs = nil
local pending = {} -- [id] = send time
local nextId = 0

remote.OnClientEvent:Connect(function(id, region)
	if type(region) == "string" then
		serverRegion = region
	end
	local sentAt = pending[id]
	if sentAt then
		pending[id] = nil
		pingMs = math.floor((os.clock() - sentAt) * 1000)
		dbg("ping", pingMs, "ms, region", serverRegion)
	end
end)

local function sendPing()
	local now = os.clock()
	for id, sentAt in pending do
		if now - sentAt > Config.PingTimeout then
			pending[id] = nil
			dbg("ping", id, "timed out")
		end
	end
	nextId += 1
	pending[nextId] = now
	remote:FireServer(nextId)
end

local function pingColor()
	if not pingMs then
		return Config.Colors.Unknown
	elseif pingMs < Config.PingGood then
		return Config.Colors.Good
	elseif pingMs < Config.PingOkay then
		return Config.Colors.Okay
	end
	return Config.Colors.Bad
end

task.spawn(function()
	while true do
		sendPing()
		task.wait(Config.PingInterval)
	end
end)

dbg("Ready")

while true do
	regionLabel.Text = "Server: " .. serverRegion
	pingLabel.Text = "Ping: " .. (pingMs and tostring(pingMs) or "--") .. " ms"
	pingLabel.TextColor3 = pingColor()
	fpsLabel.Text = "FPS: " .. tostring(fps)
	task.wait(Config.DisplayInterval)
end
