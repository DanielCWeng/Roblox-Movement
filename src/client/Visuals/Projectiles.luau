--[[
	Projectile views: each client draws its own copy of every server projectile from the spawn event and moves it
	along the same path on the combat clock. Visual builders are registered by name (e.g. "DummyBall", "Rook").
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatClock = require(Shared.CombatClock)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Impact = require(Client.Effects.Impact)

local Projectiles = { Ids = {} }

local builders: { [string]: any } = {}
local live: { [number]: any } = {}

-- builder = { build = function(spawnEvent) -> Instance (Model or BasePart), onEnd = function(view, endEvent) }
function Projectiles.registerVisual(name: string, builder: any)
	builders[name] = builder
end

-- Current drawn position of a projectile (for camera shots).
function Projectiles.position(id: number?): Vector3?
	local v = id and live[id]
	return v and v.pos
end

local function pivot(inst: Instance, cf: CFrame)
	if inst:IsA("Model") then
		inst:PivotTo(cf)
	elseif inst:IsA("BasePart") then
		inst.CFrame = cf
	end
end

local function onSpawn(e: any)
	local b = builders[e.Visual]
	local inst: Instance
	if b then
		inst = b.build(e)
	else
		inst = Impact.tempPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 1.6,
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(255, 255, 255),
		})
	end
	inst.Parent = Impact.folder()
	live[e.Id] = { event = e, inst = inst, builder = b, spin = 0 }
end

local function onEnd(e: any)
	local v = live[e.Id]
	if not v then
		return
	end
	live[e.Id] = nil
	if v.builder and v.builder.onEnd then
		v.builder.onEnd(v, e)
	else
		Impact.sparks(e.Position, false)
	end
	v.inst:Destroy()
end

local function step(dt: number)
	local now = CombatClock.now()
	for _, v in live do
		local e = v.event
		local d = math.min(e.Range, e.Speed * math.max(0, now - e.Start))
		local pos = e.Origin + e.Direction * d
		v.pos = pos
		v.spin += dt * 10 * CombatClock.scale()
		local cf = CFrame.lookAt(pos, pos + e.Direction)
		if v.builder and v.builder.orient then
			cf = v.builder.orient(cf, v)
		end
		pivot(v.inst, cf)
	end
end

function Projectiles.init()
	ClientBus.on("ProjectileSpawn", onSpawn)
	ClientBus.on("ProjectileEnd", onEnd)
	ClientBus.on("Reset", function()
		for id, v in live do
			v.inst:Destroy()
			live[id] = nil
		end
	end)
	RunService.RenderStepped:Connect(step)
end

return Projectiles
