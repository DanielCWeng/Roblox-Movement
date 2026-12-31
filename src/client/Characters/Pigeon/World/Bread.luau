--!strict
--[[
	Bread: who has it, and who is after them. The loaf floats over a head, an orange ring on the floor shows how far the flock can
	peck, and the flock runs with the same arithmetic as on the server (Core/Crumbs). "Pecked" sets it right again.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Crumbs = require("@game/ReplicatedStorage/Shared/Core/Crumbs")
local Doubles = require("../../../Scenes/Doubles")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Loaf = require("../Loaf")
local Look = require("../Look")
local Park = require("./Park")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")
local Shout = require("../../../Fx/Shout")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Run = {
	Holder: number,
	Since: number, -- seconds they have had it, not counting scenes
	X: number,
	Z: number,
	Shown: Vector3, -- the picture, that a correction doesn't make jump
	PassedFrom: Vector3?,
	Passed: number, -- seconds since it changed hands
	PeckedAt: number,
	Maid: ClientTypes.Maid,
}

local RULES: any = (Characters.get("Pigeon").Domain :: any).Params
local RUNNERS, SIZE = 15, 1.7
local LONG, OVER = 3, 4.6 -- the loaf, and how high over the middle of a body
local PASSES = 0.32 -- seconds through the air
local DASHES = 14 -- pieces of the ring
local SETTLES = 9

local Bread = {}

local runs: { [Instance]: { [number]: Run } } = {}

local function draw(park: Park.Park, run: Run, index: number)
	local flock = Flock.new(RUNNERS, SIZE, if index == 1 then "Fine" else "Plain", park.Folder)
	local loaf = Loaf.build(LONG)
	loaf.Parent = park.Folder
	run.Maid:Add(loaf)
	local ring: { BasePart } = {}
	for i = 1, DASHES do
		ring[i] = Build.part("Block", Vector3.new(1.5, 0.1, 0.34), CFrame.identity, Look.Orange, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		ring[i].Parent = park.Folder
	end
	local clock, shed = 0, 0
	run.Maid:Connect(RunService.RenderStepped, function(dt: number)
		clock += dt
		run.Passed += dt
		local holder = Bodies.get(run.Holder)
		if not holder then
			return
		end
		local inScene = Doubles.isCovered(holder)
		local to = park.Center:PointToObjectSpace(holder.Root.Position)
		local near = false
		if not inScene then
			run.Since += dt
			run.X, run.Z, near = Crumbs.follow(RULES, run.X, run.Z, to.X, to.Z, run.Since, dt)
		end
		local truth = Vector3.new(run.X, 0, run.Z)
		run.Shown += (truth - run.Shown) * (1 - math.exp(-SETTLES * dt * 2))
		if index == 1 then
			Park.watch(park, run.Holder)
		end
		local way = Look.flat(to - run.Shown)
		local eats = near and os.clock() - run.PeckedAt < 0.4
		if inScene then
			-- The scene shows a bread of its own.
			for i = 1, RUNNERS do
				flock.Hide(i)
			end
			flock.Show()
			for _, bar in ring do
				bar.CFrame = Pool.Away
			end
			loaf:PivotTo(Pool.Away)
			return
		end
		for i = 1, RUNNERS do
			local turn, out = i * 2.4 + clock * 0.25, math.sqrt(i / RUNNERS) * (RULES.FlockReach - 1)
			local spot = run.Shown + Vector3.new(math.sin(turn), 0, math.cos(turn)) * out
			local hop = math.abs(math.sin(clock * 11 + i * 1.3))
			local face = if near then Look.flat(to - spot) else way
			local at = CFrame.lookAlong(
				spot + Vector3.new(0, Flock.Stands * SIZE + hop * (if near then 0.5 else 1.1), 0),
				face
			)
			local open = not near or eats
			flock.Put(
				i,
				park.Center * at * CFrame.Angles(if near then -0.2 else 0.12, 0, 0),
				if open and i % 2 == 0 then Flock.flap(clock, i, 34) else nil,
				if near then math.max(0, math.sin(clock * 17 + i * 2)) * 1.2 else -0.2
			)
		end
		flock.Show()
		local mine = holder.IsLocal
		for i, bar in ring do
			local at = CFrame.new(run.Shown + Vector3.new(0, 0.1, 0))
				* CFrame.Angles(0, (i / DASHES) * math.pi * 2 + clock * 0.5, 0)
				* CFrame.new(0, 0, -RULES.FlockReach)
			bar.CFrame = park.Center * at
			bar.Color = if mine then Look.Orange else Look.Pale
		end
		local rest = holder.Root.Position + Vector3.new(0, OVER + math.sin(clock * 3) * 0.2, 0)
		local u = math.min(1, run.Passed / PASSES)
		local from = run.PassedFrom
		local place = if from and u < 1 then from:Lerp(rest, u) + Vector3.new(0, 14 * u * (1 - u), 0) else rest
		loaf:PivotTo(CFrame.new(place) * CFrame.Angles((1 - u) * 9, clock * 1.6, 0.12))
		shed += dt
		if shed > 0.3 then
			shed = 0
			Look.crumbs(place, 1, 2)
		end
	end)
	run.Maid:Add(flock.Give)
end

function Bread.cue(folder: Instance, data: { [string]: any })
	local park = Park.of(folder)
	if not park then
		return
	end
	local list = runs[folder] or {}
	runs[folder] = list
	local run = list[data.Index]
	local fresh = run == nil
	if not run then
		local at: Vector3 = data.At
		run = {
			Holder = data.To,
			Since = 0,
			X = at.X,
			Z = at.Z,
			Shown = Vector3.new(at.X, 0, at.Z),
			Passed = math.huge,
			PeckedAt = -1,
			Maid = Trove.new() :: any,
		}
		list[data.Index] = run
		draw(park, run, data.Index)
	else
		local before = Bodies.get(run.Holder)
		run.PassedFrom = if before then before.Root.Position + Vector3.new(0, OVER, 0) else nil
		run.Holder, run.Since, run.Passed = data.To, 0, 0
		run.X, run.Z = data.At.X, data.At.Z
	end
	local body = Bodies.get(data.To)
	if not body or Doubles.isCovered(body) then
		return
	end
	Look.sound("FlockTurns", body.Root, { Volume = if fresh then 0.5 else 1 })
	Fx.star(body.Root.Position + Vector3.new(0, OVER, 0), 3, Look.Orange)
	if body.IsLocal then
		Shout.word(Shout.beside(body.Root.Position, 4, 3), "RUN!", { Height = 2, Color = Look.Orange })
	end
end

function Bread.pecked(folder: Instance, data: { [string]: any })
	local park, list = Park.of(folder), runs[folder]
	local run = list and list[data.Index]
	local body = Bodies.get(data.Victim)
	if not (park and run and body) then
		return
	end
	run.X, run.Z = data.At.X, data.At.Z
	run.PeckedAt = os.clock()
	local at = body.Root.Position + Vector3.new(0, 0.6, 0)
	Look.sound("FlockPecks", body.Root)
	Fx.star(at, 2, Look.Orange)
	Look.feathers(CFrame.lookAlong(at, Vector3.yAxis), 3, 12)
end

-- The domain is over, or a scene wants the park without them.
function Bread.clear(folder: Instance)
	local list = runs[folder]
	if list then
		for _, run in list do
			run.Maid:Clean()
		end
	end
	runs[folder] = nil
end

return Bread
