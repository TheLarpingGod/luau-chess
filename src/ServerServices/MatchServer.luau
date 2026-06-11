--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local NetworkServer = require(script.Parent.NetworkServer)
local ServerData = require(script.Parent.ServerData)
local ServerTypes = require(script.Parent.ServerTypes)

--Variables
--local MatchesDataStore = game:GetService("DataStoreService"):GetDataStore("Matches")

local format = string.format
local getNow = DateTime.now
local rand = math.random

local PieceString = ";%d|%s|%d|%s"
local Chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

local PlayerDataTemp = ServerData.PlayerDataTemp
local OngoingMathes = ServerData.OngoingMathes

local MatchService = {}

local function FireAllMatchPlrs(Match:ServerTypes.Match, PacketName:string, ...:any)
    local plrs = {}
    for id, plr in Match.Players do
        local plrDataTemp = PlayerDataTemp[id]
        if plrDataTemp then plrs[id] = plrDataTemp.Instance end
    end
    NetworkServer.FireMultipleClients(PacketName, plrs, Match.Id, ...)
end

local function GenerateMId():string
	local now = getNow()
	local id = now:FormatUniversalTime(`YYMMDDHHmmss`,"en-us")
	for i = 1, 2 do
		local r = rand(#Chars)
		id ..= Chars:sub(r, r)
	end
    id ..= now:FormatUniversalTime(`SSS`,"en-us")
    for i = 1, 2 do
		local r = rand(#Chars)
		id ..= Chars:sub(r, r)
	end
	return id
end
--Public Functions

function MatchService.EndMatch(Match:ServerTypes.Match)
    --MatchesDataStore:SetAsync(Match.Id, Result)
    OngoingMathes[Match.Id] = nil
    FireAllMatchPlrs(Match, "EndMatch", {})
end

function MatchService.RemovePiece(Match:ServerTypes.Match, PId:number)
    print(Match.Board.piecesId[PId])
	Match.Board:RemovePiece(PId)
	FireAllMatchPlrs(Match, "RemovePiece", PId)
end

function MatchService.MakeMove(Match:ServerTypes.Match, PId:number, pos:number, moveName:BoardTypes.MoveName) 
	local Board = Match.Board
	local piece = Board.piecesId[PId]

    local targetPiece = Board.piecesPos[pos]
    if targetPiece then
        if targetPiece.name == "k" then
            MatchService.EndMatch(Match)
            return
        end
        MatchService.RemovePiece(Match, targetPiece.id)
    elseif Board.enPassant == pos then
        MatchService.RemovePiece(Match, Board.piecesPos[(moveName::number)].id)
    end
	Board:DoMove(piece, pos, moveName)

    Board.turn = Board:GetNextTurn(2)

	FireAllMatchPlrs(Match, "Move", PId, pos, moveName)
end

function MatchService.new(
    Players:{[BoardTypes.team]:Player}, Rules:BoardTypes.Rules, Board:ServerTypes.Board, ServerOnlyInfo:{[string]:any}?
)
    local id = GenerateMId()
    local self = {} :: ServerTypes.Match
    self.Id = id
    self.Board = Board
    self.Rules = Rules
    self.Players = {}
    self.ServerInfo = ServerOnlyInfo or {}

    for team, plr in Players do
        self.Players[plr.UserId] = {
            Team = team
        }
    end

    OngoingMathes[id] = self

    --Sending to clients
    local PiecesString = ""
    for i, p in Board.piecesId do
        PiecesString..= format(PieceString, i, p.name, p.pos, p.team)
    end
    PiecesString = PiecesString:sub(2)

    local plrs = {}
    for i, plr in Players do
        table.insert(plrs, plr)
    end

    if Rules.Players == 1 then
        NetworkServer.FireClient("Match", plrs[1], id, Rules, PiecesString, Board.turn, Board.size.x, Board.size.y)
    else
        NetworkServer.FireMultipleClients("Match", plrs, id, Rules, PiecesString, Board.turn, Board.size.x, Board.size.y)
    end
end

return MatchService