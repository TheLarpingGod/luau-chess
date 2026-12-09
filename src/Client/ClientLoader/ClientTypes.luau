local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local Match = require(ReplicatedStorage.Types.Match)

export type Board = typeof(setmetatable({} :: {
    --Properties--
    Model:Model?,
    GUI:unknown?,
    SelectedPiece:number?,
    CanMoveTo:{[number]:BoardTypes.MoveName},

    --Methods
    MakeMove:(self:Board, PId:number, target:number, type:BoardTypes.MoveName) -> (),
    DestroyPiece:(self:Board, PId:number) -> (),
    Render3D:(self:Board) -> Model,
    AddPiece:(self:Board, PId:number, name:BoardTypes.PieceName, team:BoardTypes.team, pos:number) -> (),
    RenderPiece:(self:Board, Piece:BoardTypes.Piece, PId:number, SkinFolder:Folder?) -> (),
    SelectSquare:(self:Board, pos:number, Match:Match) -> (),
}, {} :: BoardTypes.BoardShared)) & BoardTypes.BoardShared

export type Match = Match.Match & {
    Board:Board
}

return nil