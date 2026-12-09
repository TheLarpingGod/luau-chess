--!strict
--!optimize 2
--!native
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

-- Reused across calls to avoid per-call table allocations when callers omit out tables
local scratchPos = table.create(64) :: {number}
local scratchTypes = table.create(64) :: {Types.MoveName}

--Local Functions

local function GenMoves
	(team:BoardTypes.team, absP:number, name:BoardTypes.PieceName, piecesPos:{[number]:Types.Piece}, size:vector, isRTS:boolean, TDir:vector, movesPos:{number}, movesType:{Types.MoveName}): number
	local rawSizeX = size.x
	local sizeX, sizeY = rawSizeX*65536, size.y
	local maxDist = math.max(rawSizeX, sizeY)-1

	local tX = TDir.x
	local tY = TDir.y

	local absY = bit32.band(absP, 0xFFFF)
	local absX = absP-absY

	local count = 0
	for _, direction in Directions[name] do
		local addToListIfLegal = if isRTS and direction.type == "attack" then moveTypes["both"] else moveTypes[direction.type]
		local offX = absX + direction.offX
		local offY = absY + if direction.sideBased then direction.offY * tY else direction.offY

		if direction.recursive then
			local stepX = direction.stepX
			local stepY = direction.stepY
			if direction.sideBased then stepX *= tX; stepY *= tY end
			for _ = 1, maxDist do
				if offX < 1 or offY < 1 or offX > sizeX or offY > sizeY then break end
				local canContinue, newCount = addToListIfLegal(movesPos, movesType, count, piecesPos, offX+offY, team)
				count = newCount
				if canContinue then offX += stepX; offY += stepY
				else break end
			end
		elseif offX > 0 and offY > 0 and offX <= sizeX and offY <= sizeY then
			local _, newCount = addToListIfLegal(movesPos, movesType, count, piecesPos, offX+offY, team)
			count = newCount
		end
	end

	return count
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

function Board:GetLegalMoves(pieceId, rules, outPos, outTypes)
	local Piece = self.piecesId[pieceId]
	local name = Piece.name
	local team = Piece.team
	local pos = Piece.pos
	local piecesPos = self.piecesPos
	local TDir = TeamsDirections[team]

	local movesPos = outPos or scratchPos
	local movesType = outTypes or scratchTypes
	local count = GenMoves(team, pos, name, piecesPos, self.size, false, TDir, movesPos, movesType)
	if name == "p" then
		local dirY = TDir.y
		local y = bit32.band(pos, 0xFFFF)
		local enPassant = self.enPassant
		if y == 4.5 - 2.5 * dirY and y + 2 * dirY <= self.size.y and not piecesPos[pos + dirY] and not piecesPos[pos + 2 * dirY] then
			count += 1
			movesPos[count] = pos + 2 * dirY
			movesType[count] = "longP"
		elseif enPassant and (enPassant == pos + dirY - 65536 or enPassant == pos + dirY + 65536) then
			count += 1
			movesPos[count] = enPassant
			movesType[count] = enPassant - dirY
		end
	end
	return movesPos, movesType, count
end

function Board:GetNextTurn(teamCount:number)
	return MoveOrder[find(MoveOrder, self.turn) % teamCount + 1]
end

--Main
Board.__index = Board
return Board