--!strict
-- A knight that has been given away: how tall it is, and how it goes. Used by every gambit.

local Build = require("../../../Model/Build")
local Glow = require("../Glow")
local Paint = require("../Paint")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

local Given = {
	Height = 4.2, -- studs
	EmptyArm = 0.9, -- seconds until the next one sits there
}

-- One horseshoe, spinning on the floor like a coin.
local function horseshoe(at: Vector3)
	local parts = {}
	for i = 0, 6 do
		local angle = math.rad(-125 + i * 250 / 6)
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.5, 0.2, 0.34),
				CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -0.75),
				Paint.Indigo:Lerp(Paint.Bone, 0.35),
				{ Material = Enum.Material.Metal }
			)
		)
	end
	local shoe = Build.model("Horseshoe", parts)
	shoe.Parent = workspace:FindFirstChild("Effects")
	local floor = Glow.floor(at)
	Timeline.add(1.5, function(t)
		local up = math.max(0, math.sin(math.min(1, t * 3.4) * math.pi)) * 3.4
		local falls = math.clamp((t - 0.3) / 0.45, 0, 1)
		local tilt = 80 * (1 - falls ^ 0.6)
		shoe:PivotTo(
			CFrame.new(floor + Vector3.new(0, 0.12 + up + 0.7 * math.sin(math.rad(tilt)), 0))
				* CFrame.Angles(0, (1 - (1 - t) ^ 2) * 34, 0)
				* CFrame.Angles(math.rad(tilt), 0, 0)
		)
		if t > 0.9 then
			shoe:ScaleTo(math.max(0.02, (1 - t) * 10))
		end
	end, function()
		shoe:Destroy()
	end)
end

function Given.goesOff(at: Vector3, radius: number)
	Glow.explode(at, radius)
	Sounds.play("Whump", at, { Character = "Witty" })
	horseshoe(at)
end

return Given
