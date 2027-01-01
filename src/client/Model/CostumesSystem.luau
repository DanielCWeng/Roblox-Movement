--!strict
-- CostumesSystem: dresses everybody who appears, again when an outfit from Blender has come, and keeps far costumes simple.

local Bodies = require("../Bodies")
local Costumes = require("./Costumes")
local Events = require("../Events")
local MeshOutfit = require("./MeshOutfit")

local SIMPLIFY_EVERY = 0.4

return {
	start = function()
		Events.BodyAdded:Connect(Costumes.dress)
		for _, body in Bodies.all() do
			Costumes.dress(body)
		end
		MeshOutfit.whenOneComes(Costumes.change)
		task.spawn(function()
			while true do
				task.wait(SIMPLIFY_EVERY)
				Costumes.simplify(workspace.CurrentCamera.CFrame.Position)
			end
		end)
	end,
}
