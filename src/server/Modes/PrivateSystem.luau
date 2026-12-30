--!strict
-- PrivateSystem: the owner of a private server changes its rules. Owner: MODES. docs/v3/GAME.md, section 15.

local Asks = require("./Asks")
local Private = require("./Private")
local Publish = require("./Publish")
local Sessions = require("./Sessions")

local function show(player: Player)
	if Private.isPrivate() then
		Publish.set(player, "PrivateServer", {
			Mine = Private.isOwner(player),
			Options = table.clone(Private.Values),
			Counts = Private.counts(), -- false: nothing is earned here
		})
	end
end

return {
	Needs = { "JoinSystem" },
	init = function()
		Asks.on("PrivateOption", "Text", function(session, text)
			local id, value = string.match(text, "^(%w+)=(.+)$")
			if id and value and Private.isOwner(session.Player) and Private.choose(id, value) then
				for player in Sessions.all() do
					show(player)
				end
			end
		end)
		Sessions.Opened:Connect(function(session)
			show(session.Player)
		end)
	end,
}
