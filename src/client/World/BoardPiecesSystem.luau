--!strict
--[[
	BoardPiecesSystem: a game stands on every board of the map that has the tag "InPlay". Whoever slams a table anywhere near
	throws all of them over, and one king rolls on when everything else is quiet. Then they are put up again.
	A table that breaks loses its pieces to the floor; they are back when the table is.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local BoardPieces = require("./BoardPieces")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Hidden = require("./Hidden")
local Quality = require("../Fx/Quality")

local RULES = Config.Place.Shaken
local LOOK_EVERY = 0.25 -- seconds

-- A table that comes back is a new instance on the same spot, so the spot is its name.
type Known = { Board: BasePart?, Set: BoardPieces.BoardPieces }

local known: { [string]: Known } = {}
local nextLook = 0

local function nameOf(board: BasePart): string
	local at = board.Position
	return `{math.round(at.X)} {math.round(at.Y)} {math.round(at.Z)}`
end

local function look(now: number)
	local eye = workspace.CurrentCamera.CFrame.Position
	local near = RULES.Near * math.max(Quality.limits().Detail, 0.5)
	for _, one in known do
		one.Set:Show((one.Set.Middle.Position - eye).Magnitude < near)
		if one.Board == nil or Hidden.is(one.Board, "Broken") then
			one.Set:Lose(now)
		else
			one.Set:Return()
		end
	end
end

local function shook(at: Vector3, reach: number?)
	local far = reach or RULES.Reach
	local now = os.clock()
	local nearest: Known?, distance = nil, far
	for _, one in known do
		local gap = (one.Set.Middle.Position - at).Magnitude
		if one.Set.Shown and not one.Set.Off and gap < distance and one.Set:King() then
			nearest, distance = one, gap
		end
	end
	local king = if nearest then nearest.Set:King() else nil
	for _, one in known do
		local gap = (one.Set.Middle.Position - at).Magnitude
		if gap < far then
			one.Set:Shake(now, 1 - gap / far, gap / RULES.WaveSpeed, king)
		end
	end
end

return {
	start = function()
		local folder = Instance.new("Folder")
		folder.Name = "BoardPieces"
		folder.Parent = workspace
		local function added(item: Instance)
			local board = item :: BasePart
			local name = nameOf(board)
			local one = known[name]
			if one then
				one.Board = board
			else
				known[name] = { Board = board, Set = BoardPieces.new(board, folder) }
			end
		end
		CollectionService:GetInstanceAddedSignal("InPlay"):Connect(added)
		CollectionService:GetInstanceRemovedSignal("InPlay"):Connect(function(item)
			local one = known[nameOf(item :: BasePart)]
			if one and one.Board == item then
				one.Board = nil
			end
		end)
		for _, item in CollectionService:GetTagged("InPlay") do
			added(item)
		end
		Events.TableShook:Connect(shook)
		RunService.RenderStepped:Connect(function()
			local now = os.clock()
			if now >= nextLook then
				nextLook = now + LOOK_EVERY
				look(now)
			end
			for _, one in known do
				one.Set:Step(now)
			end
		end)
	end,
}
