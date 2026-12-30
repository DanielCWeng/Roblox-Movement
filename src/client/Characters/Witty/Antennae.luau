--!strict
--[[
	Antennae: the two white pawns on springs on his headband. They swing after every movement of the head, and they are his
	meter: the worse it looks for him, the straighter they stand and the more they glow (Core/PieceDown).
]]

local RunService = game:GetService("RunService")

local Build = require("../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local PieceDown = require("@game/ReplicatedStorage/Shared/Core/PieceDown")
local Pieces = require("../../Model/Pieces")

local RULES: any = Characters.get("Witty").Passive.Params
local IVORY = Color3.fromRGB(250, 246, 236)
local SPRING = Color3.fromRGB(186, 198, 214)

local LENGTH = 0.8 -- of the spring
local RINGS = 5
local APART, ON_TOP, OUTWARD = 0.4, 0.58, 20 -- where they sit on the head, and how they lean
local STIFF, DAMP = 210, 7 -- of the swing
local PULL = 0.011 -- radians for every stud per second squared
local MOST = 0.9
local STANDS_UP = 0.8 -- how much of the lean goes when he is nearly gone

local Antennae = {}

export type Swing = { X: number, Z: number, SpeedX: number, SpeedZ: number }

local function build(color: Color3): Model
	local parts = {}
	for i = 1, RINGS do
		local at = CFrame.new(0, LENGTH * (i - 0.5) / RINGS, 0) * Build.turn(12, 0, 0)
		table.insert(parts, Build.disc(0.19, 0.08, at, SPRING, { Shadow = false }))
	end
	for _, piece in
		{
			Build.disc(0.42, 0.11, CFrame.new(0, LENGTH + 0.03, 0), IVORY, { Name = "Tip" }),
			Build.disc(0.24, 0.26, CFrame.new(0, LENGTH + 0.19, 0), IVORY, { Name = "Tip" }),
			Build.disc(0.34, 0.07, CFrame.new(0, LENGTH + 0.33, 0), color, { Name = "Collar" }),
			Build.part("Ball", Vector3.one * 0.42, CFrame.new(0, LENGTH + 0.52, 0), IVORY, { Name = "Tip" }),
		}
	do
		table.insert(parts, piece)
	end
	return Build.model("Antenna", parts)
end

local function base(side: number, straight: number): CFrame
	local lean = OUTWARD * (1 - STANDS_UP * straight)
	return CFrame.new(APART * side, ON_TOP, 0.06) * Build.turn(-6 * (1 - straight), 0, -lean * side)
end

local function step(swing: Swing, pullX: number, pullZ: number, dt: number)
	swing.SpeedX += (-STIFF * swing.X - DAMP * swing.SpeedX + STIFF * pullX) * dt
	swing.SpeedZ += (-STIFF * swing.Z - DAMP * swing.SpeedZ + STIFF * pullZ) * dt
	swing.X = math.clamp(swing.X + swing.SpeedX * dt, -MOST, MOST)
	swing.Z = math.clamp(swing.Z + swing.SpeedZ * dt, -MOST, MOST)
end

-- How far down this body is, 0 to 1. Awakened he shines all the time.
local function downOf(model: Model): number
	if model:GetAttribute("Awake") == true then
		return 1
	end
	local health, most = model:GetAttribute("Health"), model:GetAttribute("MaxHealth")
	if type(health) ~= "number" or type(most) ~= "number" then
		return 0
	end
	return PieceDown.share(health, most, RULES)
end

-- Puts both on this body's head and keeps them swinging until the maid is cleaned.
function Antennae.wear(model: Model, maid: ClientTypes.Maid, color: Color3): { Model }
	local head = model:FindFirstChild("Head") :: BasePart
	local both, welds, swings = {}, {}, {} :: { Swing }
	for i, side in { -1, 1 } do
		local antenna = build(color)
		Build.attach(antenna, head, base(side, 0))
		both[i] = antenna
		welds[i] = (antenna.PrimaryPart :: BasePart):FindFirstChildOfClass("Weld") :: any
		swings[i] = { X = 0, Z = 0, SpeedX = 0, SpeedZ = 0 }
	end
	local last, velocity = head.Position, Vector3.zero
	local shown = -1
	maid:Connect(RunService.RenderStepped, function(dt: number)
		if dt <= 0 or not head.Parent then
			return
		end
		local now = head.Position
		local moved = (now - last) / dt
		if moved.Magnitude > 200 then
			moved = velocity -- put somewhere else, not moved
		end
		local push = head.CFrame:VectorToObjectSpace(velocity - moved) / math.max(dt, 1 / 120)
		last, velocity = now, moved
		local down = downOf(model)
		for i, side in { -1, 1 } do
			local swing = swings[i]
			-- Longer pictures are taken in small steps, or the spring would explode.
			local steps = math.clamp(math.ceil(dt * 120), 1, 8)
			for _ = 1, steps do
				step(
					swing,
					math.clamp(push.Z * PULL, -MOST, MOST) + down * 0.05 * math.sin(os.clock() * 31 + i),
					math.clamp(-push.X * PULL, -MOST, MOST),
					math.min(dt / steps, 1 / 60)
				)
			end
			welds[i].C0 = base(side, down) * CFrame.Angles(swing.X, 0, swing.Z)
		end
		local glow = math.floor(down * 10 + 0.5) / 10
		if glow ~= shown then
			shown = glow
			for _, antenna in both do
				for _, part in antenna:GetChildren() do
					if part:IsA("BasePart") and part.Name == "Tip" then
						part.Color = IVORY:Lerp(color, glow)
						part.Material = if glow >= 0.6 then Enum.Material.Neon else Enum.Material.SmoothPlastic
					end
				end
			end
		end
	end)
	return both
end

return Antennae
