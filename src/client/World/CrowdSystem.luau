--!strict
--[[
	CrowdSystem: the paper spectators round a duel board jump up when somebody is knocked out. Owner: MAP.
	docs/v3/MAP.md, section 7. The server puts them there (server/World/DuelBoards, tag "Spectator").
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Events = require("../Events")
local Sounds = require("../Sound/Sounds")

local NEAR = 160 -- studs from the knock-out to the stands of the same board
local SECONDS = 3.2
local HOPS = 2.6 -- per second
local HIGH = 1.5

type Paper = { Part: BasePart, Home: CFrame, Phase: number }

local cheering = false

local function audience(at: Vector3): { Paper }
	local found: { Paper } = {}
	for _, item in CollectionService:GetTagged("Spectator") do
		local part = item :: BasePart
		if (part.Position - at).Magnitude < NEAR then
			-- Head and body of one and the same person hop together.
			local seat = math.floor(part.Position.X * 0.7) + math.floor(part.Position.Z * 0.7)
			table.insert(found, { Part = part, Home = part.CFrame, Phase = seat * 1.7 })
		end
	end
	return found
end

local function cheer(at: Vector3)
	local people = audience(at)
	if cheering or #people == 0 then
		return
	end
	cheering = true
	Sounds.play("Cheer", at)
	local began = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local since = os.clock() - began
		local over = since >= SECONDS
		local share = if over then 0 else math.min(1, (SECONDS - since) / 0.8)
		for _, one in people do
			local hop = math.abs(math.sin(since * HOPS * math.pi + one.Phase)) * HIGH * share
			one.Part.CFrame = one.Home + Vector3.new(0, hop, 0)
		end
		if over then
			connection:Disconnect()
			cheering = false
		end
	end)
end

return {
	start = function()
		Events.KnockoutSeen:Connect(function(message)
			local victim = Bodies.get(message.Victim)
			if victim then
				cheer(victim.Root.Position)
			end
		end)
	end,
}
