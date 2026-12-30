--!strict
--[[
	Bystanders: a scene on the map is played where people are. Whoever happens to stand where the camera has to be isn't in the
	picture for that shot. Owner: SCENES. Not for shots whose subject is a real body (the victims during a wind-up).
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Doubles = require("./Doubles")

local CLEAR = 7 -- studs round the lens

local Bystanders = {}

function Bystanders.clear(stage: ClientTypes.Stage)
	if not stage.Close then
		return
	end
	local gone: { ClientTypes.Body } = {}
	stage.Maid:Add(function()
		for _, body in gone do
			Doubles.unhide(body)
		end
	end)
	stage:Each(function(t)
		local lens = stage:Lens(t).Position
		for _, body in Bodies.all() do
			if (body.Root.Position - lens).Magnitude < CLEAR and not Doubles.isCovered(body) then
				Doubles.hide(body)
				table.insert(gone, body)
			end
		end
	end)
end

return Bystanders
