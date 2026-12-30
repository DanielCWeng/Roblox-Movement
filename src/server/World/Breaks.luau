--!strict
--[[
	Breaks: what can break, and that it comes back. Owner: MAP. docs/v3/MAP.md, section 5.
	A breakable thing is a model with the tag "Breakable" (MapKit/Bench makes them). Broken, it leaves the world for
	Config.Place.Breakables.ReturnSeconds; the clients are told first and draw the pieces.
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Rules = require("../Fight/Rules")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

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

local RULES = Config.Place.Breakables
local ROOM = 1.5 -- studs around it that must be free of people before it returns

local Breaks = {
	Broken = Signal.new() :: Signal.Signal<Thing, Fighter?>,
	Returned = Signal.new() :: Signal.Signal<Thing>,
}

local things: { [string]: Thing } = {}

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
		things[model.Name] = {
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
	end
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

local function gap(thing: Thing, at: Vector3): number
	local own = thing.Middle:PointToObjectSpace(at)
	return (own - own:Max(-thing.Half):Min(thing.Half)).Magnitude
end

-- Everything whole within the radius that this power breaks. power 0: only what is flimsy.
function Breaks.near(at: Vector3, radius: number, power: number): { Thing }
	local found = {}
	for _, thing in things do
		local enough = thing.Strength <= power or (thing.Flimsy and power == 0)
		if enough and not thing.Alone and not thing.BackAt and gap(thing, at) <= radius then
			table.insert(found, thing)
		end
	end
	return found
end

function Breaks.smash(list: { Thing }, from: Vector3, power: number, by: Fighter?)
	if not Rules.ThingsBreak then
		return
	end
	local ids = {}
	for _, thing in list do
		if not thing.BackAt then
			thing.BackAt = os.clock() + RULES.ReturnSeconds
			thing.Announced = false
			table.insert(ids, thing.Id)
		end
	end
	if #ids == 0 then
		return
	end
	-- First the message, then the change: the clients still see what is about to break.
	Net.tell("World", nil, { Kind = "Break", Ids = ids, From = from, Power = power })
	for _, id in ids do
		local thing = things[id]
		Events.PlaceBroken:Fire(thing.Part, by)
		thing.Model.Parent = nil
		Breaks.Broken:Fire(thing, by)
	end
end

local function somebodyIn(thing: Thing): boolean
	for _, fighter in Fighters.all() do
		if gap(thing, fighter.Root.Position) < ROOM + 1 then
			return true
		end
	end
	return false
end

function Breaks.step()
	local now = os.clock()
	local soon: { string } = {}
	for _, thing in things do
		local back = thing.BackAt
		if not back then
			continue
		end
		if not thing.Announced and now >= back - RULES.WarnBeforeReturnSeconds then
			thing.Announced = true
			table.insert(soon, thing.Id)
		end
		if now >= back and not somebodyIn(thing) then
			thing.BackAt = nil
			thing.Model.Parent = thing.Home
			Breaks.Returned:Fire(thing)
		end
	end
	if #soon > 0 then
		Net.tell("World", nil, { Kind = "Return", Ids = soon })
	end
end

return Breaks
