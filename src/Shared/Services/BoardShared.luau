local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
--Services

--Dependencies

--Variables
local BoardShared = {}

BoardShared.TeamsDirections = {
	["w"] = vector.create( 1, 1),
	["b"] = vector.create( 1,-1)
} :: {[BoardTypes.team]:vector}

--Local Functions

--Public Functions

--Main

return BoardShared