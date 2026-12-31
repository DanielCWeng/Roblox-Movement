--!strict
-- What belongs to his body: the knight in his hand that does the hitting, the green ring he rises on, the pool he sinks into,
-- and the shadow of somebody very large for as long as the awakening lasts.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Carried = require("../Carried")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")
local Shared = require("../../../Moves/SharedEffects")
local Sounds = require("../../../Sound/Sounds")
local Swings = require("../../../Moves/Swings")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local LEAD = 4 -- frames before the contact

local function trail(cue: Cue, limb: string, from: Vector3, to: Vector3)
	Fx.trail(Hands.limb(cue.Body, limb), from, to, Paint.Green, 0.16, cue.Maid)
end

local ARC: Swings.Style = {
	Color = Paint.Green,
	Core = Paint.Window,
	Awake = Paint.Indigo,
	Radius = 4.8,
	Width = 1.2,
	Seconds = 0.18,
}

-- The horse's nose leaves the ribbon, not his fist.
local function butt(cue: Cue)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 11) - LEAD))
	trail(cue, "LeftHand", Vector3.new(0, 0, -0.6), Vector3.new(0, 0, -2.1))
	cue:Wait(LEAD)
	local look = cue.Body.Root.CFrame.LookVector
	Fx.squares(CFrame.lookAlong(Hands.at(cue.Body, "Left") + look * 1.5, look), 3, 9, Paint.Green)
end

local function boot(cue: Cue)
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 11) - LEAD))
	trail(cue, "RightFoot", Vector3.new(0, -0.7, -0.6), Vector3.new(0, 0.7, -0.6))
end

-- Four: it goes off, turns round out there and comes back to be caught.
local OUT, BACK, FAR = 9, 9, 8.5 -- frames, frames, studs
local function throw(cue: Cue)
	local body = cue.Body
	local contact = if cue.Move then cue.Move.Startup else 15
	cue:Wait(contact - 1)
	local show = Carried.hide(body)
	local knight = Pieces.piece("Knight", 2.1, { Color = Paint.Bone, Trim = Paint.Leaf, Detail = 0.5 })
	knight.Parent = workspace:FindFirstChild("Effects")
	local from, look = Hands.between(body), Paint.flat(body.Root.CFrame.LookVector)
	local last = from
	local stop = Hands.draw(body, OUT + BACK, function(frame)
		local at: Vector3
		if frame <= OUT then
			at = from + look * FAR * (1 - (1 - frame / OUT) ^ 2)
		else
			at = (from + look * FAR):Lerp(Hands.at(body, "Left"), ((frame - OUT) / BACK) ^ 2)
		end
		at += Vector3.new(0, math.sin(frame / (OUT + BACK) * math.pi) * 0.8, 0)
		knight:PivotTo(CFrame.lookAlong(at, look) * CFrame.Angles(-frame * 0.85, 0, 0) * CFrame.new(0, -1, 0))
		if (at - last).Magnitude > 2.4 then
			Fx.streaks(CFrame.lookAt(at, at + (at - last)), 1, 2.5, Paint.Green)
			last = at
		end
	end, function()
		knight:Destroy()
		show()
	end)
	cue.Maid:Add(stop)
	Fx.ring(CFrame.lookAlong(from + look, look), 5, 0.2, Paint.Green)
	cue:Wait(OUT + BACK)
	Fx.star(Hands.at(body, "Left"), 1.6, Paint.Window)
	Sounds.play("KnightCaught", Hands.at(body, "Left"), { Character = "Witty" })
end

local function uppercut(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 15
	local feet = Hands.feet(cue.Body)
	cue:Wait(math.max(0, startup - 9))
	Fx.square(CFrame.lookAlong(feet, cue.Body.Root.CFrame.LookVector), 4.4, 0.12, Paint.Green, { Hold = 0.1 })
	cue:Wait(6)
	trail(cue, "LeftHand", Vector3.new(0, 0, -0.4), Vector3.new(0, 0, -2.2))
	-- The ring he stands on goes up with him, and two more after it.
	for i = 0, 2 do
		local circle = Glow.circle(14, Paint.Green, false, cue.Detail)
		local base = CFrame.new(Hands.feet(cue.Body))
		Timeline.add(0.34, function(t)
			local up = (1 - (1 - t) ^ 2) * 7
			circle.Place(base * CFrame.new(0, up, 0), 2.6 - 0.9 * t, 0.42 * (1 - t), 0.05 + 0.7 * t)
		end, circle.Release, i * 0.06)
	end
end

local function sits(cue: Cue)
	task.spawn(Shared.M1_DownslamHit, cue)
	local victim = cue.Victim
	if victim then
		Glow.cropCircle(victim.Root.Position, 3.4, 1.1)
	end
end

-- What he hits with a thing made of light gives off light. The rest of the hit is everybody's.
local function dashStrike(cue: Cue)
	trail(cue, "LeftHand", Vector3.new(0, 0, -0.5), Vector3.new(0, 0, -2.2))
end

------------------------------------------------------------------------------------------------
-- As long as it lasts: a shadow that isn't his
------------------------------------------------------------------------------------------------

-- In studs on the floor, away from his feet: where, how wide, how long.
local SHADOW = {
	{ 1.3, 5.2, 1.6 },
	{ 2.7, 4.2, 1.4 },
	{ 5.4, 3, 4.6 },
	{ 9, 2.4, 3.2 },
	{ 10.9, 3.8, 0.8 },
	{ 11.8, 3, 1.2 },
	{ 13.6, 0.8, 2.6 },
	{ 13.8, 2.4, 0.8 },
}
local SHADOW_EYES = 9.2

local function aura(cue: Cue)
	local body = cue.Body
	local parts, eyes = {}, {}
	local folder = Instance.new("Folder")
	folder.Name = "KingShadow"
	folder.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(folder)
	local function part(size: Vector3, color: Color3, material: Enum.Material, transparency: number): BasePart
		local made = Build.part("Block", size, Pool.Away, color, {
			Anchored = true,
			Material = material,
			Transparency = transparency,
			Shadow = false,
		})
		made.Parent = folder
		return made
	end
	for i, bar in SHADOW do
		parts[i] = part(Vector3.new(bar[2], 0.04, bar[3]), Paint.Night, Enum.Material.SmoothPlastic, 0.42)
	end
	for i = 1, 2 do
		eyes[i] = part(Vector3.new(0.7, 0.05, 0.9), Paint.Green, Enum.Material.Neon, 0)
	end
	local floor, looked, next = body.Root.Position, 0, 0
	local turn, began = 0, Bodies.time(body)
	cue.Maid:Connect(RunService.RenderStepped, function(dt: number)
		local age = Bodies.time(body) - began
		looked -= dt
		if looked <= 0 then
			looked = 0.12
			floor = Glow.floor(body.Root.Position)
		end
		local high = body.Root.Position.Y - floor.Y > 14 or Doubles.isCovered(body)
		-- It lies behind him, but it is in no hurry to follow, and it breathes.
		local _, yaw = CFrame.lookAlong(Vector3.zero, Paint.flat(body.Root.CFrame.LookVector)):ToOrientation()
		turn += ((yaw - turn + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 2.2)
		local at = CFrame.new(body.Root.Position.X, floor.Y + 0.07, body.Root.Position.Z)
			* CFrame.Angles(0, turn + 0.5 + 0.05 * math.sin(age * 1.3), 0)
		local grown = Paint.smooth(age / 0.6)
		for i, bar in SHADOW do
			parts[i].CFrame = if high then Pool.Away else at * CFrame.new(0, 0.002 * i, bar[1] * grown)
		end
		local open = if age % 3.7 < 0.12 then 0.12 else 1
		for i, eye in eyes do
			eye.Size = Vector3.new(0.7, 0.05, 0.9 * open)
			eye.CFrame = if high
				then Pool.Away
				else at * CFrame.new(if i == 1 then -0.62 else 0.62, 0.03, SHADOW_EYES * grown)
		end
		if age > next and not high then
			next = age + 0.35 / cue.Detail
			Fx.squares(CFrame.lookAlong(at * Vector3.new(0, 0.3, 4 * grown), Vector3.yAxis), 1, 7, Paint.Green)
		end
	end)
end

return {
	M1_1 = Swings.with(butt, Swings.strike(ARC, { Up = 0.8, Roll = -16, From = 105, To = -15 })),
	M1_2 = Swings.with(boot, Swings.strike(ARC, { Up = -0.6, Roll = 20, From = -110, To = 30, Radius = 5.2 })),
	M1_3 = Swings.with(butt, Swings.strike(ARC, { Up = 0.8, Roll = -10, From = 120, To = -70, Width = 1.4 })),
	M1_4 = throw,
	M1_Uppercut = uppercut,
	M1_DownslamHit = sits,
	DashStrike = dashStrike,
	Aura = aura,
}
