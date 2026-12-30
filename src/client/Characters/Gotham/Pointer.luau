--!strict
-- The pointer from his stage: brass, taller than he is. He throws it like a javelin (The Pin).

local Build = require("../../Model/Build")

local BRASS = Color3.fromRGB(235, 176, 58)
local VIOLET, IVORY = Color3.fromRGB(150, 104, 255), Color3.fromRGB(243, 234, 214)
local LONG = 7.5

return function(): Model
	return Build.model("Pointer", {
		Build.part(
			"Cylinder",
			Vector3.new(LONG, 0.26, 0.26),
			CFrame.Angles(0, math.pi / 2, 0),
			BRASS,
			{ Material = Enum.Material.Metal }
		),
		Build.part("Block", Vector3.new(0.5, 0.5, 0.9), CFrame.new(0, 0, -LONG / 2), VIOLET),
		Build.part("Block", Vector3.new(0.75, 0.75, 0.3), CFrame.new(0, 0, LONG / 2), IVORY),
	})
end
