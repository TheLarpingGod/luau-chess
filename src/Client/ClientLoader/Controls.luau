--!strict
local UserInputService = game:GetService("UserInputService")

--Dependencies
local LocalData = require(script.Parent.LocalData)

--Variables
local Camera = workspace.CurrentCamera

local function Click(InputObject: InputObject)
    local ScreenPos = InputObject.Position

    local UnitRay = Camera:ScreenPointToRay(ScreenPos.X, ScreenPos.Y)

    local RaycastResult = workspace:Raycast(UnitRay.Origin, UnitRay.Direction * 200)

    if RaycastResult then
        local Target = RaycastResult.Instance
        local BoardModel = Target.Parent
        local MId = BoardModel:GetAttribute("MId")
        if MId then
            LocalData.ActiveMatchId = MId

            local Match = LocalData.Matches[MId]
            local Board = Match.Board
            
            local name = tonumber(Target.Name) :: number
            Board:SelectSquare(if name < 65536 then Board.piecesId[name].pos else name, Match)
            -- ID less than 65536 means its a piece, otherwise its a square
        end
    end
end

--Main
local InputTypes = {
    [Enum.UserInputType.MouseButton1] = Click,
    [Enum.UserInputType.Touch] = Click
} :: {[Enum.UserInputType]: (input: InputObject) -> ()}

UserInputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
    if gpe then return end

    local func = InputTypes[input.UserInputType]
    if func then func(input) end


end)

return nil