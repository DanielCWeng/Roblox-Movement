--!strict
--[[
	Tail: a fan of five feathers behind it, and its throat. No physics: the tail closes and lifts with speed, opens when it lands or
	celebrates, and dips with every step. `wear` keeps that up on a body; `lay` puts it somewhere for scenes.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Quality = require("../../Fx/Quality")
local RunService = game:GetService("RunService")

local FEATHERS = 5
local ROOT = CFrame.new(0, -0.02, 1.28) -- on the lower torso
local LONG = 1.9
local CLOSED, OPEN = 7, 25 -- degrees between two feathers
local FAST = 26 -- studs per second: closed and straight
local HANGS, LIFTS = -26, 4 -- degrees over the line of the body
local SOFT = 9
local FAR_PICTURES = 1 / 12

local Tail = {}

Tail.Feathers = FEATHERS
Tail.Rest = { 0.3, HANGS } -- spread and lift of somebody who stands

local ALONG: { [string]: number } = { Tail = 0, TailBand = 0.62, TailEnd = 0.86 } -- the dark band and the light tip

-- Where a part of feather i is, seen from the lower torso. spread: 0 closed, 1 wide open. lift: degrees.
function Tail.place(name: string, i: number, spread: number, lift: number): CFrame
	local out = i - (FEATHERS + 1) / 2
	return ROOT
		* Build.turn(math.abs(out) * 2.5 * spread - lift, 0, 0)
		* Build.turn(0, out * (CLOSED + (OPEN - CLOSED) * spread), 0)
		* CFrame.new(0, -0.03 * math.abs(out) + ALONG[name] * 0.005, LONG / 2 + ALONG[name])
end

function Tail.lay(model: Model, spread: number, lift: number)
	for i = 1, FEATHERS do
		for name in ALONG do
			local part = model:FindFirstChild(name .. i)
			if part and part:IsA("BasePart") then
				Build.move(part, Tail.place(name, i, spread, lift))
			end
		end
	end
end

function Tail.wear(model: Model, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local spread, lift, now, waited = Tail.Rest[1], Tail.Rest[2], 0, 0
	maid:Connect(RunService.Heartbeat, function(dt: number)
		now += dt
		waited += dt
		if waited < (if Quality.at(root.Position) < 0.6 then FAR_PICTURES else 0) then
			return
		end
		local speed = root.AssemblyLinearVelocity
		local flat = Vector3.new(speed.X, 0, speed.Z).Magnitude
		local party = model:GetAttribute("Celebrates") == true
		local wide = if party then 1 elseif math.abs(speed.Y) > 8 then 0.9 else 0.28 * (1 - math.min(1, flat / FAST))
		local high = if party
			then 30
			else HANGS + (LIFTS - HANGS) * math.min(1, flat / FAST) + math.sin(now * 14) * math.min(4, flat * 0.3)
		local u = 1 - math.exp(-SOFT * waited)
		spread += (wide - spread) * u
		lift += (high - lift) * u
		waited = 0
		Tail.lay(model, spread, lift)
	end)
end

return Tail
