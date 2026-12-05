-- VERSION: V1.0.0 (Created)
-- TYPE: LocalScript
-- NAME: PingRegionVersion
-- PLACE IN: StarterPlayer > StarterPlayerScripts
-- Optional add-on: adds the place version under the ping HUD.
-- Needs the core system. Its VersionLabel child is the look, edit it in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("PingRegion"):WaitForChild("PingRegionConfig"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild(Config.GuiName, 60)
local container = gui and gui:WaitForChild("Container", 10)
local template = script:WaitForChild("VersionLabel", 10)
if not (container and template) then
	warn("[PingRegionVersion] HUD Container or VersionLabel missing")
	return
end

local label = template:Clone()
label.Text = Config.VersionPrefix .. tostring(game.PlaceVersion)
container.Size += UDim2.fromOffset(0, label.Size.Y.Offset + 2)
label.Parent = container

if Config.DEBUG then
	print("[PingRegionVersion] Added:", label.Text)
end
