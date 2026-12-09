--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--Dependencies
local BoardServiceShared = require(ReplicatedStorage.Services.BoardShared)
local ClientTypes = require(script.Parent.ClientTypes)
local NetworkClient = require(script.Parent.NetworkClient)
local _BoardClass = require(ReplicatedStorage.Classes.Board.BoardClass)
local Util = require(ReplicatedStorage.Services.Util)
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)

--Variables
local BoardClass = _BoardClass :: ClientTypes.Board & {__index:ClientTypes.Board}
local BoardService = {}

local Tiles = {} :: {Part}

local TeamColors = {
    w = Color3.fromRGB(170, 160, 160),
    b = Color3.fromRGB(58, 60, 67)
} :: {[BoardTypes.team]: Color3}

local CF = CFrame.new

local PieceSkins = ReplicatedStorage:FindFirstChild("PieceModels") :: Folder?

local Highlights3D = Instance.new("Folder")
local SquareHighlightCircle = Instance.fromExisting(Util.Part)
local SquareHighlightPart = Instance.fromExisting(Util.Part)

local SetPieceModelPosition:(model:BasePart, pos:number, team:BoardTypes.team) -> ()
do
    local halfPi = math.pi/2
    local CFAngles = CFrame.Angles
    local teamDirs = BoardServiceShared.TeamsDirections

    SetPieceModelPosition = function(model, pos, team)
        local x = pos//65536
        model:PivotTo(CF(x*2, 3+model.Size.Y*.5, (pos-x*65536)*2) * CFAngles(0, halfPi - halfPi*teamDirs[team].y, 0))
    end
end

local function CreateFallbackPiece(name:BoardTypes.PieceName, team:BoardTypes.team): BasePart
    local part = Instance.fromExisting(Util.Part)
    part.Size = Vector3.new(1.2, 1.4, 1.2)
    part.Material = Enum.Material.SmoothPlastic

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromScale(1.4, 1.4)
    billboard.StudsOffset = Vector3.new(0, 0.1, 0)
    billboard.AlwaysOnTop = false
    billboard.MaxDistance = 120
    billboard.Parent = part

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Text = string.upper(name)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = if team == "w" then Color3.fromRGB(25, 25, 25) else Color3.fromRGB(240, 240, 240)
    label.Parent = billboard

    return part
end


--Board Class Functions

function BoardClass:DestroyPiece(PId:number)
    self:RemovePiece(PId)
    local Model = self.Model
    if Model then
        local PieceModel = Model:FindFirstChild(tostring(PId)) :: BasePart?
        if not PieceModel then error("Client Desync, no model found") end
        PieceModel:Destroy()
    end
end

function BoardClass:MakeMove(PId, target, type:BoardTypes.MoveName)
    --TODO: Make actual animation
    local x = target//65536
	local y = target-x*65536
    self:DoMove(self.piecesId[PId], target, type)

    local Model = self.Model
    if Model then
        local PieceModel = Model:FindFirstChild(tostring(PId)) :: BasePart?
        if not PieceModel then error("Client Desync, no model found") end

        PieceModel.Position = Vector3.new(x*2, 3+PieceModel.Size.Y/2, y*2)
    end
end

function BoardClass:AddPiece(id, name, team, pos)
    local Piece = {
        name = name,
        team = team,
        pos = pos
    } :: BoardTypes.Piece

    self.piecesId[id] = Piece
    self.piecesPos[pos] = Piece
    self.occ[(pos % 65536 - 1) * self.size.x + pos // 65536] = team
end

function BoardClass:RenderPiece(Piece:BoardTypes.Piece, id:number, SkinPack:Folder?)
    local name = Piece.name
    local team = Piece.team
    if self.Model then
        local template = if SkinPack then SkinPack:FindFirstChild(name) :: BasePart? else nil
        local PieceModel: BasePart = if template then template:Clone() else CreateFallbackPiece(name, team)
        SetPieceModelPosition(PieceModel, Piece.pos, team)
        PieceModel.Name = tostring(id)
        PieceModel.Color = TeamColors[team]
        PieceModel.Parent = self.Model
    end
end

function BoardClass:SelectSquare(pos:number, Match:ClientTypes.Match)
    Highlights3D:ClearAllChildren()

    local Piece = self.piecesPos[pos]
    local LegalSquares = self.CanMoveTo

    if LegalSquares[pos] then -- Make Move
        NetworkClient.FireServer("Move", Match.Id, self.SelectedPiece, pos, LegalSquares[pos])
    elseif Piece then
        self.SelectedPiece = Piece.id
        local legalPositions, legalTypes, moveCount = self:GetLegalMoves(Piece.id, Match.Rules)
        local Model = self.Model
        table.clear(LegalSquares)
        for i = 1, moveCount do
            local targetPos = legalPositions[i]
            LegalSquares[targetPos] = legalTypes[i]
            local x = targetPos//65536
            local y = targetPos-x*65536
            if Model then
                local HighlightCircle = Instance.fromExisting(SquareHighlightCircle)
                HighlightCircle.Position = Vector3.new(x*2, 3.1, y*2)
                HighlightCircle.Parent = Highlights3D

                local HighlightPart = Instance.fromExisting(SquareHighlightPart)
                HighlightPart.Position = Vector3.new(x*2, 2.9, y*2)
                HighlightPart.Parent = Highlights3D
            end
        end
    end
end

function BoardClass:Render3D()
    if self.Model then
        self.Model:ClearAllChildren()
    else
        local newModel = Instance.new("Model")
        newModel.Parent = workspace

        self.Model = newModel
    end

    local size = self.size
    local currentModel = self.Model :: Model
    
    local i = 0
    for y = 1, size.y do
        for x = 1, size.x do
            i += 1
            local Tile = Instance.fromExisting(Tiles[i%2])
            Tile.Position = Vector3.new(x*2, 2.9, y*2)
            Tile.Parent = currentModel
            Tile.Name = tostring(x*65536+y)
        end
        i += 1
    end

    local skin = if PieceSkins then PieceSkins:FindFirstChild("Evil Doodles") :: Folder? else nil
    for id, Piece in self.piecesId do
        self:RenderPiece(Piece, id, skin)
    end
    return currentModel
end

--Public Functions

function BoardService.new(PiecesString:string, turn:string, sizeX:number, SizeY:number)
    local self = {} :: ClientTypes.Board
    setmetatable(self, BoardClass)

    self.turn = turn
    self.size = vector.create(sizeX, SizeY)

    local PiecesIds = {} :: {[number]:BoardTypes.Piece}
    local PiecesPos = {} :: {[number]:BoardTypes.Piece}
    local occ = table.create(sizeX * SizeY, false) :: {BoardTypes.team | false}

    for _, PieceString in PiecesString:split(";") do
        local PieceData = PieceString:split("|")
        local id = tonumber(PieceData[1]) :: number
        local name = PieceData[2] :: BoardTypes.PieceName

        local Piece = {} :: BoardTypes.Piece
        Piece.name = name
        local team = PieceData[4] :: BoardTypes.team
        Piece.team = team
        local pos = tonumber(PieceData[3]) :: number
        Piece.pos = pos
        Piece.id = id

        PiecesPos[pos] = Piece
        PiecesIds[id] = Piece
        occ[(pos % 65536 - 1) * sizeX + pos // 65536] = team
    end

    self.piecesId = PiecesIds
    self.piecesPos = PiecesPos
    self.occ = occ
    self.CanMoveTo = {}
    return self
end

--Main
SquareHighlightCircle.Shape = Enum.PartType.Cylinder
SquareHighlightCircle.Material = Enum.Material.Neon
SquareHighlightCircle.Orientation = Vector3.new(0,0,90)
SquareHighlightCircle.Size = Vector3.new(0.1,.96,.96)

SquareHighlightPart.Size = Vector3.new(2.04,0.35,2.04)
SquareHighlightPart.Color = Color3.fromRGB(213, 115, 61)
SquareHighlightPart.Transparency = 0.7
SquareHighlightPart.Material = Enum.Material.SmoothPlastic

Tiles[0] = Instance.fromExisting(Util.Part)
Tiles[0].Size = Vector3.new(2,0.2,2)
Tiles[0].CanQuery = true
Tiles[0].Color = Color3.fromRGB(27, 30, 35)

Tiles[1] = Instance.fromExisting(Tiles[0])
Tiles[1].Color = Color3.fromRGB(163, 162, 165)

Highlights3D.Name = "Board Highlights"
Highlights3D.Parent = workspace


BoardClass.__index = BoardClass
return BoardService