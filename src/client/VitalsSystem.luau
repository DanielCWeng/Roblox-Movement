--!strict
-- VitalsSystem: keeps Vitals up to date from the server's messages.

local RunService = game:GetService("RunService")

local Bodies = require("./Bodies")
local Events = require("./Events")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Control/Own")
local OwnMail = require("./Control/OwnMail")
local Vitals = require("./Vitals")

-- A fighter without a body here may still turn out to be ours.
local function isSomebodyElse(fighter: number): boolean
	local body = Bodies.get(fighter)
	return body ~= nil and not body.IsLocal
end

return {
	Needs = { "ControlSystem" },
	init = function()
		OwnMail.listen("Vitals", Vitals.heard)
		Net.listen("Fight", function(message: any)
			local own = Own.Body
			if message.Kind == "Status" and not isSomebodyElse(message.Fighter) then
				OwnMail.hold(message.Fighter, function()
					Vitals.status(message.Id, message.Seconds)
				end)
			elseif own and message.Kind == "Hit" and message.Attacker == own.Id and message.Damage > 0 then
				Vitals.landed(message.Damage)
			end
		end)
		Events.LocalBodyChanged:Connect(Vitals.reset)
	end,
	start = function()
		RunService:BindToRenderStep("Vitals", Enum.RenderPriority.Camera.Value + 3, Vitals.step)
	end,
}
