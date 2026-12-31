--[[
	Roster: the data files of all characters for the specs, and small sums about them. Loaded one by one, because the game's own loader
	(shared/Characters) looks for instances, which Lune doesn't have.
]]

local Config = require("../src/shared/Config")
local Punches = require("../src/shared/Core/Punches")

local Roster = {}

Roster.All = {
	Gotham = require("../src/shared/Characters/Gotham"),
	Witty = require("../src/shared/Characters/Witty"),
	Magnus = require("../src/shared/Characters/Magnus"),
	Hikaru = require("../src/shared/Characters/Hikaru"),
	Fischer = require("../src/shared/Characters/Fischer"),
	Niemann = require("../src/shared/Characters/Niemann"),
	Polgar = require("../src/shared/Characters/Polgar"),
	Tal = require("../src/shared/Characters/Tal"),
	Gukesh = require("../src/shared/Characters/Gukesh"),
	Botez = require("../src/shared/Characters/Botez"),
	Anna = require("../src/shared/Characters/Anna"),
	Pigeon = require("../src/shared/Characters/Pigeon"),
}

-- Their ids in the order of the character select. A test that is meant for everybody goes through these.
Roster.Ids = {} :: { string }
for id in Roster.All do
	table.insert(Roster.Ids, id)
end
table.sort(Roster.Ids, function(a, b)
	return Roster.All[a].Order < Roster.All[b].Order
end)

Roster.Scenes = {
	Gotham = require("../src/client/Characters/Gotham/Scenes"),
	Witty = require("../src/client/Characters/Witty/Scenes"),
	Magnus = require("../src/client/Characters/Magnus/Scenes"),
	Hikaru = require("../src/client/Characters/Hikaru/Scenes"),
	Fischer = require("../src/client/Characters/Fischer/Scenes"),
	Niemann = require("../src/client/Characters/Niemann/Scenes"),
	Polgar = require("../src/client/Characters/Polgar/Scenes"),
	Tal = require("../src/client/Characters/Tal/Scenes"),
	Gukesh = require("../src/client/Characters/Gukesh/Scenes"),
	Botez = require("../src/client/Characters/Botez/Scenes"),
	Anna = require("../src/client/Characters/Anna/Scenes"),
	Pigeon = require("../src/client/Characters/Pigeon/Scenes"),
}

-- Everything a character says, in the words of the public version: lines, greetings and captions.
function Roster.texts(id: string): { [string]: boolean }
	local said = {}
	local function add(text: any)
		if text then
			said[if type(text) == "string" then text else text.Parody] = true
		end
	end
	for _, line in Roster.All[id].Lines do
		add(line)
	end
	for _, line in Roster.All[id].Meets or {} do
		add(line)
	end
	for _, scene in Roster.Scenes[id] do
		for _, shot in scene.Shots do
			add(shot.Caption)
		end
	end
	return said
end

-- Every hit in a move, with where it was found: single, listed, last of a barrage, special cases in Params.
function Roster.hits(move): { { Where: string, Hit: any } }
	local found = {}
	if move.Hit then
		table.insert(found, { Where = "Hit", Hit = move.Hit })
	end
	for i, hit in move.Hits or {} do
		table.insert(found, { Where = `Hits[{i}]`, Hit = hit })
	end
	for key, value in move.Params or {} do
		if type(value) == "table" and value.Damage and value.Down then
			table.insert(found, { Where = `Params.{key}`, Hit = value })
		end
	end
	return found
end

-- What a move does if all of it lands on one person.
function Roster.damage(move): number
	local sum = 0
	for _, hit in move.Hits or {} do
		sum += hit.Damage
	end
	if move.Hit then
		local params = move.Params or {}
		local times = if move.Every then params.Hits or params.Pawns or math.floor(move.Active / move.Every) else 1
		sum += move.Hit.Damage * times
		if params.Last then
			sum += params.Last.Damage - (if move.Every then 0 else move.Hit.Damage)
		end
	end
	return sum
end

-- The numbers of the four punches on the ground.
function Roster.string(character, style: string?): { any }
	local moves = Punches.of(character, style)
	local string = {}
	for i = 1, #Config.Feel.M1.Hits do
		local move = moves[`M1_{i}{if style then ":" .. style else ""}`]
		string[i] = {
			Startup = move.Startup,
			Active = move.Active,
			Recovery = move.Recovery,
			Damage = move.Hit.Damage,
			Stun = move.Hit.Stun or 0,
		}
	end
	return string
end

return Roster
