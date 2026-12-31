--!strict
--[[
	ClearView: nothing on the map stands between a scene's camera and the people it films. In this order: the shot as it is, the
	same from the other side, from nearer by; and what is still in the way then isn't drawn as long as the shot lasts.

	It measures from the people, not from the point the camera looks at: that one may lie far behind them, and a camera that
	is pulled towards it ends up inside somebody.
]]

export type Choice = {
	Mirrored: boolean, -- from the other side
	Nearer: number, -- 1, or less: how much of the way from the people to the camera is left
	Hidden: { BasePart },
}

local THICK = 0.4 -- studs: radius of a line of sight
local AWAY = 0.6 -- the camera stays that far off whatever it was moved for
local NEAREST = 4.5 -- studs from the middle of the people; nearer than that and the camera is among their clothes
local LARGEST = 40 -- studs: anything larger isn't furniture but the ground or a house, and stays
local MOST = 24 -- things to hide along one line

local ClearView = {}

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude

-- scene: whatever the scene has put up itself is meant to be in the picture.
local function ignored(scene: Instance): { Instance }
	local out: { Instance } = { scene }
	for _, name in { "Fighters", "Effects", "Domains", "Interiors" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			table.insert(out, folder)
		end
	end
	return out
end

-- How much of the way one can see: 1 is all of it.
local function open(from: Vector3, to: Vector3): number
	local way = to - from
	local hit = workspace:Spherecast(from, THICK, way, sight)
	return if hit then math.clamp((hit.Distance - AWAY) / way.Magnitude, 0, 1) else 1
end

local function worst(people: { Vector3 }, cameras: { Vector3 }): number
	local least = 1
	for _, camera in cameras do
		for _, at in people do
			least = math.min(least, open(at, camera))
		end
	end
	return least
end

-- The whole thing a part belongs to, if it is a thing.
local function whole(part: BasePart): { BasePart }
	local model = part:FindFirstAncestorWhichIsA("Model")
	local list: { BasePart } = {}
	if model and model ~= workspace and model:GetExtentsSize().Magnitude < LARGEST then
		for _, item in model:GetDescendants() do
			if item:IsA("BasePart") then
				table.insert(list, item)
			end
		end
	elseif part.Size.Magnitude < LARGEST then
		list[1] = part
	end
	return list
end

local function between(scene: Instance, people: { Vector3 }, cameras: { Vector3 }): { BasePart }
	local all: { BasePart } = {}
	local out = ignored(scene)
	for _, camera in cameras do
		for _, at in people do
			for _ = 1, MOST do
				local hit = workspace:Spherecast(at, THICK, camera - at, sight)
				if not hit then
					break
				end
				for _, part in whole(hit.Instance :: BasePart) do
					table.insert(all, part)
					table.insert(out, part :: Instance)
				end
				table.insert(out, hit.Instance :: Instance)
				sight.FilterDescendantsInstances = out
			end
		end
	end
	return all
end

-- people: points that have to be seen. straight, mirrored: where the camera is during the shot, one way and the other.
function ClearView.choose(
	scene: Instance,
	people: { Vector3 },
	middle: Vector3,
	straight: { Vector3 },
	mirrored: { Vector3 }
): Choice
	sight.FilterDescendantsInstances = ignored(scene)
	local own = worst(people, straight)
	if own >= 1 then
		return { Mirrored = false, Nearer = 1, Hidden = {} }
	end
	local other = worst(people, mirrored)
	local cameras: { Vector3 } = if other > own then mirrored else straight
	local nearer = math.max(own, other)
	if nearer < 1 then
		local shortest = math.huge
		for _, camera in cameras do
			shortest = math.min(shortest, (camera - middle).Magnitude)
		end
		nearer = math.clamp(math.max(nearer, NEAREST / shortest), 0, 1)
	end
	local moved: { Vector3 } = {}
	for i, camera in cameras do
		moved[i] = middle + (camera - middle) * nearer
	end
	return { Mirrored = other > own, Nearer = nearer, Hidden = between(scene, people, moved) }
end

function ClearView.show(choice: Choice?, visible: boolean)
	if choice then
		for _, part in choice.Hidden do
			part.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

return ClearView
