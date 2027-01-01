--[[
	The words a player can read, against docs/guardrails.md: no real names in the public version, no words that Roblox
	or the people behind the characters would mind, nothing from somebody else's series.
]]

local Combos = require("../../src/shared/Combos")
local Config = require("../../src/shared/Config")
local Labels = require("../../src/shared/Core/Labels")
local Roster = require("../Roster")
local SharedScenes = require("../../src/client/Scenes/SharedScenes")
local Words = require("../../src/client/Screens/Words")

-- Whole words, lower case. Only the Real version of a text may use the first list.
local REAL_NAMES = {
	"judit",
	"polgar",
	"polgár",
	"gotham",
	"gothamchess",
	"levy",
	"rozman",
	"magnus",
	"carlsen",
	"hikaru",
	"nakamura",
	"gmhikaru",
	"bobby",
	"fischer",
	"hans",
	"niemann",
	"volen",
	"dyulgerov",
	"witty",
	"alien",
	"spassky",
	"reykjavik",
	"tal",
	"mikhail",
	"misha",
	"riga",
	"botez",
	"botezlive",
	"alexandra",
	"andrea",
	"anna",
	"cramling",
	"pia",
	"juan",
	"bellon",
}
local NEVER = {
	-- accusations, gambling, drugs, sex, politics, lawsuits
	"cheat",
	"cheater",
	"cheating",
	"beads",
	"engine",
	"stockfish",
	"lawsuit",
	"sue",
	"casino",
	"bet",
	"gamble",
	"wager",
	"poker",
	"slot",
	"jackpot",
	"lottery",
	"bongcloud",
	"bong",
	"wine",
	"beer",
	"sexy",
	"jew",
	"jewish",
	"1992",
	-- other people's marks
	"jujutsu",
	"kaisen",
	"sukuna",
	"gojo",
	"void",
	"shrine",
	"mahoraga",
	"hakari",
	"toji",
	"megumi",
	"itadori",
	"fide",
	"freestyle",
	"lichess",
	"netflix",
}

return function(T)
	local function look(where: string, text: string, realAllowed: boolean?)
		for word in string.gmatch(string.lower(text), "[%a%d]+") do
			T.falsy(table.find(NEVER, word), `{where} says "{word}"`)
			if not realAllowed then
				-- "Alien Gambit" and "Knight Visitor" are about aliens, not about a person.
				T.falsy(word ~= "alien" and table.find(REAL_NAMES, word), `{where} says "{word}"`)
			end
		end
	end
	local function text(where: string, value: any)
		if type(value) == "string" then
			look(where, value)
		elseif value then
			look(where, value.Parody)
			look(where, value.Real, true)
		end
	end

	T.describe("Words", function()
		for id, character in Roster.All do
			T.it(`{id} says nothing we would regret`, function()
				text("Name", character.Name)
				look("Role", character.Role)
				look("Tagline", character.Tagline)
				for _, part in { character.Passive, character.SecondJump, character.Awakening, character.Domain or {} } do
					look("Name", (part :: any).Name or "")
					look("Hint", (part :: any).Hint or "")
				end
				for name, move in character.Moves do
					text(name, move.Name)
					look(name, move.Tag or "")
					look(name, move.Hint)
				end
				for name, line in character.Lines do
					text(`Lines.{name}`, line)
				end
				for name, line in character.Meets or {} do
					text(`Meets.{name}`, line)
				end
				for outfit, lines in character.Outfits or {} do
					for _, line in lines do
						look(`Outfits.{outfit}`, line)
					end
				end
				for _, list in { character.Emotes, character.Titles } do
					for _, entry in list :: any do
						look(entry.Id, entry.Name)
						look(entry.Id, entry.Hint or entry.Task)
					end
				end
				for name, scene in Roster.Scenes[id] do
					for _, shot in scene.Shots do
						text(`{name}.{shot.Name}`, shot.Caption)
						look(`{name}.{shot.Name}`, shot.Title or "")
						look(`{name}.{shot.Name}`, shot.Name)
					end
				end
			end)
		end
		T.it("nor does the interface", function()
			local function walk(where: string, value: any)
				if type(value) == "string" then
					look(where, value)
				elseif type(value) == "table" then
					for key, one in value do
						walk(`{where}.{key}`, one)
					end
				elseif type(value) == "function" then
					local ok, made = pcall(value, 2, 3)
					look(where, if ok and type(made) == "string" then made else "")
				end
			end
			for name, value in Words do
				walk(name, value)
			end
		end)
		T.it("a key named in a move's text is one the interface can translate", function()
			-- Phones and gamepads have no G. Kit/KeyCap puts in what this device has.
			local function keys(where: string, said: string)
				for _, before in { "[Pp]ress", "[Hh]old", "[Tt]ap", "[Ll]et go of" } do
					for key in string.gmatch(said, `{before} ([%u%d])%f[%W]`) do
						T.truthy(Words.KeysInTexts[key], `{where} names the key {key}`)
					end
				end
			end
			for id, character in Roster.All do
				keys(id, character.Awakening.Hint)
				keys(id, if character.Domain then character.Domain.Hint else "")
				for name, move in character.Moves do
					keys(`{id}.{name}`, move.Hint)
				end
			end
			for name, hint in Labels :: any do
				keys(name, hint)
			end
			for id, routes in Combos :: any do
				for _, route in routes do
					keys(`{id}: {route.Name}`, route.Note)
				end
			end
			for _, tip in Words.LoadingTips do
				T.falsy(string.find(tip, "[Pp]ress [%u%d]%f[%W]"), `"{tip}" names a key`)
			end
		end)
		T.it(
			"everybody has a word for everybody, except the two who never get one (docs/guardrails.md, section 2)",
			function()
				for id, character in Roster.All do
					for other in Roster.All do
						local apart = (id == "Magnus" and other == "Niemann") or (id == "Niemann" and other == "Magnus")
						T.eq((character.Meets or {})[other] ~= nil, not apart, `{id} meets {other}`)
					end
				end
			end
		)
		T.it("nor does anything shared", function()
			for name, scene in SharedScenes do
				for _, shot in scene.Shots do
					text(name, shot.Caption)
					look(name, shot.Title or "")
				end
			end
			for _, district in Config.Place.Districts do
				look("Place", district.Name)
			end
			for _, task in Config.Game.Tasks do
				look("Tasks", task.Text)
			end
			for _, good in Config.Goods do
				look("Goods", good.Name)
				look("Goods", good.Hint)
			end
			for _, badge in Config.Game.Badges do
				look("Badges", badge.Name)
				look("Badges", badge.Task)
			end
			for _, badge in Config.Art.Badges do
				look("Badges", badge.Name)
			end
			for _, setting in Config.Settings do
				look("Settings", setting.Name)
			end
		end)
	end)
end
