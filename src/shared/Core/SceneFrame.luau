--!strict
--[[
	SceneFrame: how much wider a scene's picture has to be on a narrow screen, so that nobody is cut off who is in it on a
	wide one. Pure module. The scenes are made for a screen of 16 to 9.
]]

export type Seen = { X: number, Depth: number, Half: number } -- studs to the side of the lens and in front of it; half of their width

local DESIGNED = 16 / 9
local WIDEST_FOV = 100 -- degrees from top to bottom, on an upright phone still only 57 from side to side; from here on the
-- camera steps back instead, and that takes it into whatever stands behind it

local SceneFrame = {}

-- How many times as wide it has to be: 1 or more.
function SceneFrame.wider(people: { Seen }, fov: number, aspect: number): number
	local tall = math.tan(math.rad(fov / 2))
	local most = 1
	for _, one in people do
		local middle = math.abs(one.X)
		-- Whoever stands outside of the picture on a wide screen as well is meant to.
		if aspect < DESIGNED and one.Depth > one.Half and middle < one.Depth * tall * DESIGNED then
			local edge = math.min((middle + one.Half) / one.Depth, tall * DESIGNED)
			most = math.max(most, edge / (tall * aspect))
		end
	end
	return most
end

-- The lens for it, and how far the camera steps back from what is `depth` studs away.
function SceneFrame.lens(fov: number, wider: number, depth: number): (number, number)
	local wanted = math.tan(math.rad(fov / 2)) * wider
	local open = math.min(wanted, math.max(math.tan(math.rad(WIDEST_FOV / 2)), math.tan(math.rad(fov / 2))))
	return math.deg(math.atan(open)) * 2, depth * (wanted / open - 1)
end

return SceneFrame
