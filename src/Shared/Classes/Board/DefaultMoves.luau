--!strict
--!optimize 2
--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)

export type moveType = "move" | "attack" | "both"

export type Direction = {
	dx:number,
	offX:number,
	offY:number,
	recursive:boolean?,
	type:moveType,
	typeId:number,
	sideBased:boolean?,
	stepDx:number,
	stepX:number,
	stepY:number
}

local TYPE_IDS: {[moveType]: number} = {
	both = 0,
	move = 1,
	attack = 2,
}

local function d
(offset:{number}, recursive:boolean?, moveType:moveType?, sideBased:boolean?, recStepSize:{number}?)
	local mType: moveType = moveType or "both"
	return {
		dx = offset[1],
		offX = offset[1]*65536,
		offY = offset[2],
		recursive = recursive,
		type = mType,
		typeId = TYPE_IDS[mType],
		sideBased = sideBased,
		stepDx = if recStepSize then recStepSize[1] else offset[1],
		stepX = if recStepSize then recStepSize[1]*65536 else offset[1]*65536,
		stepY = if recStepSize then recStepSize[2] else offset[2]
	} :: Direction
end

return {
	Directions = {
		p = {d({0,1}, false, "move", true), d({-1,1}, false, "attack", true), d({1,1}, false, "attack", true)},
		n = {d{-1,-2}, d{1,-2}, d{-1,2}, d{1,2}, d{-2,-1}, d{2,-1}, d{-2,1}, d{2,1}},
		b = {d({-1,-1}, true), d({-1,1}, true), d({1,-1}, true), d({1,1}, true)},
		r = {d({1,0}, true), d({0,1}, true), d({-1,0}, true), d({0,-1}, true)},
		q = {
			d({-1,-1}, true), d({-1,1}, true), d({1,-1}, true), d({1,1}, true),
			d({1,0}, true), d({0,1}, true), d({-1,0}, true), d({0,-1}, true)
		},
		k = {
			d{-1,-1}, d{-1,1}, d{1,-1}, d{1,1},
			d{1,0}, d{0,1}, d{-1,0}, d{0,-1}
		}
	} :: {[BoardTypes.PieceName]:{Direction}},
}