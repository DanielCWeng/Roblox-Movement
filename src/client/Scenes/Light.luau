--!strict
--[[
	Light: borrows the light of the whole place for a scene or a domain and gives it back exactly as it was. Owner: CORE_KIT.
	Several may want it (a domain, and a scene inside it): the newest one shows, the others wait under it.
]]

local Lighting = game:GetService("Lighting")

type Set = { [string]: any }

-- Objects in Lighting that a set may replace, by the name of their table.
local OBJECTS: { [string]: string } = {
	ColorCorrection = "ColorCorrectionEffect",
	Atmosphere = "Atmosphere",
	Bloom = "BloomEffect",
	Sky = "Sky",
}

local Light = {}

local stack: { { Reason: string, Set: Set } } = {}
local before: { [string]: any } = {} -- the place's own properties
local away: { Instance } = {} -- its own objects while ours stand in
local ours: { Instance } = {}

local function restore()
	for name, value in before do
		(Lighting :: any)[name] = value
	end
	table.clear(before)
	for _, item in ours do
		item:Destroy()
	end
	table.clear(ours)
	for _, item in away do
		item.Parent = Lighting
	end
	table.clear(away)
end

local function apply(set: Set)
	for name, value in set do
		local class = OBJECTS[name]
		if class then
			for _, item in Lighting:GetChildren() do
				if item:IsA(class) and item.Name ~= "FxTint" and not table.find(ours, item) then
					item.Parent = nil
					table.insert(away, item)
				end
			end
			if value then
				local item = Instance.new(class) :: any
				for property, wanted in value do
					item[property] = wanted
				end
				item.Name = "Scene"
				item.Parent = Lighting
				table.insert(ours, item)
			end
		else
			before[name] = (Lighting :: any)[name];
			(Lighting :: any)[name] = value
		end
	end
end

local function refresh()
	restore()
	local top = stack[#stack]
	if top then
		apply(top.Set)
	end
end

function Light.push(reason: string, set: Set)
	for i = #stack, 1, -1 do
		if stack[i].Reason == reason then
			table.remove(stack, i)
		end
	end
	table.insert(stack, { Reason = reason, Set = set })
	refresh()
end

function Light.pop(reason: string)
	for i = #stack, 1, -1 do
		if stack[i].Reason == reason then
			table.remove(stack, i)
			refresh()
		end
	end
end

return Light
