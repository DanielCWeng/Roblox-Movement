--!strict
-- The few colours everything of Knight Visitor is made of, and small sums his effects share.

local Paint = {}

Paint.Green = Color3.fromRGB(150, 255, 140) -- light of the ship: beams, rings, eyes
Paint.Leaf = Color3.fromRGB(86, 214, 98) -- the same where it has to be seen in daylight
Paint.Ghost = Color3.fromRGB(160, 240, 176) -- his summons
Paint.Indigo = Color3.fromRGB(58, 60, 152)
Paint.Night = Color3.fromRGB(18, 24, 52)
Paint.Bone = Color3.fromRGB(246, 242, 232)
Paint.Window = Color3.fromRGB(220, 255, 190)

function Paint.flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.01 then f.Unit else -Vector3.zAxis
end

function Paint.smooth(t: number): number
	local u = math.clamp(t, 0, 1)
	return u * u * (3 - 2 * u)
end

-- Comes out a little too far and settles: for everything that pops up.
function Paint.over(t: number): number
	local u = math.clamp(t, 0, 1) - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end

return Paint
