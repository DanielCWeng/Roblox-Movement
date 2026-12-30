--!strict
--[[
	Breaks: what can break, and that it comes back. Owner: MAP. docs/v3/MAP.md, section 5.
	A breakable thing is a model with the tag "Breakable" (MapKit/Bench makes them). Broken, it leaves the world for
	Config.Place.Breakables.ReturnSeconds. What houses are made of breaks in panels instead: see Walls.
	All that breaks in one step goes to the clients as one message, and only then leaves the world: they still see what is
	about to break and draw the pieces.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Nearby = require("./Nearby")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local People = require("./People")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Walls = require("./Walls")

type Fighter = FightTypes.Fighter

export type Thing = {
	Id: string,
	Model: Model,
	Home: Instance,
	Strength: number, -- 1: skills and thrown bodies, 2: awakened skills and domains
	Flimsy: boolean, -- a dash goes through, a punch is enough
	Alone: boolean, -- only breaks when somebody asks for it by name
	Middle: CFrame,
	Half: Vector3,
	Part: BasePart, -- stands for it in Events.PlaceBroken
	BackAt: number?, -- os.clock() when it returns; nil while it is whole
	Announced: boolean,
}

-- One blow, as the clients hear of it: things by name, walls by number, each followed by its panels (Core/Panels.write).
type Blow = { Things: { string }?, Walls: { any }?, From: Vector3, Power: number }

local RULES = Config.Place.Breakables
local ROOM = 1 -- studs around it that must be free of people before it returns
local MOST_BLOWS = 40 -- in one message

local Breaks = {
	Broken = Signal.new() :: Signal.Signal<Thing, Fighter?>,
	Returned = Signal.new() :: Signal.Signal<Thing>,
	WallBroken = Signal.new() :: Signal.Signal<Walls.Wall>,
}

local things: { [string]: Thing } = {}
local index = Nearby.new()
local gone: { [Thing]: true } = {}
local blows: { Blow } = {}
local leaving: { Thing } = {}
local changed: { [Walls.Wall]: true } = {}

-- Finds everything breakable in the place. Called once it is built.
function Breaks.gather()
	for _, item in CollectionService:GetTagged("Breakable") do
		local model = item :: Model
		local part = model:FindFirstChildWhichIsA("BasePart")
		if not part or not model.Parent then
			continue
		end
		assert(not things[model.Name], `two breakable things are called {model.Name}`)
		local middle, size = model:GetBoundingBox()
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local thing: Thing = {
			Id = model.Name,
			Model = model,
			Home = model.Parent,
			Strength = model:GetAttribute("Strength") :: number,
			Flimsy = model:GetAttribute("Flimsy") == true,
			Alone = model:GetAttribute("Alone") == true,
			Middle = middle,
			Half = size / 2,
			Part = part,
			Announced = false,
		}
		things[model.Name] = thing
		index:add(thing, middle, size / 2)
	end
	Walls.gather(workspace:WaitForChild("Place"))
end

function Breaks.named(id: string): Thing?
	return things[id]
end

function Breaks.of(part: Instance): Thing?
	local model = part:FindFirstAncestorWhichIsA("Model")
	while model do
		local thing = things[model.Name]
		if thing and thing.Model == model then
			return thing
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end

function Breaks.isWhole(thing: Thing): boolean
	return thing.BackAt == nil
end

-- Does it break under a blow of this power without being meant?
function Breaks.yields(thing: Thing, power: number): boolean
	return thing.Strength <= power and not thing.Alone
end

local function gap(thing: Thing, at: Vector3): number
	local own = thing.Middle:PointToObjectSpace(at)
	return (own - own:Max(-thing.Half):Min(thing.Half)).Magnitude
end

-- Everything whole within the radius that this power breaks. power 0: only what is flimsy.
function Breaks.near(at: Vector3, radius: number, power: number): { Thing }
	local found = {}
	for _, thing: Thing in index:find(at, radius) do
		local enough = thing.Strength <= power or (thing.Flimsy and power == 0)
		if enough and not thing.Alone and not thing.BackAt and gap(thing, at) <= radius then
			table.insert(found, thing)
		end
	end
	return found
end

function Breaks.smash(list: { Thing }, from: Vector3, power: number, by: Fighter?)
	local ids = {}
	for _, thing in list do
		if not thing.BackAt then
			thing.BackAt = os.clock() + RULES.ReturnSeconds
			thing.Announced = false
			gone[thing] = true
			table.insert(ids, thing.Id)
			table.insert(leaving, thing)
			Events.PlaceBroken:Fire(thing.Part, by)
			Breaks.Broken:Fire(thing, by)
		end
	end
	if #ids > 0 then
		table.insert(blows, { Things = ids, From = from, Power = power })
	end
end

-- Strikes walls. Returns whether anything broke; what didn't has cracked.
function Breaks.strike(list: { Walls.Struck }, from: Vector3, force: number, by: Fighter?): boolean
	local message: { any } = {}
	for _, struck in list do
		local through = Walls.strike(struck, force)
		if through then
			local set: Panels.Set = {}
			for _, panel in through.Panels do
				set[panel] = true
			end
			table.insert(message, through.Wall.Id)
			table.insert(message, Panels.write(set))
			changed[through.Wall] = true
			Events.PlaceBroken:Fire(through.Wall.Part, by)
			Breaks.WallBroken:Fire(through.Wall)
		end
	end
	if #message > 0 then
		table.insert(blows, { Walls = message, From = from, Power = force })
	end
	return #message > 0
end

-- The end of a step: one message, then the change.
function Breaks.flush()
	if #blows == 0 then
		return
	end
	for i = 1, #blows, MOST_BLOWS do
		local some = table.move(blows, i, math.min(i + MOST_BLOWS - 1, #blows), 1, {})
		Net.tell("World", nil, { Kind = "Break", Blows = some })
	end
	table.clear(blows)
	for _, thing in leaving do
		thing.Model.Parent = nil
	end
	table.clear(leaving)
	for wall in changed do
		Walls.settle(wall)
	end
	table.clear(changed)
end

function Breaks.step(mayGrow: (Walls.Wall) -> boolean)
	local now = os.clock()
	local soon: { string } = {}
	for thing in table.clone(gone) do
		local back = thing.BackAt :: number
		if not thing.Announced and now >= back - RULES.WarnBeforeReturnSeconds then
			thing.Announced = true
			table.insert(soon, thing.Id)
		end
		if now >= back and People.clear(thing.Middle, thing.Half + Vector3.one * ROOM, 0) then
			thing.BackAt = nil
			gone[thing] = nil
			thing.Model.Parent = thing.Home
			Breaks.Returned:Fire(thing)
		end
	end
	if #soon > 0 then
		Net.tell("World", nil, { Kind = "Return", Ids = soon })
	end
	Walls.step(now, mayGrow)
end

return Breaks
