--!strict
-- Fischer's few colours and the three sums that all his effects do. He never glows: one cold white, and otherwise shadow.

local Look = {}

Look.White = Color3.fromRGB(232, 240, 248)
Look.Lamp = Color3.fromRGB(210, 222, 232)
Look.Ink = Color3.fromRGB(20, 23, 30)
Look.Grey = Color3.fromRGB(121, 129, 138)
Look.Wood = Color3.fromRGB(120, 88, 64)
Look.Leather = Color3.fromRGB(122, 82, 52)
Look.Paper = Color3.fromRGB(238, 234, 224)
Look.Ivory = Color3.fromRGB(243, 234, 214)

function Look.flat(v: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else -Vector3.zAxis
end

function Look.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- 0 to 1 while `now` goes from `from` to `to`.
function Look.share(now: number, from: number, to: number): number
	return math.clamp((now - from) / (to - from), 0, 1)
end

return Look
