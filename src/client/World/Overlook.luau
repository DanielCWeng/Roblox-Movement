--!strict
--[[
	Overlook: a slow look over the map, through the telescope on the Tower. Owner: MAP. Any step or hit ends it.
	The same flight can stand behind a title screen: Overlook.at(seconds) says where its camera is.
]]

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local Movement = require("../Control/Movement")

local OWNER = "Overlook"
local FLIGHT = 24 -- seconds, once around
local FOV = 46

-- Where it looks from and to, one after the other, and back to the first.
local STOPS: { { From: Vector3, To: Vector3 } } = {
	{ From = Vector3.new(-14, 66, -84), To = Vector3.new(0, 0, 10) },
	{ From = Vector3.new(40, 52, -30), To = Vector3.new(146, 8, -14) },
	{ From = Vector3.new(60, 46, 60), To = Vector3.new(140, 0, 118) },
	{ From = Vector3.new(0, 50, 70), To = Vector3.new(-6, 8, 146) },
	{ From = Vector3.new(-60, 50, 50), To = Vector3.new(-150, 14, 0) },
	{ From = Vector3.new(-50, 54, -40), To = Vector3.new(-120, 14, -120) },
}

local Overlook = {}

local function smooth(points: { Vector3 }, t: number): Vector3
	local n = #points
	local i = math.floor(t)
	local f = t - i
	local a, b, c, d = points[(i - 1) % n + 1], points[i % n + 1], points[(i + 1) % n + 1], points[(i + 2) % n + 1]
	return b * 1
		+ (c - a) * (0.5 * f)
		+ (a * 2 - b * 5 + c * 4 - d) * (0.5 * f * f)
		+ (b * 3 - a - c * 3 + d) * (0.5 * f * f * f)
end

local froms: { Vector3 }, tos: { Vector3 } = {}, {}
for i, stop in STOPS do
	froms[i], tos[i] = stop.From, stop.To
end

function Overlook.at(seconds: number): CFrame
	local t = seconds % FLIGHT / FLIGHT * #STOPS
	return CFrame.lookAt(smooth(froms, t), smooth(tos, t))
end

function Overlook.start()
	local body = Bodies.mine()
	if not body or Camera.isTaken() then
		return
	end
	Camera.take(OWNER)
	local began = os.clock()
	local health = body.Model:GetAttribute("Health")
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local since = os.clock() - began
		local camera = workspace.CurrentCamera
		camera.CFrame = Overlook.at(since)
		camera.FieldOfView = FOV
		local moved = since > 0.4 and Movement.stick().Magnitude > 0.2
		if moved or since > FLIGHT or not body.Model.Parent or body.Model:GetAttribute("Health") ~= health then
			connection:Disconnect()
			Camera.give(OWNER)
		end
	end)
end

return Overlook
