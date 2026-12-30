--!strict
--[[
	Endings: the K.O. effects from the Pawn Shop, by the id of the good. Each gets the wooden piece the loser has turned into and
	does something else with it than let it topple. Owner: MODES. None is larger than 8 studs or longer than 1.5 s, so
	that nobody pays for hiding a fight.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Knockouts = require("../../Moves/Knockouts")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Plan = Knockouts.Plan

local COLORS = Config.Art.Colors
local IVORY = Build.rgb(COLORS.Ivory)
local WALNUT, BRASS, FLAG = Build.rgb(COLORS.Walnut), Build.rgb(COLORS.Brass), Build.rgb(COLORS.Flag)
local FELT = Color3.fromRGB(47, 93, 80)
local SECONDS = 1.5

local Endings: { [string]: (Plan) -> () } = {}

local function show(model: Model)
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Quickly there, a little too far, and back.
local function over(t: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + 2.4 * t * t * t + 1.4 * t * t
end

-- Between two moments of the second and a half, 0 to 1.
local function part(now: number, from: number, to: number): number
	return math.clamp((now - from) / (to - from), 0, 1)
end

-- draw(now): seconds since the K.O. at: things that happen once, in order.
local function play(plan: Plan, draw: (now: number) -> (), at: { { any } }, over: () -> ())
	local next = 1
	Timeline.add(SECONDS, function(t)
		local now = t * SECONDS
		while at[next] and now >= at[next][1] do
			next += 1
			at[next - 1][2]()
		end
		draw(now)
	end, function()
		plan.Piece:Destroy()
		over()
	end)
end

-- How the piece lies when it has tipped over the edge of its foot; share 0 to 1.
local function tipped(plan: Plan, share: number): CFrame
	local rim = plan.Height * 0.24
	return plan.Foot * CFrame.new(0, 0, -rim) * CFrame.Angles(-share * math.pi / 2 * 0.97, 0, 0) * CFrame.new(0, 0, rim)
end

------------------------------------------------------------------------------------------------
-- Back in the Box
------------------------------------------------------------------------------------------------

local LONG, WIDE, DEEP, WALL = 6.4, 3, 1.5, 0.2

local function box(): (Model, Model)
	local parts = {
		Build.part("Block", Vector3.new(WIDE, WALL, LONG), CFrame.new(0, WALL / 2, 0), WALNUT),
		Build.part("Block", Vector3.new(WIDE - 0.4, 0.06, LONG - 0.4), CFrame.new(0, WALL + 0.03, 0), FELT),
	}
	for side = -1, 1, 2 do
		local along, across =
			CFrame.new(side * (WIDE - WALL) / 2, DEEP / 2, 0), CFrame.new(0, DEEP / 2, side * (LONG - WALL) / 2)
		table.insert(parts, Build.part("Block", Vector3.new(WALL, DEEP, LONG), along, WALNUT))
		table.insert(parts, Build.part("Block", Vector3.new(WIDE, DEEP, WALL), across, WALNUT))
	end
	-- The lid is a chess board, as it should be. Its pivot is the hinge.
	local lid = { Build.part("Block", Vector3.new(WIDE, WALL, LONG), CFrame.new(-WIDE / 2, 0, 0), WALNUT) }
	local across, along = 4, 8
	local size = Vector3.new((WIDE - 0.3) / across, 0.06, (LONG - 0.3) / along)
	for i = 0, across * along - 1 do
		local x, z = i % across, i // across
		if (x + z) % 2 == 0 then
			local at = CFrame.new(-WIDE / 2 + (x - 1.5) * size.X, WALL / 2 + 0.02, (z - 3.5) * size.Z)
			table.insert(lid, Build.part("Block", size, at, IVORY, { Shadow = false }))
		end
	end
	table.insert(lid, Build.part("Block", Vector3.new(0.12, 0.4, 0.5), CFrame.new(-WIDE, -0.15, 0), BRASS))
	return Build.model("Box", parts), Build.model("Lid", lid)
end

function Endings.KoBox(plan: Plan)
	local case, lid = box()
	show(case)
	show(lid)
	local middle = plan.Foot * CFrame.new(0, 0, -plan.Height / 2 - 0.2)
	play(plan, function(now)
		-- It comes up around the falling piece, shuts, jumps once, and goes.
		local up = over(part(now, 0.1, 0.34))
		local gone = smooth(part(now, 1.24, SECONDS))
		local hop = math.sin(part(now, 0.98, 1.16) * math.pi) * 0.5
		local at = middle * CFrame.new(0, -DEEP * (1 - up) - (DEEP + 0.5) * gone + hop, 0)
		case:PivotTo(at)
		local shut = part(now, 0.66, 0.92) ^ 2
		lid:PivotTo(at * CFrame.new(WIDE / 2, DEEP, 0) * CFrame.Angles(0, 0, -math.rad(112) * (1 - shut)))
		if now < 0.92 then
			local lies = part(now, 0.26, 0.6) ^ 2.2
			plan.Piece:PivotTo(CFrame.new(0, 0.55 * lies, 0) * tipped(plan, lies))
		else
			plan.Piece:PivotTo(Pool.Away)
		end
	end, {
		{
			0.1,
			function()
				Sounds.play("BoardClack", middle.Position, { Pitch = 0.8 })
			end,
		},
		{
			0.6,
			function()
				Sounds.play("WoodFall", middle.Position)
			end,
		},
		{
			0.92,
			function()
				Sounds.play("BoardClack", middle.Position, { Pitch = 0.6 })
				Fx.dust(middle.Position, 3)
			end,
		},
	}, function()
		case:Destroy()
		lid:Destroy()
	end)
end

------------------------------------------------------------------------------------------------
-- 0-1
------------------------------------------------------------------------------------------------

local STAMP = Vector3.new(5, 0.5, 3)

function Endings.KoStamp(plan: Plan)
	local stamp = Build.model("Stamp", {
		Build.part("Block", Vector3.new(STAMP.X, 0.3, STAMP.Z), CFrame.new(0, 0.15, 0), FLAG),
		Build.part("Block", Vector3.new(STAMP.X + 0.3, 0.9, STAMP.Z + 0.3), CFrame.new(0, 0.75, 0), WALNUT),
		Build.disc(1, 1.8, CFrame.new(0, 2.1, 0), WALNUT),
		Build.part("Ball", Vector3.one * 1.7, CFrame.new(0, 3.5, 0), BRASS),
	})
	show(stamp)
	local print = Build.part("Block", Vector3.new(STAMP.X, 0.06, STAMP.Z), Pool.Away, IVORY, { Anchored = true })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(150, 90) -- scaled text stops at 100 pixels
	gui.Parent = print
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Text, text.TextScaled, text.TextColor3 = "0-1", true, FLAG
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = gui
	print.Parent = workspace:FindFirstChild("Effects")
	local foot = plan.Foot
	play(plan, function(now)
		local falls, lifts = part(now, 0.16, 0.36) ^ 2.6, smooth(part(now, 0.62, 0.9))
		local high = 7.5 * (1 - falls) + 7 * lifts
		local there = now > 0.12 and now < 0.88
		stamp:PivotTo(
			if there then foot * CFrame.new(0, high, 0) * CFrame.Angles(0.25 * lifts, 0, 0.1 * lifts) else Pool.Away
		)
		plan.Piece:PivotTo(if now < 0.33 then foot else Pool.Away)
		-- The sheet sticks to the stamp for a moment and is pulled upright, to be read by whoever did it.
		local pulled = over(part(now, 0.64, 0.96))
		print.CFrame = if now > 0.36
			then foot * CFrame.new(0, 0.06 + 4.6 * pulled, 0) * CFrame.Angles(math.rad(80) * pulled, 0, 0)
			else Pool.Away
		local faded = smooth(part(now, 1.2, SECONDS))
		text.TextTransparency, print.Transparency = faded, faded
	end, {
		{
			0.36,
			function()
				Sounds.play("WoodFall", foot.Position)
				Sounds.play("SoftThump", foot.Position)
				Fx.dust(foot.Position, 4)
				Fx.debris(foot.Position, 10, 9, WALNUT)
			end,
		},
	}, function()
		stamp:Destroy()
		print:Destroy()
	end)
end

------------------------------------------------------------------------------------------------
-- Pigeons
------------------------------------------------------------------------------------------------

local PIGEONS, HIGH, FAR = 6, 6.5, 3.4

local function pigeon(color: Color3): (Model, { BasePart })
	local shade = Build.darker(color, 0.25)
	local model = Build.model("Pigeon", {
		Build.part("Ball", Vector3.new(0.75, 0.7, 1.5), CFrame.new(), color),
		Build.part("Ball", Vector3.one * 0.55, CFrame.new(0, 0.38, -0.72), shade),
		Build.part("Block", Vector3.new(0.12, 0.1, 0.28), CFrame.new(0, 0.34, -1.08), BRASS),
		Build.part("Block", Vector3.new(0.6, 0.07, 0.75), CFrame.new(0, 0.08, 0.95) * CFrame.Angles(0.15, 0, 0), shade),
	})
	local wings = {}
	for side = 1, 2 do
		wings[side] =
			Pool.take("Block", Vector3.new(1.25, 0.06, 0.85), Pool.Away, { Color = Build.lighter(color, 0.25) })
	end
	return model, wings
end

function Endings.KoPigeons(plan: Plan)
	local birds = {}
	for i = 1, PIGEONS do
		local model, wings = pigeon(if i % 3 == 0 then plan.Color else IVORY)
		show(model)
		birds[i] = { Model = model, Wings = wings, Turn = i / PIGEONS * math.pi * 2, Late = i % 3 * 0.05 }
	end
	play(plan, function(now)
		plan.Piece:PivotTo(if now < 0.2 then plan.Foot * CFrame.Angles(0, 0, math.sin(now * 70) * 0.05) else Pool.Away)
		for i, bird in birds do
			local t = part(now, 0.2 + bird.Late, SECONDS)
			local out = 1 - (1 - t) ^ 2
			local turn = bird.Turn + t * 1.3
			local at = plan.Foot
				* CFrame.new(
					math.cos(turn) * FAR * out,
					1.4 + i * 0.35 + (HIGH - 2) * t ^ 1.3,
					math.sin(turn) * FAR * out
				)
			local size = smooth(part(t, 0, 0.12)) * (1 - smooth(part(t, 0.8, 1)))
			if size <= 0.02 then
				at = Pool.Away
			end
			-- Outwards and up, beak first.
			local pose = CFrame.new(at.Position)
				* plan.Foot.Rotation
				* CFrame.Angles(0, -turn - math.pi / 2 - 0.5, 0)
				* CFrame.Angles(0.35, 0, 0)
			bird.Model:ScaleTo(math.max(size, 0.02))
			bird.Model:PivotTo(pose)
			local flap = math.sin(now * 42 + i) * 0.95
			for side, wing in bird.Wings do
				local sign = if side == 1 then -1 else 1
				wing.Size = Vector3.new(1.25, 0.06, 0.85) * math.max(size, 0.02)
				wing.CFrame = pose
					* CFrame.new(sign * 0.22 * size, 0.24 * size, 0.05)
					* CFrame.Angles(0, 0, sign * flap)
					* CFrame.new(sign * 0.62 * size, 0, 0)
			end
		end
	end, {
		{
			0.2,
			function()
				Sounds.play("Dash", plan.Foot.Position, { Pitch = 1.3 })
				Fx.squares(CFrame.lookAlong(plan.Foot.Position + Vector3.new(0, 2.5, 0), Vector3.yAxis), 16, 11, IVORY)
			end,
		},
	}, function()
		for _, bird in birds do
			bird.Model:Destroy()
			for _, wing in bird.Wings do
				Pool.give(wing)
			end
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Fanfare
------------------------------------------------------------------------------------------------

local SMALL, TALL = 2.6, 4.4

function Endings.KoPromotion(plan: Plan)
	local main = Build.rgb(plan.By.Character.Colors.Main)
	local pawn = Pieces.piece("Pawn", SMALL, { Color = IVORY, Trim = main })
	local queen = Pieces.piece("Queen", TALL, { Color = BRASS, Trim = main })
	show(pawn)
	show(queen)
	-- Beside the loser, where whoever did it doesn't stand in front of it.
	local at = plan.Foot * CFrame.new(3.2, 0, 0.6) * CFrame.Angles(0, math.pi, 0)
	play(plan, function(now)
		plan.Piece:PivotTo(if now < 0.95 then tipped(plan, part(now, 0.16, 0.5) ^ 2.4) else Pool.Away)
		local comes = part(now, 0.12, 0.42)
		local step = if comes < 1 then at * CFrame.new(0, 0.7 * math.sin(comes * math.pi), 2.4 * (1 - comes)) else at
		pawn:PivotTo(if now > 0.12 and now < 0.62 then step else Pool.Away)
		if now >= 0.62 then
			local grown = over(part(now, 0.62, 0.84)) * (1 - smooth(part(now, 1.36, SECONDS)))
			queen:ScaleTo(math.max(grown, 0.03))
			queen:PivotTo(at * CFrame.Angles(0, now * 5, 0))
		end
	end, {
		{
			0.42,
			function()
				Sounds.play("BoardClack", at.Position, { Pitch = 1.2 })
			end,
		},
		{
			0.5,
			function()
				Sounds.play("WoodFall", plan.Foot.Position)
				Fx.dust(plan.Foot.Position + plan.Foot.LookVector * plan.Height * 0.6, 3)
			end,
		},
		{
			0.62,
			function()
				Sounds.play("TaDa", at.Position, { Volume = 0.7 })
				Fx.star(at.Position + Vector3.new(0, 2.6, 0), 4.5, BRASS)
				for _, color in { BRASS, main, IVORY } do
					Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, 2.4, 0), Vector3.yAxis), 8, 13, color)
				end
			end,
		},
		{
			0.95,
			function()
				Fx.squares(
					CFrame.lookAlong(plan.Foot.Position + plan.Foot.LookVector * 2.5, Vector3.yAxis),
					12,
					8,
					WALNUT
				)
			end,
		},
	}, function()
		pawn:Destroy()
		queen:Destroy()
	end)
end

return Endings
