--Types

--Varibales
local tclone = table.clone

local Util = {}
--Public Properties
Util.Part = Instance.new("Part")

--Public Functions


function Util.deepClone(original)
	local clone = tclone(original) 
	for key, value in original do
		if type(value) == "table" then
			clone[key] = Util.deepClone(value)
		end
	end
	return clone
end

--Main
Util.Part.Anchored = true
Util.Part.CanCollide = false
Util.Part.CastShadow = false
Util.Part.CanTouch = false
Util.Part.CanQuery = false
Util.Part.AudioCanCollide = false
Util.Part.Massless = true
Util.Part.Size = Vector3.one

Util.Part.TopSurface = Enum.SurfaceType.Smooth
Util.Part.BottomSurface = Enum.SurfaceType.Smooth
Util.Part.RightSurface = Enum.SurfaceType.Smooth
Util.Part.LeftSurface = Enum.SurfaceType.Smooth
Util.Part.FrontSurface = Enum.SurfaceType.Smooth
Util.Part.BackSurface = Enum.SurfaceType.Smooth

return Util