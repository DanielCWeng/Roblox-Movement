--!strict
--[[
	Hyperbullet: he is gone. Six places round them light up in turn with a blow each, and all one sees of the way between
	them is an arrow. Under it a clock runs at double speed; it stops for a moment, and then comes the kick.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local RunService = game:GetService("RunService")
local Shades = require("../Shades")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local MINT, AMBER, PAPER, NIGHT = Look.Mint, Look.Amber, Look.Paper, Look.Night
local AWAY = 4.6 -- studs from the middle to each place
-- What he does there: pose, second of its contact.
local BLOWS: { { any } } = {
	{ "M1_1", 0.16 },
	{ "Increment", 0.24 },
	{ "M1_2", 0.16 },
	{ "M1_4", 0.25 },
	{ "M1_3", 0.18 },
	{ "Increment", 0.57 },
}
local ORDER = { 1, 4, 2, 5, 3, 6 } -- of the places, so that two blows in a row come from opposite sides

-- Not to be seen until the returned function is called. Roblox sets the own body's transparency itself in every frame.
local function vanish(body: Body): () -> ()
	local parts: { any } = {}
	for _, item in body.Model:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			table.insert(parts, item)
		end
	end
	local function set(share: number)
		for _, part in parts do
			part.LocalTransparencyModifier = share
		end
	end
	set(1)
	local link: RBXScriptConnection? = RunService.RenderStepped:Connect(function()
		set(1)
	end)
	return function()
		if link then
			link:Disconnect()
			link = nil
			set(0)
		end
	end
end

local back: { [Body]: () -> () } = {}

local function reappear(body: Body)
	local show = back[body]
	if show then
		back[body] = nil
		show()
	end
end

local function hyperbullet(cue: Cue)
	-- The world holds its breath: three lines run into him.
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 16
	for i = 0, 2 do
		cue:Wait(startup / 4)
		local side = CFrame.new(body.Root.Position) * CFrame.Angles(0, i * 2.1, 0)
		Look.line((side * CFrame.new(0, 1, -9)).Position, (side * CFrame.new(0, 0.5, -1)).Position, 0.18, 0.1, MINT)
	end
end

local function storm(cue: Cue)
	local body, move = cue.Body, cue.Move
	if not move then
		return
	end
	local every, active = move.Every :: number, move.Active
	local middle = cue.At.Position
	Shades.leave(body, body.Root.CFrame, PAPER, 0.2)
	reappear(body)
	back[body] = vanish(body)
	cue.Maid:Add(function()
		reappear(body)
	end)

	local floor = Paper.floor(middle, 12) or middle.Y - 3
	local under = CFrame.new(middle.X, floor + 0.12, middle.Z)
	local dial = Look.dial(MINT, cue.Maid)
	local shade = Shades.take(body, NIGHT, 0)
	local glow = Shades.take(body, MINT, 0.35)
	local path = Look.arrow(PAPER)
	cue.Maid:Add(shade.Give)
	cue.Maid:Add(glow.Give)
	cue.Maid:Add(path.Give)

	local sides = (move.Params :: any).Sides
	local function placeAt(count: number): CFrame
		local side = ORDER[count % sides + 1]
		local turn = side / sides * math.pi * 2 + count * 0.05
		local out = Vector3.new(math.sin(turn), 0, math.cos(turn)) * AWAY
		return CFrame.lookAt(middle + out, middle)
	end
	local shown = -1
	cue.Maid:Add(Hands.draw(body, active, function(frame)
		local count = math.floor(frame / every)
		local into = frame - count * every
		dial(under, 9, frame * 0.42, math.min(1, frame / 5))
		if count ~= shown then
			shown = count
			local here, before = placeAt(count), placeAt(count - 1)
			local blow = BLOWS[count % #BLOWS + 1]
			shade.Show(here, blow[1], blow[2])
			-- The second edge is where he was a blink ago: half a stud behind.
			glow.Show(here * CFrame.new(0.25, 0.1, 0.55), blow[1], blow[2])
			local from = here.Position + Vector3.new(0, 1, 0)
			Look.line(from, middle + (middle - here.Position) * 0.5 + Vector3.new(0, 0.6, 0), 0.32, 0.09, MINT)
			path.Place(before.Position, here.Position + here.LookVector * 1.2, 0.16)
			Fx.squares(CFrame.lookAlong(middle, here.LookVector), 2, 12, if count % 2 == 0 then MINT else PAPER)
			Look.sound(
				"HyperTick",
				middle,
				{ Pitch = 1 + 0.25 * (count % 2) + frame / active * 0.5, Volume = if cue.Mine then 0.9 else 0.5 }
			)
		end
		if into > every * 0.75 then
			path.Hide()
		end
	end, function()
		shade.Give()
		glow.Give()
		path.Hide()
	end))
end

-- One kick, from the side he stands on, right through the middle.
local function last(cue: Cue)
	local body, middle = cue.Body, cue.At.Position
	local from = body.Root.Position
	local way = Look.flat(middle - from)
	if (middle - from).Magnitude < 1 then
		way = Look.flat(body.Root.CFrame.LookVector)
	end
	local stands = CFrame.lookAlong(middle - way * 3.4, way)
	local kick = Shades.take(body, NIGHT, 0)
	local glow = Shades.take(body, AMBER, 0.55) -- a hint of him: it stands between his camera and whom he kicks
	kick.Show(stands, "HyperbulletKick", 0)
	glow.Show(stands * CFrame.new(0, 0.12, 0.7), "HyperbulletKick", 0)
	for i = -1, 1 do
		local up = Vector3.new(0, 0.9 + i * 0.7, 0)
		Look.line(
			middle - way * 7 + up,
			middle + way * 16 + up,
			if i == 0 then 0.6 else 0.2,
			0.24,
			if i == 0 then AMBER else PAPER
		)
	end
	Fx.ring(CFrame.lookAlong(middle + way * 2, way), 16, 0.26, AMBER)
	Fx.streaks(CFrame.lookAlong(middle, way), 10, 15, MINT)
	Fx.dust(Vector3.new(middle.X, middle.Y - 2.6, middle.Z), 7)
	Look.sound("HyperLast", middle)
	if cue.Mine then
		Fx.speedLines(0.8, 0.25)
	end
	Hands.draw(body, 13, function(frame)
		if frame > 10 then
			kick.Fade(0.6)
			glow.Fade(0.8)
		end
	end, function()
		kick.Give()
		glow.Give()
	end)
	cue:Wait(9)
	reappear(body)
	Fx.star(body.Root.Position + Vector3.new(0, 1.5, 0), 3, PAPER)
end

return {
	Hyperbullet = hyperbullet,
	HyperbulletStorm = storm,
	HyperbulletLast = last,
}
