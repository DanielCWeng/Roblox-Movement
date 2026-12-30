--!strict
--[[
	Visitor: Fischer in somebody else's domain. The rules leave him alone by themselves (Domains.Affects); here is what one sees
	of it: a door in the wall for those who stay outside, a round piece of plain floor that goes with him, and the title.
]]

local Domains = require("../../Fight/Domains")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Scenes = require("../../Fight/Scenes")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain
type Visit = { Domain: Domain, Shown: boolean, Faded: boolean }

local SEEN_FROM = 200 -- studs

local Visitor = {}

local live: { [Domain]: boolean } = setmetatable({}, { __mode = "k" }) :: any
Events.DomainOpened:Connect(function(domain)
	live[domain] = true
end)

local function show(fighter: Fighter, cue: string, data: { [string]: any }?)
	Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = cue, Data = data })
end

-- He himself is inside already, so this goes to whoever is near the place where he was.
local function showDoor(fighter: Fighter, at: CFrame)
	local outside: { Player } = {}
	for _, other in Tell.Everybody do
		if other.Player and other ~= fighter and (other.Root.Position - at.Position).Magnitude < SEEN_FROM then
			table.insert(outside, other.Player)
		end
	end
	local door = { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = "DoorInTheWall", Data = { At = at } }
	Net.tell("Fight", outside, door :: any)
end

local function leave(fighter: Fighter)
	fighter.Memory.Visit = nil
	show(fighter, "PlainFloorOver")
end

function Visitor.step(fighter: Fighter)
	local visit: Visit? = fighter.Memory.Visit
	local domain = Domains.of(fighter)
	if domain and domain.Owner == fighter then
		domain = nil
	end
	if visit and visit.Domain ~= domain then
		leave(fighter)
		visit = nil
	end
	if not domain then
		fighter.Memory.Outside = Fighters.feet(fighter)
	end
	local params = fighter.Character.Passive.Params :: any
	if domain and not visit then
		if live[domain] then -- it was already running: nobody took him in, he walked
			Events.Deed:Fire(fighter, "BackRoomTitle", 1)
			if fighter.Memory.Outside then
				showDoor(fighter, fighter.Memory.Outside)
			end
		end
		fighter.Memory.Visit = { Domain = domain, Shown = false, Faded = false }
	elseif visit and not visit.Shown then
		if not Scenes.isLocked(fighter) then -- while the scene runs nobody is shown anything of him
			visit.Shown = true
			show(fighter, "PlainFloor", { Radius = params.CircleRadius })
		end
	elseif visit and not visit.Faded and domain and domain:Affects(fighter) > 0 then
		visit.Faded = true
		show(fighter, "PlainFloorFades")
	end
end

return Visitor
