--[[ Converters from Config's plain tables to Roblox types. ]]

local Vec = {}

function Vec.v3(t: { number }?): Vector3
	if t == nil then
		return Vector3.zero
	end
	return Vector3.new(t[1] or 0, t[2] or 0, t[3] or 0)
end

function Vec.color(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- Flatten onto the ground plane and normalise (falls back to `fallback` if too small).
function Vec.flat(v: Vector3, fallback: Vector3?): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 1e-3 then
		return fallback or Vector3.new(0, 0, -1)
	end
	return f.Unit
end

-- Signed angle in degrees between a facing direction and a direction, on the ground plane.
function Vec.angleBetweenFlat(facing: Vector3, dir: Vector3): number
	local a, b = Vec.flat(facing), Vec.flat(dir)
	local dot = math.clamp(a:Dot(b), -1, 1)
	return math.deg(math.acos(dot))
end

return Vec
