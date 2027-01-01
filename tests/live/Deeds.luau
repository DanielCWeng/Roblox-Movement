--[[
	Everything a fighter can do to somebody, in the order in which cover.live and tests/stress/cover watch it. `Do` presses
	the buttons; Studs is how far away the victim stands. Kinds: "normal", "awake", "shared" (the same for all), "scenes".
]]

local roblox = require("@lune/roblox")

local Roster = require("../Roster")

local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

export type Deed = {
	Name: string,
	Studs: number?, -- default: by how far the move reaches
	Most: number, -- seconds to watch at most
	Do: (fight: any) -> (),
}

local NEAREST, FARTHEST = 5, 14

local Deeds = {}

local function button(name: string, key: string): Deed
	return {
		Name = name,
		Most = 4.5,
		Do = function(fight)
			fight.me:press(key, 0.07)
		end,
	}
end

local STRING: Deed = {
	Name = "M1",
	Studs = 5,
	Most = 2.6,
	Do = function(fight)
		fight.me:press("M1", 1.7)
	end,
}

local EVERYBODY: { Deed } = {
	STRING,
	button("Skill1", "1"),
	button("Skill2", "2"),
	button("Skill3", "3"),
	button("Skill4", "4"),
	button("Special", "R"),
}

-- Four in one place: Ann with Bob, and across them Cid with a fourth, who all press what they have.
local function four(fight: any)
	local fighters = fight.cast.fighters
	local middle = Vector3.new(0, 0, -3)
	fight:run(function()
		fighters.place(fight.guest, CFrame.lookAt(Vector3.new(5, 0, -3), middle))
	end)
	local dan = fight.cast:spawn({
		Character = "Niemann",
		Name = "Dan",
		At = CFrame.lookAt(Vector3.new(-5, 0, -3), middle),
	})
	fight.seats.Cid:aim(Vector3.new(-100, 0, -3))
	fight.me:script("0.2 M1:0.8, 1.4 2, 2.6 1, 3.8 3")
	fight.seats.Bob:script("0.9 1, 2 2, 3.2 M1:1")
	fight.seats.Cid:script("0.2 2, 1.5 1, 2.8 3")
	local press = fight:server("Sparring.Driver").press
	for i, name in { "Skill1", "Skill2", "Skill4", "Skill1" } do
		fight.me:at(0.3 + i * 0.9, function()
			fight:run(press, dan, name)
		end)
	end
end

-- What is the same for all of them.
local SHARED: { Deed } = {
	{
		Name = "Uppercut",
		Studs = 5,
		Most = 2.6,
		Do = function(fight)
			fight.me:script("0 M1:1.7, 0.9 Space:0.9")
		end,
	},
	{
		Name = "Downslam",
		Studs = 5,
		Most = 2.8,
		Do = function(fight)
			fight.me:script("0 M1:1.05, 1.1 Space, 1.35 M1")
		end,
	},
	{
		Name = "DashStrike",
		Studs = 16,
		Most = 1.6,
		Do = function(fight)
			fight.me:script("0 Q+W:0.2")
		end,
	},
	{
		Name = "DashSide",
		Studs = 7,
		Most = 1.2,
		Do = function(fight)
			fight.me:script("0 Q+D:0.2")
		end,
	},
	{
		Name = "Blocked",
		Studs = 5,
		Most = 2.6,
		Do = function(fight)
			fight.seats.Bob:script("0 F:2.4")
			fight.me:script("0.4 M1:1.7")
		end,
	},
	{
		Name = "Parried",
		Studs = 5,
		Most = 1.6,
		Do = function(fight)
			fight.seats.Bob:script("0.12 F:0.3")
			fight.me:script("0 M1")
		end,
	},
	{ Name = "Four", Studs = 6, Most = 5, Do = four },
	{
		Name = "Crater",
		Studs = 7,
		Most = 2,
		Do = function(fight)
			fight:run(function()
				fight:server("World.Craters").add(Vector3.new(0, 0, -7), 3) -- as a domain leaves it, the largest
			end)
		end,
	},
}

-- What only its owner's screen may be full of: Cid stands beside it.
local SCENES: { Deed } = {
	{
		Name = "Awakening",
		Studs = 8,
		Most = 7,
		Do = function(fight)
			fight.me:press("G", 0.07)
		end,
	},
}

-- Moves that need somebody to walk into them, or a second press, once more with that: "Skill4+".
local function more(id: string, kind: string): { Deed }
	local character = Roster.All[id]
	local slots = if kind == "awake" then character.Awakening.Slots else character.Slots
	local special = if kind == "awake" then character.Awakening.Special or character.Special else character.Special
	local list: { Deed } = {}
	for i, key in { "1", "2", "3", "4", "R" } do
		local move = character.Moves[if i == 5 then special else slots[i]]
		if not move or not (move.Counter or move.Again) then
			continue
		end
		table.insert(list, {
			Name = (if i == 5 then "Special" else `Skill{i}`) .. "+",
			Most = 4.5,
			Studs = if move.Counter then NEAREST else nil,
			Do = function(fight)
				fight.me:press(key, 0.07)
				if move.Counter then
					fight.seats.Bob:script("0.1 M1:0.8")
				else
					fight.me:script(`{(move.Again.From + 2) / 60} {key}`)
				end
			end,
		})
	end
	return list
end

function Deeds.of(id: string, kind: string): { Deed }
	if kind == "shared" then
		return SHARED
	elseif kind == "scenes" then
		return SCENES
	end
	local list = table.clone(EVERYBODY)
	table.move(more(id, kind), 1, 5, #list + 1, list)
	return list
end

-- How far away the victim should stand for this one.
local function studs(fight: any, id: string, deed: Deed): number
	if deed.Studs then
		return deed.Studs
	end
	local fighter = fight:fighter()
	local index = tonumber(string.match(deed.Name, "^Skill(%d)"))
	local name = if index then fighter.Slots[index] else fighter.Special
	local move = fight:server("Shared.Characters").move(id, name)
	return math.clamp(fight:server("Shared.Core.MoveReach").of(move) * 0.6, NEAREST, FARTHEST)
end

-- Returns what each of the three saw: Onlookers.watch.
function Deeds.watch(fight: any, id: string, kind: string, deed: Deed): any
	if fight.cast:of(fight.me).Character.Id ~= id or not fight.foe or kind == "shared" or kind == "scenes" then
		fight:become(id, "Gotham", 6)
	end
	if kind == "awake" and not fight:fighter().Model:GetAttribute("Awake") then
		fight:run(fight:server("Fight.Awakenings").give, fight:fighter(), 20)
		fight:wait(0.4)
		fight:learn()
	elseif deed.Name == "Awakening" then
		fight.cast:fillMeter(fight:fighter())
		fight:wait(0.2)
	end
	fight:again(studs(fight, id, deed))
	return fight:watch(deed.Most, function()
		deed.Do(fight)
	end)
end

return Deeds
