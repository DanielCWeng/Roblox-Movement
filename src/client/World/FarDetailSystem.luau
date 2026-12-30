--!strict
--[[
	FarDetailSystem: what is too small to be missed from here isn't drawn. From a corner of the table one looks
	over all of it, and a phone shouldn't draw every cup in a hall 400 studs away. Nor what is under the table when one stands
	on it, or the other way round: near the stairs one sees a little of the other side, and at their foot a curtain of dark hangs
	for whoever is above. Parts are switched in groups: those of one cube of the room that are about as large.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Hidden = require("./Hidden")
local Quality = require("../Fx/Quality")

-- Across: from how far it is drawn for somebody on the other side of the table top.
type Group = {
	Middle: Vector3,
	Reach: number,
	Across: number,
	Below: boolean,
	Away: boolean,
	Parts: { [BasePart]: true },
}

local RULE = Config.Place.FarDetail
local WHY = "Far"
local TABLE = -Config.Place.Table.Depth

local groups: { [string]: Group } = {}
local groupOf: { [BasePart]: Group } = {}
local curtains: { [BasePart]: true } = {}

-- How far away a part of this size is drawn, in steps, so that groups stay few. nil: always.
local function reachOf(part: BasePart, detail: number): number?
	-- By its largest face: a rail 30 long and 0.2 thick is as easily missed as a cube of 2.4.
	local x, y, z = part.Size.X, part.Size.Y, part.Size.Z
	local side = math.sqrt(x * y * z / math.min(x, y, z))
	local wanted = side * RULE.StudsPerSide * detail
	if wanted > RULE.Always then
		return nil
	end
	local reach = RULE.Steps[1]
	for _, step in RULE.Steps do
		if step <= wanted then
			reach = step
		end
	end
	return reach
end

-- What no stairs look down to isn't there at all for the town.
local function isDeep(item: Instance): boolean
	local node = item.Parent
	while node do
		if node:GetAttribute("Deep") then
			return true
		end
		node = node.Parent
	end
	return false
end

local function add(item: Instance, detail: number)
	if not item:IsA("BasePart") or groupOf[item] or item.Transparency >= 1 then
		return
	end
	if item:GetAttribute("Curtain") then
		curtains[item] = true
		return
	end
	local below = item.Position.Y + item.Size.Y / 2 < 0.2 and item.Position.Y < TABLE
	local reach = reachOf(item, detail) or math.huge -- the large ones only go when one is on the other side of the table
	local model = item:FindFirstAncestorWhichIsA("Model")
	if model and not below and CollectionService:HasTag(model, "Throwable") then
		return
	end
	local across = if below and isDeep(item) then -math.huge else math.min(reach, RULE.Below)
	local cell = RULE.Cell
	local at = item.Position / cell
	local x, y, z = math.round(at.X), math.round(at.Y), math.round(at.Z)
	local key = `{x} {y} {z} {reach} {across} {below}`
	local group = groups[key]
	if not group then
		group = {
			Middle = Vector3.new(x, y, z) * cell,
			Reach = reach,
			Across = across,
			Below = below,
			Away = false,
			Parts = {},
		}
		groups[key] = group
	end
	group.Parts[item], groupOf[item] = true, group
	Hidden.set(item, WHY, group.Away)
end

local function remove(item: Instance)
	curtains[item :: BasePart] = nil
	local group = groupOf[item :: BasePart]
	if group then
		groupOf[item :: BasePart] = nil
		group.Parts[item :: BasePart] = nil
	end
end

local function sortAll(place: Instance, detail: number)
	for part in groupOf do
		Hidden.set(part, WHY, false)
	end
	table.clear(groups)
	table.clear(groupOf)
	table.clear(curtains)
	for _, item in place:GetDescendants() do
		add(item, detail)
	end
end

local function shouldBeAway(group: Group, eye: Vector3): boolean
	local far = (eye - group.Middle).Magnitude - RULE.Cell * 0.75
	local reach = if group.Below == (eye.Y < TABLE) then group.Reach else group.Across
	return far > reach + (if group.Away then 0 else RULE.Slack)
end

-- What has come near is there at once: somebody may just have been put on the other side of the table. What has gone far goes
-- bit by bit.
local function look(eye: Vector3)
	local gone = 0
	for part in curtains do
		Hidden.set(part, WHY, eye.Y < TABLE)
	end
	for _, group in groups do
		local away = shouldBeAway(group, eye)
		if away == group.Away or (away and gone > RULE.PerFrame) then
			continue
		end
		group.Away = away
		for part in group.Parts do
			Hidden.set(part, WHY, away)
			gone += if away then 1 else 0
		end
	end
end

return {
	start = function()
		local place = workspace:WaitForChild("Place")
		local detail = Quality.limits().Detail
		sortAll(place, detail)
		place.DescendantAdded:Connect(function(item)
			add(item, detail)
		end)
		place.DescendantRemoving:Connect(remove)
		while true do
			task.wait(RULE.EverySeconds)
			local now = Quality.limits().Detail
			if now ~= detail then
				detail = now
				sortAll(place, detail)
			end
			look(workspace.CurrentCamera.CFrame.Position)
		end
	end,
}
