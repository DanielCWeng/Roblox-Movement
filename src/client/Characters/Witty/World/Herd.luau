--!strict
--[[
	Herd: the ghost knights that live in the grass of the Mothership. A few swim round the board with only their heads out,
	like fins. Five great ones stand at the edge, asleep; each one that wakes up brings the big one closer.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")
local Quality = require("../../../Fx/Quality")
local RunService = game:GetService("RunService")
local Steed = require("../Steed")
local Timeline = require("../../../Fx/Timeline")

type Great = { Model: Model, At: CFrame, Parts: { BasePart }, Awake: boolean }
export type Herd = {
	Wake: (count: number) -> (), -- so many of the great ones are awake
	Leap: () -> (), -- all of them, out of the picture
}

local ASLEEP, ASLEEP_TRIM = Color3.fromRGB(50, 78, 88), Color3.fromRGB(38, 56, 72)
local AWAKE = Color3.fromRGB(104, 206, 132)
local GREAT, STAND, COUNT = 24, 76, 5
local SWIM = { { 53, 1, 0 }, { 49, -1, 1.4 }, { 56, 1, 2.6 }, { 51, -1, 3.9 }, { 57, 1, 4.6 }, { 46, -1, 5.6 } }
local SPEED = 9 -- studs per second
local LEAP_SECONDS, LEAP_STUDS = 0.7, 70

local Herd = {}

function Herd.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Herd
	local greats: { Great } = {}
	for i = 1, COUNT do
		-- In an arc behind the guests, where the owner sees them; in a clash behind himself.
		local turn = math.rad((i - 3) * 27) + (if side == 1 then math.pi else 0)
		local at = CFrame.Angles(0, turn, 0) * CFrame.new(0, -1, -STAND) * CFrame.Angles(0, math.pi, 0)
		local model = Pieces.piece("Knight", GREAT, { Color = ASLEEP, Trim = ASLEEP_TRIM, Detail = 0.4 })
		model.Parent = folder
		model:PivotTo(center * at)
		local parts = {}
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part.Name ~= "Root" then
				part.CastShadow = false
				table.insert(parts, part)
			end
		end
		greats[i] = { Model = model, At = at, Parts = parts, Awake = false }
		task.wait()
	end

	local swimmers = {}
	local few = Quality.limits().Detail < 0.6
	for i, way in SWIM do
		if (few and i > 3) or (side and i > 2) then
			break
		end
		swimmers[i] = { Steed = Steed.new(6.4, folder, true), Way = way }
		task.wait()
	end
	local link = RunService.Heartbeat:Connect(function()
		local time = os.clock()
		for i, one in swimmers do
			local radius, sense, phase = one.Way[1], one.Way[2], one.Way[3]
			local angle = phase + sense * time * SPEED / radius
			if side then
				-- To and fro on his own half.
				angle = (if side == 1 then math.pi else 0) + math.sin(time * 0.2 + phase)
			end
			local dive = 0.5 + 0.5 * math.sin(time * 0.8 + i * 2)
			local at = center
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, -4.2 - 3.4 * dive * dive, -radius)
				* CFrame.Angles(0, sense * math.pi / 2, 0)
			one.Steed:Pose(at, { Gallop = time * 7, Pitch = 10 * math.cos(time * 0.8 + i * 2), Reach = 0 })
		end
	end)
	maid:Add(link)

	local function wake(one: Great, awake: boolean)
		if one.Awake == awake then
			return
		end
		one.Awake = awake
		for _, part in one.Parts do
			part.Material = if awake then Enum.Material.Neon else Enum.Material.SmoothPlastic
			part.Color = if awake then AWAKE else ASLEEP
		end
		if awake then
			maid:Add(Timeline.add(0.5, function(t)
				local hop = math.sin(math.min(1, t * 1.4) * math.pi) * 6
				one.Model:PivotTo(
					center * one.At * CFrame.new(0, hop, 0) * Build.turn(12 * math.sin(t * 9) * (1 - t), 0, 0)
				)
			end))
		end
	end
	return {
		Wake = function(count)
			for i, one in greats do
				-- From the middle outwards.
				local order = ({ 4, 2, 1, 3, 5 })[i]
				wake(one, order <= count)
			end
		end,
		Leap = function()
			maid:Add(Timeline.add(LEAP_SECONDS, function(t)
				for _, one in greats do
					one.Model:PivotTo(
						center * one.At * CFrame.new(0, LEAP_STUDS * t * t, -40 * t) * Build.turn(-30 * t, 0, 0)
					)
				end
			end, function()
				for _, one in greats do
					wake(one, false)
					one.Model:PivotTo(center * one.At)
				end
			end))
		end,
	}
end

return Herd
