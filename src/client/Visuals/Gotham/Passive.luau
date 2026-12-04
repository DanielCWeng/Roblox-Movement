--[[
	Passive tell visuals (Internet's Chess Teacher): the repeating enemy glows with a yellow outline until the
	telegraphed move fires. The "?!" pop-up comes from the server's annotation event.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Sound = require(Client.Effects.Sound)

local Passive = { Ids = {} }

function Passive.init()
	ClientBus.on("PassiveTell", function(e)
		local model = e.Model
		if not model then
			return
		end
		local h = Instance.new("Highlight")
		h.Name = "PassiveTell"
		h.FillTransparency = 0.75
		h.FillColor = Vec.color(Config.Characters.Gotham.Passive.OutlineColor)
		h.OutlineColor = Vec.color(Config.Characters.Gotham.Passive.OutlineColor)
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Adornee = model
		h.Parent = model
		Sound.play("TellChime", model)
		task.delay(CombatClock.toReal(e.Lead or Config.Characters.Gotham.Passive.TellLeadSeconds), function()
			h:Destroy()
		end)
	end)
end

return Passive
