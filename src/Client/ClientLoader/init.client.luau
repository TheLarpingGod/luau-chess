--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local plr = Players.LocalPlayer :: Player

if not game:IsLoaded() then	game.Loaded:Wait() end

local LocalData = require(script.LocalData)
local LoadedIn: number

local RegisteredRemotesFolder = ReplicatedStorage:FindFirstChild("Packets")
if not RegisteredRemotesFolder then task.defer(plr.Kick, plr, "An error occurred during loading, Please use different server."); error("No packets folder") end

local RegisteredRemotes = {} :: {[string]: BaseRemoteEvent}
LocalData.PlrData, LoadedIn = (plr:WaitForChild("LoadClient") :: RemoteFunction):InvokeServer()

do
	local RoundPrecision = 1000000000
	print(`Client loaded in {math.round(LoadedIn*RoundPrecision)/RoundPrecision} seconds`)
end

task.wait()
for i, remote:BaseRemoteEvent in RegisteredRemotesFolder:GetChildren() do
	RegisteredRemotes[remote.Name] = remote
end

require(script.NetworkClient).Start(RegisteredRemotes)
require(script.ClientMain)