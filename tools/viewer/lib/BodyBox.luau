--[[
	BodyBox: the body as Roblox has it, a box of torso and head, 2 wide, 3 high and 1 deep, turned with the figure. Its flat
	underside catches on ledges on which the round stand-in of lib/Humanoids slips off. Slower, so it is only used where that
	matters: Humanoids asks for it when a humanoid's data says `box`.
]]

local roblox = require("@lune/roblox")

local Instances = require("./Instances")
local Parts = require("./Parts")

local Vector3 = roblox.Vector3
local PROPS, DATA = Instances.Fields.props, Instances.Fields.data

local HALF = Vector3.new(1, 1.5, 0.5)
local MIDDLE = Vector3.new(0, 0.5, 0) -- of torso and head, from that of the root
local SKIN = 0.02 -- two things this deep in each other only touch
local ROUNDS = 4 -- out of one thing, into the next
local SIDES = 8 -- of a cylinder
local FLAT = 0.7 -- the upward part of a normal: a floor

local BodyBox = {}

-- The corners of a solid in its own space, and the directions in which it may be left.
local function solid(shape: string, half: any): ({ any }, { any })
	local corners, ways = {}, {}
	if shape == "Cylinder" then
		local radius = math.min(half.Y, half.Z)
		for i = 1, SIDES * 2 do
			local angle = i / (SIDES * 2) * 2 * math.pi
			local y, z = math.cos(angle), math.sin(angle)
			table.insert(corners, Vector3.new(half.X, y * radius, z * radius))
			table.insert(corners, Vector3.new(-half.X, y * radius, z * radius))
			if i <= SIDES then
				table.insert(ways, Vector3.new(0, y, z))
			end
		end
		table.insert(ways, Vector3.xAxis)
		return corners, ways
	end
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				if shape ~= "Wedge" or not (y == 1 and z == -1) then
					table.insert(corners, Vector3.new(x * half.X, y * half.Y, z * half.Z))
				end
			end
		end
	end
	ways = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
	if shape == "Wedge" then
		table.insert(ways, Vector3.new(0, half.Z, -half.Y).Unit)
	end
	return corners, ways
end

-- How to push the body, whose box is at `middle`, out of this part, and how far. nil if they only touch.
local function way(part: any, middle: any, axes: { any }): (any, number)
	local data, frame = part[DATA], part[PROPS].CFrame
	local hull = data.hull
	if not hull or hull.half ~= data.half then
		local corners, ways = solid(data.shape, data.half)
		hull = { half = data.half, corners = corners, ways = ways }
		data.hull = hull
	end
	local offset = frame.Position - middle
	local best, least = nil, math.huge
	local function along(axis: any): boolean
		local own = math.abs(axis.Y) * HALF.Y
			+ math.abs(axis:Dot(axes[1])) * HALF.X
			+ math.abs(axis:Dot(axes[3])) * HALF.Z
		local at, turned = offset:Dot(axis), frame:VectorToObjectSpace(axis)
		local low, high = math.huge, -math.huge
		for _, corner in hull.corners do
			local reach = corner:Dot(turned)
			low, high = math.min(low, reach), math.max(high, reach)
		end
		local up, down = at + high + own, own - at - low -- to leave it along the axis, or against it
		if up <= SKIN or down <= SKIN then
			return false
		end
		if math.min(up, down) < least then
			least = math.min(up, down)
			best = if up < down then axis else -axis
		end
		return true
	end
	for _, axis in axes do
		if not along(axis) then
			return nil, 0
		end
	end
	if data.shape == "Ball" then
		local toBall = offset
		local near = axes[1] * math.clamp(toBall:Dot(axes[1]), -HALF.X, HALF.X)
			+ Vector3.new(0, math.clamp(toBall.Y, -HALF.Y, HALF.Y), 0)
			+ axes[3] * math.clamp(toBall:Dot(axes[3]), -HALF.Z, HALF.Z)
		local gap = near - toBall
		local radius = math.min(data.half.X, data.half.Y, data.half.Z)
		if gap.Magnitude >= radius - SKIN then
			return nil, 0
		elseif gap.Magnitude > 0.01 then
			return gap.Unit, radius - gap.Magnitude
		end
		return best, least
	end
	for _, own in hull.ways do
		if not along(frame:VectorToWorldSpace(own)) then
			return nil, 0
		end
	end
	return best, least
end

-- Pushes a body out of everything around it. Returns where its root is then, and the normals of what it touched: a floor
-- under the torso as well, which is no ground to stand on. slopes: what lies flat enough to be walked up is left to the feet.
function BodyBox.pushOut(machine: any, root: any, at: any, slopes: boolean): (any, { any })
	local frame = root[PROPS].CFrame
	local right = Vector3.new(frame.RightVector.X, 0, frame.RightVector.Z).Unit
	local axes = { right, Vector3.yAxis, Vector3.new(-right.Z, 0, right.X) }
	local touched = {}
	for _ = 1, ROUNDS do
		local middle = at + MIDDLE
		local deepest, out = 0, nil
		Parts.near(
			machine.space,
			middle.X - 1.12,
			middle.Y - HALF.Y,
			middle.Z - 1.12,
			middle.X + 1.12,
			middle.Y + HALF.Y,
			middle.Z + 1.12,
			function(part)
				if not Parts.collide(root, part) or Parts.assembly(part) == Parts.assembly(root) then
					return
				end
				local normal, depth = way(part, middle, axes)
				if normal and depth > deepest and not (slopes and normal.Y > FLAT and normal.Y < 0.999) then
					deepest, out = depth, normal
				end
			end
		)
		if not out then
			break
		end
		at += out * (deepest - SKIN / 2)
		table.insert(touched, out)
	end
	return at, touched
end

return BodyBox
