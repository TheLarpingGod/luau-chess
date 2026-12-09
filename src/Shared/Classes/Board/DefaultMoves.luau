--!strict
--!optimize 2
--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)

export type moveType = "move" | "attack" | "both"

export type Direction = {
	offX:number,
	offY:number,
	recursive:boolean?,
	type:moveType,
	sideBased:boolean?,
	stepX:number,
	stepY:number
}

local function d
(offset:{number}, recursive:boolean?, moveType:moveType?, sideBased:boolean?, recStepSize:{number}?)
	return {
		offX = offset[1]*65536,
		offY = offset[2],
		recursive = recursive,
		type = moveType or "both",
		sideBased = sideBased,
		stepX = if recStepSize then recStepSize[1]*65536 else offset[1]*65536,
		stepY = if recStepSize then recStepSize[2] else offset[2]
	} :: Direction
end

local moveTypes = {
	["both"] = function(movesPos:{number}, movesType:{BoardTypes.MoveName}, count:number, pieces:{[number]:BoardTypes.Piece}, pos:number, team:BoardTypes.team?)
		local target = pieces[pos]
		if target then
			if target.team == team then return false, count end
			count += 1
			movesPos[count] = pos
			movesType[count] = true
			return false, count
		end
		count += 1
		movesPos[count] = pos
		movesType[count] = true
		return true, count
	end,
	["attack"] = function(movesPos:{number}, movesType:{BoardTypes.MoveName}, count:number, pieces:{[number]:BoardTypes.Piece}, pos:number, team:BoardTypes.team?)
		local target = pieces[pos]
		if target and target.team ~= team then
			count += 1
			movesPos[count] = pos
			movesType[count] = true
		end
		return false, count
	end,
	["move"] = function(movesPos:{number}, movesType:{BoardTypes.MoveName}, count:number, pieces:{[number]:BoardTypes.Piece}, pos:number)
		if pieces[pos] then return false, count end
		count += 1
		movesPos[count] = pos
		movesType[count] = true
		return true, count
	end
} :: {
	[moveType|string]: (movesPos:{number}, movesType:{BoardTypes.MoveName}, count:number, pieces:{[number]:BoardTypes.Piece}, pos:number, team:BoardTypes.team?) -> (boolean, number)
}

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
	moveTypes = moveTypes
}