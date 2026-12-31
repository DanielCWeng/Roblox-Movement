--!strict
--[[
	PlaceSystem: builds the town on the table when the server starts. The plan is Config.Place, the design docs/v3/MAP.md.
	Each district is a file in Districts/ or Districts/Houses/, named like its key in Config.Place.Districts, that returns a
	function(folder, at).
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")

-- In view from everywhere, so they never stream out.
local ALWAYS_THERE = { Board = true, ClockTower = true, Tracks = true, Subway = true }
local EMPTY = { Ground = true, Rim = true, Board = true }
-- Not districts, but built the same way, around the middle of the table.
local EVERYWHERE = { "Ground", "Rim", "Tracks", "Spans", "Corners", "Drawer", "Riddles", "Subway" }

local function build(place: Instance, name: string, at: CFrame)
	if Config.Place.Empty and not EMPTY[name] then
		return
	end
	local districts = script.Parent.Districts
	local module = districts:FindFirstChild(name) or districts.Houses:FindFirstChild(name)
	if not module then
		return
	end
	local model = Instance.new("Model")
	model.Name = name
	if ALWAYS_THERE[name] then
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end
	local ok, problem = pcall((require :: any)(module), model, at)
	if not ok then
		warn(`[Place] {name}: {problem}`) -- a town without a café is better than no town
	end
	model.Parent = place
end

return {
	-- At once and not over several frames: nobody is here yet, and whoever comes must have a floor.
	init = function()
		local place = Instance.new("Folder")
		place.Name = "Place"
		for _, name in EVERYWHERE do
			build(place, name, CFrame.identity)
		end
		for key, district in Config.Place.Districts do
			local turn = CFrame.Angles(0, math.rad(district.Turn or 0), 0)
			build(place, key, CFrame.new(district.At[1], 0, district.At[2]) * turn)
		end
		place.Parent = workspace
	end,
}
