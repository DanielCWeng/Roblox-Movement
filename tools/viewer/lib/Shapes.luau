--[[
	Shapes: ray and overlap tests between the simple solids the simulation knows: boxes, balls, cylinders (along X)
	and wedges. Everything else is treated as its bounding box. Works in plain numbers for speed.
]]

local Shapes = {}

-- Ray (origin o, direction d) against a centred box with half extents h, both in the box's space.
-- Returns the fraction along d and the local normal, or nil. Rays that start inside do not hit.
local function rayBox(ox, oy, oz, dx, dy, dz, hx, hy, hz): (number?, number?, number?, number?)
	local tmin, tmax = -math.huge, math.huge
	local nx, ny, nz = 0, 0, 0
	if math.abs(dx) < 1e-9 then
		if math.abs(ox) > hx then
			return nil
		end
	else
		local a, b = (-hx - ox) / dx, (hx - ox) / dx
		if a > b then
			a, b = b, a
		end
		if a > tmin then
			tmin = a
			nx, ny, nz = if dx > 0 then -1 else 1, 0, 0
		end
		tmax = math.min(tmax, b)
	end
	if math.abs(dy) < 1e-9 then
		if math.abs(oy) > hy then
			return nil
		end
	else
		local a, b = (-hy - oy) / dy, (hy - oy) / dy
		if a > b then
			a, b = b, a
		end
		if a > tmin then
			tmin = a
			nx, ny, nz = 0, if dy > 0 then -1 else 1, 0
		end
		tmax = math.min(tmax, b)
	end
	if math.abs(dz) < 1e-9 then
		if math.abs(oz) > hz then
			return nil
		end
	else
		local a, b = (-hz - oz) / dz, (hz - oz) / dz
		if a > b then
			a, b = b, a
		end
		if a > tmin then
			tmin = a
			nx, ny, nz = 0, 0, if dz > 0 then -1 else 1
		end
		tmax = math.min(tmax, b)
	end
	if tmin > tmax or tmin < 0 then
		return nil
	end
	return tmin, nx, ny, nz
end

local function rayBall(ox, oy, oz, dx, dy, dz, r): (number?, number?, number?, number?)
	local a = dx * dx + dy * dy + dz * dz
	local b = ox * dx + oy * dy + oz * dz
	local c = ox * ox + oy * oy + oz * oz - r * r
	local disc = b * b - a * c
	if c < 0 or disc < 0 or a < 1e-12 then
		return nil
	end
	local t = (-b - math.sqrt(disc)) / a
	if t < 0 then
		return nil
	end
	return t, (ox + dx * t) / r, (oy + dy * t) / r, (oz + dz * t) / r
end

local function rayCylinder(ox, oy, oz, dx, dy, dz, hx, r): (number?, number?, number?, number?)
	local best, nx, ny, nz = nil, 0, 0, 0
	local a = dy * dy + dz * dz
	local b = oy * dy + oz * dz
	local c = oy * oy + oz * oz - r * r
	if c < 0 and math.abs(ox) < hx then
		return nil
	end
	if a > 1e-12 then
		local disc = b * b - a * c
		if disc >= 0 then
			local t = (-b - math.sqrt(disc)) / a
			if t >= 0 and math.abs(ox + dx * t) <= hx then
				best, ny, nz = t, (oy + dy * t) / r, (oz + dz * t) / r
			end
		end
	end
	if math.abs(dx) > 1e-9 then
		local side = if dx > 0 then -1 else 1
		local t = (side * hx - ox) / dx
		if t >= 0 and (best == nil or t < best) then
			local y, z = oy + dy * t, oz + dz * t
			if y * y + z * z <= r * r then
				best, nx, ny, nz = t, side, 0, 0
			end
		end
	end
	return best, nx, ny, nz
end

-- A wedge is the box below the plane that rises from the front-bottom edge to the back-top edge.
local function rayWedge(ox, oy, oz, dx, dy, dz, hx, hy, hz): (number?, number?, number?, number?)
	local len = math.sqrt(hy * hy + hz * hz)
	local py, pz = hz / len, -hy / len -- outward normal of the slope
	local planes = { { 1, 0, 0, hx }, { -1, 0, 0, hx }, { 0, -1, 0, hy }, { 0, 0, 1, hz }, { 0, py, pz, 0 } }
	local tmin, tmax, hit = -math.huge, math.huge, nil
	for _, p in planes do
		local denom = p[1] * dx + p[2] * dy + p[3] * dz
		local dist = p[4] - (p[1] * ox + p[2] * oy + p[3] * oz)
		if math.abs(denom) < 1e-9 then
			if dist < 0 then
				return nil
			end
		else
			local t = dist / denom
			if denom < 0 then
				if t > tmin then
					tmin, hit = t, p
				end
			else
				tmax = math.min(tmax, t)
			end
		end
	end
	if tmin > tmax or tmin < 0 or not hit then
		return nil
	end
	return tmin, hit[1], hit[2], hit[3]
end

-- `grow` inflates the solid (used to sweep a sphere instead of a ray).
function Shapes.ray(
	shape: string,
	hx,
	hy,
	hz,
	grow: number,
	ox,
	oy,
	oz,
	dx,
	dy,
	dz
): (number?, number?, number?, number?)
	if shape == "Ball" then
		return rayBall(ox, oy, oz, dx, dy, dz, math.min(hx, hy, hz) + grow)
	elseif shape == "Cylinder" then
		return rayCylinder(ox, oy, oz, dx, dy, dz, hx + grow, math.min(hy, hz) + grow)
	elseif shape == "Wedge" and grow == 0 then
		return rayWedge(ox, oy, oz, dx, dy, dz, hx, hy, hz)
	end
	return rayBox(ox, oy, oz, dx, dy, dz, hx + grow, hy + grow, hz + grow)
end

-- Closest point of the solid to a local point. Returns the point and whether the query point is inside.
function Shapes.closest(shape: string, hx, hy, hz, x, y, z): (number, number, number, boolean)
	if shape == "Ball" then
		local r = math.min(hx, hy, hz)
		local d = math.sqrt(x * x + y * y + z * z)
		if d <= r then
			return x, y, z, true
		end
		return x / d * r, y / d * r, z / d * r, false
	elseif shape == "Cylinder" then
		local r = math.min(hy, hz)
		local cx = math.clamp(x, -hx, hx)
		local d = math.sqrt(y * y + z * z)
		if d > r then
			return cx, y / d * r, z / d * r, false
		end
		return cx, y, z, cx == x
	elseif shape == "Wedge" then
		local cx, cy, cz = math.clamp(x, -hx, hx), math.clamp(y, -hy, hy), math.clamp(z, -hz, hz)
		local len = math.sqrt(hy * hy + hz * hz)
		local ny, nz = hz / len, -hy / len
		local over = cy * ny + cz * nz
		if over > 0 then
			cy, cz = math.clamp(cy - ny * over, -hy, hy), math.clamp(cz - nz * over, -hz, hz)
		end
		return cx, cy, cz, cx == x and cy == y and cz == z
	end
	local cx, cy, cz = math.clamp(x, -hx, hx), math.clamp(y, -hy, hy), math.clamp(z, -hz, hz)
	return cx, cy, cz, cx == x and cy == y and cz == z
end

-- Separating-axis test between two oriented boxes given as CFrames and half sizes.
function Shapes.boxesOverlap(a: any, ah: any, b: any, bh: any): boolean
	local rel = a:ToObjectSpace(b)
	local tx, ty, tz, m00, m01, m02, m10, m11, m12, m20, m21, m22 = rel:GetComponents()
	local A = { ah.X, ah.Y, ah.Z }
	local B = { bh.X, bh.Y, bh.Z }
	local R = { { m00, m01, m02 }, { m10, m11, m12 }, { m20, m21, m22 } }
	local T = { tx, ty, tz }
	local Q = { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }
	for i = 1, 3 do
		for j = 1, 3 do
			Q[i][j] = math.abs(R[i][j]) + 1e-6
		end
	end
	for i = 1, 3 do
		if math.abs(T[i]) > A[i] + B[1] * Q[i][1] + B[2] * Q[i][2] + B[3] * Q[i][3] then
			return false
		end
	end
	for j = 1, 3 do
		if
			math.abs(T[1] * R[1][j] + T[2] * R[2][j] + T[3] * R[3][j])
			> B[j] + A[1] * Q[1][j] + A[2] * Q[2][j] + A[3] * Q[3][j]
		then
			return false
		end
	end
	for i = 1, 3 do
		local i1, i2 = i % 3 + 1, (i + 1) % 3 + 1
		for j = 1, 3 do
			local j1, j2 = j % 3 + 1, (j + 1) % 3 + 1
			local ra = A[i1] * Q[i2][j] + A[i2] * Q[i1][j]
			local rb = B[j1] * Q[i][j2] + B[j2] * Q[i][j1]
			if math.abs(T[i2] * R[i1][j] - T[i1] * R[i2][j]) > ra + rb then
				return false
			end
		end
	end
	return true
end

return Shapes
