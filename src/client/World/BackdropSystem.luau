--!strict
--[[
	BackdropSystem: keeps the study around the player. Owner: MAP. The duel boards are far away from the town but stand in the
	same room, so the room goes along. Every ten minutes a cat walks by above.
]]

local RunService = game:GetService("RunService")

local Backdrop = require("./Backdrop")
local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local LOOK_EVERY = 0.5
local DUEL_DROP = 30 -- studs the room lies lower under a duel board: it hovers over the desk

local CAT = { EverySeconds = 600, Lasts = 22, Links = 14, Link = 24, Width = 26 }

local function middleOf(arena: string?): Vector3?
	local board = tonumber(string.match(arena or "", "^Duel(%d+)$"))
	if board then
		local plan = Config.Place.DuelBoards
		return Vector3.new(plan.First[1] + plan.Apart * (board - 1), plan.First[2] - DUEL_DROP, plan.First[3])
	end
	return if arena == "Town" or arena == nil then Vector3.zero else nil -- a domain has walls of its own
end

-- A tail that hangs into the picture from above, sways and is pulled up again.
local function cat(parent: Instance): (number, CFrame) -> ()
	local bench = Bench.new(parent, CFrame.identity, 1)
	local parts: { BasePart } = {}
	for i = 1, CAT.Links do
		parts[i] =
			bench:ball(CAT.Width - i * 0.7, CFrame.new(0, -5000, 0), if i > CAT.Links - 3 then "Ivory" else "Ebony+", {
				Drawn = true,
				Shadow = false,
				Material = Enum.Material.Fabric,
			})
	end
	local away = true
	return function(now, origin)
		local since = now % CAT.EverySeconds
		if since > CAT.Lasts then
			if not away then
				away = true
				for _, part in parts do
					part.CFrame = CFrame.new(0, -5000, 0)
				end
			end
			return
		end
		away = false
		local t = since / CAT.Lasts
		local down = math.sin(t * math.pi) ^ 0.5
		local at = Vector3.new(-60 + t * 160, 470 + (1 - down) * 340, -300)
		local lean = 0
		for i, part in parts do
			lean += math.sin(now * 1.5 - i * 0.42) * 0.09
			at += Vector3.new(math.sin(lean), -math.cos(lean), 0) * CAT.Link * 0.8
			part.CFrame = origin * CFrame.new(at)
		end
	end
end

return {
	start = function()
		local model = Backdrop.build()
		model.Parent = workspace
		local tail = cat(model)
		local at = Vector3.zero
		local next = 0
		RunService.RenderStepped:Connect(function()
			tail(workspace:GetServerTimeNow(), CFrame.new(at))
			local clock = os.clock()
			if clock < next then
				return
			end
			next = clock + LOOK_EVERY
			local body = Bodies.mine()
			local middle = middleOf(if body then body.Model:GetAttribute("Arena") :: string? else nil)
			if middle and middle ~= at then
				at = middle
				model:PivotTo(CFrame.new(at))
			end
		end)
	end,
}
