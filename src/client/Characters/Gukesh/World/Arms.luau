--!strict
--[[
	Arms: the four arms of the old game, carved in stone, as tall as houses: a row of foot soldiers, a horse, an elephant, a chariot. They stand
	at the water until it is their turn. Then they are picked up like pieces and set down on the squares they strike (Core/FourArms); only the
	chariot drives. The elephant is lifted highest and comes down hardest.
]]

local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Court = require("./Court")
local FourArms = require("@game/ReplicatedStorage/Shared/Core/FourArms")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Quality = require("../../../Fx/Quality")
local Timeline = require("../../../Fx/Timeline")

type Figure = { Model: Model, Home: CFrame, At: CFrame }
type Arm = { Figures: { Figure }, Stop: (() -> ())? }
export type Arms = { Center: CFrame, Of: { [string]: Arm } }

local RULES: any = (Characters.get("Gukesh").Domain :: any).Params
local MARBLE, STONE, SHADE = Court.Marble, Court.Sandstone, Court.Shade
local GREY, GREY_DARK = Color3.fromRGB(132, 128, 138), Color3.fromRGB(98, 92, 106)
local BLUE, GOLD, INK = Color3.fromRGB(44, 62, 148), Color3.fromRGB(246, 168, 48), Color3.fromRGB(20, 25, 54)
local WOOD = Color3.fromRGB(128, 72, 46)

local LANDS = 0.86 -- share of the warning at which a lifted one begins to come down
local LIFT = { Foot = 13, Horse = 24, Elephant = 46, Chariot = 9 } :: { [string]: number }
local RESTS, RETURNS = 0.45, 0.8 -- seconds: it stays on its squares, and is carried back
local DRIVES = 0.3 -- seconds in which the chariot crosses the board

local Arms = {}

local standing: { [Instance]: Arms } = {}

------------------------------------------------------------------------------------------------
-- How they are carved. Everything looks along -z; the pivot is on the floor in the middle
------------------------------------------------------------------------------------------------

type Add = (Build.Shape, { number }, CFrame, Color3) -> ()

local at, turn = CFrame.new, Build.turn

local function carve(name: string, make: (Add) -> ()): Model
	local parts: { BasePart } = {}
	make(function(shape, size, where, color)
		table.insert(parts, Build.part(shape, Vector3.new(size[1], size[2], size[3]), where, color, { Shadow = false }))
	end)
	local model = Build.model(name, parts)
	model.WorldPivot = CFrame.identity
	return model
end

-- The woven border again, as the hem of a cloth: a band and its diamonds. long: along z.
local function hem(add: Add, where: CFrame, long: number, high: number, count: number)
	add("Block", { 0.4, high, long }, where, GOLD)
	for i = 1, count do
		local z = ((i - 0.5) / count - 0.5) * long
		local side = high * 0.52
		add("Block", { 0.6, side, side }, where * at(0, 0, z) * turn(45, 0, 0), if i % 2 == 0 then STONE else INK)
	end
end

local function footSoldier(index: number): Model
	local light = index % 2 == 0
	local body, coat = if light then MARBLE else STONE, if light then BLUE else INK
	return carve("Foot", function(add)
		add("Block", { 6, 0.9, 6 }, at(0, 0.45, 0), SHADE)
		add("Block", { 4, 4.6, 2.8 }, at(0, 3.2, 0), coat)
		add("Block", { 4.4, 0.7, 3.2 }, at(0, 1.3, 0), GOLD)
		add("Block", { 4.4, 3.4, 2.6 }, at(0, 7.1, 0), body)
		add("Ball", { 2.7, 2.9, 2.7 }, at(0, 10.2, 0), body)
		add("Ball", { 3.2, 2, 3.2 }, at(0, 11.2, 0), coat)
		add("Block", { 0.7, 1.4, 0.7 }, at(0, 12.6, 0), GOLD)
		-- A round shield in front and a spear beside it.
		add("Cylinder", { 0.7, 5.4, 5.4 }, at(-0.7, 6, -2.1) * turn(0, 90, 0), if light then STONE else MARBLE)
		add("Cylinder", { 0.9, 2, 2 }, at(-0.7, 6, -2.3) * turn(0, 90, 0), GOLD)
		add("Block", { 0.45, 13.4, 0.45 }, at(2.7, 7.4, -1), WOOD)
		add("Block", { 1.2, 1.2, 0.4 }, at(2.7, 14.2, -1) * turn(0, 0, 45), MARBLE)
	end)
end

local function horse(): Model
	return carve("Horse", function(add)
		add("Block", { 9, 1, 15 }, at(0, 0.5, 0), SHADE)
		-- Up on its hind legs.
		local body = at(0, 10.2, 1.6) * turn(24, 0, 0)
		add("Block", { 5, 5.4, 10 }, body, MARBLE)
		for side = -1, 1, 2 do
			add("Block", { 1.7, 6.6, 2 }, at(side * 1.6, 4.2, 5.2) * turn(-10, 0, 0), MARBLE)
			add("Block", { 1.5, 4.4, 1.7 }, body * at(side * 1.6, -2.4, -5) * turn(58, 0, 0), MARBLE)
			add("Block", { 1.4, 3.6, 1.5 }, body * at(side * 1.6, -4.4, -5.6) * turn(-20, 0, 0), MARBLE)
			add("Block", { 0.7, 1.7, 0.8 }, body * at(side * 0.8, 11, -5.8), MARBLE)
			hem(add, body * at(side * 2.7, -1.7, 1.2), 5, 1.2, 3)
		end
		add("Block", { 5.5, 4.4, 5 }, body * at(0, 0.8, 1.2), BLUE)
		add("Block", { 3.4, 8, 3.6 }, body * at(0, 5.4, -4.6) * turn(22, 0, 0), MARBLE)
		add("Block", { 2.8, 3, 6 }, body * at(0, 9, -7.6) * turn(-34, 0, 0), MARBLE)
		add("Block", { 1, 9, 1.6 }, body * at(0, 6.4, -2.5) * turn(22, 0, 0), STONE)
		add("Block", { 3, 0.7, 1 }, body * at(0, 8.6, -9.2) * turn(-34, 0, 0), GOLD)
		add("Block", { 1.4, 7, 1.6 }, at(0, 7, 8.4) * turn(28, 0, 0), STONE)
	end)
end

local function elephant(): Model
	return carve("Elephant", function(add)
		add("Block", { 21, 1.6, 27 }, at(0, 0.8, 1), SHADE)
		add("Block", { 19, 0.8, 25 }, at(0, 1.8, 1), STONE)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				add("Block", { 5, 9.4, 5 }, at(x * 4.6, 6.6, 2 + z * 6.4), GREY)
				add("Block", { 5.4, 1.4, 5.4 }, at(x * 4.6, 2.9, 2 + z * 6.4), GREY_DARK)
			end
		end
		add("Block", { 14.4, 11.6, 18 }, at(0, 15.8, 2), GREY)
		add("Ball", { 14, 7, 17 }, at(0, 21.4, 2), GREY)
		-- Head, brow, ears that stand out, and a trunk that is raised: he announces himself.
		local head = at(0, 19.6, -9.6)
		add("Block", { 9.4, 9.4, 8 }, head, GREY)
		add("Ball", { 9, 6, 7 }, head * at(0, 4.6, 0.4), GREY)
		for side = -1, 1, 2 do
			add("Block", { 7.4, 9, 1 }, head * at(side * 7.4, 0.4, 1.8) * turn(0, side * 24, side * -8), GREY_DARK)
			add("Block", { 5, 6, 0.5 }, head * at(side * 7.3, 0.2, 1.1) * turn(0, side * 24, side * -8), STONE)
			add("Ball", { 1, 1.2, 1 }, head * at(side * 3.6, 1.2, -3.9), INK)
			add("Cylinder", { 7, 1.4, 1.4 }, head * at(side * 3.1, -4.4, -6) * turn(24, 90, 0), MARBLE)
			-- The cloth on his back hangs down both sides.
			add("Block", { 0.7, 10.6, 12 }, at(side * 7.5, 16.4, 3), BLUE)
			hem(add, at(side * 7.7, 11.6, 3), 12, 2, 6)
		end
		add("Block", { 15.6, 0.9, 12 }, at(0, 24.6, 3), BLUE)
		add("Block", { 4, 6, 3.8 }, head * at(0, -4.8, -5) * turn(18, 0, 0), GREY)
		add("Block", { 3.2, 5.4, 3 }, head * at(0, -6.6, -8.4) * turn(66, 0, 0), GREY)
		add("Block", { 2.6, 6.6, 2.4 }, head * at(0, -4, -11.4) * turn(-14, 0, 0), GREY)
		-- A cloth over the brow, plain, with a hem.
		add("Block", { 5, 4.4, 0.6 }, head * at(0, 2.6, -4), BLUE)
		add("Block", { 5.2, 0.8, 0.7 }, head * at(0, 0.6, -4), GOLD)
		-- An empty seat under a small roof.
		add("Block", { 9, 2.6, 8 }, at(0, 26.2, 3), WOOD)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				add("Block", { 0.7, 6, 0.7 }, at(x * 4, 30, 3 + z * 3.4), GOLD)
			end
		end
		add("Block", { 10.4, 0.9, 9.4 }, at(0, 33.2, 3), STONE)
		add("Ball", { 7.4, 4.4, 6.8 }, at(0, 33.8, 3), MARBLE)
		add("Block", { 0.9, 7, 0.9 }, at(0, 15, 11.6) * turn(10, 0, 0), GREY_DARK)
	end)
end

local SPOKES = 3 -- bars across a wheel
local function chariot(): Model
	return carve("Chariot", function(add)
		add("Block", { 8.4, 1.2, 14 }, at(0, 6, 0), WOOD)
		for side = -1, 1, 2 do
			local wheel = at(side * 6, 5.6, 1)
			add("Cylinder", { 1.2, 11.2, 11.2 }, wheel, SHADE)
			add("Cylinder", { 1.5, 8.8, 8.8 }, wheel, STONE)
			add("Cylinder", { 2.2, 2.6, 2.6 }, wheel, GOLD)
			for i = 1, SPOKES do
				add("Block", { 1.8, 9.4, 0.9 }, wheel * turn(180 / SPOKES * i, 0, 0), MARBLE)
			end
			add("Block", { 0.8, 4.4, 11 }, at(side * 4, 8.8, 1), BLUE)
			hem(add, at(side * 4.3, 7.4, 1), 11, 1.5, 5)
			add("Block", { 0.8, 9, 0.8 }, at(side * 3.6, 13.4, 5.6), GOLD)
			add("Block", { 0.8, 9, 0.8 }, at(side * 3.6, 13.4, -3), GOLD)
		end
		add("Block", { 8.8, 5.6, 0.9 }, at(0, 9.2, -5.4), STONE)
		add("Block", { 10, 1, 12.4 }, at(0, 18.2, 1.3), STONE)
		add("Block", { 7, 1.6, 9 }, at(0, 19.4, 1.3), MARBLE)
		add("Block", { 3.6, 1.4, 5 }, at(0, 20.8, 1.3), STONE)
		-- The pole, and a blade of marble at the end of it.
		add("Block", { 1, 1, 11 }, at(0, 5.6, -11), WOOD)
		add("Block", { 6, 0.9, 0.9 }, at(0, 5.8, -15.6), WOOD)
		add("Block", { 2.4, 2.4, 0.8 }, at(0, 5.8, -16.8) * turn(0, 90, 0) * turn(0, 0, 45), MARBLE)
	end)
end

------------------------------------------------------------------------------------------------
-- Where they stand
------------------------------------------------------------------------------------------------

local function facing(from: Vector3, to: Vector3): CFrame
	return CFrame.lookAt(from, Vector3.new(to.X, from.Y, to.Z))
end

function Arms.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid): Arms
	local arms: Arms = { Center = center, Of = {} }
	local function put(model: Model, home: CFrame): Figure
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		model:PivotTo(center * home)
		model.Parent = folder
		task.wait()
		return { Model = model, Home = home, At = home }
	end
	local soldiers = {}
	local every = if Quality.limits().Detail >= 0.6 then 1 else 2
	for file = 1, RULES.Squares, every do
		local x = FourArms.middle(RULES, file, 1)
		table.insert(soldiers, put(footSoldier(file // every), at(x, 0, Court.Line) * CFrame.Angles(0, math.pi, 0)))
	end
	local places = Court.Bastions
	arms.Of.Foot = { Figures = soldiers }
	arms.Of.Horse = { Figures = { put(horse(), facing(places.Horse, Vector3.new(0, 0, 10))) } }
	arms.Of.Elephant = { Figures = { put(elephant(), facing(places.Elephant, Vector3.new(0, 0, 10))) } }
	arms.Of.Chariot = { Figures = { put(chariot(), facing(places.Chariot, Vector3.new(0, 0, 10))) } }
	standing[folder] = arms
	maid:Add(function()
		standing[folder] = nil
		for _, arm in arms.Of do
			if arm.Stop then
				arm.Stop()
			end
		end
	end)
	return arms
end

-- Those of the board this spot is on.
function Arms.near(spot: Vector3): Arms?
	for _, arms in standing do
		if (arms.Center.Position - spot).Magnitude < 2 * Court.Board then
			return arms
		end
	end
	return nil
end

local function place(arms: Arms, figure: Figure, where: CFrame)
	figure.At = where
	figure.Model:PivotTo(arms.Center * where)
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Picked up from `from`, carried high over the board, held for a moment, and set down on `to` when t is 1.
local function carried(from: CFrame, to: CFrame, lift: number, t: number): CFrame
	local along = smooth(t / (LANDS * 0.8))
	local flat = from:Lerp(to, along)
	local up = if t < LANDS then lift * smooth(t / (LANDS * 0.6)) else lift * (1 - ((t - LANDS) / (1 - LANDS)) ^ 2.2)
	return flat + Vector3.new(0, up, 0)
end

local function middle(file: number, rank: number): Vector3
	local x, z = FourArms.middle(RULES, file, rank)
	return Vector3.new(x, 0, z)
end

-- Where each figure of an arm is set down for this turn.
local function goals(name: string, turnOf: FourArms.Turn, count: number): { CFrame }
	local file, rank = turnOf.File, turnOf.Rank
	if name == "Foot" then
		local list = {}
		for i = 1, count do
			local own = 1 + (i - 1) * (RULES.Squares / count)
			list[i] = CFrame.new(middle(own, rank + 0.5)) * CFrame.Angles(0, if turnOf.Turned then 0 else math.pi, 0)
		end
		return list
	elseif name == "Horse" then
		local side = if turnOf.Turned then file - 1 else file + 1
		return { facing(middle(side, rank), middle(side + (side - file), rank)) }
	elseif name == "Elephant" then
		return { facing(middle(file, rank), Vector3.new(middle(file, rank).X * 0.5, 0, 60)) }
	end
	local out = Court.Board + 6
	local from = if turnOf.Turned then out else -out
	return { facing(Vector3.new(middle(file + 0.5, 1).X, 0, from), Vector3.new(middle(file + 0.5, 1).X, 0, 0)) }
end

local function armOf(arms: Arms, turnOf: FourArms.Turn): (Arm, string)
	local name = FourArms.Names[turnOf.Arm]
	return arms.Of[name], name
end

local function stop(arm: Arm)
	if arm.Stop then
		arm.Stop()
		arm.Stop = nil
	end
end

-- Everybody sees where, and has so many seconds.
function Arms.warn(arms: Arms, turnOf: FourArms.Turn, seconds: number)
	local arm, name = armOf(arms, turnOf)
	stop(arm)
	local starts = {}
	for i, figure in arm.Figures do
		starts[i] = figure.At
	end
	local to = goals(name, turnOf, #arm.Figures)
	if name == "Chariot" then
		local figure, across = arm.Figures[1], CFrame.new(0, 0, -2 * (Court.Board + 6))
		-- It is at its end of the files in good time, rolls back a little, and is through when the time is up.
		arm.Stop = Timeline.add(seconds + DRIVES * 0.35, function(t)
			local now = t * (seconds + DRIVES * 0.35)
			local set = math.min(1, now / (seconds * 0.5))
			local rolls = math.clamp((now - seconds + DRIVES * 0.65) / DRIVES, 0, 1)
			local back = 5 * smooth((now - seconds * 0.5) / (seconds * 0.3)) * (1 - math.min(1, rolls * 4))
			local own = if set < 1 then carried(starts[1], to[1], LIFT.Chariot, set) else to[1] * CFrame.new(0, 0, back)
			place(arms, figure, own * CFrame.new(0, 0, across.Z * rolls))
		end)
		return
	end
	local bent: CFrame? = nil
	if name == "Horse" then
		-- First to where its path begins, then along the bend.
		bent = facing(middle(turnOf.File, turnOf.Rank + 2), middle(turnOf.File, turnOf.Rank))
	end
	arm.Stop = Timeline.add(seconds, function(t)
		for i, figure in arm.Figures do
			if bent then
				local first = 0.5
				if t < first then
					place(arms, figure, carried(starts[i], bent, LIFT.Horse * 0.7, t / first))
				else
					place(arms, figure, carried(bent, to[i], LIFT.Horse, (t - first) / (1 - first)))
				end
			else
				-- The row comes down like one, but not quite at once.
				local late = if name == "Foot" then 0.04 * math.abs(math.sin(i * 2.4)) else 0
				place(arms, figure, carried(starts[i], to[i], LIFT[name], math.clamp((t - late) / (1 - late), 0, 1)))
			end
		end
	end)
end

local function home(arms: Arms, arm: Arm, name: string, rests: number)
	local starts = {}
	arm.Stop = Timeline.add(RETURNS, function(t)
		for i, figure in arm.Figures do
			starts[i] = starts[i] or figure.At
			local flat = starts[i]:Lerp(figure.Home, smooth(t))
			place(arms, figure, flat + Vector3.new(0, LIFT[name] * 0.6 * math.sin(math.pi * t), 0))
		end
	end, nil, rests)
end

local SHAKES: { [string]: string } = { Foot = "Light", Horse = "Light", Elephant = "Heavy", Chariot = "Medium" }

function Arms.strike(arms: Arms, turnOf: FourArms.Turn)
	local arm, name = armOf(arms, turnOf)
	for _, area in FourArms.rects(RULES, turnOf) do
		local spot = (arms.Center * CFrame.new(area.X, 0, area.Z)).Position
		local small = math.min(area.Width, area.Depth)
		Fx.ring(Fx.down(spot + Vector3.new(0, 0.5, 0)), math.max(area.Width, area.Depth) * 0.8, 0.35, Look.Paper)
		Fx.dust(spot, small * 0.5)
		if name == "Elephant" then
			Look.box(spot, small, 26, 0.55)
			Fx.crack(spot, small * 0.5, 2.5)
			Fx.debris(spot, 22, 60, Court.Sandstone)
			Fx.ring(Fx.down(spot + Vector3.new(0, 1, 0)), small * 2.4, 0.5, Look.Gold)
		elseif name == "Horse" then
			Look.box(spot, small, 12, 0.4)
		end
	end
	if name == "Foot" then
		for _, goal in goals(name, turnOf, #arm.Figures) do
			Look.box((arms.Center * goal).Position, 11, 7, 0.36)
		end
	elseif name == "Chariot" then
		for _, figure in arm.Figures do
			Fx.streaks(arms.Center * figure.At * CFrame.new(0, 6, 20), 10, 40, Look.Paper)
		end
	end
	local x, z = FourArms.middle(RULES, turnOf.File, turnOf.Rank)
	Camera.shake(SHAKES[name], (arms.Center * CFrame.new(x, 0, z)).Position)
	Look.sound(`{name}Strikes`, arms.Center.Position)
	home(arms, arm, name, RESTS)
end

-- Held back: a shiver, and it is carried home without having struck.
function Arms.stay(arms: Arms, turnOf: FourArms.Turn)
	local arm, name = armOf(arms, turnOf)
	stop(arm)
	Look.sound("Stays", arms.Center.Position)
	home(arms, arm, name, 0.1)
end

-- For scenes: an arm lifted so many studs over where it stands, four at the most. where: over this spot instead, as high as you like.
function Arms.lift(arms: Arms, name: string, up: number, where: CFrame?)
	for i, figure in arms.Of[name].Figures do
		if where then
			place(arms, figure, where + Vector3.new(0, up, 0))
			continue
		end
		-- In a row they come down one after the other.
		place(arms, figure, figure.Home + Vector3.new(0, math.clamp(up - (#arms.Of[name].Figures - i) * 2, 0, 4), 0))
	end
end

function Arms.sink(arms: Arms, seconds: number)
	for _, arm in arms.Of do
		stop(arm)
	end
	Timeline.add(seconds, function(t)
		for _, arm in arms.Of do
			for _, figure in arm.Figures do
				figure.Model:PivotTo(arms.Center * figure.At * CFrame.new(0, -44 * t * t, 0))
			end
		end
	end)
end

return Arms
