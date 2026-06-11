--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataTypes = require(ReplicatedStorage.Types.Data)

export type PlayerData = DataTypes.PlayerData & {

}

export type PlayerDataTemp = {
	loaded:boolean,
	joinedAt:number,
	Instance:Player
}

return {
	PlayerData = {
		cash = 0,
	} :: PlayerData
} 