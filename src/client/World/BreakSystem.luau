--!strict
--[[
	BreakSystem: shows what breaks and what bodies do to walls. Owner: MAP.
	When we ourselves fly or dash into something, or punch it, we don't wait for the server: it gives way on this screen
	at once, so that nothing ever catches a dash. If the server doesn't agree within a second, it stands there again.
	Which walls a throw of ours goes through the server says at its start ("Ahead"); they open when we get there.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Hidden = require("./Hidden")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Motion = require("../Control/Motion")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local BreakSounds = require("./BreakSounds")
local Own = require("../Control/Own")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Rubble = require("./Rubble")
local Scars = require("./Scars")
local Shards = require("./Shards")
local Walls = require("./Walls")

type Known = {
	Model: Model,
	At: CFrame,
	Size: Vector3,
	Strength: number,
	Flimsy: boolean,
	Here: boolean, -- it is in the world, as far as we know
	Solid: { BasePart }?, -- given way ahead of the server: the parts that were solid before
}

local DASH, PUNCH = Config.Place.DashThrough, Config.Place.PunchThrough
local THROWN_SPEED = 25 -- a body that flies slower than this is stopped by a crate
local LOOK_AHEAD = 0.07 -- seconds
local ANSWER = 1 -- seconds the server has to agree
local BODY = 1.6
local WHY = "Broken"
local AHEAD_SECONDS = 2.5 -- how long the word that a wall will give way holds

local known: { [string]: Known } = {}
local expected: { [number]: { Panels: Panels.Set, Until: number } } = {} -- walls our throw goes through, by number

local function giveWay(one: Known)
	local solid: { BasePart } = {}
	for _, part in one.Model:GetDescendants() do
		if part:IsA("BasePart") then
			Hidden.set(part, WHY, true)
			if part.CanCollide then
				part.CanCollide = false
				table.insert(solid, part)
			end
		end
	end
	one.Solid = solid
end

local function stand(one: Known)
	for _, part in one.Model:GetDescendants() do
		if part:IsA("BasePart") then
			Hidden.set(part, WHY, false)
		end
	end
	if one.Solid then
		for _, part in one.Solid do
			part.CanCollide = true
		end
	end
	one.Solid = nil
end

local function added(item: Instance)
	local model = item :: Model
	local at, size = model:GetBoundingBox()
	local old = known[model.Name]
	known[model.Name] = {
		Model = model,
		At = at,
		Size = size,
		Strength = (model:GetAttribute("Strength") :: number?) or 1,
		Flimsy = model:GetAttribute("Flimsy") == true,
		Here = true,
	}
	if old and not old.Here then
		Shards.returned(at.Position)
	end
end

local function removed(item: Instance)
	local one = known[item.Name]
	if one and one.Model == item and one.Solid then
		stand(one)
	end
end

local function thingsBroken(blow: any)
	for _, id in blow.Things do
		local one = known[id]
		if one then
			one.Here = false
			if not one.Solid then
				Shards.burst(one.Model, blow.From, blow.Power)
			end
		end
	end
end

-- All that the message is about, as it still stands here.
local function leaving(message: any): { Instance }
	local list: { Instance } = {}
	for _, blow in message.Blows do
		for _, id in blow.Things or {} do
			local one = known[id]
			if one then
				table.insert(list, one.Model)
			end
		end
		local walls = blow.Walls or {}
		for i = 1, #walls, 2 do
			local wall = Walls.get(walls[i])
			local carrier = wall and wall.Carrier
			if carrier then
				table.insert(list, carrier)
			end
		end
	end
	return list
end

local function broken(message: any)
	Rubble.Leaving = leaving(message)
	for _, blow in message.Blows do
		if blow.Things then
			thingsBroken(blow)
		end
		local walls = blow.Walls or {}
		for i = 1, #walls, 2 do
			expected[walls[i]] = nil
			Walls.broken(walls[i], Panels.read(walls[i + 1]), blow.From, blow.Power)
		end
	end
	Rubble.Leaving = {}
end

local function goesThrough(message: any)
	for i = 1, #message.Walls, 2 do
		expected[message.Walls[i]] = { Panels = Panels.read(message.Walls[i + 1]), Until = os.clock() + AHEAD_SECONDS }
	end
end

-- A roof that has lost its hold: it groans, and dust comes out of its joints.
local function creaks(message: any)
	local wall = Walls.get(message.Wall)
	if not wall or not wall.Carrier then
		return
	end
	BreakSounds("Creak", wall.At.Position)
	Camera.shake("Light", wall.At.Position, false)
	for index = 1, #wall.Cut.Panels, 3 do
		Shards.trickle(Walls.panel(wall, index))
	end
end

local function back(message: any)
	for _, id in message.Ids do
		local one = known[id]
		if one then
			Shards.outline(one.At, one.Size, Config.Place.Breakables.WarnBeforeReturnSeconds)
		end
	end
end

local handlers: { [string]: (any) -> () } = {
	Break = broken,
	Ahead = goesThrough,
	Creak = creaks,
	Return = back,
	Wall = function(message)
		Shards.impact(message.At, message.Power)
	end,
}

local function gap(one: Known, at: Vector3): number
	local own = one.At:PointToObjectSpace(at)
	local half = one.Size / 2
	return (own - own:Max(-half):Min(half)).Magnitude
end

-- It breaks here now; if the server hasn't said the same a moment later, it is put back.
local function ownBreak(one: Known, from: Vector3)
	giveWay(one)
	Shards.burst(one.Model, from, 1)
	task.delay(ANSWER, function()
		if one.Here and one.Solid then
			stand(one)
		end
	end)
end

local function punched(body: ClientTypes.Body, moveId: string)
	if not body.IsLocal or MoveClass.of(moveId) ~= "M1" then
		return
	end
	local ok, move = pcall(Characters.move, body.Character.Id, moveId)
	task.wait(if ok then move.Startup / Config.Feel.FPS else 0)
	local at = body.Root.Position + body.Root.CFrame.LookVector * PUNCH.Reach
	for _, one in known do
		if one.Here and not one.Solid and one.Flimsy and gap(one, at) <= PUNCH.Radius then
			ownBreak(one, body.Root.Position)
		end
	end
end

-- Is this place among the panels, or almost?
local function reaches(wall: Walls.Wall, panels: Panels.Set, at: Vector3): boolean
	local own = wall.At:PointToObjectSpace(at)
	for index in panels do
		local panel = wall.Cut.Panels[index]
		if panel and Panels.gap(panel.Box, own.X, own.Y, own.Z) < BODY then
			return true
		end
	end
	return false
end

local function openWalls(at: Vector3, from: Vector3)
	local now = os.clock()
	for id, plan in expected do
		local wall = Walls.get(id)
		if not wall or now > plan.Until then
			expected[id] = nil
		elseif reaches(wall, plan.Panels, at) or reaches(wall, plan.Panels, (at + from) / 2) then
			-- What stands beside it opens in the same moment: nothing may catch a shoulder.
			for other, more in expected do
				local beside = Walls.get(other)
				if
					beside
					and (other == id or (beside.At.Position - wall.At.Position).Magnitude < beside.Size.Magnitude + 6)
				then
					expected[other] = nil
					Walls.open(beside, more.Panels, from)
				end
			end
			return
		end
	end
end

local function ahead(dt: number)
	local body = Bodies.mine()
	Walls.step(if body then body.Root.Position else nil)
	if not body then
		return
	end
	local speed = Motion.speed()
	local flat = Vector3.new(speed.X, 0, speed.Z)
	if flat.Magnitude < 1 then
		return
	end
	local here = body.Root.Position
	local at = here + flat * LOOK_AHEAD
	if next(expected) then
		openWalls(here + flat * dt * 2, here - flat.Unit * 2) -- no sooner than it must: one sees it
	end
	local thrown = Own.isDown() and flat.Magnitude > THROWN_SPEED
	if not thrown and flat.Magnitude < DASH.Speed then
		return
	end
	for _, one in known do
		if not one.Here or one.Solid or not (one.Flimsy or (thrown and one.Strength <= 1)) then
			continue
		end
		if gap(one, at) < BODY then
			ownBreak(one, here - flat.Unit * 2)
		end
	end
end

return {
	start = function()
		CollectionService:GetInstanceAddedSignal("Breakable"):Connect(added)
		CollectionService:GetInstanceRemovedSignal("Breakable"):Connect(removed)
		for _, item in CollectionService:GetTagged("Breakable") do
			added(item)
		end
		Scars.start()
		Walls.start()
		Net.listen("World", function(message: any)
			local handler = handlers[message.Kind]
			if handler then
				handler(message)
			end
		end)
		Events.CastSeen:Connect(punched)
		RunService.PreSimulation:Connect(ahead)
	end,
}
