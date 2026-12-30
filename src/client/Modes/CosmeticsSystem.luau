--!strict
-- CosmeticsSystem: K.O. effects and trails somebody has bought, as the server writes them on the bodies. Owner: MODES.
-- docs/v3/GAME.md, section 10. In a duel, whoever has chosen few effects doesn't see those of the other one.

local RunService = game:GetService("RunService")

local ClientState = require("./ClientState")
local Endings = require("./Cosmetics/Endings")
local Knockouts = require("../Moves/Knockouts")
local Settings = require("./Settings")
local Trails = require("./Cosmetics/Trails")

local LOOK_SECONDS = 1 / 20

local function mayShow(): boolean
	return not (ClientState.State.Duel and Settings.get("Effects") == "Low")
end

return {
	Needs = { "BodiesSystem", "MovesSystem", "ModesSystem" },
	start = function()
		for id, ending in Endings do
			Knockouts.Endings[id] = ending
		end
		Knockouts.MayShow = function(by)
			return by.IsLocal or mayShow()
		end
		local since = 0
		RunService.RenderStepped:Connect(function(dt)
			since += dt
			if since >= LOOK_SECONDS then
				since = 0
				if mayShow() then
					Trails.look()
				end
			end
		end)
	end,
}
