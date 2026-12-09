--Services
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

--Dependencies
local NetworkServer = require(ServerStorage.Services.NetworkServer)
local DataLoader = require(ServerStorage.Services.DataLoader)
local ServerData = require(ServerStorage.Services.ServerData)
local ServerDataTemplates = require(ServerStorage.Services.ServerData.Templates)

--Registering Packets
NetworkServer.RegisterPacket("Match")

NetworkServer.RegisterPacket("Move")

NetworkServer.RegisterPacket("RemovePiece")

NetworkServer.RegisterPacket("EndMatch")

--Variables

local LoadTimes = {} :: {[number]:number?}

local function SendDataToNewPlayer(plr:Player)
	local id = plr.UserId
	local LoadClient = plr:FindFirstChild("LoadClient") :: RemoteFunction
	local LoadedIn = LoadTimes[id]
	
	LoadTimes[id] = nil
	ServerData.PlayerDataTemp[id].loaded = true

	task.defer(LoadClient.Destroy, LoadClient)
	return ServerData.PlayerData[id], LoadedIn
end

--Main
NetworkServer.Start()

Players.PlayerAdded:Connect(function(plr)
	local success, result = pcall(DataLoader.LoadData, plr)
	
	if not success then plr:Kick("Unable to load data. Please use another server."); error(result); return end
	
	local id = plr.UserId
	ServerData.PlayerDataTemp[id] = {
		loaded = false,
		joinedAt = time(),
		Instance = plr
	} :: ServerDataTemplates.PlayerDataTemp
	
	LoadTimes[id] = result
	
	local LoadClient = Instance.new("RemoteFunction")
	LoadClient.Name = "LoadClient"
	LoadClient.OnServerInvoke = SendDataToNewPlayer
	LoadClient.Parent = plr
end)

Players.PlayerRemoving:Connect(function(plr)
	local id = plr.UserId
	DataLoader.SaveData(id)
	ServerData.PlayerData[id] = nil
	ServerData.PlayerDataTemp[id] = nil
end)

require(script.Parent.ServerMain)