--!strict
--local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerData = require(script.Parent.ServerData)
local DataTemplate = require(script.Parent.ServerData.Templates)
local Util = require(ReplicatedStorage.Services.Util)

--Data Stores
--local MainDataStore = DataStoreService:GetGlobalDataStore()

--Variables
local PlayersData = ServerData.PlayerData
local PlayersDataTemp = ServerData.PlayerDataTemp
local PlayersDataTemplate = DataTemplate.PlayerData :: {[string]:any}

local clock = os.clock
local deepClone = Util.deepClone

local DataLoader = {}

--Public Functions
function DataLoader.SaveData(id:number)
	if not PlayersDataTemp[id].loaded then return end
	
	--local PlayerData = PlayersData[id]
	
	print(PlayersData)
	
	--MainDataStore:SetAsync(id, PlayersData[id])
end

function DataLoader.LoadData(plr:Player): number
	local id = plr.UserId
	local startTime = clock()
	
	--MainDataStore:RemoveAsync(id)
	local LoadedData = deepClone(PlayersDataTemplate)--MainDataStore:GetAsync(id)
	
	if LoadedData then
		for key, value in PlayersDataTemplate do
			if not LoadedData[key] then
				LoadedData[key] = if type(value) == "table" then deepClone(value) else value
			end
		end
		PlayersData[id] = LoadedData
	else PlayersData[id] = deepClone(PlayersDataTemplate) end
	
	return clock() - startTime
end

return DataLoader