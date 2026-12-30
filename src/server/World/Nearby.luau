--!strict
--[[
	Nearby: finds what stands around a point without looking at the whole town. Owner: MAP. Things are entered once with
	the room they take up, in the cubes of a coarse lattice.
]]

local CELL = 24 -- studs
local SPAN = 1024 -- cells along one axis, more than there are

export type Nearby<T> = {
	add: (Nearby<T>, item: T, at: CFrame, half: Vector3) -> (),
	find: (Nearby<T>, at: Vector3, radius: number) -> { T },
}

local Nearby = {}
Nearby.__index = Nearby

function Nearby.new(): Nearby<any>
	return (setmetatable({ cells = {} :: { [number]: { any } } }, Nearby) :: any) :: Nearby<any>
end

-- Half the size of the upright box around a turned one.
function Nearby.reach(at: CFrame, half: Vector3): Vector3
	local x, y, z = at.RightVector * half.X, at.UpVector * half.Y, at.LookVector * half.Z
	return Vector3.new(
		math.abs(x.X) + math.abs(y.X) + math.abs(z.X),
		math.abs(x.Y) + math.abs(y.Y) + math.abs(z.Y),
		math.abs(x.Z) + math.abs(y.Z) + math.abs(z.Z)
	)
end

local function each(from: Vector3, to: Vector3, fn: (number) -> ())
	for x = math.floor(from.X / CELL), math.floor(to.X / CELL) do
		for y = math.floor(from.Y / CELL), math.floor(to.Y / CELL) do
			for z = math.floor(from.Z / CELL), math.floor(to.Z / CELL) do
				fn((x * SPAN + y) * SPAN + z)
			end
		end
	end
end

function Nearby.add(self: any, item: any, at: CFrame, half: Vector3)
	local reach = Nearby.reach(at, half)
	each(at.Position - reach, at.Position + reach, function(cell)
		local list = self.cells[cell]
		if not list then
			list = {}
			self.cells[cell] = list
		end
		table.insert(list, item)
	end)
end

-- Everything that may be within the radius: whoever asks still measures.
function Nearby.find(self: any, at: Vector3, radius: number): { any }
	local found, seen = {}, {}
	each(at - Vector3.one * radius, at + Vector3.one * radius, function(cell)
		for _, item in self.cells[cell] or {} do
			if not seen[item] then
				seen[item] = true
				table.insert(found, item)
			end
		end
	end)
	return found
end

return Nearby
