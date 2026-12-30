--!strict
--[[
	Visitor: Fischer in somebody else's domain. The rules leave him alone by themselves (Domains.Affects); here is what one sees
	of it, a round piece of plain floor that goes with him, and the title for walking in through the wall.
]]

local Domains = require("../../Fight/Domains")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Domain = FightTypes.Domain
type Visit = { Domain: Domain, Faded: boolean }

local Visitor = {}

local live: { [Domain]: boolean } = setmetatable({}, { __mode = "k" }) :: any
Events.DomainOpened:Connect(function(domain)
	live[domain] = true
end)

local function show(fighter: Fighter, cue: string, data: { [string]: any }?)
	Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = cue, Data = data })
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
	local params = fighter.Character.Passive.Params :: any
	if domain and not visit then
		if live[domain] then -- it was already running: nobody took him in, he walked
			Events.Deed:Fire(fighter, "BackRoomTitle", 1)
		end
		fighter.Memory.Visit = { Domain = domain, Faded = false }
		show(fighter, "PlainFloor", { Radius = params.CircleRadius })
	elseif visit and not visit.Faded and domain and domain:Affects(fighter) > 0 then
		visit.Faded = true
		show(fighter, "PlainFloorFades")
	end
end

return Visitor
