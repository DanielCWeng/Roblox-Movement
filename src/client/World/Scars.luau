--!strict
--[[
	Scars: what stays to be seen of a blow: cracks across a wall that still holds, the torn edge of a hole, the panel that
	is on its way back, craters (CraterSystem). Owner: MAP. Drawn on this client only, the nearest first, never more than
	Art.Limits.Scars parts. The same wall tears the same way for everybody: what looks thrown is thrown with its number.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Shards = require("./Shards")
local Tears = require("./Tears")
local Timeline = require("../Fx/Timeline")
local Walls = require("./Walls")

export type Draw = (parts: { BasePart }, share: number) -> () -- puts what it takes from the Pool into parts
type Scar = { Draw: Draw, Middle: Vector3, Parts: { BasePart }?, Wanted: number }

local REACH = 130 -- studs from which one still sees them
local LOOK_EVERY = 0.35 -- seconds
local Scars = {}

local scars: { [any]: Scar } = {}
local ghosts: { [Walls.Wall]: { [number]: () -> () } } = {}
local used = 0

local function release(scar: Scar)
	if scar.Parts then
		for _, part in scar.Parts do
			Pool.give(part)
		end
		used -= #scar.Parts
		table.clear(scar.Parts) -- whoever still holds the list sees that they are gone
		scar.Parts = nil
	end
end

local function draw(scar: Scar)
	release(scar)
	local parts: { BasePart } = {}
	scar.Draw(parts, math.max(0.5, Quality.limits().Detail))
	scar.Parts, scar.Wanted = parts, #parts
	used += #parts
end

local function drawWall(wall: Walls.Wall): Draw
	return function(parts, share)
		local random = Random.new(wall.Id)
		if next(wall.Gone) then
			Tears.edges(wall, parts, random, share)
		end
		if next(wall.Cracks) then
			Tears.cracks(wall, parts, random, share)
		end
	end
end

------------------------------------------------------------------------------------------------
-- On its way back
------------------------------------------------------------------------------------------------

-- The panel comes flying from beside the wall and slides into its place just when it is solid again.
local function ghost(wall: Walls.Wall, index: number): () -> ()
	local panel = Walls.panel(wall, index)
	local seconds = Config.Place.Walls.WarnSeconds
	local random = Random.new(wall.Id * 91 + index)
	local side = wall.At:VectorToWorldSpace(Tears.Axes[wall.Cut.Deep])
	local off = side * random:NextNumber(2, 3.5) * (if random:NextNumber() < 0.5 then 1 else -1)
		+ Vector3.new(0, -random:NextNumber(0.5, 1.5), 0)
	local tilt = CFrame.Angles(random:NextNumber(-0.7, 0.7), random:NextNumber(-0.7, 0.7), random:NextNumber(-0.7, 0.7))
	local kind: Pool.Kind = if wall.Cut.At[2] == nil
			and wall.Size.Y == wall.Size.Z
			and wall.Size.Y > 1.2
		then "Cylinder"
		else "Block"
	local part = Pool.take(kind, panel.Size * 0.98, panel.At, { Color = wall.Color, Material = wall.Material })
	local over = false
	local stop = Timeline.add(60, function(t)
		local s = math.clamp(t * 60 / seconds, 0, 1)
		local left = (1 - s) ^ 2.2
		part.CFrame = (panel.At + off * left) * CFrame.identity:Lerp(tilt, left)
		-- Somebody stands in its way: it waits, and lets itself be seen through.
		part.Transparency = if s >= 1 then 0.6 else 0.85 - 0.75 * s
	end, function()
		over = true
		Pool.give(part)
	end)
	return function()
		if not over then
			stop()
		end
	end
end

local function drawGhosts(wall: Walls.Wall)
	local list: { [number]: () -> () } = ghosts[wall] or {} :: any
	for index, stop in list do
		if not wall.Coming[index] then
			list[index] = nil
			stop()
			if wall.Carrier and not wall.Gone[index] then
				Shards.returned(Walls.panel(wall, index).At.Position, 0.5)
			end
		end
	end
	for index in wall.Coming do
		if not list[index] and wall.Cut.Panels[index] and Quality.at(wall.At.Position) > 0 then
			list[index] = ghost(wall, index)
		end
	end
	ghosts[wall] = if next(list) then list else nil :: any
end

------------------------------------------------------------------------------------------------
-- Which ones are drawn
------------------------------------------------------------------------------------------------

local function look()
	local eye = workspace.CurrentCamera.CFrame.Position
	local order: { Scar } = {}
	for _, scar in scars do
		table.insert(order, scar)
	end
	table.sort(order, function(a, b)
		return (a.Middle - eye).Magnitude < (b.Middle - eye).Magnitude
	end)
	local most, total = Quality.limits().Scars, 0
	local drawn: { Scar } = {}
	for _, scar in order do
		local fits = (scar.Middle - eye).Magnitude < REACH and total + scar.Wanted <= most
		if fits then
			total += scar.Wanted
			table.insert(drawn, scar)
		else
			release(scar)
		end
	end
	for _, scar in drawn do
		if not scar.Parts then
			draw(scar)
			if used > most then
				release(scar)
			end
		end
	end
end

-- Something new to be seen, or the same thing changed. key: whatever tells it from the others.
function Scars.set(key: any, middle: Vector3, how: Draw)
	local scar = scars[key]
	if not scar then
		scar = { Draw = how, Middle = middle, Parts = nil, Wanted = 0 }
		scars[key] = scar
	end
	release(scar)
	if (middle - workspace.CurrentCamera.CFrame.Position).Magnitude < REACH then
		draw(scar)
		if used > Quality.limits().Scars then
			look()
		end
	end
end

function Scars.clear(key: any)
	local scar = scars[key]
	if scar then
		release(scar)
		scars[key] = nil
	end
end

local function changed(wall: Walls.Wall)
	drawGhosts(wall)
	if wall.Carrier and (next(wall.Gone) or next(wall.Cracks)) then
		Scars.set(wall, wall.At.Position, drawWall(wall))
	else
		Scars.clear(wall)
	end
end

function Scars.count(): number
	return used
end

-- Called once, by BreakSystem.
function Scars.start()
	Walls.Changed:Connect(changed)
	task.spawn(function()
		while true do
			task.wait(LOOK_EVERY)
			look()
		end
	end)
end

return Scars
