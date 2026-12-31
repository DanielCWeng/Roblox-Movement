--!strict
--[[
	BeatRing: the small ring that shows the beat. It lies round the feet of whoever is steered and shuts once every half
	second; a blow or a clap at that moment counts for more. The one who steers sees it a little earlier than everybody else,
	by the way the press still has to go to the server, so that what looks right is right.
]]

local Beat = require("@game/ReplicatedStorage/Shared/Core/Beat")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../Scenes/Doubles")
local Look = require("./Look")
local Players = game:GetService("Players")
local Pool = require("../../Fx/Pool")

type Body = ClientTypes.Body

local RULES: any = Characters.get("Botez").Passive.Params
local EVERY = RULES.BeatSeconds
local WINDOW = RULES.WindowFrames / Config.Feel.FPS
local FROM, SHUT = 3.3, 1.35 -- studs from the feet
local RUNS, STANDS = 8, 4 -- pieces of the ring that shuts, and corners of the one it shuts on
local SEEN = 55 -- studs, for everybody else
local FAINT = 0.55 -- transparency, for everybody else

local BeatRing = {}

local function oneWay(): number
	local ok, seconds = pcall(function()
		return Players.LocalPlayer:GetNetworkPing()
	end)
	return if ok and type(seconds) == "number" then math.clamp(seconds, 0, 0.6) / 2 else 0
end

-- Called in every picture by the figure of the other sister (Company), as long as they are in the fight.
function BeatRing.new(body: Body): { Step: () -> (), Give: () -> () }
	local model = body.Model
	local parts: { BasePart } = {}
	for i = 1, RUNS + STANDS do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Pink else Look.Teal,
			Material = Enum.Material.Neon,
		})
	end
	local ping, asked = 0, -math.huge
	local function hide()
		for _, part in parts do
			part.CFrame = Pool.Away
		end
	end
	return {
		Step = function()
			local began = model:GetAttribute("BeatAt") :: number?
			local far = (body.Root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
			if not began or Doubles.isCovered(body) or (not body.IsLocal and far > SEEN) then
				hide()
				return
			end
			local now = workspace:GetServerTimeNow()
			if body.IsLocal and now - asked > 1 then
				asked, ping = now, oneWay()
			end
			local at = now + (if body.IsLocal then ping else 0)
			local share = ((at - began) / EVERY) % 1
			local isOn = Beat.isOn(at, began, EVERY, WINDOW)
			local radius = FROM + (SHUT - FROM) * share ^ 1.4
			local clear = if body.IsLocal then 0.1 else FAINT
			local floor = body.Root.Position - Vector3.new(0, body.Humanoid.HipHeight + body.Root.Size.Y / 2 - 0.12, 0)
			for i, part in parts do
				local runs = i <= RUNS
				local r = if runs then radius else SHUT
				local count = if runs then RUNS else STANDS
				local angle = (i - 0.5) / count * math.pi * 2
				local wide = if runs then r * 0.52 else 0.7
				part.Size = Vector3.new(wide, 0.05, if isOn then 0.26 elseif runs then 0.13 else 0.09)
				part.CFrame = CFrame.new(floor) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -r)
				part.Transparency = if isOn
					then clear * 0.5
					elseif runs then clear + (1 - clear) * (1 - share) * 0.8
					else clear + 0.3
			end
		end,
		Give = function()
			for _, part in parts do
				Pool.give(part)
			end
		end,
	}
end

return BeatRing
