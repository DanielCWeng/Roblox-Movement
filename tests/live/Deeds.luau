--[[
	Everything a fighter can do to somebody, in the order in which cover.live and tests/stress/cover watch it. `Do` presses
	the buttons; Studs is how far away the victim stands, Kind "normal" or "awake".
]]

local roblox = require("@lune/roblox")

local Vector3 = roblox.Vector3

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
	{
		Name = "Awakening",
		Studs = 8,
		Most = 7,
		Do = function(fight)
			fight.me:press("G", 0.07)
		end,
	},
	{
		Name = "Crater",
		Studs = 7,
		Most = 2,
		Do = function(fight)
			fight:run(function()
				fight:server("World.Craters").add(Vector3.new(0, 0, -7), 8)
			end)
		end,
	},
}

function Deeds.of(id: string, kind: string): { Deed }
	local list = table.clone(EVERYBODY)
	if kind == "shared" then
		list = SHARED
	end
	return list
end

-- How far away the victim should stand for this one.
local function studs(fight: any, id: string, deed: Deed): number
	if deed.Studs then
		return deed.Studs
	end
	local fighter = fight:fighter()
	local index = tonumber(string.match(deed.Name, "^Skill(%d)$"))
	local name = if index then fighter.Slots[index] else fighter.Special
	local move = fight:server("Shared.Characters").move(id, name)
	return math.clamp(fight:server("Shared.Core.MoveReach").of(move) * 0.6, NEAREST, FARTHEST)
end

-- Returns what each of the three saw: Onlookers.watch.
function Deeds.watch(fight: any, id: string, kind: string, deed: Deed): any
	if fight.cast:of(fight.me).Character.Id ~= id or not fight.foe or kind == "shared" then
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
