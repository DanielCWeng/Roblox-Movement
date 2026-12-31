--!strict
--[[
	The queen that hit nobody. She lies there with a light over her until somebody takes her, and whoever carries her has her
	over their head, for everybody to see. How long she still lies there one sees by the ring round her.
]]

local Animator = require("../../../Anim/Animator")
local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue
type Loose = { Model: Model, At: Vector3, Turn: number, By: Body?, Stop: () -> () }

local PARAMS: any = (Characters.get("Botez").Moves :: any).Gambit.Params
local FALLS = 0.32 -- seconds, from the air onto her side
local THICK = 1.6 -- studs from the floor to the middle of her as she lies
local CARRY_TURN = 60 -- frames of the Gambit before the throw: the carrier's own pose
local HALF = Props.QueenHeight / 2
local MARKS = 12
local LONG = 60 -- seconds; the server says when she goes

local loose: { [number]: Loose } = {}

local function remove(id: number)
	local queen = loose[id]
	if queen then
		loose[id] = nil
		queen.Stop()
	end
end

local function letGo(queen: Loose)
	if queen.By then
		Animator.stop(queen.By, "Action", 0.1)
		queen.By = nil
	end
end

local function lay(id: number, at: Vector3, falls: boolean)
	remove(id)
	local model = Look.put(Props.queen())
	local queen: Loose = { Model = model, At = at, Turn = id * 1.7, By = nil, Stop = function() end }
	local marks: { BasePart } = {}
	for i = 1, MARKS do
		marks[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Pink else Look.Teal,
			Material = Enum.Material.Neon,
		})
	end
	local began, wasBy = os.clock(), false
	queen.Stop = Timeline.add(LONG, function()
		local age = os.clock() - began
		local by = queen.By
		if by then
			wasBy = true
			-- Over their head on both hands, or out of the picture with them.
			local covered = Doubles.isCovered(by) or not by.Model.Parent
			local head = by.Root.CFrame * CFrame.new(0, 4.4, 0.2)
			model:PivotTo(
				if covered then Pool.Away else head * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, -HALF, 0)
			)
			for _, mark in marks do
				mark.CFrame = Pool.Away
			end
			return
		elseif wasBy then
			began, age, wasBy = os.clock(), 0, false
		end
		local u = if falls then math.clamp(age / FALLS, 0, 1) else 1
		local bounce = if u < 1
			then (1 - u) * 5
			else math.max(0, 0.7 - (age - FALLS) * 2.4) * math.abs(math.sin((age - FALLS) * 13))
		model:PivotTo(
			CFrame.new(queen.At + Vector3.new(0, THICK + bounce, 0))
				* CFrame.Angles(0, queen.Turn, 0)
				* CFrame.Angles(math.rad(-90) - (1 - u) * 2, 0, 0)
				* CFrame.new(0, -HALF, 0)
		)
		-- The ring goes out one mark at a time.
		local left = MARKS * (1 - math.clamp(age / PARAMS.LiesSeconds, 0, 1))
		for i, mark in marks do
			local on = i <= math.ceil(left)
			mark.Size = Vector3.new(1.5, 0.08, if on then 0.28 else 0.08)
			mark.CFrame = CFrame.new(queen.At + Vector3.new(0, 0.08, 0))
				* CFrame.Angles(0, i / MARKS * math.pi * 2, 0)
				* CFrame.new(0, 0, -HALF - 1.2)
		end
	end, function()
		letGo(queen)
		model:Destroy()
		for _, mark in marks do
			Pool.give(mark)
		end
		if loose[id] == queen then
			loose[id] = nil
		end
	end)
	loose[id] = queen
end

local function lies(cue: Cue)
	local data = cue.Data
	local id, at = data.Queen, data.At
	local there = loose[id]
	if there then -- somebody dropped her
		letGo(there)
		there.At = at
	else
		lay(id, at, data.Falls == true)
	end
	Look.sound("QueenFalls", at)
	Fx.crack(at, 6)
	Fx.dust(at, 6)
end

local function taken(cue: Cue)
	local id = cue.Data.Queen
	local by = Bodies.get(cue.Data.By)
	if not by then
		return
	end
	if not loose[id] then
		lay(id, by.Root.Position, false)
	end
	loose[id].By = by
	-- Anybody can carry her, so it is the sisters' pose on whoever it is.
	Animator.play(
		by,
		"CarryQueen",
		"Action",
		{ Of = "Botez", Upper = true, Hold = true, Seconds = CARRY_TURN, FadeSeconds = 0.12 }
	)
	Look.sound("QueenTaken", by.Root)
	Fx.star(by.Root.Position + Vector3.new(0, 4, 0), 4, Look.Paper)
end

local function gone(cue: Cue)
	local queen = loose[cue.Data.Queen]
	if queen then
		if cue.Data.Reason ~= "Thrown" then
			Fx.squares(CFrame.new(queen.At + Vector3.new(0, 1, 0)), 14, 14, Look.Paper)
			Look.sound("QueenHome", queen.At)
		end
		remove(cue.Data.Queen)
	end
end

return { QueenLies = lies, QueenTaken = taken, QueenGone = gone }
