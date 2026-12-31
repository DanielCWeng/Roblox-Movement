--!strict
--[[
	SpotLight: the light of "Spot On" that goes after the guests. A cone from the ring of lamps to a bright circle on the floor
	with a hard edge: who is hit inside it is hit harder. The server says where it is a few times a second; it glides between.
]]

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Look = require("../Look")
local RunService = game:GetService("RunService")

type Light = { Disc: BasePart, Cone: BasePart, Rim: { BasePart }, At: Vector3, To: Vector3, Link: RBXScriptConnection }

local RADIUS: number = (Characters.get("Botez").Domain :: any).Params.SpotOn.Radius
local HIGH = 38
local RIM = 20
local FOLLOWS = 9 -- how fast it closes the way to where it should be
local WARM = Color3.fromRGB(255, 226, 150)

local SpotLight = {}

local lights: { [Instance]: Light } = {}

local function draw(light: Light, t: number)
	local floor = CFrame.new(light.At)
	light.Disc.CFrame = floor * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, 0, math.pi / 2)
	light.Cone.CFrame = floor * CFrame.new(0, HIGH / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	for i, part in light.Rim do
		part.CFrame = floor * CFrame.Angles(0, i / RIM * math.pi * 2 + t * 0.6, 0) * CFrame.new(0, 0.14, -RADIUS)
	end
end

function SpotLight.to(folder: Folder, center: CFrame, at: Vector3)
	local light = lights[folder]
	local floor = Vector3.new(at.X, center.Position.Y, at.Z)
	if light then
		light.To = floor
		return
	end
	local function part(shape: Build.Shape, size: Vector3, transparency: number): BasePart
		local made = Build.part(shape, size, center, WARM, {
			Material = Enum.Material.Neon,
			Transparency = transparency,
			Anchored = true,
			Shadow = false,
		})
		made.Parent = folder
		return made
	end
	local rim = {}
	for i = 1, RIM do
		rim[i] = part("Block", Vector3.new(RADIUS * math.pi * 2 / RIM * 0.72, 0.1, 0.4), 0)
	end
	local began = os.clock()
	local made: Light
	made = {
		Disc = part("Cylinder", Vector3.new(0.06, RADIUS * 2, RADIUS * 2), 0.62),
		Cone = part("Cylinder", Vector3.new(HIGH, RADIUS * 1.5, RADIUS * 1.5), 0.93),
		Rim = rim,
		At = floor,
		To = floor,
		Link = RunService.RenderStepped:Connect(function(dt)
			made.At = made.At:Lerp(made.To, 1 - math.exp(-FOLLOWS * dt))
			draw(made, os.clock() - began)
		end),
	}
	lights[folder] = made
	draw(made, 0)
	Look.sound("VoteOpens", floor)
end

function SpotLight.off(folder: Folder)
	local light = lights[folder]
	if light then
		lights[folder] = nil
		light.Link:Disconnect()
		light.Disc:Destroy()
		light.Cone:Destroy()
		for _, part in light.Rim do
			part:Destroy()
		end
	end
end

return SpotLight
