-- The shelf with the figures: whoever is shown there is seen, whatever they have brought along.

local deviceNamed = require("../../tools/viewer/lib/Devices")
local Scenes = require("../screens/Scenes")
local Stage = require("../../tools/viewer/lib/Stage")
local Visit = require("../screens/Visit")

local DIM = 0.35 -- of white: light clothes stand out from this under any lamp

return function(T: any)
	T.describe("the character page", function()
		T.it("no pale wall behind a figure, not in the other portrait either", function()
			local stage = Stage.new({ screen = deviceNamed("1280x720"), set = { "Place.Empty=true" } })
			local player = stage:player()
			local visit = Visit.new(stage, player)
			for _, scene in Scenes do
				if scene.Name == "CharacterOtherPortrait" then
					visit:show(scene)
				end
			end
			local space = player.client:service("Workspace")
			local eye = space.CurrentCamera.CFrame
			local walls = 0
			for _, part in space.Effects:GetDescendants() do
				if part:IsA("BasePart") and math.min(part.Size.X, part.Size.Y) > 3 then
					local at = eye:PointToObjectSpace(part.Position)
					if at.Magnitude < 60 and at.Z < 0 then
						walls += 1
						local c = part.Color
						local bright = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
						T.truthy(bright < DIM, `{part.Size} is {math.round(bright * 100)} % bright`)
					end
				end
			end
			T.truthy(walls > 0, "he isn't sitting under his board")
		end)
	end)
end
