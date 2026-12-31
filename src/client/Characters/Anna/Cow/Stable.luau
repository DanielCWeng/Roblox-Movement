--!strict
--[[
	Stable: the rest of the herd, kept between two moves. A cow is thirty parts and more; making seven of them in the frame in which
	a stampede begins would be felt.
]]

local Body = require("./Body")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

local KEEP = 10
local AWAY = CFrame.new(0, 19000, 0)

local Stable = {}

local free: { Body.Cow } = {}
local coat = 0
local folder: Instance? = nil

function Stable.take(): Body.Cow
	local cow = table.remove(free)
	if not cow then
		coat = coat % 3 + 1
		folder = folder or workspace:FindFirstChild("Effects")
		cow = Body.new(folder :: Instance, Trove.new() :: any, { Simple = true, Coat = coat })
	end
	local taken = cow :: Body.Cow
	taken.Show(true)
	return taken
end

function Stable.give(cow: Body.Cow)
	if #free >= KEEP then
		cow.Model:Destroy()
		return
	end
	cow.Place(AWAY, {})
	table.insert(free, cow)
end

return Stable
