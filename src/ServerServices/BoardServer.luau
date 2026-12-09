--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local ServerStorage = game:GetService("ServerStorage")

--Dependencies
local BoardService = setmetatable({}, require(ReplicatedStorage.Services.BoardShared))
local ServerTypes = require(script.Parent.ServerTypes)
local BoardClassShared = require(ReplicatedStorage.Classes.Board.BoardClass)
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)

--Types
type Board = ServerTypes.Board

--Variables
local BoardClass = setmetatable(BoardClassShared, {}) :: Board & {__index:Board}

local function loadLine(self:Board, line:string, y:number)
	local x = 1
	for i, char in line:split("") do
		local offset = tonumber(char)
		if offset then x += offset
		else self:AddPiece(char, x*65536+y, if char:lower() == char then "b" else "w"); x+=1 end
	end
end

--Board

function BoardClass:AddPiece(name, pos, team)
	local piece = {} :: BoardTypes.Piece
	piece.pos = pos
	piece.name = name:lower()
	piece.team = team
	piece.id = self.n

	self.piecesId[self.n] = piece
	self.piecesPos[pos] = piece
	self.occ[(pos % 65536 - 1) * self.size.x + pos // 65536] = team
	self.n += 1
end

--Public Functions
function BoardService.fromFEN(FEN:string) 
	local data = FEN:split(" ")
	local self = {} :: ServerTypes.Board
	setmetatable(self, BoardClass) 

	self.piecesId = {}
	self.piecesPos = {}	
	self.occ = table.create(64, false) :: {BoardTypes.team | false}
	
	self.n = 1
	self.turn = data[2]
	self.castling = {w = {k=false,q=false}, b = {k=false,q=false}}
	for _, v in data[3]:split("") do self.castling[if v:lower()== v then "b" else "w"][v:lower()] = true end
	self.enPassant = nil--data[4]
	--self.halfmoveClock = tonumber(data[5]) or 1
	self.totalMoves = tonumber(data[6]) or 1
	self.size = vector.create(8,8)

	for y, line in data[1]:split("/") do
		loadLine(self, line:reverse(), 9-y)
	end
	return self
end

--Main
BoardClass.__index = BoardClass
return BoardService