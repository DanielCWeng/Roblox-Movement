--!strict
-- What belongs to his body: the edge of whatever he swings, the briefcase he blocks with, and the shadow he throws awake.

local Case = require("../Case")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Events = require("../../../Events")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Lamps = require("../Lamps")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Weapons = require("../Weapons")

type Cue = ClientTypes.Cue

local LEAD = 4 -- frames before the contact at which the ribbon begins
local GRIP = Weapons.Grip
local DARK_AROUND = 12 -- studs in which the lamps go out while he is awake

local Body = {}

local function pointOn(length: number): Vector3
	return (GRIP * CFrame.new(0, -length, 0)).Position
end

-- A ribbon along the outer half of what he holds, for so many frames: only while it cuts, not on the way back.
local function ribbon(cue: Cue, side: string, frames: number)
	local hand = Hands.limb(cue.Body, side .. "Hand")
	local maid: ClientTypes.Maid = Trove.new() :: any
	if (cue.Body.Model:GetAttribute("Style") == "Rook") == (side == "Right") then
		Fx.trail(hand, pointOn(0.8), pointOn(Weapons.HammerLength + 0.5), Look.Grey, 0.15, maid)
	else
		Fx.trail(hand, pointOn(2.2), pointOn(Weapons.BladeLength), Look.White, 0.13, maid)
	end
	cue.Maid:Add(Hands.draw(cue.Body, frames, function() end, function()
		maid:Clean()
	end))
end
Body.ribbon = ribbon

local function isRook(cue: Cue): boolean
	return cue.Body.Model:GetAttribute("Style") == "Rook"
end

-- The blade cuts thin and white, the hammer pushes a broad grey piece of air along.
local BLADE: Swings.Style = { Color = Look.White, Radius = 5.6, Width = 0.75, Seconds = 0.16 }
Body.Blade = BLADE
local HAMMER: Swings.Style = { Color = Look.Grey, Core = Look.White, Radius = 4.8, Width = 1.8, Seconds = 0.22 }

local function edge(cue: Cue)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 11) - LEAD))
	ribbon(cue, "Right", LEAD + 5)
	if cue.Body.Model:GetAttribute("Awake") then
		ribbon(cue, "Left", LEAD + 5)
	end
end

-- What the edge draws, and the arc: one for each weapon.
local function swing(blade: Swings.Cut, hammer: Swings.Cut): ClientTypes.Effect
	local thin, broad = Swings.strike(BLADE, blade), Swings.strike(HAMMER, hammer)
	return function(cue)
		task.spawn(if isRook(cue) then broad else thin, cue)
		edge(cue)
	end
end

-- The last one: the lunge leaves a thin line in the air, the hammer knocks the dust out of the floor.
local function lastSwing(cue: Cue)
	edge(cue)
	cue:Wait(LEAD)
	local at = cue.Body.Root.CFrame
	if isRook(cue) then
		local feet = Hands.feet(cue.Body) + Look.flat(at.LookVector) * 3.5
		Fx.dust(feet, 5)
		Fx.streaks(at * CFrame.new(0, 0.6, -2.5), 5, 6, Look.Ivory)
		Swings.cut(cue, HAMMER, { { Up = 0.6, Roll = 4, From = -150, To = 95, Radius = 5.4 } })
	else
		Cut.open((at * CFrame.new(0.2, 0.8, -1)).Position, (at * CFrame.new(0, 0.8, -11)).Position, 0.24, 0.2)
	end
end

local function dashStrike(cue: Cue)
	ribbon(cue, "Right", 8)
	lastSwing(cue)
end

------------------------------------------------------------------------------------------------
-- The briefcase
------------------------------------------------------------------------------------------------

-- A parry: he opens it, the blow goes in, he shuts it. A few of his notes come out. The poses are Block and Parry.
local function block(cue: Cue)
	local body = cue.Body
	cue.Maid:Connect(Events.HitSeen, function(hit)
		if hit.Victim ~= body.Id or not Case.isOut(body) then
			return
		end
		local case = Hands.at(body, "Left") - Vector3.new(0, 0.7, 0)
		if hit.Outcome == "Parried" then
			Case.open(body, 0, 11)
			Sounds.play("CaseCatches", case, { Character = "Fischer" })
			Case.sheets(case, 5, 9)
		elseif hit.Outcome == "Blocked" then
			Case.sheets(case, 1, 6)
			Sounds.play("CaseBlocks", case, { Character = "Fischer" })
		end
	end)
end

------------------------------------------------------------------------------------------------
-- Six-Nil
------------------------------------------------------------------------------------------------

local SHADOW = { -- a man, lying on the floor: middle and size of his pieces in studs along the shadow
	{ 0.42, 3.4, 0 },
	{ -0.42, 3.4, 0 },
	{ 0, 3.4, 3.1, 1.9 },
	{ 1.18, 3, 3, 0.62 },
	{ -1.18, 3, 3, 0.62 },
	{ 0, 1.9, 6.6, 1.15 },
}

-- No light round him but less of it: the lamps go out where he walks, and his shadow is far too long.
local function aura(cue: Cue)
	local body = cue.Body
	local key = {}
	Lamps.off(key, function()
		return if body.Model.Parent then body.Root.Position else nil
	end, DARK_AROUND)
	cue.Maid:Add(function()
		Lamps.on(key)
	end)
	local parts: { BasePart } = {}
	for i in SHADOW do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Ink, Transparency = 0.42 })
	end
	cue.Maid:Add(function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
	local away = CFrame.Angles(0, math.rad(38), 0) -- the same way for all: it is the light's doing, not his
	cue.Maid:Connect(RunService.RenderStepped, function()
		local feet = Hands.feet(body)
		local floor = Paper.floor(feet, 9)
		local shown = floor ~= nil and body.Root.LocalTransparencyModifier < 1 and not body.Model:GetAttribute("Hidden")
		local origin = CFrame.new(feet.X, (floor or feet.Y) + 0.045, feet.Z) * away
		for i, piece in SHADOW do
			local x, long, from, wide = piece[1], piece[2], piece[3], piece[4] or 0.78
			parts[i].Size = Vector3.new(wide, 0.03, long)
			parts[i].CFrame = if shown then origin * CFrame.new(x, 0.002 * i, from + long / 2 + 0.2) else Pool.Away
		end
	end)
end

Body.Effects = {
	M1_1 = swing({ Up = 0.7, Roll = 6, From = -115, To = 75 }, { Up = 0.6, Roll = 6, From = -115, To = 50 }),
	M1_2 = swing({ Up = 0.8, Roll = 16, From = 80, To = -110 }, { Up = 0.8, Roll = 10, From = 100, To = -55 }),
	M1_3 = swing({ Up = 0.6, Roll = 62, From = -130, To = 65 }, { Up = 0.6, Roll = 74, From = 85, To = -80 }),
	M1_4 = lastSwing,
	M1_Uppercut = swing(
		{ Up = 0.6, Roll = 114, From = 85, To = -120, Radius = 6, Width = 1 },
		{ Up = 0.6, Roll = 108, From = 80, To = -115, Radius = 5.4 }
	),
	M1_Downslam = swing(
		{ Up = 0.2, Roll = 76, From = -150, To = 75, Radius = 6, Width = 1 },
		{ Up = 0.2, Roll = 78, From = -150, To = 75, Radius = 5.4 }
	),
	DashStrike = dashStrike,
	Block = block,
	Aura = aura,
}

return Body
