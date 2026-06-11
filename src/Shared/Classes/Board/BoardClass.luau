--!strict
--Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Dependencies
local BoardShared = require(ReplicatedStorage.Services.BoardShared)
local Types = require(ReplicatedStorage.Types.BoardTypes)
local PieceMoves = require(script.Parent.DefaultMoves)
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)

--Variables
local TeamsDirections = BoardShared.TeamsDirections

local MoveOrder = {
	"w",
	"b",
	"r",
	"B"
} :: {Types.team}

local find = table.find :: <V>({V}, V, number?) -> number

local Directions = PieceMoves.Directions
local moveTypes = PieceMoves.moveTypes

--Local Functions

@native
local function GenMoves
	(team:BoardTypes.team, absP:number, name:BoardTypes.PieceName, piecesPos:{Types.Piece}, size:vector, isRTS:boolean, TDir:vector)
	local sizeX, sizeY = size.x*65536, size.y
	local maxDist = math.max(sizeX, sizeY)-1

	local tX = TDir.x
	local tY = TDir.y

	local absY = absP%65536
	local absX = absP-absY
	
	local moves = {}
	for _, direction in Directions[name] do
		local dtype = direction.type
		local addToListIfLegal = if isRTS and dtype == "attack" then moveTypes["both"] else moveTypes[dtype]
		local offX = absX + direction.offX
		local offY = absY + if direction.sideBased then direction.offY * tY else direction.offY
		
		if direction.recursive then
			local stepX = direction.stepX
			local stepY = direction.stepY
			if direction.sideBased then stepX *= tX; stepY *= tY end
			for i = 1, maxDist do
				if offX < 1 or offY < 1 or offX > sizeX or offY > sizeY then break end
				if addToListIfLegal(moves, piecesPos, offX+offY, team) then offX += stepX; offY += stepY
				else break end
			end
		elseif offX > 0 and offY > 0 and offX <= sizeX and offY <= sizeY then
			addToListIfLegal(moves, piecesPos, offX+offY, team)
		end
	end
	
	return moves
end

--Board
local Board = {} :: Types.BoardShared & {__index:Types.BoardShared}

function Board:ChangePiecePos(piece, target)
	self.piecesPos[piece.pos] = nil
	self.piecesPos[target] = piece
	piece.pos = target
end

do
local ChangePiecePos = Board.ChangePiecePos

function Board:DoMove(piece, target, move:BoardTypes.MoveName)
	if move == "longP" then
		self.enPassant = target - TeamsDirections[piece.team].y
	else
		self.enPassant = nil
	end
	ChangePiecePos(self, piece, target)
end end



function Board:RemovePiece(id:number)
	local piece = self.piecesId[id]
	local pos = piece.pos
	self.piecesPos[pos] = nil
	self.piecesId[id] = nil
end

function Board:GetLegalMoves(pieceId, rules)
	local Piece = self.piecesId[pieceId]
	local name = Piece.name
	local team = Piece.team
	local pos = Piece.pos
	local piecesPos = self.piecesPos
	local TDir = TeamsDirections[team]

	local semiLegalMoves = GenMoves(team, pos, name, piecesPos, self.size, false, TDir)
	if name == "p" then
		local dirY = TDir.y
		if pos%65536 == 4.5 - 2.5 * dirY and semiLegalMoves[pos+1*dirY] and not piecesPos[pos+2*dirY] then
			semiLegalMoves[pos+2*dirY] = "longP"
		elseif self.enPassant and (self.enPassant == pos+dirY-65536 or self.enPassant == pos+dirY+65536) then
			semiLegalMoves[self.enPassant] = self.enPassant-dirY
		end
	end
	return semiLegalMoves
end

function Board:GetNextTurn(teamCount:number)
	return MoveOrder[find(MoveOrder, self.turn) % teamCount + 1]
end

--Main
Board.__index = Board
return Board