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

-- Reused across calls to avoid per-call table allocations when callers omit out tables
local scratchPos = table.create(64) :: {number}
local scratchTypes = table.create(64) :: {Types.MoveName}

--Local Functions

local function GenMoves
	(team:BoardTypes.team, absP:number, name:BoardTypes.PieceName, occ:{Types.team | false}, size:vector, isRTS:boolean, TDir:vector, movesPos:{number}, movesType:{Types.MoveName}): number
	local sizeX, sizeY = size.x, size.y
	local maxDist = math.max(sizeX, sizeY) - 1
	local tX, tY = TDir.x, TDir.y
	local absY = absP % 65536
	local absX = (absP - absY) * (1 / 65536)

	local count = 0
	local dirs = Directions[name]
	for i = 1, #dirs do
		local direction = dirs[i]
		local typeId = direction.typeId
		if isRTS and typeId == 2 then typeId = 0 end
		local sideBased = direction.sideBased
		local ox = absX + direction.dx
		local oy = absY + if sideBased then direction.offY * tY else direction.offY

		if direction.recursive then
			local stepDx = direction.stepDx
			local stepDy = direction.stepY
			if sideBased then stepDx *= tX; stepDy *= tY end
			local idx = (oy - 1) * sizeX + ox
			local idxStep = stepDy * sizeX + stepDx
			local pos = ox * 65536 + oy
			local posStep = stepDx * 65536 + stepDy
			if typeId == 0 then
				for _ = 1, maxDist do
					if ox < 1 or oy < 1 or ox > sizeX or oy > sizeY then break end
					local targetTeam = occ[idx]
					if targetTeam then
						if targetTeam ~= team then
							count += 1; movesPos[count] = pos; movesType[count] = true
						end
						break
					end
					count += 1; movesPos[count] = pos; movesType[count] = true
					ox += stepDx; oy += stepDy; idx += idxStep; pos += posStep
				end
			elseif typeId == 1 then
				for _ = 1, maxDist do
					if ox < 1 or oy < 1 or ox > sizeX or oy > sizeY then break end
					if occ[idx] then break end
					count += 1; movesPos[count] = pos; movesType[count] = true
					ox += stepDx; oy += stepDy; idx += idxStep; pos += posStep
				end
			elseif ox > 0 and oy > 0 and ox <= sizeX and oy <= sizeY then
				local targetTeam = occ[idx]
				if targetTeam and targetTeam ~= team then
					count += 1; movesPos[count] = pos; movesType[count] = true
				end
			end
		elseif ox > 0 and oy > 0 and ox <= sizeX and oy <= sizeY then
			local targetTeam = occ[(oy - 1) * sizeX + ox]
			if (typeId == 0 and targetTeam ~= team) or (typeId == 1 and not targetTeam) or (typeId == 2 and targetTeam and targetTeam ~= team) then
				count += 1; movesPos[count] = ox * 65536 + oy; movesType[count] = true
			end
		end
	end

	return count
end

--Board
local Board = {} :: Types.BoardShared & {__index:Types.BoardShared}

function Board:ChangePiecePos(piece, target)
	local oldPos = piece.pos
	local sizeX = self.size.x
	self.piecesPos[oldPos] = nil
	self.piecesPos[target] = piece
	self.occ[(oldPos % 65536 - 1) * sizeX + oldPos // 65536] = false
	self.occ[(target % 65536 - 1) * sizeX + target // 65536] = piece.team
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
	self.occ[(pos % 65536 - 1) * self.size.x + pos // 65536] = false
	self.piecesId[id] = nil
end

function Board:GetLegalMoves(pieceId, rules, outPos, outTypes)
	local Piece = self.piecesId[pieceId]
	local name = Piece.name
	local team = Piece.team
	local pos = Piece.pos
	local occ = self.occ
	local size = self.size
	local TDir = TeamsDirections[team]

	local movesPos = outPos or scratchPos
	local movesType = outTypes or scratchTypes
	local count = GenMoves(team, pos, name, occ, size, false, TDir, movesPos, movesType)
	if name == "p" then
		local dirY = TDir.y
		local y = pos % 65536
		local enPassant = self.enPassant
		if y == 4.5 - 2.5 * dirY and y + 2 * dirY <= size.y then
			local sizeX = size.x
			local idx = (y - 1) * sizeX + (pos - y) * (1 / 65536)
			local stepIdx = dirY * sizeX
			if not occ[idx + stepIdx] and not occ[idx + 2 * stepIdx] then
				count += 1
				movesPos[count] = pos + 2 * dirY
				movesType[count] = "longP"
			end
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