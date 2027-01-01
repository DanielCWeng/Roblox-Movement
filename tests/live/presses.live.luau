--[[
	A press does the whole move or says no at once (docs/v3/FEEL.md, section 9): the moments that used to go wrong, a few of
	them for each of three characters. All moments, buttons and characters: tests/stress/presses.
]]

local Cases = require("./PressCases")
local Judge = require("./PressJudge")
local Presses = require("./Presses")

-- Case, kit, button, connection.
local MOMENTS = {
	Gotham = {
		{ "nobody near", "Normal", "Special", "60" },
		{ "on the ground", "Normal", "Awaken", "120" },
		{ "in skill 1", "Normal", "Skill4", "200" },
		{ "cooldown for long", "Normal", "Skill2", "60" },
		{ "punch ends in 11 frames", "Normal", "Skill1", "200" },
		{ "8 frames before the own scene ends", "Normal", "Skill2", "60" },
		{ "the camera is back", "Normal", "M1", "120" },
		{ "somebody's scene is over", "Normal", "Block", "60" },
		{ "its own cut", "Awake", "Skill3", "120" },
	},
	Witty = {
		{ "nobody near", "Normal", "Dash", "0" },
		{ "skill 1 ends in 8 frames", "Normal", "Dash", "200" },
		{ "the awakening ends in 3 frames", "Awake", "Skill4", "60" },
		{ "the awakening runs out during it", "Awake", "Skill1", "60" },
		{ "about to misfire", "Normal", "Skill2", "120" },
		{ "its own cut", "Awake", "Skill1", "0" },
	},
	Fischer = {
		{ "nobody near", "Normal", "Dash", "60" }, -- its strike belongs to one of his two pieces
		{ "hammering, 5 times", "Normal", "Skill1", "120" },
		{ "the domain is used up", "Awake", "Awaken", "60" },
		{ "pinned", "Normal", "Dash", "60" },
		{ "a parry's cut is over", "Normal", "M1", "60" },
		{ "its own cut", "Awake", "Skill2", "60" },
	},
}

local function caseOf(name: string): any
	for _, case in Cases do
		if case.Name == name then
			return case
		end
	end
	error(`there is no moment called {name}`)
end

return function(T: any)
	T.describe("A press", function()
		for character, moments in MOMENTS do
			T.it(`of {character} is a whole move or a no at once`, function()
				local bench = Presses.new({ character = character })
				local wrong = {}
				for _, moment in moments do
					local name, kit, button, connection = table.unpack(moment)
					local case = caseOf(name)
					bench:line(Presses.Connections[connection])
					local trial = bench:try(case, kit, button)
					T.truthy(trial, `{name}, {button}: could not be set up`)
					for _, one in if trial then Judge.judge(trial, case) else {} do
						table.insert(wrong, `{name}, {kit} {button}, {connection} ms: {one.Kind}, {one.Note}`)
					end
				end
				T.eq(table.concat(wrong, "\n"), "")
			end)
		end
	end)
end
