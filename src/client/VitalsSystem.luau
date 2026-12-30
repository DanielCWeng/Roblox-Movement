--!strict
-- VitalsSystem: keeps Vitals up to date from the server's messages. Owner: CORE_KIT.

local RunService = game:GetService("RunService")

local Events = require("./Events")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Control/Own")
local Vitals = require("./Vitals")

return {
	Needs = { "ControlSystem" },
	init = function()
		Net.listen("Vitals", Vitals.heard)
		Net.listen("Fight", function(message: any)
			local own = Own.Body
			if not own then
				return
			elseif message.Kind == "Status" and message.Fighter == own.Id then
				Vitals.status(message.Id, message.Seconds)
			elseif message.Kind == "Hit" and message.Attacker == own.Id and message.Damage > 0 then
				Vitals.landed(message.Damage)
			end
		end)
		Events.LocalBodyChanged:Connect(Vitals.reset)
	end,
	start = function()
		RunService:BindToRenderStep("Vitals", Enum.RenderPriority.Camera.Value + 3, Vitals.step)
	end,
}
