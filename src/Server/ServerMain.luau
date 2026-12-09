--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local BoardServer = require(ServerStorage.Services.BoardServer)
local MatchServer = require(ServerStorage.Services.MatchServer)
local NetworkServer = require(ServerStorage.Services.NetworkServer)
local ServerData = require(ServerStorage.Services.ServerData)

--Variables
local OngoingMatches = ServerData.OngoingMatches

--Main
NetworkServer.BindToPacket("Move", function(PlrInstance:Player, MId:string, PId:number, pos:number, moveName:BoardTypes.MoveName)
    --Validating Request
    local Match = OngoingMatches[MId]
    if not Match then PlrInstance:Kick("Malformed request");error('Malformed "Move" request (MId)',0) end

    local plr = Match.Players[PlrInstance.UserId]
    if not plr then PlrInstance:Kick("Invalid team assignment");error("Player is not assigned to this match",0) end

    local Board = Match.Board
    local Piece = Board.piecesId[PId]
    if not Piece then PlrInstance:Kick("Malformed request");error('Malformed "Move" request (PId)',0) end

    local rules = Match.Rules

    if rules.Players > 1 and plr.Team ~= Piece.team then
        PlrInstance:Kick("Unauthorized action");error('Requested to move a piece from different team',0)
    end
    
    if not rules.NoTurns and Board.turn ~= Piece.team then
        --TODO: Add to premove queue
        return
    end

    if type(pos) ~= "number" then PlrInstance:Kick("Malformed request"); error('Malformed "Move" request (pos)',0) end
    
    --TODO: Validate if move even legal

    MatchServer.MakeMove(Match, PId, pos, moveName)
end)

--testing
local plr = game:GetService("Players").PlayerAdded:Wait()

task.wait(2)

MatchServer.new({b=plr,w=plr},{Players = 1},BoardServer.fromFEN("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"))

return nil