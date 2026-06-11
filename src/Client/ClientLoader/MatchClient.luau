--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local plr = game:GetService("Players").LocalPlayer

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local LocalData = require(Client.LocalData)
local BoardClient = require(Client.BoardClient)

local MatchClient = {}

function MatchClient.fromServerData(MId:string, rules:BoardTypes.Rules, ...)
    print(MId)
    local Board = BoardClient.new(...)

    LocalData.Matches[MId] = {
        Id = MId,
        Board = Board,
        Players = {},
        MoveHistory = {},
        Rules = rules
    }


    Board:Render3D():SetAttribute("MId", MId)
end

function MatchClient.EndMatch(MId:string)
    local Match = LocalData.Matches[MId]
    if not Match then error("Client Desync") end

    local BoardHighlights = workspace:FindFirstChild("Board Highlights")
    if BoardHighlights then BoardHighlights:ClearAllChildren() else plr:Kick() end

    local Board = Match.Board
    if Board.Model then Board.Model:Destroy() end

    LocalData.Matches[MId] = nil
end

function MatchClient.OnMove(MId:string, PId:number, target:number, moveName:BoardTypes.MoveName)
    local Match = LocalData.Matches[MId]
    if not Match then error("Client Desync") end

    if Match.Board.enPassant == target then
        warn("yooooo")
    end

    Match.Board:MakeMove(PId, target, moveName)
end

function MatchClient.RemovePiece(MId:string, PId:number)
    local Match = LocalData.Matches[MId]
    if not Match then error("Client Desync") end

    Match.Board:DestroyPiece(PId)
end 

return MatchClient