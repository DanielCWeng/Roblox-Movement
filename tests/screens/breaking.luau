--[[
	Pictures of things breaking, for the eye (docs/v3/MAP.md, section 5):
	  tools/viewer/viewer run tests/screens/breaking.luau [name ...] --out <folder>
	A strip for each material: whole, cracked, going, lying, on its way back. Then whole buildings: a front that comes down,
	the café with everything thrown at it, a body that goes through a wall, a domain's worth of craters.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

type Blow = { After: number, At: any, Power: number, Radius: number? }
type Plan = {
	From: any, -- where the player stands
	Look: any, -- what the camera looks at, from behind them
	High: number?,
	Blows: { Blow },
	Times: { number }, -- seconds since the first blow
	Thrown: { From: any, Way: any, Distance: number }?,
}

local function strip(at: any, from: any, high: number?): Plan
	return {
		From = from,
		Look = at + Vector3.new(0, high or 1, 0),
		Blows = { { After = 0.1, At = at, Power = 1 }, { After = 0.7, At = at, Power = 2 } },
		Times = { 0, 0.5, 0.75, 0.95, 1.4, 3, 5.3, 6.4 },
	}
end

local function front(): Plan
	local blows = {}
	for i, x in { -111, -125, -138, -98 } do
		table.insert(blows, { After = i * 0.35, At = Vector3.new(x, 6, -87.5), Power = 2 })
	end
	return {
		From = Vector3.new(-112, 0, -58),
		Look = Vector3.new(-120, 9, -92),
		Blows = blows,
		Times = { 0, 0.8, 1.6, 2.2, 2.5, 2.8, 3.4, 6 },
	}
end

local function cafe(): Plan
	return {
		From = Vector3.new(120, 0, -74),
		Look = Vector3.new(106, 7, -112),
		Blows = {
			{ After = 0.2, At = Vector3.new(115, 5, -108), Power = 2 },
			{ After = 0.8, At = Vector3.new(115, 5, -118), Power = 3 },
			{ After = 1.2, At = Vector3.new(115, 5, -106), Power = 3 },
			{ After = 1.6, At = Vector3.new(102, 5, -130), Power = 3 },
			{ After = 1.9, At = Vector3.new(96, 5, -130), Power = 3 },
			{ After = 2, At = Vector3.new(110, 5, -130), Power = 3 },
		},
		Times = { 0, 0.45, 1, 1.5, 2.6, 3, 3.5, 7 },
	}
end

local PLANS: { { Name: string, Plan: Plan } } = {
	{ Name = "wood", Plan = strip(Vector3.new(-134, 4.5, -146.4), Vector3.new(-129, 0, -157)) },
	{ Name = "paper", Plan = strip(Vector3.new(129, 4.5, -112), Vector3.new(118.5, 0, -107)) },
	{ Name = "stone", Plan = strip(Vector3.new(-138, 4.5, 103.6), Vector3.new(-133, 0, 92)) },
	{ Name = "column", Plan = strip(Vector3.new(-125, 5, -89), Vector3.new(-119, 0, -76), 4) },
	{ Name = "fence", Plan = strip(Vector3.new(116, 2, 77.3), Vector3.new(121, 0, 66)) },
	{ Name = "metal", Plan = strip(Vector3.new(-12, 56.5, -88), Vector3.new(-9, 55.5, -97), 0) },
	{
		Name = "thrown",
		Plan = {
			From = Vector3.new(-128, 0, 84),
			Look = Vector3.new(-138, 4, 105),
			Blows = {},
			Thrown = { From = Vector3.new(-138, 0, 95), Way = Vector3.zAxis, Distance = 28 },
			Times = { 0, 0.1, 0.2, 0.3, 0.4, 0.6, 1, 2 },
		},
	},
	{
		Name = "crater",
		Plan = {
			From = Vector3.new(-20, 0, 20),
			Look = Vector3.new(-28, 1, 4),
			Blows = {
				{ After = 0.1, At = Vector3.new(-28, 1, 6), Power = 3 },
				{ After = 0.6, At = Vector3.new(-12, 1, 2), Power = 2 },
			},
			Times = { 0, 0.15, 0.3, 0.7, 1.2, 8 },
		},
	},
	{ Name = "front", Plan = front() },
	{ Name = "cafe", Plan = cafe() },
}

return function(Stage: any, args: any)
	local out = args.options.out or "out/breaking"
	local wanted = table.move(args.words, 2, #args.words, 1, {})
	local stage = Stage.new({
		players = { "Ann" },
		ping = 0.05,
		set = { "Place.Walls.ReturnSeconds=4", "Place.Walls.QuietSeconds=4" },
	})
	stage:advance(0.5)
	local ann, cast = stage:player("Ann"), Cast.find(stage)
	local place, push = stage:module("server", "World.Place"), stage:module("server", "Body.Push")
	if args.options.effects then
		ann.client.scheduler:spawn(stage:module(ann, "Modes.Settings").set, "Effects", args.options.effects)
	end
	for _, one in PLANS do
		local plan = one.Plan
		if #wanted > 0 and not table.find(wanted, one.Name) then
			continue
		end
		local from = plan.From
		cast:become(ann, "Gotham", CFrame.lookAt(from, Vector3.new(plan.Look.X, from.Y, plan.Look.Z)))
		local victim = plan.Thrown
			and cast:spawn({ Character = "Magnus", Name = "Thrown", At = CFrame.new(plan.Thrown.From) })
		stage:advance(0.8)
		local away = ((from - plan.Look) * Vector3.new(1, 0, 1)).Unit
		local eye = from + away * 6 + Vector3.new(0, 6.5, 0) + Vector3.new(away.Z, 0, -away.X) * 3.5 -- past their shoulder
		local cells = ann:strip(
			plan.Times,
			{ camera = { cf = CFrame.lookAt(eye, plan.Look), fov = 70 }, gui = false, width = 800, height = 450 }
		)
		local began = stage:now()
		if victim and plan.Thrown then
			local thrown = plan.Thrown
			cast:onServer(function()
				push.launch(victim, thrown.Way, { Distance = thrown.Distance, Height = 4 }, 40)
			end)
		end
		for _, blow in plan.Blows do
			stage:advance(math.max(0, began + blow.After - stage:now()))
			cast:onServer(function()
				place.breakAt(blow.At, blow.Radius or 3, blow.Power, nil)
			end)
		end
		stage:advance(math.max(0, began + plan.Times[#plan.Times] + 0.1 - stage:now()))
		stage:sheet(`{out}/{one.Name}.png`, cells, { columns = 4 })
		stage:draw() -- one at a time: a picture of the whole town takes room
	end
	stage:report()
end
