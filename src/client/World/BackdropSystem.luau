--!strict
--[[
	BackdropSystem: keeps the study around the player. The duel boards are far away from the town but stand in the
	same room, so the room goes along. So does the cat that lives in it.
]]

local RunService = game:GetService("RunService")

local Backdrop = require("./Backdrop")
local Bodies = require("../Bodies")
local Cat = require("./Cat")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local WaysDown = require("@game/ReplicatedStorage/Shared/Core/WaysDown")

local LOOK_EVERY = 0.5
local UNDER = -Config.Place.Table.Depth
local SEEN_FROM_STAIRS = 60 -- studs around the head of the stairs: from there one looks out at the room
local DOMAINS_FROM = 600 -- studs up: nobody of the town is that high
local DUEL_DROP = 30 -- studs the room lies lower under a duel board: it hovers over the desk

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

return {
	start = function()
		local model = Backdrop.build()
		model.Parent = workspace
		local cat, frighten = Cat.new(model)
		Events.TableShook:Connect(function(_, reach)
			frighten(reach or 0)
		end)
		local at = Vector3.zero
		local next = 0
		local hidden = false
		RunService.RenderStepped:Connect(function()
			if hiddenFrom(workspace.CurrentCamera.CFrame.Position) ~= hidden then
				hidden = not hidden
				model.Parent = if hidden then nil else workspace
			end
			cat(workspace:GetServerTimeNow(), CFrame.new(at))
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
