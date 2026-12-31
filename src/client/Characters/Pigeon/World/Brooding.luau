--!strict
--[[
	Brooding: The Park as those outside see it. A pigeon as big as a house has sat down on everybody and keeps them warm. Its head
	follows whoever stands nearest, one eye at a time. When somebody strikes it, it is offended and loses feathers.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local RunService = game:GetService("RunService")

type Bit = { Part: BasePart, At: CFrame, Head: boolean? }

local CORAL, BRASS, BEAK = Color3.fromRGB(226, 106, 92), Color3.fromRGB(232, 182, 74), Color3.fromRGB(70, 66, 74)
local HEAD_AT = Vector3.new(0, 1.16, -0.84) -- all lengths here are shares of the radius
local STRAWS = 26
local TURNS_EVERY = 0.9 -- seconds: it looks with one eye, then with the other
local ASIDE = 0.95 -- radians its head is turned away from what it looks at
local WOBBLES = 0.5

local Brooding = {}

local function parts(folder: Folder, at: CFrame, r: number): { Bit }
	local bits: { Bit } = {}
	local function add(
		kind: Build.Shape,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		turn: CFrame?,
		head: boolean?
	)
		local place = CFrame.new(Vector3.new(x, y, z) * r) * (turn or CFrame.identity)
		local part = Build.part(kind, size * r, at, color, { Anchored = true, Shadow = false })
		part.Parent = folder
		table.insert(bits, { Part = part, At = place, Head = head })
	end
	local light = Build.lighter(Look.Grey, 0.3)
	add("Ball", 0, 0.02, 0, Vector3.new(2.16, 2.1, 2.3), light)
	add("Ball", 0, 0.26, 0.42, Vector3.new(1.86, 1.5, 1.9), Look.Grey)
	add("Ball", 0, 0.72, -0.66, Vector3.new(1.24, 0.96, 1.1), Look.Purple, Build.turn(-14, 0, 0))
	add("Ball", 0, 0.92, -0.74, Vector3.new(0.98, 0.7, 0.9), Look.Green, Build.turn(-10, 0, 0))
	for _, side in { -1, 1 } do
		add(
			"Ball",
			side * 0.94,
			0.34,
			0.2,
			Vector3.new(0.46, 1.06, 1.7),
			Build.lighter(Look.Grey, 0.45),
			Build.turn(-8, side * 6, 0)
		)
		for i = 0, 1 do
			add(
				"Ball",
				side * 1.1,
				0.3,
				0.42 + i * 0.26,
				Vector3.new(0.2, 0.74, 0.11),
				Look.Ink,
				Build.turn(-14, side * 6, 0)
			)
		end
		-- One foot looks out in front, on each side.
		for toe = -1, 1 do
			add(
				"Block",
				side * 0.5 + toe * 0.12,
				0.05,
				-1.2,
				Vector3.new(0.09, 0.09, 0.34),
				CORAL,
				Build.turn(0, toe * -24, 0)
			)
		end
	end
	for i = -2, 2 do
		local turn = CFrame.Angles(0, i * 0.17, 0)
		local place = turn * CFrame.new(0, 0.42 - math.abs(i) * 0.03, 1.5)
		add(
			"Block",
			place.X,
			place.Y,
			place.Z,
			Vector3.new(0.26, 0.05, 0.9),
			Build.darker(Look.Grey, 0.1),
			turn * Build.turn(-12, 0, 0)
		)
		local tip = turn * CFrame.new(0, 0.5 - math.abs(i) * 0.03, 1.86)
		add("Block", tip.X, tip.Y, tip.Z, Vector3.new(0.265, 0.055, 0.16), Look.Ink, turn * Build.turn(-12, 0, 0))
	end
	-- The head, seen from its own middle
	local skin = Build.darker(Look.Grey, 0.26)
	add("Ball", 0, 0, 0, Vector3.new(0.74, 0.8, 0.76), skin, nil, true)
	for _, side in { -1, 1 } do
		add("Ball", side * 0.29, 0.06, -0.12, Vector3.new(0.16, 0.34, 0.34), Look.Paper, nil, true)
		add("Ball", side * 0.33, 0.06, -0.13, Vector3.new(0.12, 0.27, 0.27), Look.Orange, nil, true)
		add("Ball", side * 0.375, 0.06, -0.135, Vector3.new(0.06, 0.12, 0.12), Look.Ink, nil, true)
		add("Block", side * 0.32, 0.22, -0.13, Vector3.new(0.16, 0.05, 0.36), skin, Build.turn(-10, 0, 0), true)
		add("Ball", side * 0.05, 0, -0.4, Vector3.new(0.12, 0.09, 0.14), Look.Paper, nil, true)
	end
	add("Block", 0, -0.07, -0.48, Vector3.new(0.13, 0.1, 0.34), BEAK, Build.turn(-12, 0, 0), true)
	local crown = CFrame.new(0.06, 0.44, 0.02) * Build.turn(6, 0, -14)
	add(
		"Cylinder",
		crown.X,
		crown.Y,
		crown.Z,
		Vector3.new(0.1, 0.42, 0.42),
		BRASS,
		crown.Rotation * Build.turn(0, 0, 90),
		true
	)
	for i = 1, 5 do
		local tip = crown * CFrame.Angles(0, i * math.pi * 0.4, 0) * CFrame.new(0, 0.11, -0.17)
		add("Wedge", tip.X, tip.Y, tip.Z, Vector3.new(0.07, 0.2, 0.12), BRASS, tip.Rotation, true)
	end
	for i = 1, STRAWS do
		local around = CFrame.Angles(0, i / STRAWS * math.pi * 2, 0)
		local place = around * CFrame.new(0, 0.05 + (i % 3) * 0.06, -1.14)
		add(
			"Block",
			place.X,
			place.Y,
			place.Z,
			Vector3.new(0.52, 0.06, 0.06),
			if i % 3 == 0 then Look.Crust else Look.Crumb,
			around * Build.turn(0, (i % 5 - 2) * 13, (i % 3 - 1) * 12)
		)
	end
	return bits
end

-- Which way it looks, from its head: at whoever is nearest, with the eye of that side.
local function nearest(from: Vector3): Vector3?
	local found, distance = nil, math.huge
	for _, body in Bodies.all() do
		local far = (body.Root.Position - from).Magnitude
		if far < distance then
			found, distance = body.Root.Position, far
		end
	end
	return found
end

function Brooding.build(folder: Folder, at: CFrame, radius: number, maid: ClientTypes.Maid): (number) -> ()
	local bits = parts(folder, at, radius)
	Look.sound("ParkOpens", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Pale)
	Fx.dust(at.Position, radius)
	local list: { BasePart }, frames: { CFrame } = {}, {}
	for i, bit in bits do
		list[i] = bit.Part
	end
	local clock, struck, looks, side, wait = 0, math.huge, CFrame.identity, 1, 0
	local head = at * CFrame.new(HEAD_AT * radius)
	maid:Connect(RunService.RenderStepped, function(dt: number)
		clock += dt
		struck += dt
		wait -= dt
		if wait <= 0 then
			wait = TURNS_EVERY
			side = -side
			local goal = nearest(head.Position)
			if goal then
				local way = head:PointToObjectSpace(goal)
				local yaw = math.clamp(math.atan2(-way.X, -way.Z), -2.2, 2.2)
				local pitch =
					math.clamp(math.atan2(way.Y, math.max(1, Vector3.new(way.X, 0, way.Z).Magnitude)), -0.7, 0.3)
				looks = CFrame.Angles(0, yaw + side * ASIDE, 0) * CFrame.Angles(pitch * 0.6, 0, side * 0.12)
			end
		end
		-- Sits down with a wobble, breathes, and is shaken by every blow.
		local lands = math.exp(-clock * 5) * math.cos(clock * 17)
		local shaken = if struck < WOBBLES then (1 - struck / WOBBLES) * math.sin(struck * 46) * 0.05 else 0
		local tall = 1 + 0.014 * math.sin(clock * 1.7) + 0.22 * lands + shaken
		local wide = 1 - 0.1 * lands - shaken * 0.6
		for i, bit in bits do
			local place = bit.At
			if bit.Head then
				local neck = HEAD_AT * radius
				place = CFrame.new(neck.X * wide, neck.Y * tall, neck.Z * wide) * looks * place
			else
				place = CFrame.new(place.X * wide, place.Y * tall, place.Z * wide) * place.Rotation
			end
			frames[i] = at * place
		end
		workspace:BulkMoveTo(list, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	local function feathers(count: number, speed: number)
		local up = CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.8, 0), Vector3.yAxis)
		Look.feathers(up, count, speed)
	end
	maid:Add(function()
		feathers(30, 34)
		Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), radius * 2.6, 0.35, Look.Pale)
		Fx.dust(at.Position, radius)
	end)
	return function()
		struck = 0
		feathers(7, 20)
		Look.sound("CooShort", at.Position)
	end
end

return Brooding
