--!strict
--[[
	Haste: how one sees that he is fast. Sprinting he drags three thin lines; in a dash a shape of him is already standing
	where he is going to be. Belongs to the clothes, so it works for whatever body wears them.
]]

local Bodies = require("../../Bodies")
local Casts = require("../../Moves/Casts")
local ClientTypes = require("../../ClientTypes")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local RunService = game:GetService("RunService")
local Timeline = require("../../Fx/Timeline")

local SPRINTS = 24 -- studs per second: from here on it is no walk
local DASHES = 44
local BLINKS = 200 -- nobody runs like this: he has been put somewhere else
local PLACED, QUIET = 60, 0.3 -- studs in one frame: another place in the world; seconds without a line after that
local AHEAD_SECONDS, MOST_AHEAD = 0.09, 4.5 -- how far ahead of him the shape stands, in studs at most
local GHOST_EVERY = 0.5 -- seconds: one for each dash
local LINES = {
	{ Limb = "UpperTorso", Up = 0.5, Across = -0.7 },
	{ Limb = "LowerTorso", Up = 0, Across = 0.75 },
	{ Limb = "LeftLowerLeg", Up = 0, Across = 0 },
}

local Haste = {}

local function line(part: BasePart, up: number, across: number, color: Color3): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(across, up + 0.06, 0.4), Vector3.new(across, up - 0.06, 0.4)
	a.Parent, b.Parent = part, part
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Color = ColorSequence.new(color)
	trail.Lifetime = 0.22
	trail.MinLength = 0.1
	trail.LightEmission, trail.LightInfluence = 0.4, 0
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Enabled = false
	trail.Parent = part
	return trail
end

-- A move that carries him has its own picture.
local function isCasting(model: Model): boolean
	for _, body in Bodies.all() do
		if body.Model == model then
			return Casts.of(body) ~= nil
		end
	end
	return false
end

local function ghostAhead(model: Model, shift: Vector3, color: Color3)
	local parts: { BasePart } = {}
	for _, limb in model:GetChildren() do
		if
			limb:IsA("BasePart")
			and limb.Name ~= "HumanoidRootPart"
			and limb.Size.Magnitude > 1.4
			and limb.Transparency < 1
		then
			local part = Pool.take("Block", limb.Size * 0.94, limb.CFrame + shift, {
				Color = color,
				Material = Enum.Material.Neon,
				Transparency = 0.5,
			})
			table.insert(parts, part)
		end
	end
	Timeline.add(0.14, function(t)
		for _, part in parts do
			part.Transparency = if t < 0.5 then 0.5 else 0.75
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

function Haste.wear(model: Model, color: Color3, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local trails: { Trail } = {}
	for _, one in LINES do
		local limb = model:FindFirstChild(one.Limb) :: BasePart?
		if limb then
			table.insert(trails, line(limb, one.Up, one.Across, color))
		end
	end
	local drags, nextGhost = false, 0
	local was, quietUntil = root.Position, 0
	maid:Connect(RunService.Heartbeat, function()
		local now = os.clock()
		if (root.Position - was).Magnitude > PLACED then
			quietUntil = now + QUIET
			for _, item in model:GetDescendants() do -- also what the aura and his moves drag
				if item:IsA("Trail") then
					item:Clear()
				end
			end
		end
		was = root.Position
		local speed = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		local fast = speed.Magnitude
		local wanted = fast > SPRINTS and fast < BLINKS and now > quietUntil
		if wanted ~= drags then
			drags = wanted
			for _, trail in trails do
				trail.Enabled = wanted
			end
		end
		if
			fast > DASHES
			and fast < BLINKS
			and now > math.max(nextGhost, quietUntil)
			and model:GetAttribute("Downed") ~= true
		then
			nextGhost = now + GHOST_EVERY
			if Quality.at(root.Position) > 0 and not isCasting(model) then
				ghostAhead(model, speed.Unit * math.min(MOST_AHEAD, fast * AHEAD_SECONDS), color)
			end
		end
	end)
end

return Haste
