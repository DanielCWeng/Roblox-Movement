--!strict
--[[
	BackdropSystem: keeps the study around the player. The duel boards are far away from the town but stand in the
	same room, so the room goes along. Every ten minutes a cat walks by above.
]]

local RunService = game:GetService("RunService")

local Backdrop = require("./Backdrop")
local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

local LOOK_EVERY = 0.5
local UNDER = -Config.Place.Table.Depth
local SEEN_FROM_STAIRS = 60 -- studs around the head of the stairs: from there one looks out at the room
local DOMAINS_FROM = 600 -- studs up: nobody of the town is that high
local DUEL_DROP = 30 -- studs the room lies lower under a duel board: it hovers over the desk

local CAT = { EverySeconds = 600, Lasts = 22, Links = 14, Link = 24, Width = 26 }

-- Where the middle of the room has to be for somebody standing here. nil: it doesn't matter, a domain has its own walls.
local function middleFor(at: Vector3): Vector3?
	local plan = Config.Place.DuelBoards
	local x, y, z = plan.First[1], plan.First[2], plan.First[3]
	if at.X > x - plan.Apart / 2 then
		local board = math.round((at.X - x) / plan.Apart)
		return Vector3.new(x + plan.Apart * board, y - DUEL_DROP, z)
	end
	return if at.Y < DOMAINS_FROM then Vector3.zero else nil
end

-- Nobody under the table sees the room, except from the stairs.
local function hiddenFrom(eye: Vector3): boolean
	if eye.Y > UNDER then
		return false
	end
	for _, way in WaysDown.all() do
		local top = way.Flights[1]
		if (Vector3.new(top.X, top.Y, top.Z) - eye).Magnitude < SEEN_FROM_STAIRS then
			return false
		end
	end
	return true
end

-- A tail that hangs into the picture from above, sways and is pulled up again.
local function cat(parent: Instance): (number, CFrame) -> ()
	local bench = Bench.new(parent, CFrame.identity, 1)
	local parts: { BasePart } = {}
	for i = 1, CAT.Links do
		parts[i] =
			bench:ball(CAT.Width - i * 0.7, CFrame.new(0, 5000, 0), if i > CAT.Links - 3 then "Ivory" else "Ebony+", {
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
					part.CFrame = CFrame.new(0, 5000, 0)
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
		local hidden = false
		RunService.RenderStepped:Connect(function()
			if hiddenFrom(workspace.CurrentCamera.CFrame.Position) ~= hidden then
				hidden = not hidden
				model.Parent = if hidden then nil else workspace
			end
			tail(workspace:GetServerTimeNow(), CFrame.new(at))
			local clock = os.clock()
			if clock < next then
				return
			end
			next = clock + LOOK_EVERY
			local body = Bodies.mine()
			local middle = middleFor(if body then body.Root.Position else Vector3.zero)
			if middle and middle ~= at then
				at = middle
				model:PivotTo(CFrame.new(at))
			end
		end)
	end,
}
