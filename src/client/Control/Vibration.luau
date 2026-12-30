--!strict
-- Vibration: the pad in the player's hands. Owner: CORE_FEEL. Light when you hit, medium when you are hit, heavy for domains.

local HapticService = game:GetService("HapticService")

local Aim = require("./Aim")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Own = require("./Own")
local Settings = require("../Modes/Settings")

local PAD = Enum.UserInputType.Gamepad1
local KINDS = {
	Light = { Motor = Enum.VibrationMotor.Small, Strength = 0.35, Seconds = 0.1 },
	Medium = { Motor = Enum.VibrationMotor.Large, Strength = 0.5, Seconds = 0.16 },
	Heavy = { Motor = Enum.VibrationMotor.Large, Strength = 1, Seconds = 0.5 },
}

local Vibration = {}

local turn = 0

-- kind: "Light", "Medium", "Heavy".
function Vibration.pulse(kind: string)
	if Aim.Device ~= "Gamepad" or not Settings.get("Vibration") or not HapticService:IsVibrationSupported(PAD) then
		return
	end
	local pulse = (KINDS :: any)[kind]
	turn += 1
	local mine = turn
	HapticService:SetMotor(PAD, pulse.Motor, pulse.Strength)
	task.delay(pulse.Seconds, function()
		HapticService:SetMotor(PAD, pulse.Motor, 0)
		if mine == turn then
			HapticService:SetMotor(PAD, Enum.VibrationMotor.Small, 0)
			HapticService:SetMotor(PAD, Enum.VibrationMotor.Large, 0)
		end
	end)
end

-- Called once, by ControlSystem.
function Vibration.listen()
	Net.listen("Fight", function(message: any)
		local own = Own.Body
		if message.Kind ~= "Hit" or not own or message.Outcome == "Dodged" then
			return
		elseif message.Victim == own.Id then
			Vibration.pulse("Medium")
		elseif message.Attacker == own.Id then
			Vibration.pulse("Light")
		end
	end)
	Net.listen("Scene", function(message: any)
		if message.Kind == "Domain" then
			Vibration.pulse("Heavy")
		end
	end)
end

return Vibration
