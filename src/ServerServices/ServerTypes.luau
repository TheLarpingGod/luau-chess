local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local Match = require(ReplicatedStorage.Types.Match)

export type Board = {
	n:number,
	
	--Methods
	AddPiece:(self:Board, name:BoardTypes.PieceName, pos:number, team:BoardTypes.team) -> ()
} & BoardTypes.BoardShared

export type Match = {
    Board:Board,
	ServerInfo:{[string]:any}
} & Match.Match

return nil