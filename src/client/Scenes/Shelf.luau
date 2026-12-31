--!strict
--[[
	Shelf: what a scene needs all at once is made beforehand and waits here, outside the world. A frame that makes hundreds of
	parts can be felt; but the bar is full a while before anybody presses G, and a domain begins with a gesture: that is when
	these are made, a few parts at a time. Stage.Ahead of a character says what there is to make, scene by scene.
	A scene that comes sooner than that makes it itself, in one go.
]]

local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Pool = require("../Fx/Pool")
local Sets = require("./Sets")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Maid = ClientTypes.Maid
type Item = { Thing: any, Maid: Maid }

local MANY = 26 -- parts per frame
-- What every scene draws with: dust, dashes, the light round a body. These stay for good.
local STOCK: { { Kind: Pool.Kind, Count: number } } = { { Kind = "Block", Count = 140 }, { Kind = "Ball", Count = 90 } }
local LINGERS = 3 -- seconds things are kept that nothing asks for: the bar is empty some time before its scene begins

local Shelf = {}

local ready: { [string]: Item } = {}
local wanted: string? = nil -- "Polgar/Awakening"
local unwantedSince: number? = nil
local working: thread? = nil

local function clear()
	if working then
		task.cancel(working)
		working = nil
	end
	for name, item in ready do
		item.Maid:Clean()
		ready[name] = nil
	end
end

local function put(name: string, make: (Maid) -> any)
	local item: Item = { Thing = nil, Maid = Trove.new() :: any }
	ready[name] = item -- at once: what is cut off in the middle has to go as well
	item.Thing = make(item.Maid)
	task.wait()
end

local function make(owner: string, ahead: ClientTypes.Ahead?)
	local made = 0
	local function rest(parts: number)
		made += parts
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	for _, stock in STOCK do
		while not Pool.stock(stock.Kind, stock.Count, MANY / 2) do
			task.wait()
		end
	end
	if not ahead then
		working = nil
		return
	end
	for name, maker in ahead.Things do
		put(name, function(maid)
			return maker(maid, rest)
		end)
	end
	for _, name in ahead.Sets do
		put(`Set/{name}`, function(maid)
			return Sets.build(owner, name, maid)
		end)
	end
	working = nil
end

local function aheadOf(owner: string, scene: string): ClientTypes.Ahead?
	local stages = Characters.part(owner, "Stage")
	return stages and stages.Ahead and stages.Ahead[scene]
end

-- Which scene may come next, if any. Asked every frame; only a new answer changes anything.
function Shelf.prepare(owner: string?, scene: string?)
	if not owner or not scene then
		local since = unwantedSince or os.clock()
		unwantedSince = since
		if wanted and os.clock() - since > LINGERS then
			wanted = nil
			clear()
		end
		return
	end
	unwantedSince = nil
	local key = `{owner}/{scene}`
	if key ~= wanted then
		wanted = key
		clear()
		local maker = task.spawn(make, owner, aheadOf(owner, scene))
		working = if coroutine.status(maker) == "dead" then nil else maker
	end
end

local function take(name: string, maid: Maid): any
	local item = ready[name]
	if not item or item.Thing == nil then
		return nil
	end
	ready[name] = nil
	maid:Add(function()
		item.Maid:Clean()
	end)
	return item.Thing
end

-- One of the things of Stage.Ahead, gone again with `maid`.
function Shelf.thing(name: string, maker: ClientTypes.AheadMaker, maid: Maid): any
	return take(name, maid) or maker(maid, function() end)
end

-- A set, ready to be put into the world.
function Shelf.set(owner: string, name: string, maid: Maid): Folder
	return take(`Set/{name}`, maid) or Sets.build(owner, name, maid)
end

return Shelf
