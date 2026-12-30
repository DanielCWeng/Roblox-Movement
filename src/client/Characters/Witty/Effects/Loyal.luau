--!strict
-- The loyal knight: whistled for, trots beside him, kicks, butts, and the third time looks back, bows and goes.

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Steed = require("../Steed")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local STRIDE = 0.85 -- radians per stud
local KICK, BUTT = 0.34, 0.3 -- seconds

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

local function whistle(cue: Cue)
	cue:Wait(5)
	local mouth = Hands.limb(cue.Body, "Head").CFrame * CFrame.new(0, 0.1, -1.1)
	for i = 0, 1 do
		Fx.ring(mouth * CFrame.new(0.5 * i, 0.4 * i, -0.8 * i), 1.6 + i, 0.16 + 0.05 * i, Paint.Window)
	end
end

local function order(cue: Cue)
	-- Three hoofprints, and as many of them lit as the orders it has had.
	local at = CFrame.lookAlong(Hands.feet(cue.Body), Paint.flat(cue.Body.Root.CFrame.LookVector))
		* CFrame.new(0, 0, -3)
	for i = 1, 3 do
		local lit = i <= (cue.Data.Number or 1)
		Fx.square(
			at * CFrame.new((i - 2) * 1.5, 0, 0),
			if lit then 1.2 else 0.7,
			0.06,
			if lit then Paint.Window else Paint.Indigo,
			{ Hold = 0.4 }
		)
	end
	sound("Whistle", cue.Body.Root.Position)
end

local function loyalKnight(cue: Cue)
	local height = cue.Data.Height or 4
	local steed = Steed.new(height)
	cue.Maid:Add(steed.Model)
	local age, walked, last, slow = 0, 0, cue.At.Position, 0
	local act: string?, actAt, data = nil, 0, {} :: any
	local isHere = Company.keep(cue.Body, steed.Model)
	Glow.cropCircle(cue.At.Position, 2.2, 0.8)
	Fx.squares(CFrame.lookAlong(cue.At.Position, Vector3.yAxis), 9, 13, Paint.Green)
	sound("Neigh", cue.At.Position)
	cue.Data.Said(function(name: string, more: any)
		act, actAt, data = name, age, more
		if name == "KnightKick" or name == "KnightButt" then
			sound("Hoof", steed.Model:GetPivot().Position)
		end
	end)
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		if not isHere(at.Position) then
			return
		end
		local moved = ((at.Position - last) * Vector3.new(1, 0, 1)).Magnitude
		last = at.Position
		walked += moved * STRIDE
		slow += ((if dt > 0 then moved / dt else 0) - slow) * math.min(1, dt * 12)
		local running = math.clamp(slow / 22, 0, 1)
		local feet = at
		local since = age - actAt
		if act == "KnightKick" and since < KICK then
			-- Round it goes, and both back legs come up.
			local u = since / KICK
			local up = math.sin(math.min(1, u * 1.6) * math.pi)
			steed:Pose(feet * CFrame.Angles(0, math.pi * math.min(1, u * 5), 0) * CFrame.new(0, 0, 0.9 * up), {
				Pitch = -52 * up,
				Tuck = 0.5 * up,
			})
		elseif act == "KnightButt" and since < BUTT then
			local up = math.sin(math.min(1, since / BUTT * 1.5) * math.pi)
			steed:Pose(feet * CFrame.new(0, 0.3 * up, -1.7 * up), { Pitch = -46 * up, Gallop = 1.5, Reach = 40 * up })
		elseif act == "KnightBow" then
			local frames, jump = data.Frames or 20, data.Jump or 10
			local frame = since * 60
			local owner = Bodies.get(data.Owner)
			if frame < frames then
				-- Looks back at him. Then the bow.
				local back = feet
				if owner then
					local way = (owner.Root.Position - feet.Position) * Vector3.new(1, 0, 1)
					if way.Magnitude > 0.5 then
						back = CFrame.lookAlong(feet.Position, way.Unit)
					end
				end
				local turned = feet:Lerp(back, Paint.smooth(frame / 6) * (1 - Paint.smooth((frame - frames + 4) / 4)))
				steed:Pose(turned, { Pitch = -30 * math.sin(math.clamp((frame - 7) / 9, 0, 1) * math.pi) })
			else
				local u = math.clamp((frame - frames) / jump, 0, 1)
				steed:Pose(feet * CFrame.new(0, 3.4 * math.sin(u * math.pi * 0.8), 0), {
					Pitch = 30 - 50 * u,
					Tuck = 1,
				})
			end
		else
			local flinch = if act == "Hurt" then math.max(0, 1 - since * 5) else 0
			local idle = 1 - running
			steed:Pose(feet * CFrame.new(0, math.abs(math.sin(walked)) * 0.5 * running, 0), {
				Gallop = walked * 2,
				Reach = 42 * running,
				Pitch = 6 * math.sin(walked * 2) * running + 3 * math.sin(age * 2.2) * idle,
				Roll = 16 * flinch,
				Squash = 1 - 0.04 * idle * (0.5 + 0.5 * math.sin(age * 4.4)),
			})
		end
	end)
end

-- A small wreath of squares where it gave itself away.
local function wreath(at: Vector3)
	local floor = CFrame.new(Glow.floor(at))
	local parts = {}
	local count = 12
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Paint.Bone else Paint.Leaf,
		})
	end
	Timeline.add(2.4, function(t)
		local now = t * 2.4
		for i, part in parts do
			local grown = Paint.over((now - 0.2 - i * 0.03) / 0.16) * (1 - Paint.smooth((now - 2) / 0.4))
			if now < 0.2 + i * 0.03 then
				grown = 0
			end
			local size = 0.62 * grown
			part.Size = Vector3.new(math.max(0.02, size), 0.12, math.max(0.02, size))
			part.CFrame = floor
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, 0.1 + 0.03 * (i % 2), -1.7)
				* CFrame.Angles(0, i, 0.2)
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

local function loyalKnightEnd(cue: Cue)
	local at = cue.At.Position
	if cue.Data.Reason == "Given" then
		Glow.explode(at, 7)
		wreath(at)
		sound("Whump", at)
		sound("KnightGiven", at)
		return
	end
	-- Gone home: it dissolves upwards.
	local chest = at + Vector3.new(0, 2, 0)
	Fx.squares(CFrame.lookAlong(chest, Vector3.yAxis), 14, 12, Paint.Green)
	Fx.star(chest, 3, Paint.Green)
	sound("PawnPops", at)
end

return {
	LoyalKnightWhistle = whistle,
	LoyalKnightOrder = order,
	LoyalKnight = function(cue: Cue)
		-- The move and the ghost share a name; only the ghost has somewhere to be.
		if cue.Data.Each then
			loyalKnight(cue)
		end
	end,
	LoyalKnightEnd = function(cue: Cue)
		if cue.Data.Reason and not cue.Move then
			loyalKnightEnd(cue)
		end
	end,
}
