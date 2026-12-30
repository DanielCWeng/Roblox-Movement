--!strict
-- What comes down in the Mothership: knights, one after another, and at the end the one that all of them make together.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local Steed = require("../Steed")
local Timeline = require("../../../Fx/Timeline")

local FLAG = Build.rgb(Config.Art.Colors.Flag)
local HIGH = 50 -- studs: just under the ship
local SMALL, GREAT = 7, 30
local FALL_SECONDS = 0.5 -- of the great one; before that there is only its shadow
local STANDS, GOES = 0.5, 0.45 -- seconds the great one stays

local Falls = {}

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Witty" })
end

local function shadow(): BasePart
	return Pool.take("Cylinder", Vector3.new(0.06, 1, 1), Pool.Away, { Color = Paint.Night, Transparency = 0.5 })
end

local function lay(part: BasePart, at: Vector3, wide: number, clear: number)
	part.Size = Vector3.new(0.06, wide, wide)
	part.CFrame = CFrame.new(at + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	part.Transparency = clear
end

-- One knight on one spot. Its ring closes as it falls: when it is shut, it is there.
function Falls.knight(at: Vector3, seconds: number, radius: number)
	local ring, inner, dark = Glow.circle(20, FLAG, true), Glow.circle(14, Paint.Window), shadow()
	local steed = Steed.new(SMALL)
	local turn = CFrame.Angles(0, at.X * 0.7, 0)
	sound("ShipKnight", at)
	Timeline.add(seconds, function(t)
		ring.Place(CFrame.new(at) * CFrame.Angles(0, t * 1.5, 0), radius, 0.45, 0.05)
		inner.Place(CFrame.new(at), radius * (1 - t) + 0.3, 0.25, 0.1)
		lay(dark, at, radius * 1.4 * t, 0.75 - 0.4 * t)
		steed:Pose(
			CFrame.new(at + Vector3.new(0, HIGH * (1 - t ^ 1.7), 0)) * turn,
			{ Tuck = 1 - t, Pitch = -20 * (1 - t), Gallop = t * 16, Reach = 30 }
		)
	end, function()
		ring.Release()
		inner.Release()
		Pool.give(dark)
		sound("ShipClonk", at)
		Fx.crack(at, radius * 0.6, 1.2)
		Fx.dust(at, 5)
		Fx.ring(Fx.down(at + Vector3.new(0, 0.4, 0)), radius * 2, 0.25, Paint.Green)
		Camera.shake("Light", at)
		-- It bows and is light again.
		Timeline.add(0.4, function(t)
			steed:Pose(
				CFrame.new(at) * turn,
				{ Squash = 1 - 0.35 * math.sin(math.min(1, t * 2.5) * math.pi), Pitch = -18 * t }
			)
			steed:Fade(math.clamp((t - 0.4) / 0.6, 0, 1))
		end, function()
			steed.Model:Destroy()
			Fx.squares(CFrame.lookAlong(at + Vector3.new(0, 2, 0), Vector3.yAxis), 8, 14, Paint.Green)
		end)
	end)
end

-- The mark of the great one: it runs after its man for a while, then it has decided.
function Falls.mark(fighter: number, seconds: number, follows: number)
	local body = Bodies.get(fighter)
	if not body then
		return
	end
	local ring, inner, dark = Glow.circle(28, FLAG, true), Glow.circle(20, Paint.Green), shadow()
	local at = Glow.floor(body.Root.Position)
	sound("ShipBig", at)
	Timeline.add(seconds, function(t)
		local now = t * seconds
		if now < follows then
			at = Glow.floor(body.Root.Position)
		end
		local set = math.clamp((now - follows) / 0.15, 0, 1)
		ring.Place(CFrame.new(at) * CFrame.Angles(0, now * (1 - set) * 3, 0), 9 + 2 * (1 - set), 0.5 + 0.4 * set, 0.05)
		inner.Place(CFrame.new(at), 9 * (1 - t) + 0.4, 0.4, 0.1)
		lay(dark, at, 18 * t, 0.7 - 0.45 * t)
	end, function()
		ring.Release()
		inner.Release()
		Pool.give(dark)
	end)
end

function Falls.great(at: Vector3)
	local model = Pieces.piece("Knight", GREAT, {
		Color = Paint.Ghost,
		Trim = Paint.Indigo,
		Material = Enum.Material.Neon,
	})
	local parts: { BasePart } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			part.CastShadow = false
			table.insert(parts, part)
		end
	end
	model.Parent = workspace:FindFirstChild("Effects")
	local eye = workspace.CurrentCamera.CFrame.Position
	local look = CFrame.lookAt(at, Vector3.new(eye.X, at.Y, eye.Z)) * CFrame.Angles(0, 0.7, 0)
	Timeline.add(STANDS + GOES, function(t)
		local now = t * (STANDS + GOES)
		local rock = math.exp(-now * 7) * math.sin(now * 26) * 5
		local gone = math.clamp((now - STANDS) / GOES, 0, 1)
		model:PivotTo(look * CFrame.new(0, 2 * gone * gone - 0.5, 0) * Build.turn(0, 0, rock))
		for _, part in parts do
			part.Transparency = 0.1 + 0.9 * gone
		end
	end, function()
		model:Destroy()
		Fx.squares(CFrame.lookAlong(at + Vector3.new(0, 9, 0), Vector3.yAxis), 26, 24, Paint.Green)
	end)
	Glow.explode(at, 11)
	Fx.crack(at, 13, 3)
	Fx.debris(at, 16, 30, Color3.fromRGB(62, 92, 90))
	Fx.dust(at, 14)
	for i = 0, 2 do
		Fx.ring(Fx.down(at + Vector3.new(0, 0.5 + i, 0)), 40 - 9 * i, 0.35 + 0.1 * i, Paint.Window)
	end
	Camera.shake("Heavy", at)
	sound("ShipClonk", at)
	sound("KingThud", at)
end

Falls.Seconds = FALL_SECONDS

return Falls
